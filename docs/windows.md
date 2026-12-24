# Claude Presence on Windows, step by step

This puts a card on your Discord profile that shows whether Claude Code is working. You don't need to know how to code. It takes about five minutes, and you do it once.

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="../windows/pictures/home-working-dark.png"><img src="../windows/pictures/home-working-light.png" width="300" alt="The Claude Presence window. It shows the card, which says: Claude is working"></picture>
</p>

> [!NOTE]
> The Windows version is new. It was tested on GitHub's Windows computers with the real Claude Code and a pretend Discord. It has not been tried on many people's own PCs yet. If something is odd, [please tell us](https://github.com/KitoCodes/claude-presence/issues).

- [What you need](#what-you-need)
- [Or let Claude do it](#or-let-claude-do-it)
- [1. Download it](#1-download-it)
- [2. Open it](#2-open-it)
- [3. Type your name](#3-type-your-name)
- [4. Make a name tag on Discord](#4-make-a-name-tag-on-discord)
- [5. Turn it on](#5-turn-it-on)
- [6. See your card](#6-see-your-card)
- [Every day](#every-day)
- [If something goes wrong](#if-something-goes-wrong)
- [Get a newer version](#get-a-newer-version)
- [Remove it](#remove-it)
- [What it does on your PC](#what-it-does-on-your-pc)

## What you need

- A PC with Windows 11, or Windows 10 version 1903 or later. There is nothing else to install.
- The Discord app on that PC. Discord in a browser can't show the card.
- Claude Code on that PC, in the Claude app or in a terminal.
- A Discord account.

## Or let Claude do it

Claude Code can do the downloading for you. You still sign in to Discord yourself. Paste this into Claude Code on your PC:

```text
Set up Claude Presence on this Windows PC for me. Go one step at a time and use easy words.

1. Read https://github.com/KitoCodes/claude-presence/blob/main/docs/windows.md first.
2. Download Claude-Presence.exe from the newest release at
   https://github.com/KitoCodes/claude-presence/releases/latest
   and put it in a new folder called "Claude Presence" inside my Documents folder.
3. Open it. If Windows shows a warning, stop and let me decide. Don't turn off any protection.
4. Tell me what to click on Discord's developer page to get my Application ID.
   I sign in and accept the terms myself. Never ask me for a token, a secret or a password.
5. Tell me what to type in the Claude Presence window, then help me check that the card is on.
```

Would you rather do it yourself? Start here:

## 1. Download it

1. Open the [newest release](https://github.com/KitoCodes/claude-presence/releases/latest).
2. Under **Assets**, press **Claude-Presence.exe**.
3. Move the file from Downloads to a place where it can stay, such as a new folder in Documents. There is no installer. This one file is the whole app.

## 2. Open it

Double-click **Claude-Presence.exe**.

Windows may show a blue box that says **Windows protected your PC**. It does that for apps it hasn't seen often and that carry no paid signature. This is a free hobby app, so it has none. You can [read all of its code](../windows). If you're happy to go on:

1. Press **More info**.
2. Press **Run anyway**.

If you'd rather not, press **Don't run** and delete the file. Nothing has changed on your PC.

## 3. Type your name

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="../windows/pictures/setup-1-dark.png"><img src="../windows/pictures/setup-1-light.png" width="300" alt="Step 1 of 3. It asks: What's your name?"></picture>
</p>

Friends see this name on the card, so use one you're happy to share. It can have up to 40 letters. Then press **Next**.

## 4. Make a name tag on Discord

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="../windows/pictures/setup-2-dark.png"><img src="../windows/pictures/setup-2-light.png" width="300" alt="Step 2 of 3. It lists what to do on Discord's page, with a box for the Application ID"></picture>
</p>

Discord wants to know who is talking to it, so your card needs its own free number.

1. Press **Open the Discord page** and sign in.
2. Press **New Application**.
3. Give it a name, such as `My AI`. Discord refuses names with "Claude" in them. That's fine, because the card still says Claude.
4. Read Discord's terms, tick the box if you agree, and press **Create**. Discord may ask you to show you're a person.
5. Find **Application ID** and press **Copy**.
6. Go back to Claude Presence, click in the box, and press Ctrl and V together to paste. Then press **Next**.

**You should have** a long number, 17 to 20 digits. It's public, so it's safe to paste.

> [!IMPORTANT]
> Claude Presence never needs a token, a secret or your password. Don't give those to anyone.

## 5. Turn it on

Leave **Open when I sign in** on if you never want to think about it again. Then press **Turn on the card**.

## 6. See your card

1. Open the Discord app.
2. Open Claude Code and ask it to do something.
3. In Discord, click your own name at the bottom left.

**You should see** a card called **Claude** that says what it's doing. It can take a few seconds. The Claude Presence window says **The card is on**.

## Every day

There is nothing to press. You can close the window, and the card stays on.

| On the card | What it means |
| --- | --- |
| **Claude is working** | One chat is busy. |
| **Ana is swarming agents in Claude** | Two or more chats are busy at once. |
| **Claude is waiting for Ana** | It's your turn. |
| No card | Claude is closed, or a terminal chat has been quiet for an hour. |

Friends never see what you're working on. The card has no file names, project names, languages, commands or messages.

**Where did it go?** It lives by the clock, in the system tray. If you don't see its orange icon, press the small **^** arrow there. Click the icon to open the window. Right-click it for these:

- **Show the card** turns the card on or off.
- **Quit** takes the card away and closes the app.

To change your name, your number or the colours, open the window and change them there. They save by themselves.

## If something goes wrong

The window always says what is happening, in plain words.

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="../windows/pictures/home-discord-closed-dark.png"><img src="../windows/pictures/home-discord-closed-light.png" width="300" alt="The window says: Discord isn't open. Open the Discord app on this PC."></picture>
</p>

| What you see | What to do |
| --- | --- |
| **Discord isn't open** | Open the Discord app and wait a few seconds. Discord in a browser doesn't count. |
| **Discord doesn't know that number** | You copied a different number. Copy the **Application ID** from step 4 and paste it again. |
| **Claude Code isn't open** | Open it and wait a few seconds. |
| **Discord didn't let this app in** | Discord may be running as administrator. Quit it, then open it the normal way. |
| **Discord refused the card** | Read what Discord said under it. [Tell us](https://github.com/KitoCodes/claude-presence/issues) if it makes no sense. |
| **The card is off** | Turn on the switch next to those words. |
| It says the card is on, but you can't see it | In Discord's settings, turn on sharing your activity. Also check that you aren't set to Invisible. |
| It always says Claude is waiting | It only sees Claude Code on this PC. Normal Claude chats, chats on the web or your phone, and Claude Code inside WSL don't count as working. |
| It doesn't open when you sign in | Turn on **Open when I sign in**. Did you move the file? Open it once from its new place. |
| Windows says **Smart App Control** blocked it | That box has no "Run anyway". Turning Smart App Control off makes your whole PC less safe, so we don't suggest it. For now, Claude Presence can't run there. |

Still stuck? [Ask for help](https://github.com/KitoCodes/claude-presence/issues) and copy the words from the window.

## Get a newer version

1. Right-click the icon by the clock and choose **Quit**.
2. Do step 1 again, and let the new file replace the old one.
3. Open it. Your name and number are still there.

## Remove it

1. Open the window and turn off **Open when I sign in**.
2. Press **Quit**. The card goes away.
3. Delete **Claude-Presence.exe**.
4. To delete your name and number too, press the Windows key and R together, type `%APPDATA%`, press Enter, and delete the **Claude Presence** folder.

You can also delete your application on the [Discord page](https://discord.com/developers/applications).

## What it does on your PC

- It reads Claude Code's small status files in `.claude\sessions` in your user folder, every 5 seconds. It uses only the state, the time and the process number. It never opens your chats and never changes Claude's files.
- It hands the words to the Discord app through Discord's own local connection. It never goes online itself. Discord loads the picture and shares the card with your friends.
- It saves your choices in `%APPDATA%\Claude Presence\settings.json`.
- **Open when I sign in** adds one line to your own part of the Windows registry. Turning it off removes the line.
- It doesn't need administrator rights.

### For developers

With the [.NET SDK](https://dotnet.microsoft.com/download) on Windows:

```powershell
dotnet build windows/App -c Release -o build
```

```powershell
dotnet run --project windows/Tests
```

The first makes `build\Claude-Presence.exe`. The second runs the tests. GitHub also clicks through the real window and runs it with the real Claude Code. See `windows/Tests`.

This is a hobby project. It is not made or supported by Anthropic or Discord.
