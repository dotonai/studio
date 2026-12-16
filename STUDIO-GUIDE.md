# Dot on AI Studio

This folder is a Remotion project. Claude builds the member's videos here.

- `src/Root.tsx` lists every video (one `<Composition>` each). `src/TestVideo.tsx` is the setup test.
- `styles/` holds Dot on AI video styles. Each style has its own folder with a `STYLE.md`. Read it before building a video in that style.
- `projects/` holds one folder per video project (script, notes, assets).
- `out/` holds rendered MP4 files.

Working rules:
1. Before building, show the plan in a few lines and wait for an okay.
2. Show the video in Remotion Studio (`npm run studio`) before rendering the final MP4.
3. Change only what the member asked for. Keep everything else as it is.
4. Render with `npx remotion render <id> out/<name>.mp4`.
