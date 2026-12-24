// The real app, real Claude Code and a pretend Discord, together on Windows:
//   node windows/Tests/end-to-end.mjs <path to Claude-Presence.exe>
// Needs Claude Code from npm. It gets a pretend server that never answers, so it stays busy and needs no account.
import assert from 'node:assert/strict';
import { execFileSync, spawn } from 'node:child_process';
import { mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { createServer as createWebServer } from 'node:http';
import { createServer } from 'node:net';
import { homedir, tmpdir } from 'node:os';
import { join, resolve } from 'node:path';

const exe = resolve(process.argv[2]);
const ID = '123456789012345678', PROJECT = 'top-secret-project', PROMPT = 'hush-hush';
const sessionsFolder = join(homedir(), '.claude', 'sessions');

const messages = [];
let sockets = [], server, lost = 0;
function encode(op, body) {
  const data = Buffer.from(JSON.stringify(body)), header = Buffer.alloc(8);
  header.writeUInt32LE(op, 0);
  header.writeUInt32LE(data.length, 4);
  return Buffer.concat([header, data]);
}
function openDiscord() {
  server = createServer((socket) => {
    let rest = Buffer.alloc(0);
    sockets.push(socket);
    socket.on('error', () => {});
    socket.on('close', () => { lost++; sockets = sockets.filter((one) => one !== socket); });
    socket.on('data', (chunk) => {
      rest = Buffer.concat([rest, chunk]);
      while (rest.length >= 8 && rest.length >= 8 + rest.readUInt32LE(4)) {
        const end = 8 + rest.readUInt32LE(4), op = rest.readUInt32LE(0), body = JSON.parse(rest.subarray(8, end));
        rest = rest.subarray(end);
        messages.push({ op, body });
        if (op === 0) socket.write(encode(1, { cmd: 'DISPATCH', evt: 'READY' }));
        if (op === 1) { console.log('  card:', body.args.activity.details); socket.write(encode(1, { cmd: 'SET_ACTIVITY', evt: null, nonce: body.nonce })); }
      }
    });
  });
  return new Promise((done, fail) => server.once('error', fail).listen('\\\\.\\pipe\\discord-ipc-0', done));
}
function closeDiscord() {
  sockets.forEach((socket) => socket.destroy());
  return new Promise((done) => server.close(done));
}

async function until(what, check, seconds = 45) {
  const start = Date.now();
  while (!check()) {
    if (Date.now() - start > seconds * 1000) throw new Error(`Never happened: ${what}`);
    await new Promise((done) => setTimeout(done, 200));
  }
  console.log(`ok    ${what} (${((Date.now() - start) / 1000).toFixed(1)} s)`);
}
const cards = () => messages.filter(({ op }) => op === 1).map(({ body }) => body.args.activity);
const newest = (words, from = 0) => () => cards().length > from && cards().at(-1).details === words;
const running = (name) => execFileSync('tasklist', ['/FI', `IMAGENAME eq ${name}`, '/NH'], { encoding: 'utf8' }).split('\n').filter((line) => line.startsWith(name)).length;

const web = createWebServer((request) => request.resume()).listen(0, '127.0.0.1');
await new Promise((done) => web.once('listening', done));
const cwd = join(tmpdir(), PROJECT);
mkdirSync(cwd, { recursive: true });
const chats = [];
function startClaude() {
  const chat = spawn('claude', ['-p', PROMPT], {
    cwd, shell: true, stdio: 'ignore',
    env: { ...process.env, ANTHROPIC_API_KEY: 'not-a-real-key', ANTHROPIC_BASE_URL: `http://127.0.0.1:${web.address().port}` },
  });
  chats.push(chat);
  return chat;
}
function stop(chat) {
  try { execFileSync('taskkill', ['/PID', String(chat.pid), '/T', '/F'], { stdio: 'ignore' }); } catch { /* it had ended */ }
}

const settingsFolder = join(process.env.APPDATA, 'Claude Presence');
mkdirSync(settingsFolder, { recursive: true });
writeFileSync(join(settingsFolder, 'settings.json'), JSON.stringify({ name: 'Ana', applicationId: ID, on: true }));

let failed = false;
try {
  await openDiscord();
  const app = spawn(exe, ['--quiet'], { stdio: 'ignore' });
  let code = null;
  app.once('exit', (value) => { code = value; });
  await until('the app says hello with the number', () => messages.length > 0);
  assert.deepEqual(messages[0], { op: 0, body: { v: 1, client_id: ID } });
  assert.equal(cards().length, 0, 'No card while Claude is closed');

  const first = startClaude();
  await until('one busy Claude: "Claude is working"', newest('Claude is working'));
  const card = cards()[0];
  assert.equal(card.name, 'Claude');
  assert.match(card.assets.large_image, /icon\.png\?v=2$/);
  assert.ok(Math.abs(Date.now() - card.timestamps.start) < 60_000);
  const second = startClaude();
  await until('two busy: "Ana is swarming agents in Claude"', newest('Ana is swarming agents in Claude'));
  stop(second);
  await until('one again', newest('Claude is working', 2));

  // Real Claude writes "idle" when it's done. This one never is, so write it for it.
  for (const name of readdirSync(sessionsFolder).filter((one) => /^\d+\.json$/.test(one))) {
    const file = join(sessionsFolder, name), session = JSON.parse(readFileSync(file, 'utf8'));
    console.log('  status file:', session.status, session.pidDomain?.split(':')[0]);
    writeFileSync(file, JSON.stringify({ ...session, status: 'idle', statusUpdatedAt: Date.now() }));
  }
  await until('idle: "Claude is waiting for Ana"', newest('Claude is waiting for Ana'));

  let before = cards().length;
  await closeDiscord();
  await new Promise((done) => setTimeout(done, 7000));
  await openDiscord();
  await until('Discord came back, and so did the card', newest('Claude is waiting for Ana', before));

  let gone = lost;
  stop(first);
  await until('Claude closed, so the card went away', () => lost > gone && sockets.length === 0);

  before = cards().length;
  startClaude();
  await until('Claude opened again', newest('Claude is working', before));

  spawn(exe, [], { stdio: 'ignore' });
  await new Promise((done) => setTimeout(done, 3000));
  assert.equal(running('Claude-Presence.exe'), 1, 'Only one copy runs');

  gone = lost;
  execFileSync(exe, ['--quit']);
  await until('quitting took the card away', () => lost > gone && sockets.length === 0 && code === 0, 10);
  assert.equal(running('Claude-Presence.exe'), 0);

  const everything = JSON.stringify(messages);
  for (const secret of [PROJECT, PROMPT]) assert.ok(!everything.includes(secret), `The card gave away "${secret}"`);
  console.log(`ok    nothing about the work in ${messages.length} messages`);
} catch (error) {
  failed = true;
  console.error('FAIL ', error);
} finally {
  chats.forEach(stop);
  try { execFileSync(exe, ['--quit']); } catch { /* it never started */ }
}
process.exit(failed ? 1 : 0);
