# Design brief

The brief Claude Presence was built from. Use it when changing how it works or looks.

```text
<context>
Claude Presence is a small menu bar app for macOS, in Swift with no dependencies. It
shows what Claude Code is doing on the owner's Discord profile. It shares its plain words
and page layout with Busy Bees and Pocket Claude. The Windows app follows the same brief.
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
- Come back by itself after Discord closes, and after a login if the owner wants that.
- One window: a live picture of the card, one headline that says what is happening, one
  sentence that says what to do, one big switch. Everything else is quieter.
- Nobody should need Terminal. The first start asks for one thing per page.
- Never rely on colour alone: the words and the shape of the icon change too.
- Logo: a white terminal window with a dark ink prompt (#2B211C) and a green online dot
  (#2DBE6C), on orange that fades from #D97757 to #B9532F. It is its own drawing, and must
  not look like Anthropic's or Claude's logo.
- Colours: window #FAF6F1 in light and #262320 in dark. Switches #C4623D. Buttons and other
  places with small white words use #B9532F, because words need 4.5 to 1.
- Write the page like its sisters: banner, three example cards, install, good to know, how it knows.
</requirements>

<scope>
Change only what the task needs. Add no dependencies, accounts, servers or tokens. The app
itself never goes online.
Stop and ask before showing any new kind of information on the card.
</scope>

<done>
`mac/build.sh test` passes, including the test that the card never says what Claude works on.
The working, waiting and swarming cards show on a real Discord profile.
Every picture reads well in light and dark mode.
</done>
```
