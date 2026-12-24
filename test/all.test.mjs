// Run with: node --test
import assert from 'node:assert/strict';
import { execFile } from 'node:child_process';
import { mkdir, mkdtemp, rm, rmdir, writeFile } from 'node:fs/promises';
import { createServer } from 'node:net';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { makeCard } from '../src/card.mjs';
import { look, parseProcesses } from '../src/claude.mjs';
import { connectToDiscord, decode, encode } from '../src/discord.mjs';

const NOW = Date.parse('Wed Dec 23 12:00:00 2026 UTC');
const START = 'Wed Dec 23 10:00:00 2026';
const app = [1, { start: 0, command: '/Applications/Claude.app/Contents/MacOS/Claude' }];
const terminal = [2, { start: Date.parse(`${START} UTC`), command: 'claude' }];
const session = (status, minutesAgo = 0) => ({ pid: 2, status, procStart: START, statusUpdatedAt: NOW - minutesAgo * 60_000 });
const decide = (sessions, processes) => look(sessions, new Map(processes), NOW);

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

test('the card uses your name when you give one', () => {
  assert.equal(makeCard('waiting', { name: 'Ana' }).details, 'Claude is waiting for Ana');
  assert.equal(makeCard('waiting').details, 'Claude is waiting for its human');
  assert.equal(makeCard('swarming', { name: 'Ana' }).details, 'Ana is swarming agents in Claude');
  assert.equal(makeCard('swarming').details, 'Swarming agents in Claude');
});
test('the card says only that Claude is working, never on what', () => {
  assert.deepEqual(makeCard('working', { logo: 'https://a.b/c.png' }), {
    name: 'Claude', details: 'Claude is working', assets: { large_image: 'https://a.b/c.png', large_text: 'Claude Code' },
  });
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

test('the installer says what really happened', { skip: process.platform !== 'darwin' && 'needs a Mac' }, async (t) => {
  const home = await mkdtemp(join(tmpdir(), 'claude-presence-'));
  t.after(() => rm(home, { recursive: true }));
  await mkdir(join(home, 'Library/Logs'), { recursive: true });
  await writeFile(join(home, 'Library/Logs/claude-presence.log'), 'Showing: an old line\n');
  // Stands in for macOS: "starting" the helper only writes the line it would have logged.
  await writeFile(join(home, 'launchctl'), `#!/bin/bash
echo "$1" >> "$HOME/calls"
[[ "$1" != print ]] || exit 1
[[ "$1" != bootstrap ]] || echo "$NEWS" >> "$HOME/Library/Logs/claude-presence.log"
`, { mode: 0o755 });
  const install = (news) => new Promise((resolve) => {
    execFile('./install.sh', ['123456789012345678', '--name', 'Ana & Bo'], {
      cwd: join(import.meta.dirname, '..'),
      env: { ...process.env, HOME: home, NEWS: news, PATH: `${home}:${process.env.PATH}` },
    }, (error, stdout, stderr) => resolve({ code: error?.code ?? 0, text: stdout + stderr }));
  });
  const on = await install('Showing: Claude is working');
  assert.equal(on.code, 0);
  assert.match(on.text, /The card is on/);
  assert.match((await install('Discord is not open')).text, /Open the Discord app/);
  const wrong = await install('Invalid Client ID');
  assert.equal(wrong.code, 1);
  assert.match(wrong.text, /doesn't know that number/);
  assert.doesNotMatch(wrong.text, /The card is on/);
});
