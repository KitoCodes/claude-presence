# Security

Found a way to misuse Claude Presence, or to make it say something private? Please don't open a public issue. Use **Report a vulnerability** on the repository's **Security** tab.

What it reads, all on your own computer:

- `~/.claude/sessions`: one small status file for each running agent.
- The list of running processes, to check that an agent is still alive.

It never opens your chats.

It gives the words on the card to the Discord app on the same computer, and Discord shows them to your friends. It never goes online itself. Discord loads the card's picture from this repository, or from your own link. It needs a public application ID, never a token or a password.

On a Mac, your name, that ID and your other choices are in macOS's own settings, under `ge.kito.claude-presence.app`. Nothing else is saved.

Only the newest version on `main` gets fixes.
