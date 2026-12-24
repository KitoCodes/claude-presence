// The words on the card.
export function firstLine({ mood }, name) {
  if (mood === 'swarming') return name ? `${name} is swarming agents in Claude` : 'Swarming agents in Claude';
  return mood === 'working' ? 'Claude is working' : `Claude is waiting for ${name ?? 'its human'}`;
}

/** The extra line in detailed mode, or undefined when there is nothing to add. */
export function secondLine({ mood, busy, hasQuestion }, details) {
  if (mood === 'waiting') return hasQuestion ? 'It has a question' : undefined;
  const first = mood === 'swarming' ? `${busy.length} chats at once` : details?.doing;
  return [first, details?.model].filter(Boolean).join(' · ') || undefined;
}
