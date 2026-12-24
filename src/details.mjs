// Detailed mode: reads the end of a working chat to learn the kind of work and the model.
// Only the fixed words below and a model name ever leave this file, never anything from the chat.
import { open } from 'node:fs/promises';
import { homedir } from 'node:os';
import { join } from 'node:path';

const PROJECTS = join(homedir(), '.claude', 'projects');
const TAIL_BYTES = 2 * 1024 * 1024; // One pasted picture can fill several hundred kilobytes.

const WORK = [
  [/^(Edit|MultiEdit|Write|NotebookEdit)$/, 'Editing files'],
  [/^(Read|Grep|Glob|LS)$/, 'Reading files'],
  [/^(Bash|BashOutput|Monitor)$/, 'Running commands'],
  [/^(Agent|Task|Workflow|SendMessage)$/, 'Directing helpers'],
  [/^(WebSearch|WebFetch)$|^mcp__.*search/i, 'Looking things up'],
  [/^mcp__.*(browser|chrome)/i, 'Using a browser'],
  [/^mcp__computer-use/, 'Using the Mac'],
];

export function kindOfWork(tool) {
  return WORK.find(([pattern]) => pattern.test(tool))?.[1];
}

/** 'claude-opus-5-6' becomes 'Opus 5.6'. Anything that isn't a Claude model gives undefined. */
export function modelName(id) {
  const match = /^claude-([a-z]+)-(\d{1,2})(?:-(\d{1,2}))?(?!\d)/.exec(id ?? '');
  return match ? `${match[1][0].toUpperCase()}${match[1].slice(1)} ${match[2]}${match[3] ? `.${match[3]}` : ''}` : undefined;
}

/** Reads chat lines from the newest back to the last thing the person asked. */
export function describe(text) {
  let doing, model;
  for (const line of text.split('\n').reverse()) {
    let entry;
    try {
      entry = JSON.parse(line);
    } catch {
      continue; // cut off by the start of the tail, or still being written
    }
    const content = entry?.message?.content;
    if (entry?.isSidechain || content === undefined) continue;
    if (entry.type === 'assistant') {
      model ??= modelName(entry.message.model);
      const tools = Array.isArray(content) ? content.filter((block) => block.type === 'tool_use') : [];
      for (const tool of tools.reverse()) doing ??= kindOfWork(tool.name);
    } else if (entry.type === 'user' && !(Array.isArray(content) && content.some((block) => block.type === 'tool_result'))) {
      doing ??= 'Thinking'; // Older work belongs to an earlier question.
    }
    if (doing && model) break;
  }
  return { doing: doing ?? 'Thinking', model };
}

export async function readDetails({ sessionId, cwd }) {
  if (!/^[\w-]+$/.test(sessionId ?? '') || typeof cwd !== 'string') return null;
  let file;
  try {
    file = await open(join(PROJECTS, cwd.replace(/[^A-Za-z0-9]/g, '-'), `${sessionId}.jsonl`));
    const { size } = await file.stat();
    const length = Math.min(size, TAIL_BYTES);
    const { buffer, bytesRead } = await file.read(Buffer.alloc(length), 0, length, size - length);
    return describe(buffer.toString('utf8', 0, bytesRead));
  } catch {
    return null; // The card still works without the extra line.
  } finally {
    await file?.close();
  }
}
