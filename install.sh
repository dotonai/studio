#!/bin/bash
# Dot on AI Studio – installer for macOS.
# Installs the Dot on AI Studio app into ~/Applications. Asks for no password, uses no sudo.
# The app then sets up everything else itself on first launch (Node.js, the video engine, your Claude sign-in).
#
#   bash install.sh             install, or update to the newest version
#   bash install.sh --remove    remove the app (your videos stay in ~/Dot on AI Studio)
#   bash install.sh --status    show what is installed
set -euo pipefail

REPO="dotonai/studio"
RELEASE="${DOTONAI_RELEASE_URL:-https://github.com/$REPO/releases/latest/download}"
APPS="${DOTONAI_APPS_DIR:-$HOME/Applications}"
APP="$APPS/Dot on AI Studio.app"
STUDIO="$HOME/Dot on AI Studio"
DATA="$HOME/Library/Application Support/Dot on AI Studio"

say()  { printf '\033[1m%s\033[0m\n' "$*"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
fail() { printf '  \033[31m✗\033[0m %s\n' "$*"; echo; echo "Paste this into Claude Code for help:"; echo "  Fix Dot on AI Studio for me: https://github.com/$REPO"; exit 1; }
# quit only the copy this script replaces, never another copy that may be running elsewhere
quit_app() { pgrep -f "^$APP/Contents/MacOS/" >/dev/null 2>&1 || return 0; osascript -e 'tell application id "ai.dotonai.studio" to quit' >/dev/null 2>&1 || true; sleep 2; }
version_of() { /usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$1/Contents/Info.plist" 2>/dev/null || echo none; }
# move to the Trash without asking for Finder permission; never overwrite something already in the Trash
trash() { local n d; n="$(basename "$1")"; d="$HOME/.Trash/$n"; [ -e "$d" ] && d="$HOME/.Trash/$n $(date +%H.%M.%S)"; mkdir -p "$HOME/.Trash"; mv "$1" "$d"; }
fetch() { case "$RELEASE" in file://*) cp "${RELEASE#file://}/$1" "$2" ;; *) curl -fsSL --connect-timeout 15 "$RELEASE/$1" -o "$2" ;; esac; }

[ "$(uname -s)" = "Darwin" ] || fail "This installer is for macOS."

case "${1:-}" in
  --status)
    say "Dot on AI Studio – status"
    echo "  App:        $( [ -d "$APP" ] && echo "$(version_of "$APP") in $APPS" || echo "not installed")"
    echo "  macOS:      $(sw_vers -productVersion) on $(uname -m)"
    echo "  Videos:     $( [ -d "$STUDIO/Videos" ] && ls "$STUDIO/Videos" | wc -l | tr -d ' ' || echo 0) in $STUDIO/Videos"
    echo "  Engine:     $( [ -f "$STUDIO/.engine/.installed.json" ] && echo ready || echo "not set up yet")"
    echo "  Free space: $(df -g "$HOME" | awk 'NR==2 {print $4}') GB"
    exit 0 ;;
  --remove)
    say "Removing Dot on AI Studio"
    quit_app
    if [ -d "$APP" ]; then trash "$APP" && ok "App moved to the Trash"; else ok "App was not installed"; fi
    [ -d "$APP.old" ] && trash "$APP.old"
    if [ -d "$STUDIO/.engine" ]; then trash "$STUDIO/.engine" && ok "Video engine moved to the Trash"; fi
    if [ -d "$DATA" ]; then trash "$DATA" && ok "App settings moved to the Trash"; fi
    ok "Your videos are still in $STUDIO/Videos. Delete that folder yourself if you want them gone."
    exit 0 ;;
esac

say "Dot on AI Studio – install"
ARCH="$(uname -m)"; case "$ARCH" in arm64) ok "Mac with Apple chip" ;; x86_64) fail "This Mac has an Intel processor. Dot on AI Studio needs a Mac with Apple chip (M1 or newer) for now." ;; *) fail "Unknown processor: $ARCH" ;; esac
MAJOR=$(sw_vers -productVersion | cut -d. -f1); [ "$MAJOR" -ge 12 ] || fail "macOS 12 or newer is needed (you have $(sw_vers -productVersion))."
FREE_GB=$(df -g "$HOME" | awk 'NR==2 {print $4}'); [ "${FREE_GB:-0}" -ge 3 ] || fail "Only ${FREE_GB} GB free. The studio needs about 3 GB."
ok "macOS $(sw_vers -productVersion), ${FREE_GB} GB free"

TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
fetch manifest.json "$TMP/manifest.json" || fail "Could not reach the download page. Check your internet connection."
# read the manifest with JavaScript for Automation (built into every Mac, no extra tools)
read -r VERSION NAME SUM < <(osascript -l JavaScript -e "
  const m = JSON.parse($.NSString.stringWithContentsOfFileEncodingError('$TMP/manifest.json', $.NSUTF8StringEncoding, null).js);
  const p = m.packages.find((p) => p.platform === 'darwin' && p.arch === '$ARCH');
  p ? [m.version, p.name, p.sha256].join(' ') : 'none none none';")
[ "$NAME" != "none" ] || fail "There is no download for this Mac yet ($ARCH)."
HAVE="$( [ -d "$APP" ] && version_of "$APP" || echo none)"
if [ "$HAVE" = "$VERSION" ]; then ok "Dot on AI Studio $VERSION is already installed"; else
  echo "  Downloading Dot on AI Studio $VERSION …"
  fetch "$NAME" "$TMP/app.zip" || fail "Download failed. Check your internet connection and try again."
  [ "$(shasum -a 256 "$TMP/app.zip" | cut -d' ' -f1)" = "$SUM" ] || fail "The download did not match its checksum. Try again."
  ok "Download checked (SHA-256)"
  ditto -x -k "$TMP/app.zip" "$TMP/x" || fail "Could not unpack the download."
  quit_app
  mkdir -p "$APPS"
  rm -rf "$APP.old"; [ -d "$APP" ] && mv "$APP" "$APP.old"
  mv "$TMP/x/Dot on AI Studio.app" "$APP" || { [ -d "$APP.old" ] && mv "$APP.old" "$APP"; fail "Could not copy the app into $APPS."; }
  rm -rf "$APP.old"
  ok "Installed Dot on AI Studio $VERSION in $APPS"
fi

[ -z "${DOTONAI_NO_OPEN:-}" ] && open "$APP"
echo
if [ -z "${DOTONAI_NO_OPEN:-}" ]; then say "Done. Dot on AI Studio is open."; else say "Done. Dot on AI Studio is installed."; fi
echo "  It finishes the setup itself in about three minutes. Next lesson: First launch."
