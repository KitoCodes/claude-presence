// Detailed mode: reads the end of a working chat to learn the kind of work, the language and the model.
// Only the fixed words below and a model name ever leave this file, never anything from the chat.
import { open } from 'node:fs/promises';
import { homedir } from 'node:os';
import { extname, join } from 'node:path';

const PROJECTS = join(homedir(), '.claude', 'projects');
const TAIL_BYTES = 2 * 1024 * 1024; // One pasted picture can fill several hundred kilobytes.
const THINKING = { doing: 'Thinking', picture: 'thinking' };

const WORK = [
  [/^(Edit|MultiEdit|Write|NotebookEdit)$/, 'Editing files', 'editing', 'Editing'],
  [/^(Read|Grep|Glob|LS)$/, 'Reading files', 'reading', 'Reading'],
  [/^(Bash|BashOutput|Monitor)$/, 'Running commands', 'commands'],
  [/^(Agent|Task|Workflow|SendMessage)$/, 'Directing helpers', 'helpers'],
  [/^(WebSearch|WebFetch)$|^mcp__.*search/i, 'Looking things up', 'searching'],
  [/^mcp__.*(browser|chrome)/i, 'Using a browser', 'browser'],
  [/^mcp__computer-use/, 'Using the Mac', 'mac'],
];

/** File endings to a language's name and its picture in docs/card. */
const LANGUAGES = new Map(Object.entries({
  js: ['JavaScript', 'js'], mjs: ['JavaScript', 'js'], cjs: ['JavaScript', 'js'], jsx: ['React', 'react'], tsx: ['React', 'react'],
  ts: ['TypeScript', 'ts'], py: ['Python', 'py'], ipynb: ['a notebook', 'py'], swift: ['Swift', 'swift'], html: ['HTML', 'html'],
  css: ['CSS', 'css'], scss: ['CSS', 'css'], json: ['JSON', 'json'], yml: ['YAML', 'yaml'], yaml: ['YAML', 'yaml'], md: ['Markdown', 'md'],
  sh: ['a shell script', 'sh'], zsh: ['a shell script', 'sh'], java: ['Java', 'java'], kt: ['Kotlin', 'kt'], cs: ['C#', 'cs'], c: ['C', 'c'],
  h: ['C', 'c'], cpp: ['C++', 'cpp'], hpp: ['C++', 'cpp'], go: ['Go', 'go'], rs: ['Rust', 'rs'], lua: ['Lua', 'lua'], luau: ['Luau', 'lua'],
  rb: ['Ruby', 'rb'], php: ['PHP', 'php'], sql: ['SQL', 'sql'],
}));

export const pictures = [...new Set([THINKING.picture, ...WORK.map(([, , picture]) => picture), ...[...LANGUAGES.values()].map(([, picture]) => picture)])];

/** Turns a tool into words and a picture, or undefined for a tool that says nothing about the work. */
export function kindOfWork({ name, input }) {
  const found = WORK.find(([pattern]) => pattern.test(name));
  if (!found) return undefined;
  const [, doing, picture, verb] = found;
  const path = input?.file_path ?? input?.notebook_path;
  const language = verb && typeof path === 'string' && LANGUAGES.get(extname(path).slice(1).toLowerCase());
  return language ? { doing: `${verb} ${language[0]}`, picture: language[1] } : { doing, picture };
}

/** 'claude-opus-5-6' becomes 'Opus 5.6'. Anything that isn't a Claude model gives undefined. */
export function modelName(id) {
  const match = /^claude-([a-z]+)-(\d{1,2})(?:-(\d{1,2}))?(?!\d)/.exec(id ?? '');
  return match ? `${match[1][0].toUpperCase()}${match[1].slice(1)} ${match[2]}${match[3] ? `.${match[3]}` : ''}` : undefined;
}

/** Reads chat lines from the newest back to the last thing the person asked. */
export function describe(text) {
  let work, model;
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
      for (const tool of tools.reverse()) work ??= kindOfWork(tool);
    } else if (entry.type === 'user' && !(Array.isArray(content) && content.some((block) => block.type === 'tool_result'))) {
      work ??= THINKING; // Older work belongs to an earlier question.
    }
    if (work && model) break;
  }
  return { ...(work ?? THINKING), model };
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
