#!/usr/bin/env python3
"""Generate real offscreen screenshots of the Audio Scrub GUI.

Runs the actual PySide6 MainWindow with the Qt offscreen platform, feeds it
genuine sample audio carrying provenance/junk metadata, then captures two
frames: the Scan view (flagged tags) and the Clean view (credits form + dry-run
diff).

Usage:
    QT_QPA_PLATFORM=offscreen python3 scripts/make_screenshots.py
"""
from __future__ import annotations

import struct
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "src"))

from mutagen.id3 import (APIC, COMM, GEOB, ID3, TIT2, TPE1, TSSE, TXXX, USLT,
                         WOAS)
from PySide6.QtWidgets import QApplication

from audio_scrub import scanner
from audio_scrub.gui.main_window import MainWindow
from audio_scrub.policy import Policy

SCREENSHOTS = ROOT / "docs"


# --- sample audio builders (mirror the test fixtures) -----------------------

def _info_field(code: str, text: str) -> bytes:
    b = text.encode("utf-8") + b"\x00"
    if len(b) % 2:
        b += b"\x00"
    return code.encode("ascii") + struct.pack("<I", len(b)) + b


def build_wav_bytes(info=None, c2pa=True, audio=b"\x01\x02\x03\x04" * 512):
    fmt_body = struct.pack("<HHIIHH", 1, 2, 44100, 44100 * 4, 4, 16)
    chunks = [(b"fmt ", fmt_body)]
    if info:
        sub = b"".join(_info_field(c, v) for c, v in info.items())
        chunks.append((b"LIST", b"INFO" + sub))
    chunks.append((b"data", audio))
    if c2pa:
        chunks.append((b"C2PA", b"FAKE-C2PA-MANIFEST made with suno"))
    out = bytearray(b"RIFF\x00\x00\x00\x00WAVE")
    for cid, body in chunks:
        out += cid + struct.pack("<I", len(body)) + body
        if len(body) % 2:
            out += b"\x00"
    out[4:8] = struct.pack("<I", len(out) - 8)
    return bytes(out)


def make_wav(path: Path, **kwargs) -> Path:
    path.write_bytes(build_wav_bytes(**kwargs))
    return path


def make_mp3(path: Path, title="Example Records - [DNB] - Neon Skyline (2026)") -> Path:
    path.write_bytes(b"")
    id3 = ID3()
    id3.add(TIT2(encoding=3, text=[title]))
    id3.add(TPE1(encoding=3, text=["aiuser42"]))
    id3.add(COMM(encoding=3, lang="eng", desc="",
                 text=["made with suno; created=2026-03-31T13:07:59Z; id=abc-123"]))
    id3.add(USLT(encoding=3, lang="eng", desc="",
                 text="[Instrumental]\n[distorted kick drum]"))
    id3.add(WOAS(url="https://suno.com/song/abc-123"))
    id3.add(TSSE(encoding=3, text=["Lavf60.16.100"]))
    id3.add(TXXX(encoding=3, desc="major_brand", text=["isom"]))
    id3.add(GEOB(encoding=3, mime="application/c2pa", filename="",
                 desc="c2pa manifest store", data=b"fake-c2pa"))
    id3.add(APIC(encoding=3, mime="image/jpeg", type=3, desc="Cover",
                 data=b"\xff\xd8\xff\xe0fakejpeg"))
    id3.save(path, v2_version=4)
    return path


def _grab(window: MainWindow, path: Path) -> None:
    window.show()
    QApplication.processEvents()
    QApplication.processEvents()
    window.grab().save(str(path))


def main() -> int:
    app = QApplication(sys.argv)
    SCREENSHOTS.mkdir(parents=True, exist_ok=True)

    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        make_mp3(root / "Label - [DNB] - Neon Skyline (2026).mp3")
        make_wav(root / "Label - [DNB] - Midnight Drive (2026).wav",
                 info={"ICMT": "made with suno; created=2026-09-21; id=abc",
                       "ISFT": "Lavf60.16.100"})
        make_mp3(root / "Artist - Untitled (2026).mp3")

        policy = Policy()
        win = MainWindow()
        win.path_edit.setText(str(root))

        # --- Scan view ---------------------------------------------------
        scan_results = scanner.scan(str(root), policy)
        scan_page = win.pages[0]
        scan_page._on_results(scan_results)
        win.stack.setCurrentIndex(0)
        win.nav_buttons[0].setChecked(True)
        _grab(win, SCREENSHOTS / "screenshot-scan.png")

        # --- Clean view --------------------------------------------------
        clean_page = win.pages[1]
        clean_page.artist.setText("Example Artist")
        clean_page.album_artist.setText("Example Artist")
        clean_page.composer.setText("Jane Doe")
        clean_page.label.setText("Example Records")
        clean_page.copyright.setText("© 2026 Example Records. All rights reserved.")
        clean_page.year.setText("2026")
        clean_page.album.setText("[001] Midnight Drive")
        clean_results = scanner.clean(str(root), clean_page.build_policy(),
                                      dry_run=True)
        clean_page._on_results(clean_results, dry_run=True)
        win.stack.setCurrentIndex(1)
        win.nav_buttons[1].setChecked(True)
        _grab(win, SCREENSHOTS / "screenshot-clean.png")

    print(f"Wrote {SCREENSHOTS / 'screenshot-scan.png'}")
    print(f"Wrote {SCREENSHOTS / 'screenshot-clean.png'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
