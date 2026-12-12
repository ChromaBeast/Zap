#ifndef AppVersion
  #error AppVersion must be supplied by the release workflow
#endif
#ifndef BuildNumber
  #define BuildNumber "0"
#endif

[Setup]
AppId={{9327A5DD-0C3D-4D79-9815-610C768AF851}
AppName=Zap
AppVersion={#AppVersion}
AppVerName=Zap {#AppVersion}+{#BuildNumber}
AppPublisher=ChromaBeast
AppPublisherURL=https://github.com/ChromaBeast/Zap
AppUpdatesURL=https://github.com/ChromaBeast/Zap/releases
VersionInfoVersion={#AppVersion}.{#BuildNumber}
DefaultDirName={localappdata}\Programs\Zap
DefaultGroupName=Zap
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
DisableProgramGroupPage=yes
DisableDirPage=auto
UninstallDisplayIcon={app}\zap.exe
SetupIconFile=..\runner\resources\app_icon.ico
OutputDir=..\..\artifacts
OutputBaseFilename=Zap-windows-x64-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=no
RestartApplications=no

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Zap"; Filename: "{app}\zap.exe"
Name: "{autodesktop}\Zap"; Filename: "{app}\zap.exe"; Tasks: desktopicon

[Tasks]
Name: desktopicon; Description: "Create a desktop shortcut"; Flags: unchecked

[Run]
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall add rule name=""Zap"" dir=in action=allow program=""{app}\zap.exe"" enable=yes profile=private"; Flags: runhidden waituntilterminated; StatusMsg: "Configuring firewall..."
Filename: "{app}\zap.exe"; Description: "Open Zap"; Flags: nowait postinstall skipifsilent; Check: not IsUpdate
Filename: "{app}\zap.exe"; Flags: nowait; Check: IsUpdate

[UninstallRun]
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""Zap"" program=""{app}\zap.exe"""; Flags: runhidden; RunOnceId: "ZapFirewallRule"

[Code]
function OpenProcess(Access: LongWord; Inherit: Boolean; ProcessId: LongWord): THandle;
  external 'OpenProcess@kernel32.dll stdcall';
function WaitForSingleObject(Handle: THandle; Milliseconds: LongWord): LongWord;
  external 'WaitForSingleObject@kernel32.dll stdcall';
function CloseHandle(Handle: THandle): Boolean;
  external 'CloseHandle@kernel32.dll stdcall';

function IsUpdate: Boolean;
begin
  Result := ExpandConstant('{param:ZAPUPDATE|0}') = '1';
end;

function InitializeSetup: Boolean;
var
  ParentPid: Integer;
  Parent: THandle;
begin
  Result := True;
  if not IsUpdate then exit;
  ParentPid := StrToIntDef(ExpandConstant('{param:ZAPPID|0}'), 0);
  if ParentPid <= 0 then begin
    Result := False;
    exit;
  end;
  Parent := OpenProcess($00100000, False, ParentPid);
  if Parent = 0 then exit; // The app may already have exited.
  try
    Result := WaitForSingleObject(Parent, 60000) = 0;
    if not Result then Log('Zap did not exit within 60 seconds; update aborted.');
  finally
    CloseHandle(Parent);
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  if CheckForMutexes('Local\Zap-' + GetUserNameString) then
    Result := 'Close Zap from its system tray menu, then try again.';
end;

function InitializeUninstall: Boolean;
begin
  Result := not CheckForMutexes('Local\Zap-' + GetUserNameString);
  if not Result and not WizardSilent then
    MsgBox('Close Zap from its system tray menu before uninstalling.', mbInformation, MB_OK);
end;
