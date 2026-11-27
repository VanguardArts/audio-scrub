#!/usr/bin/env bash
# Portable install for audio-scrub (no root — installs to $PREFIX).
set -euo pipefail

PREFIX="${PREFIX:-$HOME/.local}"
BIN="$PREFIX/bin"
APPS="$PREFIX/share/applications"
ICONS="$PREFIX/share/icons/hicolor"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIBDIR="$PREFIX/lib/audio-scrub"

mkdir -p "$BIN" "$APPS" "$ICONS/scalable/apps" "$LIBDIR"

rm -rf "$LIBDIR/audio_scrub"
cp -r "$SRC_DIR/src/audio_scrub" "$LIBDIR/audio_scrub"
cp "$SRC_DIR/packaging/cli_main.py" "$SRC_DIR/packaging/gui_main.py" "$LIBDIR/"

printf '#!/bin/sh\nexec python3 "%s/cli_main.py" "$@"\n' "$LIBDIR" > "$BIN/audio-scrub"
printf '#!/bin/sh\nexec python3 "%s/gui_main.py" "$@"\n' "$LIBDIR" > "$BIN/audio-scrub-gui"
chmod 755 "$BIN/audio-scrub" "$BIN/audio-scrub-gui"

install -m 644 "$SRC_DIR/packaging/audio-scrub.desktop" "$APPS/audio-scrub.desktop"
install -m 644 "$SRC_DIR/packaging/audio-scrub.svg" "$ICONS/scalable/apps/audio-scrub.svg"
for sz in 16 24 32 48 64 96 128 256 512; do
    install -Dm 644 "$SRC_DIR/packaging/icons/hicolor/${sz}x${sz}/apps/audio-scrub.png" \
        "$ICONS/${sz}x${sz}/apps/audio-scrub.png"
done

command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APPS" 2>/dev/null || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -f -t "$ICONS" 2>/dev/null || true

echo "✔ audio-scrub installed to $PREFIX"
echo "  CLI:  audio-scrub"
echo "  GUI:  audio-scrub-gui"
