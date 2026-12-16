#!/bin/bash
# Dot on AI Studio – setup for macOS.
# Installs into your home folder only. Asks for no password. Changes nothing outside:
#   ~/Dot on AI Studio      your studio (videos, styles, projects)
#   ~/.dotonai              the private Node.js the studio uses (only if you have none)
# Read it before you run it. Remove everything again with: bash install.sh --remove
set -euo pipefail

REPO="dotonai/studio"
STUDIO="${DOTONAI_STUDIO_DIR:-$HOME/Dot on AI Studio}"
TOOLS="${DOTONAI_TOOLS_DIR:-$HOME/.dotonai}"
NODE_MAJOR=22
NEED_GB=3

say()  { printf '\033[1m%s\033[0m\n' "$*"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
fail() { printf '  \033[31m✗\033[0m %s\n' "$*"; echo; echo "Paste this into Claude Code for help:"; echo "  Fix Dot on AI Studio for me: https://github.com/$REPO"; exit 1; }

if [ "${1:-}" = "--remove" ]; then
  say "Removing Dot on AI Studio"
  [ -d "$STUDIO" ] && rm -rf "$STUDIO" && ok "Removed $STUDIO"
  [ -d "$TOOLS" ] && rm -rf "$TOOLS" && ok "Removed $TOOLS"
  ok "Done. Nothing else was installed."
  exit 0
fi

say "Dot on AI Studio – setup"
mkdir -p "$TOOLS"

# 1. This computer
[ "$(uname -s)" = "Darwin" ] || fail "This installer is for macOS. On Windows use install.ps1."
ARCH="$(uname -m)"
case "$ARCH" in
  arm64) ok "Mac with Apple chip" ;;
  x86_64) ok "Intel Mac (not tested yet – tell us in the community how it went)" ;;
  *) fail "Unknown processor: $ARCH" ;;
esac
FREE_GB=$(df -g "$HOME" | awk 'NR==2 {print $4}')
[ "${FREE_GB:-0}" -ge "$NEED_GB" ] || fail "Only ${FREE_GB} GB free. The studio needs about ${NEED_GB} GB."
ok "${FREE_GB} GB free"

# 2. Node.js (runs the video code). Use yours if it is new enough, else a private copy in ~/.dotonai
NODE_OK=0
if [ -z "${DOTONAI_FORCE_PRIVATE_NODE:-}" ] && command -v node >/dev/null 2>&1; then
  V=$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)
  [ "$V" -ge 18 ] && NODE_OK=1 && ok "Node.js $(node -v) (already on your Mac)"
fi
if [ "$NODE_OK" = 0 ]; then
  if [ ! -x "$TOOLS/node/bin/node" ]; then
    PLAT="darwin-$([ "$ARCH" = arm64 ] && echo arm64 || echo x64)"
    BASE="https://nodejs.org/dist/latest-v${NODE_MAJOR}.x"
    LINE=$(curl -fsSL --connect-timeout 15 "$BASE/SHASUMS256.txt" | grep " node-v[0-9.]*-$PLAT.tar.gz$") || fail "Could not reach nodejs.org"
    SUM=${LINE%% *}; FILE=${LINE##* }
    mkdir -p "$TOOLS"; TMP="$TOOLS/$FILE"
    echo "  Downloading $FILE …"
    curl -fsSL --connect-timeout 15 "$BASE/$FILE" -o "$TMP" || fail "Download of Node.js failed"
    [ "$(shasum -a 256 "$TMP" | cut -d' ' -f1)" = "$SUM" ] || { rm -f "$TMP"; fail "Node.js download did not match its official checksum"; }
    rm -rf "$TOOLS/node"; mkdir -p "$TOOLS/node"
    tar -xzf "$TMP" -C "$TOOLS/node" --strip-components 1; rm -f "$TMP"
  fi
  export PATH="$TOOLS/node/bin:$PATH"
  ok "Node.js $(node -v) (private copy in $TOOLS, checksum verified)"
fi

# 3. Studio folder from the template
if [ -f "$STUDIO/package.json" ]; then
  ok "Studio folder already there: $STUDIO (kept, your work is safe)"
else
  mkdir -p "$STUDIO"
  if [ -n "${DOTONAI_SOURCE_DIR:-}" ]; then
    SRC="$DOTONAI_SOURCE_DIR"
  else
    SRC="$TOOLS/source"; rm -rf "$SRC"; mkdir -p "$SRC"
    curl -fsSL --connect-timeout 15 "https://codeload.github.com/$REPO/tar.gz/refs/heads/main" | tar -xz -C "$SRC" --strip-components 1 || fail "Could not download the studio files from GitHub"
  fi
  cp -R "$SRC/template/." "$STUDIO/"
  mkdir -p "$STUDIO/styles" "$STUDIO/projects"
  cp -R "$SRC/styles/." "$STUDIO/styles/" 2>/dev/null || true
  cp "$SRC/STUDIO-GUIDE.md" "$STUDIO/CLAUDE.md"
  ok "Studio folder created: $STUDIO"
fi

# 4. Remotion (builds and previews videos; brings its own FFmpeg to write the MP4)
cd "$STUDIO"
echo "  Installing Remotion (1–3 minutes) …"
npm install --no-fund --no-audit --loglevel=error >/dev/null 2>"$TOOLS/npm-error.log" || { mkdir -p "$TOOLS"; fail "npm install failed – details in $TOOLS/npm-error.log"; }
ok "Remotion $(node -p 'require("remotion/package.json").version') with its own FFmpeg"

# 5. Test video
echo "  Rendering a five-second test video …"
npx remotion render TestVideo out/test.mp4 --log=error >/dev/null 2>"$TOOLS/render-error.log" || fail "Test render failed – details in $TOOLS/render-error.log"
[ -s out/test.mp4 ] || fail "The test video is empty"
ok "Test video: $STUDIO/out/test.mp4"

mkdir -p "$TOOLS"
printf '{"installed":"%s","node":"%s","remotion":"%s","studio":"%s"}\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$(node -v)" "$(node -p 'require("remotion/package.json").version')" "$STUDIO" > "$TOOLS/status.json"

[ -z "${DOTONAI_NO_OPEN:-}" ] && open out/test.mp4
echo
say "Your studio is ready."
echo "  Next: open the folder \"$(basename "$STUDIO")\" in Claude Code and follow the lesson First launch."
