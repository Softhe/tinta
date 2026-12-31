; Per-user installer for the Softhe fork's releases. See README.md here.
#ifndef AppVersion
  #error Pass the version: ISCC /DAppVersion=x.y.z tinta.iss
#endif
#ifndef ExePath
  #define ExePath "..\..\build\Release\tinta.exe"
#endif
#ifndef OutDir
  #define OutDir "..\..\out"
#endif
; Tests point this at a scratch key, away from the real associations
#ifndef RegBase
  #define RegBase "Software"
#endif

[Setup]
AppId={{6F0B6C52-6B0E-4C0B-9B0D-2C5C4E1B7A43}
AppName=Tinta
AppVersion={#AppVersion}
AppVerName=Tinta {#AppVersion}
AppPublisher=Softhe
AppPublisherURL=https://github.com/Softhe/tinta
AppSupportURL=https://github.com/Softhe/tinta/issues
VersionInfoVersion={#AppVersion}
DefaultDirName={localappdata}\Programs\Tinta
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=..\..\resources\tinta.ico
UninstallDisplayIcon={app}\tinta.exe
OutputDir={#OutDir}
OutputBaseFilename=Tinta_{#AppVersion}_x64-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; Flags: unchecked

[Files]
Source: "{#ExePath}"; DestDir: "{app}"; DestName: "tinta.exe"; Flags: ignoreversion
Source: "..\..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\Tinta"; Filename: "{app}\tinta.exe"
Name: "{autodesktop}\Tinta"; Filename: "{app}\tinta.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\tinta.exe"; Description: "Launch Tinta"; Flags: nowait postinstall skipifsilent

[Code]
// Tinta registers its file types itself (registerFileAssociation in
// src/settings.cpp). Uninstalling takes them away only when they open this
// copy: a portable Tinta elsewhere may have registered them.
procedure RemoveAssociations;
var
  Classes, Command, Ext: String;
  Exts: TArrayOfString;
  I: Integer;
begin
  Classes := '{#RegBase}\Classes\';
  if not RegQueryStringValue(HKCU, Classes + 'Tinta.MarkdownFile\shell\open\command', '', Command) then
    Exit;
  if Pos(Lowercase(ExpandConstant('{app}\tinta.exe')), Lowercase(Command)) = 0 then
    Exit;
  if RegGetValueNames(HKCU, '{#RegBase}\Tinta\Capabilities\FileAssociations', Exts) then
    for I := 0 to GetArrayLength(Exts) - 1 do begin
      Ext := Exts[I];
      RegDeleteValue(HKCU, Classes + Ext + '\OpenWithProgids', 'Tinta.MarkdownFile');
    end;
  RegDeleteKeyIncludingSubkeys(HKCU, Classes + 'Tinta.MarkdownFile');
  RegDeleteKeyIncludingSubkeys(HKCU, '{#RegBase}\Tinta\Capabilities');
  RegDeleteKeyIfEmpty(HKCU, '{#RegBase}\Tinta');
  RegDeleteValue(HKCU, '{#RegBase}\RegisteredApplications', 'Tinta');
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
    RemoveAssociations;
end;
