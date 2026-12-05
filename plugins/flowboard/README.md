# Flowboard for Claude Code

Lets Claude Code work on the designs open in Flowboard, the design app for Mac, iPad and iPhone, on this Mac:
read screens, change layers, check a design, and turn a screen into SwiftUI in your project.

## Before you install

1. Open Flowboard on your Mac.
2. Open **Settings ▸ Agents** and turn on **Let AI agents work on open documents**.

## Install

In Claude Code:

```
/plugin marketplace add Amsrak/flowboard-plugin
/plugin install flowboard@flowboard
```

When it asks for an access token, leave it empty, and give the port only if you changed it
in Flowboard (the default is 47321).

The first time Claude uses Flowboard, Flowboard asks whether Claude Code may work on your
designs, showing a short code. Choose **Allow** and Claude carries on. Flowboard lists it under
**Settings ▸ Agents ▸ Paired Agents**, where **Remove** disconnects it.

If you'd rather not pair, paste the access token from **Settings ▸ Agents** instead.

## What it adds

- **Flowboard's tools**: list documents, read the layer tree, find, create, update and delete
  layers, variables, shared styles, render a screen, check the design, export SwiftUI.
- **Skills** that tell Claude how to use them well:
  - `/flowboard:design` to read or change a design
  - `/flowboard:swiftui` to turn a screen into SwiftUI in the current project
  - `/flowboard:review` to check a design and, if asked, fix what it finds

You don't have to call the skills by name. "Make the cards on the Home screen rounder" or
"build the Settings screen from my Flowboard design" is enough.

## Good to know

- Flowboard must be running, with a document open. Claude can't open or create documents.
- Everything Claude changes appears live in Flowboard and is one undo step per change.
- It works only on the Mac where Flowboard is running. Flowboard's server listens on this Mac
  alone, and reads or changes nothing for an agent you haven't allowed.
- Flowboard for Mac is needed, and so is Claude Code. The plugin doesn't work in Claude on the
  web or in Cowork, which can't reach apps on your Mac.

## What it runs

Claude Code starts `server/bridge.sh`, a short shell script that uses only what comes with
macOS (`/bin/sh`, `curl` and `plutil`). It passes each message between Claude Code and
Flowboard's server at `http://127.0.0.1:<port>/mcp` on this Mac, and does nothing else: it
connects to nothing else and installs nothing. When it pairs, it keeps the token Flowboard gives
it in `~/Library/Application Support/Flowboard Agent`, in a file only you can read. The token
reaches `curl` in a temporary file only you can read, deleted when the script ends. If
Flowboard isn't open, the script tells Claude so, and Claude can say what to do.
- If you pasted a token and then press **Reset Access Token** in Flowboard, give the plugin the
  new one with `/plugin` ▸ flowboard ▸ configure, or leave it empty and pair.

## Privacy and licence

The plugin collects nothing and sends nothing to Amsrak. It only tells Claude Code how to reach
Flowboard on your Mac. Whatever Claude reads from your designs is handled by Claude Code and
Anthropic under their own terms. See the [privacy policy](https://github.com/Amsrak/flowboard-plugin/blob/main/PRIVACY.md).

Released under the [MIT licence](LICENSE).
