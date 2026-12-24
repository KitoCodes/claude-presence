<p align="center">
  <img src="docs/banner.png" width="820" alt="Chatty Parrot. Tells your Discord friends what Claude is up to.">
</p>

<p align="center">
  A little parrot on your Mac that shows what Claude Code is doing on your Discord profile.
</p>

<p align="center">
  <a href="https://github.com/KitoCodes/chatty-parrot/actions/workflows/test.yml"><img src="https://github.com/KitoCodes/chatty-parrot/actions/workflows/test.yml/badge.svg" alt="Tests"></a>
</p>

<p align="center">
  <a href="#install">Install</a> &nbsp;·&nbsp;
  <a href="#what-friends-see">What friends see</a> &nbsp;·&nbsp;
  <a href="#detailed-mode">Detailed mode</a> &nbsp;·&nbsp;
  <a href="#good-to-know">Good to know</a> &nbsp;·&nbsp;
  <a href="#how-it-knows">How it knows</a>
</p>

<table align="center">
  <tr>
    <td align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/working-dark.png"><img src="docs/working-light.png" width="250" alt="A chatting parrot. The card says: Claude is working, editing files, Opus 5.6"></picture></td>
    <td align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/waiting-dark.png"><img src="docs/waiting-light.png" width="250" alt="A quiet parrot looking up. The card says: Claude is waiting for Ana, it has a question"></picture></td>
    <td align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/swarm-dark.png"><img src="docs/swarm-light.png" width="250" alt="Three parrots. The card says: Ana is swarming agents in Claude, 3 chats at once"></picture></td>
  </tr>
  <tr>
    <td align="center"><b>Chatting.</b> Claude is working.</td>
    <td align="center"><b>Waiting.</b> It's your turn.</td>
    <td align="center"><b>Swarming.</b> Two or more at once.</td>
  </tr>
</table>

The pictures are drawings of the card. Discord's own card looks a little different.

## Install

You need a Mac, the Discord app, Claude Code, and [Node.js](https://nodejs.org) 20 or later. There is nothing else to download.

### 1. Make a name tag on Discord

Discord wants to know who is talking, so the parrot needs a free ID. You do this once.

1. Open the [Discord developer page](https://discord.com/developers/applications) and press **New Application**.
2. Give it any name, such as `My parrot`. Discord refuses names with "Claude" in them. That's fine, because the card has its own title.
3. Under **App Icon**, upload `docs/icon.png` or your own picture, and save.
4. Copy the **Application ID**. It's a long public number. The parrot never needs a token or a secret.

### 2. Wake the parrot

```bash
git clone https://github.com/KitoCodes/chatty-parrot.git
```

```bash
cd chatty-parrot
```

Put in your own ID and name:

```bash
./install.sh 123456789012345678 --name Ana --detailed
```

Leave out `--name` to stay nameless, and `--detailed` to keep it short. To change something later, run it again.

Open Claude and Discord, then look at your profile. The parrot also wakes up every time you log in.

## What friends see

| On the card | When |
| --- | --- |
| **Claude is working** | One chat is busy. |
| **Ana is swarming agents in Claude** | Two or more chats are busy at once. |
| **Claude is waiting for Ana** | Nothing is busy. It's your turn. |
| No card | Claude is closed, or a terminal chat has been quiet for an hour. |

## Detailed mode

With `--detailed`, the card gets a second line:

- **The kind of work:** Editing files, Reading files, Running commands, Looking things up, Using a browser, Using the Mac, Directing helpers or Thinking.
- **The model:** for example Opus 5.6.
- **How many chats** are busy, when it's a swarm.
- **It has a question**, when Claude asked you something.

It is off until you turn it on, because the parrot has to read the end of the newest busy chat. It picks from the fixed words above. File names, commands and messages never reach the card.

## Good to know

> [!NOTE]
> The parrot only looks at Claude's files. It never changes them.

- It checks every 5 seconds.
- Friends see nothing if you're invisible, or if sharing your activity is off in Discord's settings.
- The Discord app must be open on the same Mac. Discord in a browser can't hear the parrot.
- It sees Claude Code on this Mac. A normal Claude chat shows as waiting, and chats on the web or your phone don't show.
- If it can't tell what Claude is doing, it leaves the second line out.

If the card doesn't show up, read the parrot's diary:

```bash
tail ~/Library/Logs/chatty-parrot.log
```

## How it knows

Claude Code keeps one small file per running session in `~/.claude/sessions`. The parrot reads the state and time from it, and checks that the process is still alive. Then it hands the words to the Discord app through Discord's own local connection. The parrot itself never goes online. Discord shares the card with your friends.

> [!IMPORTANT]
> These files are not a documented promise, so a Claude update could change them.

## For developers

```bash
node --test
```

```bash
Tools/pictures.sh
```

The first runs the tests. The second redraws every picture in `docs/`. [DESIGN.md](DESIGN.md) holds the design brief.

## Remove it

This turns the parrot off and keeps it off:

```bash
./install.sh off
```

Then these delete what it left behind:

```bash
rm -r ~/"Library/Application Support/Chatty Parrot"
```

```bash
rm ~/Library/LaunchAgents/ge.kito.chatty-parrot.plist ~/Library/Logs/chatty-parrot.log
```

## Help out

Ideas and fixes are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md). For security problems, see [SECURITY.md](SECURITY.md).

More little helpers: [Busy Bees](https://github.com/KitoCodes/busy-bees) shows which Claude agents are working, and [Pocket Claude](https://github.com/KitoCodes/pocket-claude) lets you use Claude Code from your phone with the lid closed.

This is a hobby project. It is not made or supported by Anthropic or Discord. The code is free to use under the [MIT licence](LICENSE).
