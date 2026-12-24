// Talks to the Discord app on this Mac through its local socket. Nothing here uses the internet.
import { randomUUID } from 'node:crypto';
import { createConnection } from 'node:net';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const HANDSHAKE = 0, FRAME = 1, CLOSE = 2, PING = 3, PONG = 4;
const MAX_MESSAGE = 1024 * 1024;
const READY_TIMEOUT_MS = 10_000;

export function encode(op, body) {
  const data = Buffer.from(JSON.stringify(body));
  const header = Buffer.alloc(8);
  header.writeUInt32LE(op, 0);
  header.writeUInt32LE(data.length, 4);
  return Buffer.concat([header, data]);
}

/** Splits received bytes into whole messages; `rest` is the unfinished tail. */
export function decode(buffer) {
  const messages = [];
  while (buffer.length >= 8) {
    const length = buffer.readUInt32LE(4);
    if (length > MAX_MESSAGE) throw new Error('Discord sent a message that is too big');
    if (buffer.length < 8 + length) break;
    messages.push({ op: buffer.readUInt32LE(0), body: JSON.parse(buffer.subarray(8, 8 + length).toString('utf8')) });
    buffer = buffer.subarray(8 + length);
  }
  return { messages, rest: buffer };
}

function openSocket(path) {
  return new Promise((resolve, reject) => {
    const socket = createConnection(path);
    socket.once('connect', () => { socket.off('error', reject); resolve(socket); });
    socket.once('error', reject);
  });
}

async function findDiscord(folder) {
  for (let number = 0; number < 10; number++) {
    try {
      return await openSocket(join(folder, `discord-ipc-${number}`));
    } catch { /* not this one */ }
  }
  throw new Error('Discord is not open');
}

/** Resolves once Discord accepts the application ID. `onClose` runs once if the connection later ends. */
export async function connectToDiscord(applicationId, { folder = tmpdir(), onClose = () => {}, onError = () => {} } = {}) {
  const socket = await findDiscord(folder);
  return new Promise((resolve, reject) => {
    let rest = Buffer.alloc(0);
    let ready = false;
    let reason = 'Discord closed the connection';
    const fail = (message) => { reason = message; socket.destroy(); };
    const timer = setTimeout(() => fail('Discord did not answer'), READY_TIMEOUT_MS);

    socket.on('error', (error) => { reason = error.message; });
    socket.on('close', () => {
      clearTimeout(timer);
      if (ready) onClose(reason); else reject(new Error(reason));
    });
    socket.on('data', (chunk) => {
      let decoded;
      try {
        decoded = decode(Buffer.concat([rest, chunk]));
      } catch (error) {
        return fail(error.message);
      }
      rest = decoded.rest;
      for (const { op, body } of decoded.messages) {
        if (op === PING) socket.write(encode(PONG, body));
        else if (op === CLOSE) return fail(body.message ?? reason);
        else if (body.evt === 'ERROR') onError(body.data?.message ?? 'Discord refused the card');
        else if (body.evt === 'READY') {
          ready = true;
          clearTimeout(timer);
          resolve({
            show: (activity) => socket.write(encode(FRAME, {
              cmd: 'SET_ACTIVITY', nonce: randomUUID(), args: { pid: process.pid, activity },
            })),
            /** Discord removes the card when the connection ends. */
            close: () => socket.destroy(),
          });
        }
      }
    });
    socket.write(encode(HANDSHAKE, { v: 1, client_id: applicationId }));
  });
}
