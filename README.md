<p align="center">
  <img src="docs/banner.png" width="820" alt="Claude Presence. Show what Claude Code is doing on your Discord profile.">
</p>

<p align="center">
  Show your friends on Discord what Claude Code is doing.
</p>

<p align="center">
  <a href="https://github.com/KitoCodes/claude-presence/actions/workflows/test.yml"><img src="https://github.com/KitoCodes/claude-presence/actions/workflows/test.yml/badge.svg" alt="Tests"></a>
</p>

<p align="center">
  <a href="#install">Install</a> &nbsp;·&nbsp;
  <a href="TUTORIAL.md">Tutorial</a> &nbsp;·&nbsp;
  <a href="#what-friends-see">What friends see</a> &nbsp;·&nbsp;
  <a href="#good-to-know">Good to know</a> &nbsp;·&nbsp;
  <a href="#how-it-knows">How it knows</a>
</p>

<table align="center">
  <tr>
    <td align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/working-dark.png"><img src="docs/working-light.png" width="250" alt="The card says: Claude is working"></picture></td>
    <td align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/waiting-dark.png"><img src="docs/waiting-light.png" width="250" alt="The card says: Claude is waiting for Ana"></picture></td>
    <td align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/swarm-dark.png"><img src="docs/swarm-light.png" width="250" alt="The card says: Ana is swarming agents in Claude"></picture></td>
  </tr>
  <tr>
    <td align="center"><b>Working.</b> One chat is busy.</td>
    <td align="center"><b>Waiting.</b> It's your turn.</td>
    <td align="center"><b>Swarming.</b> Two or more chats.</td>
  </tr>
</table>

The pictures are drawings of the card. Discord's own card looks a little different.

## Install

<p align="center">
  <a href="https://github.com/KitoCodes/claude-presence/releases/latest/download/Claude-Presence.dmg"><b>Download for Mac</b></a>
  &nbsp;·&nbsp;
  <a href="https://github.com/KitoCodes/claude-presence/releases/latest/download/Claude-Presence.exe"><b>Download for Windows</b></a>
</p>

You need a Mac with macOS 14 or later, or a PC with Windows 10 or 11. You also need the Discord app and Claude Code. It takes about five minutes.

**On Windows?** [Follow the Windows guide](docs/windows.md). That version is new, and nobody has tried it on their own PC yet. The rest of this page is about the Mac app.

**New to this?** [Let Claude do it](TUTORIAL.md#let-claude-do-it), or follow the [step-by-step tutorial](TUTORIAL.md). It explains every click, with pictures.

The short version:

1. Open the file you downloaded and drag Claude Presence onto the **Applications** folder.
2. Open it from there. Your Mac stops it the first time, and that's expected. [The tutorial shows what to press](TUTORIAL.md#2-open-it-the-first-time).
3. Follow the welcome. It asks for your name and a free number from Discord, and shows you where to get it.

Did you use the old version, the one you turned on with `install.sh`? [Turn that one off first](#if-you-used-the-old-version).

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/window-on-dark.png"><img src="docs/window-on-light.png" width="330" alt="The window: a picture of your card, what is happening right now, the switch, your name, your Application ID, your own logo, open at login, and light or dark"></picture>
</p>

## What friends see

| On the card | When |
| --- | --- |
| **Claude is working** | One chat is busy. |
| **Ana is swarming agents in Claude** | Two or more chats are busy at once. |
| **Claude is waiting for Ana** | Nothing is busy. It's your turn. |
| No card | Claude is closed, or a terminal chat has been quiet for an hour. |

The card never says what you're working on. It has no file names, project names, languages, commands or messages, and Claude Presence never opens your chats.

## Good to know

> [!NOTE]
> Claude Presence only looks at Claude's files. It never changes them.

- It checks every 5 seconds.
- It lives in your menu bar. Closing the window leaves it there. **Quit** takes your card away.
- Friends see nothing if you're invisible, or if sharing your activity is off in Discord's settings.
- The Discord app must be open on the same Mac. Discord in a browser can't show the card.
- It sees Claude Code on this Mac. A normal Claude chat shows as waiting, and chats on the web or your phone don't show.
- Discord loads the card's picture from this repository, or from your own link if you give one.

If the card doesn't show up, open the window. It says what is wrong and what to do.

## How it knows

Claude Code keeps one small file per running session in `~/.claude/sessions`. Claude Presence reads the state and time from it, and checks that the process is still alive. Then it hands the words to the Discord app through Discord's own local connection. It never goes online itself. Discord loads the picture and shares the card with your friends.

> [!IMPORTANT]
> These files are not a documented promise, so a Claude update could change them.

## For developers

The Mac app is in `mac/`. It needs Apple's Command Line Tools with Swift 6, and nothing else.

```bash
mac/build.sh test
```

```bash
mac/build.sh pictures
```

The first runs the tests, builds the app and tries it with a pretend Discord. The second redraws every picture. [DESIGN.md](DESIGN.md) holds the design brief, and [CONTRIBUTING.md](CONTRIBUTING.md) explains how to make a release.

## Remove it

1. Open the window and switch off **Open when I log in**.
2. Press **Quit**.
3. Move Claude Presence from Applications to the Trash.

Your name, number and other choices stay in a small settings file. To delete that too, run this in Terminal:

```bash
defaults delete ge.kito.claude-presence.app
```

You can also delete your free application on the [Discord developer page](https://discord.com/developers/applications).

## If you used the old version

Before the app, Claude Presence was a small helper that you turned on with `install.sh`. It needed Node.js. If you leave it on, you get two cards.

First write down your number, because the app asks for it. This shows it. It's the long one:

```bash
grep -Eo '[0-9]{17,20}' ~/Library/LaunchAgents/ge.kito.claude-presence.plist
```

Then turn the helper off:

```bash
launchctl bootout gui/$UID/ge.kito.claude-presence
```

If it says `No such process`, it was already off. Then delete what it left behind:

```bash
rm ~/Library/LaunchAgents/ge.kito.claude-presence.plist ~/Library/Logs/claude-presence.log
```

```bash
rm -r ~/"Library/Application Support/Claude Presence"
```

You can also move the `claude-presence-main` folder to the Trash. The app keeps its settings somewhere else, so none of this touches them.

## Help out

Ideas and fixes are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md). For security problems, see [SECURITY.md](SECURITY.md).

More little helpers: [Busy Bees](https://github.com/KitoCodes/busy-bees) shows which Claude agents are working, and [Pocket Claude](https://github.com/KitoCodes/pocket-claude) lets you use Claude Code from your phone with the lid closed.

This is a hobby project. It is not made or supported by Anthropic or Discord. The code is free to use under the [MIT licence](LICENSE).
