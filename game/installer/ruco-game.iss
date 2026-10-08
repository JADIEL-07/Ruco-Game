; Instalador de Ruco Game para Windows (Inno Setup 6)
; Compilar: ISCC.exe game\installer\ruco-game.iss  (requiere builds\windows\RucoGame.exe)
#define AppName "Ruco Game"
#define AppVersion "0.5.1"
#define AppExe "RucoGame.exe"

[Setup]
AppId={{B7C3A9E2-5D1F-4C8A-9E47-0A1B2C3D4E5F}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=Ruco
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=..\..\builds\windows
OutputBaseFilename=RucoGame-Setup
SetupIconFile=..\assets\sprites\icon.ico
UninstallDisplayIcon={app}\{#AppExe}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\..\builds\windows\{#AppExe}"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "Jugar a {#AppName}"; Flags: nowait postinstall skipifsilent
