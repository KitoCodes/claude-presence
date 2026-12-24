# Claude Presence on Windows, step by step

This puts a card on your Discord profile that shows whether Claude Code is working. You don't need to know how to code. It takes about five minutes, and you do it once.

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="../windows/pictures/window-working-dark.png"><img src="../windows/pictures/window-working-light.png" width="300" alt="The Claude Presence window. It shows the card, which says: Claude is working"></picture>
</p>

> [!NOTE]
> The Windows version is new. It was tested on GitHub's Windows computers with the real Claude Code and a pretend Discord. Nobody has tried it on their own PC yet, as far as we know. If something is odd, [please tell us](https://github.com/KitoCodes/claude-presence/issues).

- [Let Claude do it](#let-claude-do-it)
- [What you need](#what-you-need)
- [1. Download](#1-download)
- [2. Open it the first time](#2-open-it-the-first-time)
- [3. Set it up](#3-set-it-up)
- [4. See your card](#4-see-your-card)
- [Every day](#every-day)
- [If something goes wrong](#if-something-goes-wrong)
- [Get a newer version](#get-a-newer-version)
- [Remove it](#remove-it)
- [What it does on your PC](#what-it-does-on-your-pc)

## Let Claude do it

Two ways to install: let Claude do it, or follow the steps below yourself. Both end the same.

1. Open Claude Code on your PC. In the Claude app, that's the **Code** tab. In a terminal, type `claude`.
2. Copy this whole message, paste it in, and send it.

```text
Install Claude Presence on this Windows PC for me. It's a free app that shows on my Discord profile when Claude is working: https://github.com/KitoCodes/claude-presence
I'm new to this, so use short, simple words.

1. Check that this PC has Windows 10 or 11 and the Discord app. If not, stop and tell me.
2. Read https://raw.githubusercontent.com/KitoCodes/claude-presence/main/docs/windows.md so you know the steps.
3. Tell me in one or two lines what you are about to do, and wait for my OK.
4. Download Claude-Presence.exe only from https://github.com/KitoCodes/claude-presence/releases/latest. If it isn't there, stop and tell me.
5. Put it in a new folder called "Claude Presence" inside my Documents folder. If a copy is already on this PC, ask me before you replace it.
6. Open it. If Windows stops it, don't work around that. Show me what to press, as the tutorial explains.
7. Open https://discord.com/developers/applications for me and guide me while I sign in, read the terms and make my free application. I do those parts myself. I only need the Application ID, which is a public number. Never ask me for a token, a secret or my password.
8. Help me put the number and my name into the app and turn on "Show my card on Discord". Then check that it says the card is on.

Don't use administrator rights, change security settings, or install anything else. If a step fails, stop and tell me what you saw.
```

Claude tells you its plan and waits for your OK. You still sign in to Discord, read its terms and make the free application yourself.

## What you need

- **A PC with Windows 11**, or Windows 10 version 1903 or later. There is nothing else to install.
- **The Discord app on that PC**, and a Discord account. Discord in a browser can't show the card.
- **Claude Code on that PC.** In the Claude app, it is the **Code** tab. If you use `claude` in a terminal, that works too.

## 1. Download

1. Press **[Download Claude Presence for Windows](https://github.com/KitoCodes/claude-presence/releases/latest/download/Claude-Presence.exe)**.

   **You should see** a file called `Claude-Presence.exe`, usually in your Downloads folder.

2. Move that file to a place where it can stay, such as a new folder in Documents.

There is no installer. This one file is the whole app.

## 2. Open it the first time

Double-click **Claude-Presence.exe**.

Windows may show a blue box that says **Windows protected your PC**. It does that for apps it hasn't seen often and that carry no paid signature. This is a free hobby app, so it has none. You can [read all of its code](../windows). If you're happy to go on:

1. Press **More info**.
2. Press **Run anyway**.

   **You should see** a window that says **Welcome to Claude Presence**.

If you'd rather not, press **Don't run** and delete the file. Nothing has changed on your PC.

## 3. Set it up

The welcome has four short pages. Press **Continue** to go on.

### Your name

Type the name your friends know you by. It has 1 to 40 letters. The picture shows how it looks on the card.

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="../windows/pictures/welcome-name-dark.png"><img src="../windows/pictures/welcome-name-light.png" width="380" alt="The welcome asks for your name and shows it on the card"></picture>
</p>

### Your number from Discord

Discord wants to know who is talking to it, so your card needs its own free number. Discord calls it an **Application ID**.

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="../windows/pictures/welcome-id-dark.png"><img src="../windows/pictures/welcome-id-light.png" width="380" alt="The welcome shows the four steps to get the Application ID, with a place to paste it"></picture>
</p>

1. Press **Open Discord's page**, and sign in.
2. Press **New Application**.
3. Give it a name, such as `My AI`. Discord refuses names with "Claude" in them. That's fine, because the card still says Claude.
4. Read Discord's terms, tick the box if you agree, and press **Create**. Discord may ask you to show you're a person.
5. Find **Application ID** and press **Copy**.
6. Go back to the welcome, click in the box, and paste. To paste, hold Ctrl and press V.

**You should see** a long number, 17 to 20 digits, and **Continue** turns bright orange.

> [!IMPORTANT]
> The Application ID is public, so it's safe to paste. Claude Presence never needs a token, a secret or your password. Don't give those to anyone.

### The switch

Flip **Show my card on Discord**. If you want the card every day, also flip **Open when I sign in**.

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="../windows/pictures/welcome-on-dark.png"><img src="../windows/pictures/welcome-on-light.png" width="380" alt="The welcome says that your card is on"></picture>
</p>

**You should see** the words **Your card is on**. If you see something else, the line under it says what to do. Then press **Done**.

## 4. See your card

1. Open Claude Code and ask it to do something.
2. In the Discord app, click your own name at the bottom left.

**You should see** a card called **Claude** that says what it's doing. It can take a few seconds.

## Every day

There is nothing to press. Claude Presence sits by the clock, in the system tray. If you don't see its orange icon, press the small **^** arrow there.

| On the card | What it means |
| --- | --- |
| **Claude is working** | One chat is busy. |
| **Ana is swarming agents in Claude** | Two or more chats are busy at once. |
| **Claude is waiting for Ana** | It's your turn. |
| No card | Claude is closed, or a terminal chat has been quiet for an hour. |

Friends never see what you're working on. The card has no file names, project names, languages, commands or messages.

| The small dot on the icon | What it means |
| --- | --- |
| **Green and full** | Your card is on. |
| **A ring** | Friends see nothing right now. |
| **An exclamation mark** | It needs you. Open the window to see why. |

Click the icon to open the window. Right-click it to switch the card off or on, or to quit. Closing the window doesn't quit. **Quit** takes your card away.

### Change something

Click the icon by the clock.

- **Your name** and **Application ID**: type a new one. It's used about a second after you stop typing.
- **Your own logo**: paste a link to a picture that starts with `https://`. Leave it empty for the usual one. The window always shows the usual one, because Claude Presence doesn't go online.
- **Open when I sign in**: your card is there every time you start your PC.
- **Light or dark**: changes this window, not your card.

## If something goes wrong

The window always says what is happening, and what to do.

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="../windows/pictures/window-discordclosed-dark.png"><img src="../windows/pictures/window-discordclosed-light.png" width="300" alt="The window says: Discord isn't open. Open the Discord app on this PC."></picture>
</p>

| What you see | What to do |
| --- | --- |
| **Almost ready** | Your name or your number is missing. Fill them in. |
| **Discord isn't open** | Open the Discord app and wait a few seconds. Discord in a browser doesn't count. |
| **Discord doesn't know that number** | You copied a different number. Copy the **Application ID** again, as in [step 3](#your-number-from-discord). |
| **Discord isn't answering** | It keeps trying. If this stays, quit Discord and open it again. |
| **Claude Code isn't open** | Open it and wait a few seconds. A terminal chat that has been quiet for an hour counts as closed. |
| **I can't see what Claude is doing** | It keeps trying. If this stays, quit Claude Presence and open it again. |
| **Discord didn't let me in** | Discord may be running as administrator. Quit it, then open it the normal way. |
| **Discord didn't take the card** | Check the link under **Your own logo**, or clear it. Then switch the card off and on. |
| **Your card is on**, but you can't see it | In Discord's settings, turn on sharing your activity. Also check that you aren't set to Invisible. |
| It always says Claude is waiting | It only sees Claude Code on this PC. Normal Claude chats, chats on the web or your phone, and Claude Code inside WSL don't count as working. |
| It doesn't open when you sign in | Turn on **Open when I sign in**. Did you move the file? Open it once from its new place. |
| Windows says **Smart App Control** blocked it | That box has no "Run anyway". Turning Smart App Control off makes your whole PC less safe, so we don't suggest it. For now, Claude Presence can't run there. |

Still stuck? [Ask for help](https://github.com/KitoCodes/claude-presence/issues) and copy the words from the window.

## Get a newer version

1. Right-click the icon by the clock and choose **Quit**.
2. [Download it again](https://github.com/KitoCodes/claude-presence/releases/latest/download/Claude-Presence.exe), and let the new file replace the old one.
3. Open it. Windows may ask again, as in [step 2](#2-open-it-the-first-time). Your name and number are still there.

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
