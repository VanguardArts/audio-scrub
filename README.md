# Audio Scrub

**Byte-safe audio metadata hygiene.** Inspect what a folder of audio files is
really carrying, strip provenance and junk metadata (comments, lyrics, origin
URLs, C2PA manifests, encoder fingerprints, cover art), apply clean uniform
credits, and normalize titles — **without ever re-encoding your audio.**

audio-scrub is dry-run by default, atomic when it writes, and verifies the audio
payload is byte-identical after every rewrite.

## Why

Audio files picked up from generators, converters and DAW exports carry more
than you think: generator comments and track URLs, unsynced lyric dumps,
C2PA content-provenance manifests, container-origin markers, encoder strings,
embedded thumbnails. General tag editors ignore half of it — especially the
`C2PA` chunk that now ships inside **WAV** files.

audio-scrub is built around a simple loop:

```
scan  →  see everything that's embedded, with predicted actions
clean →  strip provenance, set credits, normalize titles (dry-run first)
verify → prove nothing revealing remains (exit 1 if it does — CI-friendly)
```

## Install

> **Coming from 0.7.0 or earlier?** This app used to be called `metascrub`. Remove
> that version first (`sudo apt remove metascrub`, `sudo dnf remove metascrub`,
> or delete the app), then install this one. The command is now `audio-scrub`.
> The separate [Metascrub](https://github.com/VanguardArts/metascrub) app now
> uses the old name.

### Installers (no Python needed)

Grab the package for your platform from
[Releases](https://github.com/VanguardArts/audio-scrub/releases):

| Platform | Package | Contains |
|----------|---------|----------|
| Windows  | `audio-scrub-setup-windows.exe` — Inno Setup wizard | GUI + CLI |
| macOS    | `audio-scrub-gui-macos.dmg` — drag to Applications | GUI app |
| Linux    | `audio-scrub_<version>_amd64.deb` — `sudo apt install ./audio-scrub_*_amd64.deb` | GUI + CLI |
| Linux    | `audio-scrub-gui-linux.AppImage` — portable, any distro | GUI |

Portable CLI-only archives (`audio-scrub-cli-{linux,macos}.tar.gz`,
`audio-scrub-cli-windows.zip`) are attached to the release as well.

### Linux distro packages

Native (noarch) packages are also available for every major distro family:

| Distro family | Format | Install |
|---|---|---|
| Fedora / RHEL / openSUSE | `.rpm` | `sudo dnf install ./audio-scrub-*.rpm` |
| Arch / Manjaro | `PKGBUILD` | build with `makepkg`, then `sudo pacman -U audio-scrub-*.pkg.tar.zst` |
| NixOS / Nix | flake | `nix profile install github:VanguardArts/audio-scrub` |
| Any distro | Flatpak | build with `make flatpak` (not attached to releases) |
| Any Linux (no root) | portable | `./install.sh` (installs to `~/.local`) |

Build them from source with `make rpm`, `make flatpak`, or `make icons` (see `Makefile`).

The packages are unsigned, so Windows SmartScreen and macOS Gatekeeper will
warn on first run. On Windows choose **More info → Run anyway**; on macOS
right-click the app → **Open** (or run
`xattr -d com.apple.quarantine audio-scrub-gui.app`).

### From source (pip)

```bash
pip install .          # or: pipx install .
pip install .[gui]     # with the desktop GUI (PySide6)
```

Requires Python ≥ 3.9 and [mutagen](https://mutagen.readthedocs.io/).
YAML policies additionally need `pip install .[yaml]`.

## Uninstall

### 🪟 Windows

Uninstall via **Settings → Apps → Installed apps** (select *audio-scrub*), or
run the Inno Setup uninstaller (`Uninstall audio-scrub.exe`) in the install
folder. The portable CLI `.zip` is self-contained — just delete the extracted
folder.

### 🍎 macOS

Drag **audio-scrub** out of **Applications** to the Trash. The portable CLI
`.tar.gz` is self-contained — just delete the extracted folder.

### 🐧 Linux

| Format | Uninstall |
| --- | --- |
| Debian / Ubuntu / Mint (`.deb`) | `sudo apt remove audio-scrub` (or `sudo dpkg -r audio-scrub`) |
| Fedora / RHEL / openSUSE (`.rpm`) | `sudo dnf remove audio-scrub` |
| Arch / Manjaro (PKGBUILD) | `sudo pacman -R audio-scrub` |
| NixOS / Nix (flake) | `nix profile remove audio-scrub` (list entries with `nix profile list`) |
| Flatpak | `flatpak uninstall com.vanguardarts.AudioScrub` |
| AppImage | delete the `.AppImage` file |
| Portable (`./install.sh`) | `./uninstall.sh` |

### pip / pipx

```bash
pipx uninstall audio-scrub     # if installed with pipx
pip uninstall audio-scrub      # if installed with pip
```


## Quickstart

```bash
# 1. See what's inside
audio-scrub scan ~/Music/releases

# 2. Preview a cleanup (no files touched)
audio-scrub clean ~/Music/releases \
  --artist "Example Artist" \
  --composer "Jane Doe" \
  --label "Example Records" \
  --copyright "© 2026 Example Records. All rights reserved." \
  --year 2026 \
  --album "[001] Midnight Drive" --release-subdir RELEASES \
  --label-prefix "Example Records - "

# 3. Apply
audio-scrub clean ~/Music/releases --policy policy.yaml --apply

# 4. Verify (exit code 0 = clean, 1 = traces remain)
audio-scrub verify ~/Music/releases
```

`--release-subdir RELEASES` applies the album tag only to files under
`RELEASES/` — singles get no album tag. `--exclude 'Samples/'` skips paths by
regex (repeatable), e.g. sample/stem assets or another artist's archival folder.

## Desktop GUI

A dark-themed desktop app wraps the same engine:

```bash
pip install .[gui]
audio-scrub-gui          # or: python -m audio_scrub.gui
```

![Scan view](docs/screenshot-scan.png)

* **Scan** — every embedded tag/chunk in a color-coded table (red = would be
  stripped, yellow = matches an extra signature), with a live filter, and a
  one-click **Auto-clean** once results are in.
* **Clean** — credits/rules form, policy load/save, dry-run diff, then Apply
  behind a confirmation dialog. Work runs on a background thread with a
  progress bar.

![Clean view](docs/screenshot-clean.png)

* **Verify** — one-click provenance check with a big pass/fail badge.

## What gets stripped (defaults, all configurable)

| Evidence                              | MP3 (ID3v2.4)                          | WAV (RIFF)        |
|---------------------------------------|----------------------------------------|-------------------|
| comments ("made with ...", ids)       | `COMM`, `TXXX`                         | `INFO:ICMT`       |
| lyrics                                | `USLT`, `SYLT`                         | —                 |
| origin/source URLs                    | `WOAS`, `WXXX`                         | —                 |
| content-provenance manifest           | `GEOB` (c2pa)                          | `C2PA` chunk      |
| container-origin markers              | `TXXX:major_brand` etc.                | —                 |
| encoder fingerprint (`Lavf...`)       | `TSSE`, `TENC`                         | `INFO:ISFT`       |
| private/watermark frames              | `PRIV`                                 | —                 |
| embedded cover art                    | `APIC` (`--keep-cover-art` to keep)    | —                 |

## Credits mapping

| Credit            | MP3 (ID3v2.4)        | WAV (RIFF INFO) |
|-------------------|----------------------|-----------------|
| Artist            | `TPE1` (+`TPE2`)     | `IART`          |
| Album / Release   | `TALB` (release dirs only) | `IPRD`    |
| Year              | `TDRC`               | `ICRD`          |
| Genre (per track) | `TCON`               | `IGNR`          |
| Composer / Production | `TCOM`           | `IENG`          |
| Label / Publisher | `TPUB`               | *(no field)*    |
| Copyright         | `TCOP`               | `ICOP`          |
| Title             | `TIT2`               | `INAM`          |

## Title rules

Titles are derived from **filenames** (embedded titles are often stale or
service-polluted). Given `Example Records - [DNB] - Monochrome [NextGen Edition]
(2026) v2.wav`, the default rules produce `Monochrome [NextGen Edition] v2`:

1. strip the extension;
2. strip the label prefix (`--label-prefix "Example Records - "`);
3. strip the first `[Genre] - ` bracket;
4. strip bare genre prefixes (`titles.strip_genre_prefixes`, e.g. `"DnB - "`);
5. strip any `(YYYY)` year; collapse whitespace.

Edition/version markers (`[Original Edition]`, `v1`, `[Rework]`...) survive,
because they distinguish distinct releases. Disable with `--no-titles`.

## Policy files

Put everything in one YAML/JSON file and reuse it:

```yaml
credits:
  artist: Example Artist
  composer: Jane Doe
  label: Example Records
  copyright: "© 2026 Example Records. All rights reserved."
  year: "2026"
  album: "[001] Midnight Drive"
  release_subdir: RELEASES
titles:
  strip_label_prefix: "Example Records - "
genre_mode: brackets          # per-track genre from the [Genre] in the filename
remove_cover_art: true
remove_unset_credits: true   # evict credit tags even when no replacement is set,
                             # so stale/revealing credits can never survive a clean
exclude: ['Samples/', 'OtherArtist']
extra_signatures: ['mygeneratorusername']
```

CLI flags override policy values. See [examples/policy.example.yaml](examples/policy.example.yaml).

Values matching an `extra_signatures` entry are shown **yellow** ("flag") in
scan results: the clean keeps them (only strips provenance), but Verify hunts
them, so you can hunt down leftovers like an old username yourself. Combined
with `remove_unset_credits`, signature hits in credit fields disappear
entirely instead of being flagged.

## WAV specifics

* Parses the RIFF chunk list directly — handles `LIST`/`INFO` **and** the
  `C2PA` provenance chunk most tools miss.
* An ID3v2 tag embedded in an `id3 ` chunk is cleaned with the same rules as an
  MP3's tag. If the tag cannot be read, the whole chunk is removed.
* Other chunks that contain a provenance signature are kept but flagged, and
  make Verify fail.
* `fmt `, `data` and other chunks are copied **byte-for-byte**; audio is
  never transcoded.
* Writes are atomic (`*.audio-scrub.tmp` → rename), and after every write the
  audio chunks are re-hashed and compared to the original. On any mismatch the
  original file is left untouched.
* RIFF INFO has no `label`/`composer` field — the production credit goes to
  `IENG` and the label lives in the MP3 sidecar.

## Exit codes

| Code | Meaning |
|------|---------|
| 0    | success (verify: clean) |
| 1    | verify found provenance signatures |
| 2    | error (bad policy, file errors during clean) |

## Roadmap

- [x] Desktop GUI (PySide6, 8 dark themes incl. slate/anthracite)
- [x] First-launch tutorial wizard (reopenable from the sidebar)
- [x] One-click Auto-clean from scan results (with auto re-scan)
- [ ] FLAC / Ogg / M4A adapters (Vorbis comments, MP4 atoms)
- [ ] Cover-art replace (not just strip)
- [ ] MusicBrainz lookup for real credits
- [ ] Watch-folder mode

## A note on responsible use

audio-scrub is a metadata hygiene/privacy tool: it removes personal info, service
fingerprints and junk from files you own, and applies your own credits. Be aware
that some distributors and jurisdictions increasingly require disclosure of
AI-generated content, and removing provenance metadata does not by itself change
the copyright status of a work. You are responsible for how you use it.

## License

[MIT](LICENSE) © 2026 [Vanguard Arts SRL](https://vanguardarts.vip/).

## Vanguard Arts

Audio Scrub is made by **Vanguard Arts SRL**.

- **Website:** https://vanguardarts.vip/
- **Contact and support:** https://vanguardarts.vip/contact
