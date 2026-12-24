# Design brief

The brief Claude Presence was built from. Use it when changing how it works or looks.

```text
<context>
Claude Presence is a small background helper for macOS, in plain Node.js with no
dependencies. It shows what Claude Code is doing on the owner's Discord profile.
It shares its plain words and page layout with Busy Bees and Pocket Claude.
</context>

<task>
Let a friend who glances at the owner's Discord profile answer one question within two
seconds: "Is Claude working?"
</task>

<requirements>
- Show one short line: working, waiting for the owner, or swarming (two or more busy chats).
- Show one picture: the logo.
- Build every word on the card from a fixed list and the owner's chosen name. NEVER show what
  the owner is working on: no languages, chat titles, folders, file names, commands or messages.
- NEVER open a chat. The small status files are enough.
- Everyone uses their own Discord application ID. NEVER put one in the code.
- Come back by itself after a crash, a login, or Discord closing.
- Logo: a white terminal window with a coral prompt and a green online dot, on blue.
- Write the page like its sisters: banner, three example cards, install, good to know, how it knows.
</requirements>

<scope>
Change only what the task needs. Add no dependencies, accounts, servers or tokens.
Stop and ask before showing any new kind of information on the card.
</scope>

<done>
`node --test` passes, including the test that the card never says what Claude works on.
The working, waiting and swarming cards show on a real Discord profile.
Every picture reads well in light and dark mode.
</done>
```
