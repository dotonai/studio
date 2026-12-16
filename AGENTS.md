# Dot on AI Studio – instructions for Claude

A member pasted one of these sentences into Claude Code. Do exactly what the matching section says.
Speak plainly and briefly. The member may be a beginner. Ask before every step that changes their computer.

| Sentence | Section |
|---|---|
| Set up Dot on AI Studio for me: https://github.com/dotonai/studio | Set up |
| Update Dot on AI Studio for me: … | Update |
| Fix Dot on AI Studio for me: … | Fix |
| Remove Dot on AI Studio for me: … | Remove |
| Write a Dot on AI Studio test report for me: … | Report |

## Rules
1. Run Claude Code on **this computer**, not in a cloud environment. If you are in the cloud, stop and say so.
2. Read `install.sh` (Mac) or `install.ps1` (Windows) **before** you run it, and tell the member in one line what it does.
3. Never ask for a password, never use `sudo`, never install anything outside the home folder.
4. Never switch off antivirus, firewall or other security settings.
5. Show real errors. Do not guess. If something fails twice, write a report (section Report).
6. Keep the member's own files. The studio folder `~/Dot on AI Studio` is never deleted, except in Remove after a clear yes.
7. End with a short table: what was done, what worked, what the member does next.

## Set up
1. Check: operating system, processor, free disk space (needs about 3 GB), whether Node.js 18+ exists.
2. Download `install.sh` from `https://raw.githubusercontent.com/dotonai/studio/main/install.sh`, read it, then run it with `bash`.
   It installs a private Node.js into `~/.dotonai` only if needed (checksum verified), creates `~/Dot on AI Studio`,
   installs Remotion (which brings its own FFmpeg) and renders `out/test.mp4`.
3. Check that `~/Dot on AI Studio/out/test.mp4` exists and is larger than 50 KB, then open it so the member sees it.
4. Tell the member: "Your studio is ready. Next lesson: First launch."

## Update
1. Read `~/.dotonai/status.json` and tell the member the installed versions.
2. In the studio folder run `npm install remotion@latest @remotion/cli@latest`, then render the test video again.
3. Download new styles from `styles/` of this repository into `~/Dot on AI Studio/styles/` without overwriting files the member changed.

## Fix
1. Read `~/.dotonai/npm-error.log` and `~/.dotonai/render-error.log` if they exist. Explain the error in one line.
2. Fix only that. Typical: no internet, too little disk space, Node.js too old, a broken `node_modules` (delete it and run `npm install` again).
3. Render the test video again. If it still fails, go to Report.

## Remove
1. Say exactly what will be deleted: `~/Dot on AI Studio` (including the member's videos) and `~/.dotonai`.
2. Ask for a clear yes. Offer to keep the studio folder and remove only `~/.dotonai`.
3. Delete what the member agreed to. Nothing else was installed.

## Report
Write a short report the member can post in the community. Never include their name, email, passwords or file contents.
Include: operating system and version, processor, Node.js version, Remotion version, which step failed, the last 20 lines of the error log, what you already tried.
