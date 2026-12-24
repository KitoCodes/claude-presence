// The words and pictures on the card.
const PICTURES = 'https://raw.githubusercontent.com/KitoCodes/claude-presence/main/docs/card';

function firstLine(mood, name) {
  if (mood === 'swarming') return name ? `${name} is swarming agents in Claude` : 'Swarming agents in Claude';
  return mood === 'working' ? 'Claude is working' : `Claude is waiting for ${name ?? 'its human'}`;
}

/** `details` comes from detailed mode. Without it the card keeps to its first line. */
export function makeCard({ mood, busy, hasQuestion }, { name, logo = `${PICTURES}/logo.png`, detailed = false, details = null } = {}) {
  let state, picture = mood;
  if (detailed && mood === 'waiting' && hasQuestion) {
    [state, picture] = ['It has a question', 'question'];
  } else if (detailed && mood !== 'waiting') {
    const doing = mood === 'swarming' ? `${busy.length} chats at once` : details?.doing;
    state = [doing, details?.model].filter(Boolean).join(' · ') || undefined;
    if (mood === 'working' && details) picture = details.picture;
  }
  const words = firstLine(mood, name);
  return {
    name: 'Claude', // Without it the card would show the application's name.
    details: words,
    state,
    assets: { large_image: `${PICTURES}/${picture}.png`, large_text: state ?? words, small_image: logo, small_text: 'Claude Code' },
  };
}
