#!/usr/bin/env bash
# Build the Flatpak for audio-scrub (requires flatpak + flatpak-builder).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MANIFEST="$ROOT/packaging/flatpak/com.vanguardarts.AudioScrub.yml"
OUT="$ROOT/build/flatpak"

command -v flatpak-builder >/dev/null 2>&1 || { echo "error: flatpak-builder not found" >&2; exit 1; }
flatpak remote-add --if-not-exists --user flathub https://flathub.org/repo/flathub.flatpakrepo

mkdir -p "$OUT"
flatpak-builder --force-clean --user --install-deps-from=flathub "$OUT/build-dir" "$MANIFEST"
flatpak build-export "$OUT/repo" "$OUT/build-dir"
flatpak build-bundle "$OUT/repo" "$OUT/audio-scrub.flatpak" com.vanguardarts.AudioScrub
echo "✔ Flatpak built: $OUT/audio-scrub.flatpak"
