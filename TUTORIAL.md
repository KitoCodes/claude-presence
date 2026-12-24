# Claude Presence, step by step

This puts a card on your Discord profile that shows what Claude Code is doing. You don't need to know how to code. It takes about five minutes, and you do it once.

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/working-dark.png"><img src="docs/working-light.png" width="300" alt="The card says: Claude is working"></picture>
</p>

This page is for a Mac. **On Windows?** [Follow the Windows guide](docs/windows.md).

- [Let Claude do it](#let-claude-do-it)
- [What you need](#what-you-need)
- [1. Download](#1-download)
- [2. Open it the first time](#2-open-it-the-first-time)
- [3. Set it up](#3-set-it-up)
- [4. See your card](#4-see-your-card)
- [Every day](#every-day)
- [If something goes wrong](#if-something-goes-wrong)
- [Get a newer version](#get-a-newer-version)
- [If you used the old version](#if-you-used-the-old-version)
- [Build it yourself](#build-it-yourself)
- [Remove it](#remove-it)

<p align="center">
  <img src="docs/tutorial.webp" width="720" alt="A 30-second animation of installing Claude Presence on a Mac. The steps below say the same in words.">
</p>

## Let Claude do it

Two ways to install: let Claude do it, or follow the steps below yourself. Both end the same.

1. Open Claude Code on the computer you want the app on. In the Claude app, that's the **Code** tab. In a terminal, type `claude`.
2. Copy this whole message, paste it in, and send it.

```text
Install Claude Presence on this computer for me. It's a free app that shows on my Discord profile when Claude is working: https://github.com/KitoCodes/claude-presence
I'm new to this, so use short, simple words.

1. Check if this is a Mac with macOS 14 or later, or a PC with Windows 10 or 11, and that the Discord app is on it. If not, stop and tell me.
2. Read https://raw.githubusercontent.com/KitoCodes/claude-presence/main/TUTORIAL.md so you know the steps. On Windows, read https://raw.githubusercontent.com/KitoCodes/claude-presence/main/docs/windows.md instead.
3. Tell me in one or two lines what you are about to do, and wait for my OK.
4. Download the app only from https://github.com/KitoCodes/claude-presence/releases/latest (Claude-Presence.dmg for a Mac, Claude-Presence.exe for Windows). If the file for my computer isn't there, stop and tell me.
5. Put it where the tutorial says. If a copy is already on this computer, ask me before you replace it.
6. Open it. If my computer stops it, don't work around that. Show me what to press, as the tutorial explains.
7. Open https://discord.com/developers/applications for me and guide me while I sign in, read the terms and make my free application. I do those parts myself. I only need the Application ID, which is a public number. Never ask me for a token, a secret or my password.
8. Help me put the number and my name into the app and turn on "Show my card on Discord". Then check that it says the card is on.

Don't use administrator rights, change security settings, or install anything else. If a step fails, stop and tell me what you saw.
```

Claude tells you its plan and waits for your OK. A few things you still do yourself:

- If your Mac stops the app, press **Open Anyway** and type your Mac's password.
- Sign in to Discord, read its terms, and make the free application.

Never give Claude your password, for your Mac or for Discord.

## What you need

- **A Mac with macOS 14 or later.** To check, open the Apple menu in the top left corner and choose **About This Mac**. Apple silicon and Intel Macs both work.
- **Your Mac's password.** You type it once, when you open the app the first time.
- **The Discord app on that Mac**, and a Discord account. Discord in a browser can't show the card.
- **Claude Code on that Mac.** In the Claude app, it is the **Code** tab. If you use `claude` in a terminal, that works too.

## 1. Download

1. Press **[Download Claude Presence for Mac](https://github.com/KitoCodes/claude-presence/releases/latest/download/Claude-Presence.dmg)**.

   **You should see** a file called `Claude-Presence.dmg`, usually in your Downloads folder.

2. Open that file.

   **You should see** a window that says "Drag Claude Presence into Applications". The orange icon is on the left and the **Applications** folder is on the right.

3. Drag the orange icon onto the **Applications** folder.

   **You should see** Claude Presence when you open your Applications folder.

## 2. Open it the first time

Open **Claude Presence** from your Applications folder. Don't open it from the download's window.

Your Mac will say "Claude Presence" was not opened. That's normal, and you only do this once for each version you download.

<table align="center">
  <tr>
    <td align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/open-1-dark.png"><img src="docs/open-1-light.png" width="250" alt="The message that Claude Presence was not opened, with Done marked"></picture></td>
    <td align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/open-2-dark.png"><img src="docs/open-2-light.png" width="250" alt="Privacy and Security in System Settings, with Open Anyway marked"></picture></td>
    <td align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/open-3-dark.png"><img src="docs/open-3-light.png" width="250" alt="The last question, with Open Anyway marked"></picture></td>
  </tr>
  <tr>
    <td align="center"><b>1.</b> Press <b>Done</b>.</td>
    <td align="center"><b>2.</b> Press <b>Open Anyway</b>.</td>
    <td align="center"><b>3.</b> Press it once more.</td>
  </tr>
</table>

1. In the message, press **Done**. Don't press Move to Trash.

   **You should see** the message go away. Claude Presence isn't open yet.

2. Open the Apple menu, then **System Settings**, then **Privacy & Security**. Scroll down to **Security**.

   **You should see** a line saying that "Claude Presence" was blocked, with an **Open Anyway** button. The button stays for about an hour after you tried to open the app.

3. Press **Open Anyway**. Your Mac asks once more, so press **Open Anyway** again and enter your Mac's password.

   **You should see** a window that says **Welcome to Claude Presence**.

On macOS 14 it's shorter: in Applications, hold Control, click **Claude Presence**, choose **Open**, then press **Open** again.

### Why does my Mac say this?

Your Mac didn't find anything bad. It says this about every app that Apple hasn't checked. Apple only checks apps from makers who pay for its developer program, and this is a free hobby project.

You don't have to take my word for it. All the code is [on GitHub](https://github.com/KitoCodes/claude-presence), and GitHub builds the download from it, [in the open](https://github.com/KitoCodes/claude-presence/actions/workflows/release.yml). You can also [build it yourself](#build-it-yourself).

Only press **Open Anyway** for an app you trust, and leave your Mac's protection switched on.

## 3. Set it up

The welcome has four short pages. Press **Continue** to go on.

### Your name

Type the name your friends know you by. It has 1 to 40 letters. The picture shows how it looks on the card.

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/welcome-name-dark.png"><img src="docs/welcome-name-light.png" width="380" alt="The welcome asks for your name and shows it on the card"></picture>
</p>

### Your number from Discord

Discord wants to know who is talking to it, so your card needs its own free number. Discord calls it an **Application ID**.

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/welcome-id-dark.png"><img src="docs/welcome-id-light.png" width="380" alt="The welcome shows the four steps to get the Application ID, with a place to paste it"></picture>
</p>

1. Press **Open Discord's Page**, and sign in.
2. Press **New Application**.
3. Give it a name, such as `My AI`. Discord refuses names with "Claude" in them. That's fine, because the card still says Claude.
4. Read Discord's terms, tick the box if you agree, and press **Create**. Discord may ask you to show you're a person.
5. Find **Application ID** and press **Copy**.
6. Go back to the welcome, click in the box, and paste. To paste, hold Command and press V.

**You should see** a long number, 17 to 20 digits, and **Continue** turns orange.

> [!IMPORTANT]
> The Application ID is public, so it's safe to paste. Claude Presence never needs a token, a secret or your password. Don't give those to anyone.

### The switch

Flip **Show my card on Discord**. If you want the card every day, also flip **Open when I log in**.

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/welcome-on-dark.png"><img src="docs/welcome-on-light.png" width="380" alt="The welcome says that your card is on"></picture>
</p>

**You should see** the words **Your card is on**. If you see something else, the line under it says what to do. Then press **Done**.

## 4. See your card

1. Open Claude Code and ask it to do something.
2. In the Discord app, click your own name at the bottom left.

**You should see** a card called **Claude** that says what it's doing. It can take a few seconds.

## Every day

There is nothing to press. Claude Presence sits in your menu bar, at the top of the screen, as a small window with a dot.

| On the card | What it means |
| --- | --- |
| **Claude is working** | One chat is busy. |
| **Ana is swarming agents in Claude** | Two or more chats are busy at once. |
| **Claude is waiting for Ana** | It's your turn. |
| No card | Claude is closed, or a terminal chat has been quiet for an hour. |

Friends never see what you're working on. The card has no file names, project names, languages, commands or messages.

| The small dot in the menu bar | What it means |
| --- | --- |
| **Full** | Your card is on. |
| **A ring** | Friends see nothing right now. |
| **An exclamation mark** | It needs you. Open the window to see why. |

Click the icon in the menu bar to switch the card off or on, to open the window, or to quit. Closing the window doesn't quit. **Quit** takes your card away.

### Change something

Click the icon in the menu bar, then **Open Claude Presence**.

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/window-on-dark.png"><img src="docs/window-on-light.png" width="330" alt="The window, with a picture of your card, the switch and your settings"></picture>
</p>

- **Your name** and **Application ID**: type a new one. It's used about a second after you stop typing.
- **Your own logo**: paste a link to a picture that starts with `https://`. Leave it empty for the usual one. The window always shows the usual one, because Claude Presence doesn't go online.
- **Open when I log in**: your card is there every time you start your Mac.
- **Light or dark**: changes this window, not your card.

## If something goes wrong

| What you see | What to do |
| --- | --- |
| "Claude Presence" was not opened | This is normal the first time. Follow [step 2](#2-open-it-the-first-time). |
| There is no **Open Anyway** button | It goes away after about an hour. Open Claude Presence from Applications again, press **Done**, and look again. |
| "Move Claude Presence to Applications first" | You opened it from the download's window. Press **OK**, drag it onto the Applications folder, and open it from there. |
| "Another Claude Presence is already open" | You have two copies. Press **Show the Other One** to find the other copy. Quit it and move it to the Trash. Your settings stay. |
| No icon in the menu bar | A full menu bar or the notch can hide it. Open Claude Presence from Applications again, and the window opens. |
| **Almost ready** | Your name or your number is missing. Fill them in. |
| **Discord isn't open** | Open the Discord app on this Mac and wait a few seconds. |
| **Discord doesn't know that number** | You copied a different number. Copy the **Application ID** again, as in [step 3](#your-number-from-discord). If the number is right, wait. It tries again every minute. |
| **Discord isn't answering** | It keeps trying. If this stays, quit Discord and open it again. |
| **Discord didn't take the card** | Check the link under **Your own logo**, or clear it. Then switch the card off and on. |
| **Claude Code isn't open** | Open it and wait a few seconds. A terminal chat that has been quiet for an hour counts as closed. |
| **I can't see what Claude is doing** | It keeps trying. If this stays, quit Claude Presence and open it again. |
| **Your card is on**, but you can't see it | In Discord's settings, turn on sharing your activity. Also check that you aren't set to Invisible. |
| It always says Claude is waiting | It only sees Claude Code on this Mac. Normal Claude chats, and chats on the web or your phone, don't count as working. |
| You see two cards | The old helper is still on. [Turn it off](README.md#if-you-used-the-old-version). |
| **Open when I log in** doesn't stay on | Open **System Settings**, then **General**, then **Login Items**, and allow Claude Presence. |

Still stuck? [Ask for help](https://github.com/KitoCodes/claude-presence/issues/new/choose). Write down the big words in the window and the sentence under them.

## Get a newer version

1. Click the icon in the menu bar and press **Quit**.
2. [Download it again](https://github.com/KitoCodes/claude-presence/releases/latest/download/Claude-Presence.dmg) and open the file.
3. Drag the orange icon onto **Applications** and choose **Replace**.
4. Open it from Applications. Your Mac stops each new version once, so follow [step 2](#2-open-it-the-first-time) again.

**You should see** your old name and number. They stay.

## If you used the old version

Before the app, you turned Claude Presence on in Terminal with `install.sh`. Turn that helper off, or you get two cards. You can keep your number. [The main page has the lines to copy](README.md#if-you-used-the-old-version).

You don't need Node.js for Claude Presence any more.

## Build it yourself

You can skip this part. It is for people who want to make the app from the code. You need Apple's Command Line Tools with Swift 6.

If you have the downloaded Claude Presence, quit it and move it to the Trash first. Then open Terminal and run these one at a time.

```bash
git clone https://github.com/KitoCodes/claude-presence.git
```

```bash
claude-presence/mac/build.sh install
```

**You should see** "Installed in ~/Applications". That is the Applications folder inside your home folder. Open **Claude Presence** from there. Your Mac doesn't stop an app you built yourself.

## Remove it

The steps are [on the main page](README.md#remove-it).
