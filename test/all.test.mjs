// Run with: node --test
import assert from 'node:assert/strict';
import { mkdtemp, rmdir } from 'node:fs/promises';
import { createServer } from 'node:net';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { firstLine, secondLine } from '../src/card.mjs';
import { look, parseProcesses } from '../src/claude.mjs';
import { describe, kindOfWork, modelName } from '../src/details.mjs';
import { connectToDiscord, decode, encode } from '../src/discord.mjs';

const NOW = Date.parse('Wed Dec 23 12:00:00 2026 UTC');
const START = 'Wed Dec 23 10:00:00 2026';
const app = [1, { start: 0, command: '/Applications/Claude.app/Contents/MacOS/Claude' }];
const terminal = [2, { start: Date.parse(`${START} UTC`), command: 'claude' }];
const session = (status, minutesAgo = 0) => ({ pid: 2, status, procStart: START, statusUpdatedAt: NOW - minutesAgo * 60_000 });
const decide = (sessions, processes) => look(sessions, new Map(processes), NOW)?.mood ?? null;

test('busy means working, everything else means your turn', () => {
  assert.equal(decide([session('busy', 300)], [app, terminal]), 'working');
  for (const status of ['idle', 'waiting', 'shell', undefined]) assert.equal(decide([session(status)], [app, terminal]), 'waiting');
});
test('two busy chats at once are a swarm', () => {
  assert.equal(decide([session('busy'), session('idle')], [terminal]), 'working');
  assert.equal(decide([session('busy'), session('busy')], [terminal]), 'swarming');
});
test('nothing shows when Claude is closed or a terminal was forgotten', () => {
  assert.equal(decide([], []), null);
  assert.equal(decide([session('busy')], []), null);
  assert.equal(decide([session('idle', 59)], [terminal]), 'waiting');
  assert.equal(decide([session('idle', 61)], [terminal]), null);
});
test('a reused process number is not Claude', () => {
  assert.equal(decide([session('busy')], [[2, { ...terminal[1], command: '/bin/zsh' }]]), null);
  assert.equal(decide([session('busy')], [[2, { ...terminal[1], start: NOW }]]), null);
});
test('reads the process list, including paths with spaces', () => {
  const list = parseProcesses('  7 Sun Dec  6 09:08:07 2026     /A b/claude\nrubbish\n');
  assert.deepEqual([...list], [[7, { start: new Date(2026, 11, 6, 9, 8, 7).getTime(), command: '/A b/claude' }]]);
});
test('messages survive being cut anywhere', () => {
  const bytes = Buffer.concat([encode(1, { a: 'ქ' }), encode(3, {})]);
  for (let cut = 0; cut <= bytes.length; cut++) {
    const first = decode(bytes.subarray(0, cut));
    const second = decode(Buffer.concat([first.rest, bytes.subarray(cut)]));
    assert.deepEqual([...first.messages, ...second.messages], [{ op: 1, body: { a: 'ქ' } }, { op: 3, body: {} }]);
  }
});

test('the newest working chat comes first, and only a fresh question counts', () => {
  const see = (...sessions) => look(sessions, new Map([app, terminal]), NOW);
  assert.deepEqual(see(session('busy', 9), session('busy', 1)).busy.map((chat) => (NOW - chat.statusUpdatedAt) / 60_000), [1, 9]);
  assert.equal(see(session('waiting', 5)).hasQuestion, true);
  assert.equal(see(session('waiting', 90)).hasQuestion, false);
});
test('the card uses your name when you give one', () => {
  assert.equal(firstLine({ mood: 'waiting' }, 'Ana'), 'Claude is waiting for Ana');
  assert.equal(firstLine({ mood: 'waiting' }), 'Claude is waiting for its human');
  assert.equal(firstLine({ mood: 'swarming' }, 'Ana'), 'Ana is swarming agents in Claude');
  assert.equal(firstLine({ mood: 'swarming' }), 'Swarming agents in Claude');
});
test('the second line leaves out what it does not know', () => {
  const working = { mood: 'working', busy: [{}] };
  assert.equal(secondLine(working, { doing: 'Editing files', model: 'Opus 5.6' }), 'Editing files · Opus 5.6');
  assert.equal(secondLine(working, { doing: 'Thinking' }), 'Thinking');
  assert.equal(secondLine(working, null), undefined);
  assert.equal(secondLine({ mood: 'swarming', busy: [{}, {}, {}] }, null), '3 chats at once');
  assert.equal(secondLine({ mood: 'waiting', busy: [], hasQuestion: true }), 'It has a question');
  assert.equal(secondLine({ mood: 'waiting', busy: [], hasQuestion: false }), undefined);
});
test('model names are short, and strange ones are left out', () => {
  assert.equal(modelName('claude-opus-5-6'), 'Opus 5.6');
  assert.equal(modelName('claude-haiku-4-5-20251001'), 'Haiku 4.5');
  assert.equal(modelName('claude-sonnet-4-20250514'), 'Sonnet 4');
  for (const id of ['<synthetic>', 'secret-model', undefined]) assert.equal(modelName(id), undefined);
});

const asked = (text) => ({ type: 'user', message: { content: text } });
const used = (name, input = {}) => ({ type: 'assistant', message: { model: 'claude-opus-5-6', content: [{ type: 'tool_use', name, input }] } });
const answer = { type: 'user', message: { content: [{ type: 'tool_result', content: 'ok' }] } };
const chat = (...entries) => describe(entries.map((entry) => JSON.stringify(entry)).join('\n'));
test('says what the newest known tool does', () => {
  assert.deepEqual(chat(asked('hi'), used('Read'), answer, used('Edit'), answer, used('TodoWrite')), { doing: 'Editing files', model: 'Opus 5.6' });
  assert.equal(chat(used('Edit'), answer, asked('something new')).doing, 'Thinking');
  assert.equal(chat({ ...used('Edit'), isSidechain: true }).doing, 'Thinking');
  assert.equal(describe('cut off"}\n' + JSON.stringify(used('Bash')) + '\n{"half').doing, 'Running commands');
  assert.deepEqual(describe('null\n7\n'), { doing: 'Thinking', model: undefined });
  assert.equal(kindOfWork('mcp__Claude_Browser__navigate'), 'Using a browser');
});
test('nothing written in a chat can reach the card', () => {
  const seen = JSON.stringify(chat(asked('SECRET'), used('Bash', { command: 'SECRET' }), used('mcp__SECRET__SECRET', { file: 'SECRET' })));
  assert.ok(!seen.includes('SECRET'));
});

async function fakeDiscord(t, answer) {
  const folder = await mkdtemp(join(tmpdir(), 'cd-'));
  const received = [];
  const server = createServer((socket) => socket.on('data', (data) => {
    for (const message of decode(data).messages) { received.push(message); answer(socket, message); }
  }));
  await new Promise((resolve) => server.listen(join(folder, 'discord-ipc-3'), resolve));
  t.after(async () => { await new Promise((resolve) => server.close(resolve)); await rmdir(folder); });
  return { folder, received };
}
test('connects, answers pings, shows a card and notices Discord quitting', async (t) => {
  let done;
  const quit = new Promise((resolve) => { done = resolve; });
  const { folder, received } = await fakeDiscord(t, (socket, { op, body }) => {
    if (op === 0) socket.write(Buffer.concat([encode(1, { evt: 'READY' }), encode(3, { n: 1 })]));
    if (body.cmd) socket.end();
  });
  const discord = await connectToDiscord('123', { folder, onClose: done });
  discord.show({ details: 'hi' });
  await quit;
  assert.deepEqual(received[0], { op: 0, body: { v: 1, client_id: '123' } });
  assert.ok(received.some(({ op, body }) => op === 4 && body.n === 1));
  assert.ok(received.some(({ body }) => body.args?.activity?.details === 'hi'));
});
test('explains a refused ID and a closed Discord', async (t) => {
  const { folder } = await fakeDiscord(t, (socket) => socket.write(encode(2, { code: 4000, message: 'Invalid Client ID' })));
  await assert.rejects(connectToDiscord('123', { folder }), /Invalid Client ID/);
  await assert.rejects(connectToDiscord('123', { folder: join(folder, 'none') }), /not open/);
});
