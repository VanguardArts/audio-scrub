; Inno Setup script: audio-scrub Windows installer (GUI + CLI).
; Build:  iscc /DAppVersion=0.2.1 packaging\audio-scrub.iss
#ifndef AppVersion
  #define AppVersion "0.0.0-dev"
#endif

[Setup]
AppId={{7E6A9C2E-3F0B-4A1D-9E2C-5B8F1A6D4C70}
AppName=Audio Scrub
AppVersion={#AppVersion}
AppPublisher=audio-scrub contributors
AppPublisherURL=https://github.com/VanguardArts/audio-scrub
AppSupportURL=https://github.com/VanguardArts/audio-scrub/issues
DefaultDirName={autopf}\audio-scrub
DefaultGroupName=Audio Scrub
LicenseFile=..\LICENSE
OutputDir=..\dist
OutputBaseFilename=audio-scrub-setup-windows
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayIcon={app}\audio-scrub-gui.exe

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; \
    GroupDescription: "Additional shortcuts:"

[Files]
Source: "..\dist\audio-scrub-gui.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\audio-scrub-cli.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\audio-scrub"; Filename: "{app}\audio-scrub-gui.exe"
Name: "{autodesktop}\audio-scrub"; Filename: "{app}\audio-scrub-gui.exe"; \
    Tasks: desktopicon

[Run]
Filename: "{app}\audio-scrub-gui.exe"; Description: "Launch audio-scrub"; \
    Flags: nowait postinstall skipifsilent
