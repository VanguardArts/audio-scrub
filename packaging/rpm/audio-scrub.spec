Name:           audio-scrub
Version:        0.8.0
Release:        1%{?dist}
Summary:        Byte-safe audio metadata hygiene (CLI + GUI)
License:        MIT
URL:            https://github.com/VanguardArts/audio-scrub
Source0:        %{name}-%{version}.tar.gz

BuildArch:      noarch
Requires:       python3
Requires:       python3-mutagen
Requires:       python3-pyside6

%description
Inspect, strip and normalize audio metadata (comments, lyrics, C2PA provenance,
origin URLs, cover art) without re-encoding audio. Ships the audio-scrub command
line tool and the audio-scrub-gui desktop app.

%prep
%autosetup

%build
# pure Python

%install
LIBDIR=%{buildroot}%{_prefix}/lib/audio-scrub
mkdir -p "$LIBDIR" %{buildroot}%{_bindir} \
         %{buildroot}%{_datadir}/applications \
         %{buildroot}%{_datadir}/icons/hicolor/scalable/apps

cp -r src/audio_scrub "$LIBDIR/audio_scrub"
cp packaging/cli_main.py packaging/gui_main.py "$LIBDIR/"

printf '#!/bin/sh\nexec python3 %{_prefix}/lib/audio-scrub/cli_main.py "$@"\n' \
    > %{buildroot}%{_bindir}/audio-scrub
printf '#!/bin/sh\nexec python3 %{_prefix}/lib/audio-scrub/gui_main.py "$@"\n' \
    > %{buildroot}%{_bindir}/audio-scrub-gui
chmod 755 %{buildroot}%{_bindir}/audio-scrub %{buildroot}%{_bindir}/audio-scrub-gui

install -m 644 packaging/audio-scrub.desktop \
    %{buildroot}%{_datadir}/applications/audio-scrub.desktop
install -m 644 packaging/audio-scrub.svg \
    %{buildroot}%{_datadir}/icons/hicolor/scalable/apps/audio-scrub.svg
for sz in 16 24 32 48 64 96 128 256 512; do
  install -Dm 644 "packaging/icons/hicolor/${sz}x${sz}/apps/audio-scrub.png" \
      "%{buildroot}%{_datadir}/icons/hicolor/${sz}x${sz}/apps/audio-scrub.png"
done

%files
%{_bindir}/audio-scrub
%{_bindir}/audio-scrub-gui
%{_prefix}/lib/audio-scrub/
%{_datadir}/applications/audio-scrub.desktop
%{_datadir}/icons/hicolor/scalable/apps/audio-scrub.svg
%{_datadir}/icons/hicolor/16x16/apps/audio-scrub.png
%{_datadir}/icons/hicolor/24x24/apps/audio-scrub.png
%{_datadir}/icons/hicolor/32x32/apps/audio-scrub.png
%{_datadir}/icons/hicolor/48x48/apps/audio-scrub.png
%{_datadir}/icons/hicolor/64x64/apps/audio-scrub.png
%{_datadir}/icons/hicolor/96x96/apps/audio-scrub.png
%{_datadir}/icons/hicolor/128x128/apps/audio-scrub.png
%{_datadir}/icons/hicolor/256x256/apps/audio-scrub.png
%{_datadir}/icons/hicolor/512x512/apps/audio-scrub.png

%changelog
* Thu Dec 17 2026 Vanguard Arts SRL <https://vanguardarts.vip/> - 0.8.0-1
- First release under the audio-scrub name.

* Sat Nov 21 2026 Vanguard Arts SRL <https://vanguardarts.vip/> - 0.7.0-1
* Sat Nov 21 2026 Vanguard Arts SRL <https://vanguardarts.vip/> - 0.6.0-1
- Initial RPM packaging (noarch, pure Python).
