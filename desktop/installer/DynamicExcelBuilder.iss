#define MyAppName "Dynamic Excel Builder"
#ifndef MyAppVersion
#define MyAppVersion "1.0.0"
#endif
#ifndef SourceDir
#define SourceDir "..\DesktopApp\bin\Release\net8.0-windows\win-x64\publish"
#endif
#ifndef OutputDir
#define OutputDir "..\..\release"
#endif

[Setup]
AppId={{9C812A7B-9917-4C82-9BE8-6FDF8A7E5B21}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher=Dynamic Excel Builder
DefaultDirName={autopf}\Dynamic Excel Builder
DefaultGroupName=Dynamic Excel Builder
DisableProgramGroupPage=yes
OutputDir={#OutputDir}
OutputBaseFilename=DynamicExcelBuilderSetup-{#MyAppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=lowest
SetupLogging=yes
UninstallDisplayName={#MyAppName}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional icons:"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Dynamic Excel Builder"; Filename: "{app}\DynamicExcelBuilder.exe"
Name: "{autodesktop}\Dynamic Excel Builder"; Filename: "{app}\DynamicExcelBuilder.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\DynamicExcelBuilder.exe"; Description: "Launch Dynamic Excel Builder"; Flags: nowait postinstall skipifsilent
