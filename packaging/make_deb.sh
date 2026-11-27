#!/usr/bin/env bash
# Build a .deb package from the PyInstaller binaries in $DIST_DIR.
# Needs: dpkg-deb, and $DIST_DIR/{audio-scrub-cli,audio-scrub-gui,audio-scrub.png}.
set -euo pipefail

VERSION="${VERSION:?set VERSION (e.g. 0.2.1)}"
DIST_DIR="${DIST_DIR:-dist}"
OUT="$DIST_DIR/audio-scrub_${VERSION}_amd64.deb"

PKG="$DIST_DIR/deb-root"
rm -rf "$PKG"
mkdir -p "$PKG/DEBIAN" "$PKG/usr/bin" \
         "$PKG/usr/share/applications" \
         "$PKG/usr/share/icons/hicolor/256x256/apps"

install -m 755 "$DIST_DIR/audio-scrub-cli" "$PKG/usr/bin/audio-scrub"
install -m 755 "$DIST_DIR/audio-scrub-gui" "$PKG/usr/bin/audio-scrub-gui"
install -m 644 packaging/audio-scrub.desktop \
    "$PKG/usr/share/applications/audio-scrub.desktop"
install -m 644 "$DIST_DIR/audio-scrub.png" \
    "$PKG/usr/share/icons/hicolor/256x256/apps/audio-scrub.png"

SIZE=$(du -sk "$PKG" | cut -f1)
cat > "$PKG/DEBIAN/control" <<CTRL_EOF
Package: audio-scrub
Version: $VERSION
Section: sound
Priority: optional
Architecture: amd64
Installed-Size: $SIZE
Maintainer: audio-scrub contributors <https://github.com/VanguardArts/audio-scrub>
Homepage: https://github.com/VanguardArts/audio-scrub
Description: Byte-safe audio metadata hygiene (CLI + GUI)
 Inspect, strip and normalize audio metadata (comments, lyrics, C2PA
 provenance, origin URLs, cover art) without re-encoding audio.
 Ships the audio-scrub command line tool and the audio-scrub-gui desktop app.
CTRL_EOF

dpkg-deb --build --root-owner-group "$PKG" "$OUT"
rm -rf "$PKG"
echo "built $OUT"
