#!/usr/bin/env bash
# Build a distributable .dmg containing the audio-scrub GUI .app (macOS only).
set -euo pipefail

DIST_DIR="${DIST_DIR:-dist}"
STAGE="$DIST_DIR/dmg-staging"

rm -rf "$STAGE"
mkdir -p "$STAGE"
cp -R "$DIST_DIR/audio-scrub-gui.app" "$STAGE/"
ln -s /Applications "$STAGE/Applications"

hdiutil create -volname audio-scrub -srcfolder "$STAGE" -ov -format UDZO \
    "$DIST_DIR/audio-scrub-gui-macos.dmg"
rm -rf "$STAGE"
echo "built $DIST_DIR/audio-scrub-gui-macos.dmg"
