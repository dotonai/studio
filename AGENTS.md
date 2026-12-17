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
1. Run on **this computer** (Local), not in a cloud environment. If you are in the cloud, stop and say so.
2. Find out the system first. **Mac:** use `install.sh`. **Windows:** use `install.ps1` in PowerShell.
   Download the installer from `https://raw.githubusercontent.com/dotonai/studio/main/install.sh` (Mac) or
   `https://raw.githubusercontent.com/dotonai/studio/main/install.ps1` (Windows), read it **before** you run it,
   and tell the member in one line what it does.
3. Never ask for a password, never use `sudo` or "Run as administrator". Mac: the app goes into `~/Applications`.
   Windows: the app goes into `%LOCALAPPDATA%\Programs\Dot on AI Studio`. Everything else stays in the home folder.
4. Never switch off antivirus, firewall, Gatekeeper, SmartScreen or other security settings, and never remove quarantine flags by hand.
5. Show real errors. Do not guess. If something fails twice, go to Report.
6. Keep the member's videos. `~/Dot on AI Studio/Videos` is never deleted by you.
7. End with a short table: what was done, what worked, what the member does next.

Below, "the installer" means `bash install.sh` on a Mac and, on Windows, in PowerShell:
`powershell -NoProfile -ExecutionPolicy Bypass -File install.ps1` (add `-Status` or `-Remove` where `--status` / `--remove` is written).

## Set up
1. Check: Mac with macOS 12 or newer, or Windows 10 (1809) / 11 64-bit; at least 3 GB free.
2. Run the installer. It downloads the app, checks its SHA-256, installs it (Mac: `~/Applications`; Windows:
   `%LOCALAPPDATA%\Programs`, plus Start menu and desktop shortcuts) and opens it.
3. Tell the member: "The app is open. Log in with your Skool account, then it sets up the rest itself (about three minutes).
   Follow the lesson First launch." The studio opens only for members of the Dot on AI Community.
   The app installs Node.js, the video engine and asks them to sign in to Claude. You do not do those steps.

## Update
Run the installer again. It replaces the app only if a newer version exists. Videos and settings stay.
(The app also updates itself when it runs from where the installer put it.)

## Fix
1. Run the installer with `--status` (Windows: `-Status`) and explain the result in one or two lines.
2. Typical fixes:
   - The app does not open or shows an empty window: run the installer again (it installs a fresh copy, videos stay).
   - "The preview could not start": tell the member to open the app's Settings (gear, top right) and press "Set up everything".
   - The app says "Not a member yet": they logged in with a Skool account that is not in the community. Tell them to press
     "Use another Skool account", or to join at https://www.skool.com/dot-on-ai-4217/about and press "Try again".
   - Every message fails with an error about the Claude Code version: run `claude update`, then send the message again.
     (The app normally does this by itself.)
   - Claude says it is not signed in: run `claude auth status`. If signed out, tell the member to press "Sign in" in the app's Settings.
3. If it still fails, go to Report.

## Remove
1. Say exactly what happens: the installer with `--remove` (Windows: `-Remove`) removes the app, its settings and the video engine (about 1 GB).
   On a Mac they go to the Trash; on Windows they are deleted.
   The member's videos in `~/Dot on AI Studio/Videos` stay.
2. Ask for a clear yes, then run it.
3. Only if the member asks in so many words to delete the videos too, remove `~/Dot on AI Studio` as well.

## Report
Write a short report the member can paste in the community. Never include names, email addresses, passwords or file contents.
Include: the system (Mac or Windows), the output of the installer with `--status` / `-Status`, `claude --version`, which step failed in the app, the exact words the app showed,
what was already tried. Ask the member two short questions: what they did right before it failed, and what they expected.
