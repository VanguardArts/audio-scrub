# Changelog

Notable changes to Audio Scrub. Versions follow [Semantic Versioning](https://semver.org).

## [0.8.0] - 2026-12-17

### Changed
- **The app is now called Audio Scrub.** It was `metascrub` up to 0.7.0. The
  package, downloads and commands are now `audio-scrub` and `audio-scrub-gui`.
- The packages and installer name Vanguard Arts SRL as the publisher.

### Fixed
- **WAV files: ID3 tags stored inside the file are now cleaned.** Earlier
  versions left them in place, so comments, links, lyrics and cover art could
  survive, and Verify still reported the file as clean. Please clean and verify
  WAV files processed with 0.7.0 or earlier again.
- Verify now also fails when another WAV chunk contains a provenance signature.
- Building the `.rpm` and Arch packages under the new name.

### Upgrading
- Remove the old `metascrub` package or app first, then install this one.
  Preferences saved by the old desktop app are not carried over.

[0.8.0]: https://github.com/VanguardArts/audio-scrub/releases/tag/v0.8.0
