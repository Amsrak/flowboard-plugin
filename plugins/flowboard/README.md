# Flowboard for Claude Code

Lets Claude Code work on the designs open in Flowboard, the design app for Mac, iPad and iPhone, on this Mac:
read screens, change layers, check a design, and turn a screen into SwiftUI in your project.

## Before you install

1. Open Flowboard on your Mac.
2. Open **Settings ▸ Agents** and turn on **Let AI agents work on open documents**.
3. Copy the **access token** shown there.

## Install

In Claude Code:

```
/plugin marketplace add rebeccaak-amsrak/flowboard-plugin
/plugin install flowboard@flowboard
```

You will be asked for the access token, and for the port if you changed it in Flowboard
(the default is 47321). The token is kept by Claude Code, not written into your project.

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
- It works only on the Mac where Flowboard is running. The server listens on this Mac alone
  and refuses requests without the token.
- If you press **Reset Access Token** in Flowboard, give the plugin the new one with
  `/plugin` ▸ flowboard ▸ configure.

## Privacy and licence

The plugin collects nothing and sends nothing to Amsrak. It only tells Claude Code how to reach
Flowboard on your Mac. Whatever Claude reads from your designs is handled by Claude Code and
Anthropic under their own terms. See the [privacy policy](https://github.com/rebeccaak-amsrak/flowboard-plugin/blob/main/PRIVACY.md).

Released under the [MIT licence](LICENSE).
