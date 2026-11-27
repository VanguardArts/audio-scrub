"""GUI entry point:  audio-scrub-gui  (or:  python -m audio_scrub.gui)."""
from __future__ import annotations

import sys
from typing import List, Optional


def main(argv: Optional[List[str]] = None) -> int:
    try:
        from PySide6.QtWidgets import QApplication
    except ImportError:
        print("The audio-scrub GUI needs PySide6:  pip install audio-scrub[gui]",
              file=sys.stderr)
        return 2

    from PySide6.QtCore import QSettings

    from .. import __version__
    from .main_window import MainWindow, app_icon
    from .theme import DEFAULT_THEME, apply_theme

    app = QApplication(argv if argv is not None else sys.argv)
    app.setApplicationName("Audio Scrub")
    app.setApplicationVersion(__version__)
    app.setOrganizationName("audio-scrub")
    saved_theme = QSettings("audio-scrub", "audio-scrub").value(
        "theme", DEFAULT_THEME)
    apply_theme(app, saved_theme)
    app.setWindowIcon(app_icon())

    window = MainWindow()
    window.show()
    window.auto_tutorial_if_first_launch()
    exit_code = app.exec()
    # Destroy the window while the QApplication is still fully alive.
    # Signal connections on child widgets capture the window, forming
    # reference cycles that CPython's GC cannot see through C++; without
    # this the window can leak into interpreter shutdown, where PySide6's
    # global cleanup would tear it down in a bad state.
    window.deleteLater()
    app.sendPostedEvents(None, 0)
    app.processEvents()
    return exit_code


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
