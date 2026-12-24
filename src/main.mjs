// Keeps the Discord card in step with Claude.
// Usage: node src/main.mjs <Discord application ID> [--name <your name>] [--detailed] [--logo <https link>]
import { parseArgs } from 'node:util';
import { makeCard } from './card.mjs';
import { lookAtClaude } from './claude.mjs';
import { readDetails } from './details.mjs';
import { connectToDiscord } from './discord.mjs';

const CHECK_EVERY_MS = 5000; // Discord allows about five changes every 20 seconds.

function readOptions() {
  const { values, positionals } = parseArgs({
    allowPositionals: true,
    options: { name: { type: 'string' }, logo: { type: 'string' }, detailed: { type: 'boolean', default: false } },
  });
  const name = values.name?.trim();
  if (positionals.length !== 1 || !/^\d{17,20}$/.test(positionals[0])) throw new Error('Give one Discord application ID, 17 to 20 digits.');
  if (name !== undefined && (name.length < 1 || name.length > 40)) throw new Error('A name has 1 to 40 letters.');
  if (values.logo !== undefined && !(/^https:\/\//.test(values.logo) && values.logo.length <= 256)) throw new Error('A logo is an https link of up to 256 letters.');
  return { applicationId: positionals[0], name, logo: values.logo, detailed: values.detailed };
}

let options;
try {
  options = readOptions();
} catch (error) {
  console.error(error.message);
  process.exit(1);
}

let lastLine;
function log(line) {
  if (line === lastLine) return; // The same problem every few seconds would fill the log.
  lastLine = line;
  console.log(`${new Date().toISOString()} ${line}`);
}

let discord = null;
let shown = null;
let openedAt = null;

async function check() {
  const claude = await lookAtClaude();
  if (!claude) {
    openedAt = null;
    if (discord) { log('Claude is closed'); discord.close(); }
    return;
  }
  const details = options.detailed && claude.busy.length > 0 ? await readDetails(claude.busy[0]) : null;
  const card = makeCard(claude, { ...options, details });
  openedAt ??= Date.now();
  if (!discord) {
    shown = null;
    discord = await connectToDiscord(options.applicationId, {
      onClose: (reason) => { discord = null; log(reason); },
      onError: (message) => log(`Discord said: ${message}`),
    });
  }
  const wanted = JSON.stringify(card);
  if (wanted === shown) return;
  discord.show({ ...card, timestamps: { start: openedAt }, instance: false });
  shown = wanted;
  log(`Showing: ${card.details}`);
}

for (const signal of ['SIGINT', 'SIGTERM']) {
  process.on(signal, () => { discord?.close(); process.exit(0); });
}

for (;;) {
  try {
    await check();
  } catch (error) {
    log(error.message);
  }
  await new Promise((resolve) => setTimeout(resolve, CHECK_EVERY_MS));
}
