# Nix package for audio-scrub.
#
# Build with:  nix build
{ lib, stdenv, python3, makeWrapper }:

let
  py = python3.withPackages (ps: [ ps.mutagen ps.pyside6 ps.pyyaml ]);
in
stdenv.mkDerivation rec {
  pname = "audio-scrub";
  version = "0.7.0";

  src = ./.;

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    install -dm755 "$out/lib/audio-scrub"
    cp -r src/audio_scrub "$out/lib/audio-scrub/audio_scrub"
    cp packaging/cli_main.py packaging/gui_main.py "$out/lib/audio-scrub/"

    makeWrapper "${py}/bin/python3" "$out/bin/audio-scrub" \
      --add-flags "$out/lib/audio-scrub/cli_main.py"
    makeWrapper "${py}/bin/python3" "$out/bin/audio-scrub-gui" \
      --add-flags "$out/lib/audio-scrub/gui_main.py"

    install -Dm644 packaging/audio-scrub.desktop \
      "$out/share/applications/audio-scrub.desktop"
    install -Dm644 packaging/audio-scrub.svg \
      "$out/share/icons/hicolor/scalable/apps/audio-scrub.svg"
    for sz in 16 24 32 48 64 96 128 256 512; do
      install -Dm644 packaging/icons/hicolor/''${sz}x''${sz}/apps/audio-scrub.png \
        "$out/share/icons/hicolor/''${sz}x''${sz}/apps/audio-scrub.png"
    done
    runHook postInstall
  '';

  meta = with lib; {
    description = "Byte-safe audio metadata hygiene (CLI + GUI)";
    homepage = "https://github.com/VanguardArts/audio-scrub";
    license = licenses.mit;
    mainProgram = "audio-scrub";
    platforms = platforms.linux;
  };
}
