# Design brief

The brief Chatty Parrot was built from. Use it when changing how it works or looks.

```text
<context>
Chatty Parrot is a small background helper for macOS, in plain Node.js with no
dependencies. It shows what Claude Code is doing on the owner's Discord profile.
It is the third in a family with Busy Bees and Pocket Claude: one friendly character,
one job, everyday words.
</context>

<task>
Let a friend who glances at the owner's Discord profile answer two questions within two
seconds: "Is Claude working?" and "On what kind of thing?"
</task>

<requirements>
- Show one short line: working, waiting for the owner, or swarming (two or more busy chats).
- In detailed mode, add one line: the kind of work and the model, or how many chats are busy.
- Detailed mode is off until the owner turns it on, because it reads the end of a chat.
- Build every word on the card from a fixed list, a model name, a number and the owner's
  chosen name. NEVER show chat titles, folders, file names, commands or messages.
- Everyone uses their own Discord application ID. NEVER put one in the code.
- Come back by itself after a crash, a login, or Discord closing.
- Mascot: a flat, round parrot with big eyes, no outlines and soft gradients, on violet.
  Beak open means Claude is working. Beak shut and eyes up means it's your turn.
- Write the page like its sisters: banner, three moods, install, good to know, how it knows.
</requirements>

<scope>
Change only what the task needs. Add no dependencies, accounts, servers or tokens.
Stop and ask before showing any new kind of information on the card.
</scope>

<done>
`node --test` passes, including the test that nothing written in a chat reaches the card.
The working, waiting and swarming cards show on a real Discord profile.
Every picture reads well in light and dark mode.
</done>
```
