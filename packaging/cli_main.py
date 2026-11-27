"""PyInstaller entry point for the standalone audio-scrub CLI binary."""
import sys

from audio_scrub.cli import main

if __name__ == "__main__":
    sys.exit(main())
