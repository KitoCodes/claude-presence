# Helping out

Ideas, bug reports and fixes are welcome.

## Try your change

The Mac app is in `mac/`, and the Windows app is in `windows/`. For the Mac app you need macOS 14 or later and Apple's Command Line Tools with Swift 6. There is no Xcode project and nothing else to download.

```bash
mac/build.sh test
```

It runs the tests, builds the app, and tries it with a pretend Discord. It never talks to your real Discord.

```bash
mac/build.sh pictures
```

This draws every screen into `mac/build/pictures`. Look at them in light and dark. It also redraws the pictures in `docs/`, the app icon and the download's background, so only commit those if you meant to change them.

## Before you open a pull request

- Keep it to one change, and say why it helps.
- Add a test when you change how something works.
- Use made-up names in tests and pictures, never your own chats.
- Use everyday words, on the card and in the app.

## Promises to keep

- It only reads. It never changes Claude's files.
- It never opens chats.
- Only fixed words, and the name and logo you chose, can reach the card. Never what someone is working on.
- It talks only to the Discord app on the same Mac.
- When it can't tell, it says less. It never guesses.

## Make a release

The version number is in the `VERSION` file, and nowhere else.

1. Change `VERSION`, for example to `1.1.0`, and merge that into `main`.
2. Tag that commit `v1.1.0` and push the tag. GitHub runs the tests, builds the downloads for Mac and Windows, and puts both in one **draft** release.
3. Wait until both files are there. Download them, open them and try the apps. Then press **Publish release**.

To build the Mac file yourself, as `mac/build/Claude-Presence.dmg`:

```bash
mac/build.sh dmg
```

After changing where the icons sit in the download's window, in `mac/Tools/disk-image.applescript`:

```bash
mac/build.sh window
```

### Signing, if you have a paid Apple Developer account

Without it everything works, but people have to press **Open Anyway** once. With it, macOS opens the app without stopping. Add these secrets to the repository, and the release workflow signs and notarizes by itself. Then also take the note about the first time out of `mac/Tools/Art.swift` and [TUTORIAL.md](TUTORIAL.md), because the message is gone:

| Secret | What it is |
| --- | --- |
| `SIGN_IDENTITY` | The certificate's name, starting with "Developer ID Application:" |
| `SIGN_CERTIFICATE` | The certificate and its key as a `.p12` file, written as base64 |
| `SIGN_CERTIFICATE_PASSWORD` | The password of that `.p12` file |
| `NOTARY_KEY` | The text of an App Store Connect API key (`.p8`) |
| `NOTARY_KEY_ID` and `NOTARY_ISSUER` | That key's ID and issuer |

Never tell people to turn off macOS's checks to get around the message.
