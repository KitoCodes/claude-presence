// The words and the picture on the card. It never says what Claude is working on.
const LOGO = 'https://raw.githubusercontent.com/KitoCodes/claude-presence/main/docs/icon.png';

function words(mood, name) {
  if (mood === 'swarming') return name ? `${name} is swarming agents in Claude` : 'Swarming agents in Claude';
  return mood === 'working' ? 'Claude is working' : `Claude is waiting for ${name ?? 'its human'}`;
}

export function makeCard(mood, { name, logo = LOGO } = {}) {
  return {
    name: 'Claude', // Without it the card would show the application's name.
    details: words(mood, name),
    assets: { large_image: logo, large_text: 'Claude Code' },
  };
}
