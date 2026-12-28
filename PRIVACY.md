# Flowboard privacy policy

Last updated: 29 December 2026

Flowboard is a design app for Mac, iPad and iPhone, made by Amsrak. This policy covers the
Flowboard app and the Flowboard plugin for Claude Code.

## In short

- Flowboard has no account, no analytics, no advertising and no tracking. We don't collect
  information about you or how you use the app.
- Your documents stay on your devices and, if you turn it on, in your own iCloud.
- Something leaves your device only when you choose a feature that needs it: iCloud sync and
  sharing, working with nearby devices, sharing over FaceTime, an online AI model you add your
  own key for, an AI agent you let in, or uploading to App Store Connect. Each is described below.

## Your documents

Documents are files on your device, in the places you save them. Amsrak never receives them.

## iCloud sync and sharing

If you turn on iCloud sync, documents are stored in your private iCloud database through
Apple's CloudKit. If you share a document, the people you invite can read or edit it through
iCloud. Apple holds this data under [Apple's privacy policy](https://www.apple.com/legal/privacy/).
Amsrak can't read it.

## Nearby devices

To edit a document together, or to play a prototype on another device, Flowboard looks for
nearby Macs, iPads and iPhones on your local network. It asks for permission first. What it
sends goes directly between your devices on that network, not to Amsrak.

**View on Phone** shows your prototype as a web page to phones on the same network that scan its
QR code. It goes straight from your device to the phone and is not uploaded. The connection is not
encrypted, so use it on a network you trust. Anyone on that network with the code can open the
design until you stop showing it; each code works for one showing only.

## FaceTime

**Share Over FaceTime** sends the open document, and the changes each of you makes, to the people
on your FaceTime call who join. It travels through Apple's SharePlay, not through Amsrak. Everyone
who joins keeps a copy when it ends.

## AI assistant

- **Apple's on-device model** runs on your device and sends nothing anywhere.
- **Online models** (such as Anthropic, OpenAI, Google, xAI, OpenRouter, or a service you add)
  are used only if you enter your own key for them. When you make a request, Flowboard sends
  the provider the request and the parts of the document needed to answer it. That provider
  handles it under its own privacy policy. Your keys are kept in the Keychain on your device.

## AI agents and the Claude Code plugin

Agents are off until you turn on **Settings ▸ Agents ▸ Let AI agents work on open documents**.
Flowboard then accepts connections only from apps on the same Mac (127.0.0.1) that have the
access token shown there, or that you allowed when they asked to pair. You can reset the token,
or remove a paired agent, at any time.

An agent you connect, such as Claude Code, Claude Desktop, Cursor, Codex or Gemini CLI, can read
and change your open documents. Whatever it reads is handled by that app and its AI provider
under their own privacy policies. The Flowboard plugin for Claude Code only tells Claude Code
how to reach Flowboard on your Mac. When it pairs, it keeps the token Flowboard gives it in a
file on your Mac that only you can read. It collects nothing and sends nothing to Amsrak.

## App Store Connect

**Upload to App Store Connect** is used only if you add a key you made there. Flowboard then asks
App Store Connect for your apps, their versions and their languages, and sends the screenshots and
app previews you choose when you press Upload. They go straight from your device to Apple, which
handles them under your agreement with it. The key is kept in the Keychain on your device and is
used only with App Store Connect. You can remove it from the same sheet at any time. Amsrak
receives none of this.

## Photos, files and recordings

Flowboard sees only the photos, videos and files you choose to add. It adds a video to your
photo library only when you choose Save to Photos. Recordings of prototype
playthroughs are saved on your device.

## Children

Flowboard isn't directed at children and doesn't knowingly collect anything from anyone.

## Changes

If this policy changes, the new version will be posted here with a new date.

## Contact

Questions about privacy: open an issue at
[github.com/Amsrak/flowboard-plugin/issues](https://github.com/Amsrak/flowboard-plugin/issues).
