#!/usr/bin/env bash
# Build an AppImage of the audio-scrub GUI from $DIST_DIR/audio-scrub-gui.
# Needs: $APPIMAGETOOL (path to appimagetool) and $DIST_DIR/audio-scrub.png.
# Note: APP_DIR is intentionally not named APPDIR (AppImage runtime uses it).
set -euo pipefail

DIST_DIR="${DIST_DIR:-dist}"
APPIMAGETOOL="${APPIMAGETOOL:-appimagetool}"
OUT="$DIST_DIR/audio-scrub-gui-linux.AppImage"

APP_DIR="$DIST_DIR/AppDir"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/usr/bin"

install -m 755 "$DIST_DIR/audio-scrub-gui" "$APP_DIR/usr/bin/audio-scrub-gui"
install -m 644 packaging/audio-scrub.desktop "$APP_DIR/audio-scrub.desktop"
install -m 644 "$DIST_DIR/audio-scrub.png" "$APP_DIR/audio-scrub.png"

cat > "$APP_DIR/AppRun" <<'RUN_EOF'
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/usr/bin/audio-scrub-gui" "$@"
RUN_EOF
chmod +x "$APP_DIR/AppRun"

ARCH=x86_64 "$APPIMAGETOOL" --appimage-extract-and-run "$APP_DIR" "$OUT"
rm -rf "$APP_DIR"
echo "built $OUT"
