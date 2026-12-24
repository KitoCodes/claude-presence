# Claude Presence, step by step

This puts a card on your Discord profile that shows what Claude Code is doing. You don't need to know how to code. It takes about five minutes, and you do it once.

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/working-dark.png"><img src="docs/working-light.png" width="300" alt="The card says: Claude is working"></picture>
</p>

- [What you need](#what-you-need)
- [1. Get Node.js](#1-get-nodejs)
- [2. Download Claude Presence](#2-download-claude-presence)
- [3. Make a name tag on Discord](#3-make-a-name-tag-on-discord)
- [4. Turn it on](#4-turn-it-on)
- [5. See your card](#5-see-your-card)
- [Every day](#every-day)
- [If something goes wrong](#if-something-goes-wrong)
- [Change it later](#change-it-later)
- [Get a newer version](#get-a-newer-version)

## What you need

- A Mac.
- The Discord app on that Mac. Discord in a browser can't show the card.
- Claude Code on that Mac, in the Claude app or in Terminal.
- A Discord account.

**What is Terminal?** It's an app on every Mac where you type what you want done. To open it, hold Command and press the space bar, type `Terminal`, and press Return. To use a command from this page, copy it, paste it into Terminal and press Return.

## 1. Get Node.js

Node.js is a free program that runs Claude Presence. You may already have it. Ask Terminal:

```bash
node --version
```

**You should see** a number like `v24.1.0`. If the first part is 20 or more, go to step 2.

If it says `command not found`, or the number is lower, download Node.js from [nodejs.org](https://nodejs.org) and open the file. When it's done, close Terminal, open it again, and ask once more.

## 2. Download Claude Presence

```bash
cd ~ && curl -fsSL https://github.com/KitoCodes/claude-presence/archive/refs/heads/main.tar.gz | tar xz
```

**You should see** nothing new, just a line waiting for your next command. That means it worked. There is now a folder called `claude-presence-main` in your home folder.

## 3. Make a name tag on Discord

Discord wants to know who is talking to it, so your card needs its own free ID.

1. Open the [Discord developer page](https://discord.com/developers/applications) and sign in.
2. Press **New Application**.
3. Give it a name, such as `My AI`. Discord refuses names with "Claude" in them. That's fine, because the card still says Claude.
4. Read Discord's terms, tick the box if you agree, and press **Create**. Discord may ask you to show you're a person.
5. Find **Application ID** and press **Copy**.

**You should have** a long number, 17 to 20 digits. It's public, so it's safe to paste.

> [!IMPORTANT]
> Claude Presence never needs a token, a secret or your password. Don't give those to anyone.

## 4. Turn it on

Go to the folder:

```bash
cd ~/claude-presence-main
```

Then use this command, with your own number and your own name:

```bash
./install.sh 123456789012345678 --name Ana
```

If your name has a space in it, put it in quotes, like `--name "Ana Lee"`.

**You should see** `The card is on. Look at your Discord profile.` If you see something else, it tells you what to do next.

## 5. See your card

1. Open Claude Code and ask it to do something.
2. In the Discord app, click your own name at the bottom left.

**You should see** a card called **Claude** that says what it's doing. It can take a few seconds.

## Every day

There is nothing to press. It starts when you log in to your Mac.

| On the card | What it means |
| --- | --- |
| **Claude is working** | One chat is busy. |
| **Ana is swarming agents in Claude** | Two or more chats are busy at once. |
| **Claude is waiting for Ana** | It's your turn. |
| No card | Claude is closed, or a terminal chat has been quiet for an hour. |

Friends never see what you're working on. The card has no file names, project names, languages, commands or messages.

To turn it off:

```bash
cd ~/claude-presence-main && ./install.sh off
```

To turn it back on, do step 4 again.

## If something goes wrong

| What you see | What to do |
| --- | --- |
| `Claude Presence needs Node.js 20 or later` | Do step 1, then open a new Terminal window. |
| `no such file or directory` | You're in the wrong folder. Run `cd ~/claude-presence-main` first. If that fails too, do step 2 again. |
| `Usage: ./install.sh ...` | The number is missing or isn't 17 to 20 digits, or an option is misspelled. Copy the command from step 4 again. |
| `Discord doesn't know that number` | You copied a different number. Copy the **Application ID** from step 3. |
| `Open the Discord app on this Mac` | Open it and wait a few seconds. |
| `Open Claude Code` | Open it and wait a few seconds. |
| It says the card is on, but you can't see it | In Discord's settings, turn on sharing your activity. Also check that you aren't set to Invisible. |
| It always says Claude is waiting | It only sees Claude Code on this Mac. Normal Claude chats, and chats on the web or your phone, don't count as working. |
| It stopped after you updated Node.js | Do step 4 again, so it finds the new one. |

Still stuck? Look at the last lines of its diary:

```bash
tail ~/Library/Logs/claude-presence.log
```

Then [ask for help](https://github.com/KitoCodes/claude-presence/issues) and paste those lines.

## Change it later

To change your name, run the command from step 4 again with the new one.

## Get a newer version

Do step 2 again, then step 4. You keep the same number.

## Remove it

The steps are [on the main page](README.md#remove-it).
