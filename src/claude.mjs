// Works out what Claude Code is doing on this Mac from its status files and the process list.
import { execFile } from 'node:child_process';
import { readdir, readFile } from 'node:fs/promises';
import { homedir } from 'node:os';
import { basename, join } from 'node:path';
import { promisify } from 'node:util';

const SESSIONS = join(homedir(), '.claude', 'sessions');
const DESKTOP_APP = '/Applications/Claude.app/Contents/MacOS/Claude';
const QUIET_AFTER_MS = 60 * 60 * 1000;
const SWARM_SIZE = 2;

/** Parses `ps -axo pid=,lstart=,comm=` into a map of pid to start time and command. */
export function parseProcesses(text) {
  const processes = new Map();
  for (const line of text.split('\n')) {
    const match = line.match(/^\s*(\d+)\s+(\w{3}\s+\w{3}\s+\d+\s+[\d:]{8}\s+\d{4})\s+(.+?)\s*$/);
    if (match) processes.set(Number(match[1]), { start: Date.parse(match[2]), command: match[3] });
  }
  return processes;
}

/** A status file can outlive its session, and macOS can give its number to another program. */
function isAlive(session, processes) {
  const found = processes.get(session.pid);
  if (!found || !basename(found.command).toLowerCase().startsWith('claude')) return false;
  const recorded = Date.parse(`${session.procStart} UTC`);
  return Number.isNaN(recorded) || Math.abs(recorded - found.start) < 2000;
}

/**
 * Returns null when Claude is closed, else `{ mood, busy, hasQuestion }`.
 * `mood` is 'swarming', 'working' or 'waiting'. `busy` holds the working chats, newest first.
 */
export function look(sessions, processes, now) {
  const alive = sessions.filter((session) => isAlive(session, processes));
  const busy = alive.filter(({ status }) => status === 'busy').sort((a, b) => b.statusUpdatedAt - a.statusUpdatedAt);
  // A terminal left open for days shouldn't keep the card up.
  const usedLately = alive.filter(({ statusUpdatedAt }) => now - statusUpdatedAt < QUIET_AFTER_MS);
  const hasQuestion = usedLately.some(({ status }) => status === 'waiting');
  if (busy.length > 0) return { mood: busy.length >= SWARM_SIZE ? 'swarming' : 'working', busy, hasQuestion };
  const appIsOpen = [...processes.values()].some(({ command }) => command === DESKTOP_APP);
  return appIsOpen || usedLately.length > 0 ? { mood: 'waiting', busy, hasQuestion } : null;
}

async function readSessions() {
  let names;
  try {
    names = await readdir(SESSIONS);
  } catch (error) {
    if (error.code === 'ENOENT') return [];
    throw error;
  }
  const sessions = await Promise.all(names.filter((name) => name.endsWith('.json')).map(async (name) => {
    try {
      const { pid, status, statusUpdatedAt, procStart, sessionId, cwd } = JSON.parse(await readFile(join(SESSIONS, name), 'utf8'));
      return { pid, status, statusUpdatedAt, procStart, sessionId, cwd };
    } catch {
      return null; // Claude was rewriting or removing it; the next look will catch up.
    }
  }));
  return sessions.filter(Boolean);
}

export async function lookAtClaude() {
  const [sessions, { stdout }] = await Promise.all([
    readSessions(),
    promisify(execFile)('/bin/ps', ['-axo', 'pid=,lstart=,comm='], {
      env: { ...process.env, LC_ALL: 'C' }, maxBuffer: 16 * 1024 * 1024, timeout: 10_000,
    }),
  ]);
  return look(sessions, parseProcesses(stdout), Date.now());
}
