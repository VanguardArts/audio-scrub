#!/usr/bin/env bash
# Uninstall audio-scrub (portable install only).
set -euo pipefail

PREFIX="${PREFIX:-$HOME/.local}"
LIBDIR="$PREFIX/lib/audio-scrub"

rm -rf "$LIBDIR"
rm -f "$PREFIX/bin/audio-scrub" "$PREFIX/bin/audio-scrub-gui"
rm -f "$PREFIX/share/applications/audio-scrub.desktop"
rm -f "$PREFIX/share/icons/hicolor/scalable/apps/audio-scrub.svg"
for sz in 16 24 32 48 64 96 128 256 512; do
    rm -f "$PREFIX/share/icons/hicolor/${sz}x${sz}/apps/audio-scrub.png"
done

echo "✔ audio-scrub uninstalled from $PREFIX"
