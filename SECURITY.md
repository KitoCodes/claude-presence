# Security

Found a way to misuse Claude Presence, or to make it say something private? Please don't open a public issue. Use **Report a vulnerability** on the repository's **Security** tab.

What it reads, all on your own Mac:

- `~/.claude/sessions`: one small status file for each running agent.
- `~/.claude/projects`: only in detailed mode, the end of the newest busy chat.
- The list of running processes, to check that an agent is still alive.

It gives the words on the card to the Discord app on the same Mac, and Discord shows them to your friends. It never goes online itself. Discord loads the card's pictures from this repository. It needs a public application ID, never a token or a password.

Only the newest version on `main` gets fixes.
