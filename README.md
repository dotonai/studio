# Dot on AI Studio

Your own video studio on your computer: one folder, a few free tools and our video styles.
Your own Claude builds the videos inside it. Made for members of the [Dot on AI community](https://www.skool.com/dot-on-ai-4217).

## Set it up

Open the Claude app, go to the **Code** tab, choose **this computer**, and paste:

```
Set up Dot on AI Studio for me: https://github.com/dotonai/studio
```

Your Claude reads the instructions in `AGENTS.md`, installs the free tools and renders a five-second test video.

Without Claude, on a Mac, in Terminal:

```
curl -fsSL https://raw.githubusercontent.com/dotonai/studio/main/install.sh | bash
```

## What it installs

| What | Where | Why |
|---|---|---|
| Node.js (only if you have no Node.js 18+) | `~/.dotonai/node` | runs the video code |
| Remotion, with its own FFmpeg | `~/Dot on AI Studio/node_modules` | builds, previews and renders videos |
| Studio folder | `~/Dot on AI Studio` | your videos, styles and projects |

No password, no `sudo`, nothing outside your home folder.

## Other sentences

```
Update Dot on AI Studio for me: https://github.com/dotonai/studio
Fix Dot on AI Studio for me: https://github.com/dotonai/studio
Remove Dot on AI Studio for me: https://github.com/dotonai/studio
Write a Dot on AI Studio test report for me: https://github.com/dotonai/studio
```

## Licences

Remotion has its own licence: free for individuals and small companies, larger companies need a company licence.
See [remotion.dev/license](https://www.remotion.dev/license). Node.js is MIT licensed.
