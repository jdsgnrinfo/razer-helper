; Inno Setup script for RazerHelper. Build it with installer\build.ps1.
;
; The app is published self-contained with the .NET 10 Desktop Runtime bundled,
; so no separate runtime installation is required. It installs for the current
; user only (no administrator prompt); the app asks for administrator approval
; itself, later, only for the actions that need it (such as stopping Razer's services).

#ifndef AppVersion
  #define AppVersion "0.1.2"
#endif

; Where "dotnet publish" put the app.
#ifndef SourceDir
  #define SourceDir "..\publish"
#endif

[Setup]
AppId={{CE01BA03-F232-44FD-B752-AF65F2ECA437}
AppName=RazerHelper
AppVersion={#AppVersion}
AppPublisher=jdsgnrinfo (fork of Paul Rodriguez's RazerHelper)
AppPublisherURL=https://github.com/jdsgnrinfo/razer-helper
DefaultDirName={autopf}\RazerHelper
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; Windows 11.
MinVersion=10.0.22000
; If RazerHelper is running, Setup asks the user to close it instead of failing on a locked file.
AppMutex=Local\RazerHelper.SingleInstance
SetupIconFile=..\src\RazerHelper\Assets\RazerHelper.ico
UninstallDisplayIcon={app}\RazerHelper.exe
OutputDir=..\dist
OutputBaseFilename=RazerHelper-Setup-{#AppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\RazerHelper"; Filename: "{app}\RazerHelper.exe"

[Run]
Filename: "{app}\RazerHelper.exe"; Description: "Start RazerHelper"; Flags: nowait postinstall skipifsilent

[Code]
// The app's own start-at-login entry is not something Setup created, so remove it by hand.
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usPostUninstall then
    RegDeleteValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'RazerHelper');
end;
