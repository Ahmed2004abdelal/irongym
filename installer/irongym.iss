#define AppName "Iron Gym"
#define AppVersion GetEnv("APP_VERSION")
#define BuildDir "..\build\windows\x64\runner\Release"

[Setup]
AppId={{8F3B7A52-4C1D-4E6A-9B2F-1D5E7C9A3B64}
AppName={#AppName}
AppVersion={#AppVersion}
DefaultDirName={autopf}\iron gym
DefaultGroupName={#AppName}
OutputDir=Output
OutputBaseFilename=IronGym-Setup-{#AppVersion}
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
MinVersion=6.1sp1
PrivilegesRequired=admin
UninstallDisplayIcon={app}\irongym.exe

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; Flags: unchecked

[Files]
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\irongym.exe"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\irongym.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\irongym.exe"; Description: "Launch {#AppName}"; Flags: nowait postinstall skipifsilent
