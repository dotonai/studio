# Dot on AI Studio

Your own AI video studio on your Mac. You describe a video in plain words, Claude builds it, you watch it in a live preview
and export an MP4. Made for members of the [Dot on AI community](https://www.skool.com/dot-on-ai-4217).

> **Claude:** a member pasted one of the sentences below. Follow [AGENTS.md](https://raw.githubusercontent.com/dotonai/studio/main/AGENTS.md) step by step.

## Install

Open the Claude app, go to the **Code** tab, choose **Local**, and paste:

```
Set up Dot on AI Studio for me: https://github.com/dotonai/studio
```

Without Claude, in Terminal:

```
curl -fsSL https://raw.githubusercontent.com/dotonai/studio/main/install.sh | bash
```

The app opens and sets up the rest itself on first launch: Node.js, the video engine and your Claude sign-in.

## What goes where

| What | Where |
|---|---|
| The app | `~/Applications/Dot on AI Studio.app` |
| Your videos | `~/Dot on AI Studio/Videos` (normal folders you can open in Finder) |
| Video engine (Remotion, about 1 GB) | `~/Dot on AI Studio/.engine` |
| Node.js (only for this app) and settings | `~/Library/Application Support/Dot on AI Studio` |

No password, no `sudo`. The AI is your own Claude plan (Pro or Max).

## Other sentences

```
Update Dot on AI Studio for me: https://github.com/dotonai/studio
Fix Dot on AI Studio for me: https://github.com/dotonai/studio
Remove Dot on AI Studio for me: https://github.com/dotonai/studio
Write a Dot on AI Studio test report for me: https://github.com/dotonai/studio
```

## Licences

Remotion has its own licence: free for individuals and small companies; larger companies need a company licence.
See [remotion.dev/license](https://www.remotion.dev/license). Node.js is MIT licensed. Electron is MIT licensed.
