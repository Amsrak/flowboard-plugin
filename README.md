# Flowboard plugins

Plugins for Flowboard, the design app for Mac, iPad and iPhone.

| Plugin | What it does |
| --- | --- |
| [flowboard](plugins/flowboard) | Lets Claude Code read and change the designs open in Flowboard on your Mac, check them, and turn screens into SwiftUI |

## Install in Claude Code

```
/plugin marketplace add Amsrak/flowboard-plugin
/plugin install flowboard@flowboard
```

First open Flowboard, go to **Settings ▸ Agents** and turn on **Let AI agents work on open
documents**. When the plugin asks for an access token, leave it empty: the first time Claude
uses Flowboard, Flowboard asks you to allow it, with a short code. See the
[plugin's README](plugins/flowboard/README.md) for more.

## Privacy and licence

- [Privacy policy](PRIVACY.md) for Flowboard and this plugin.
- Released under the [MIT licence](LICENSE).
