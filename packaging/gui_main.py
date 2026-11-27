"""PyInstaller entry point for the standalone audio-scrub GUI binary."""
import sys

from audio_scrub.gui.app import main

if __name__ == "__main__":
    sys.exit(main())
