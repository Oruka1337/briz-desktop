; Бриз для Windows: установщик одним файлом (Inno Setup 6).
; Собирает scripts\briz-build.ps1 после публикации программы в папку Briz:
;   ISCC.exe /DAppVersion=1.0.1 /DSourceDir=<папка Briz> /DOutputDir=<куда> scripts\briz-setup.iss
; Ставит без прав администратора в %LOCALAPPDATA%\Programs\Briz — туда же пишет программа
; обновления (AmazTool) и настройки (guiConfigs).

#ifndef AppVersion
  #define AppVersion "1.0.1"
#endif
#ifndef SourceDir
  #define SourceDir "D:\briz\win-release\Briz"
#endif
#ifndef OutputDir
  #define OutputDir "D:\briz\win-release"
#endif

[Setup]
AppId={{B0ED71B9-0D62-4D65-8E25-1CB42ECF5474}
AppName=Бриз
AppVersion={#AppVersion}
AppVerName=Бриз {#AppVersion}
AppPublisher=Бриз
AppPublisherURL=https://brizvpn.ru
AppSupportURL=https://t.me/BrizVPNrobot
AppUpdatesURL=https://brizvpn.ru/download/#windows
; сведения о файле установщика (Свойства → Подробно): антивирусы хуже относятся к файлам без них
VersionInfoVersion={#AppVersion}
VersionInfoProductVersion={#AppVersion}
VersionInfoProductName=Бриз
VersionInfoCompany=Бриз
VersionInfoDescription=Установка Бриз — VPN-клиент для Windows
VersionInfoCopyright=© Бриз; основано на v2rayN © 2dust, GPL-3.0
DefaultDirName={localappdata}\Programs\Briz
DefaultGroupName=Бриз
DisableProgramGroupPage=yes
DisableDirPage=yes
DisableReadyPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputDir={#OutputDir}
OutputBaseFilename=Briz-{#AppVersion}-setup
SetupIconFile=..\v2rayN\v2rayN\Resources\briz.ico
UninstallDisplayIcon={app}\Briz.exe
UninstallDisplayName=Бриз
Compression=lzma2/ultra64
SolidCompression=yes
LZMAUseSeparateProcess=yes
WizardStyle=modern
CloseApplications=force
RestartApplications=no

[Languages]
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"

[Tasks]
Name: "desktopicon"; Description: "Ярлык на рабочем столе"; GroupDescription: "Ярлыки:"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs; Excludes: "guiConfigs\*,guiLogs\*,guiTemps\*,binConfigs\*"

[Icons]
Name: "{autoprograms}\Бриз"; Filename: "{app}\Briz.exe"
Name: "{autodesktop}\Бриз"; Filename: "{app}\Briz.exe"; Tasks: desktopicon

[Registry]
; ссылки briz://install-sub?url=... из бота и личного кабинета (программа потом обновляет путь сама)
Root: HKCU; Subkey: "Software\Classes\briz"; ValueType: string; ValueName: ""; ValueData: "URL:Briz"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\briz"; ValueType: string; ValueName: "URL Protocol"; ValueData: ""
Root: HKCU; Subkey: "Software\Classes\briz\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: """{app}\Briz.exe"",0"
Root: HKCU; Subkey: "Software\Classes\briz\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\Briz.exe"" ""%1"""

[Run]
Filename: "{app}\Briz.exe"; Description: "Запустить Бриз"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; настройки, подписка и журналы — программа создаёт их сама, установщик о них не знает
Type: filesandordirs; Name: "{app}\guiConfigs"
Type: filesandordirs; Name: "{app}\guiLogs"
Type: filesandordirs; Name: "{app}\guiTemps"
Type: filesandordirs; Name: "{app}\binConfigs"

[Code]
const
  InetKey = 'Software\Microsoft\Windows\CurrentVersion\Internet Settings';

// Закрыть Бриз и его ядра (xray, sing-box), запущенные из папки программы
procedure StopBriz();
var
  Code: Integer;
begin
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM Briz.exe', '', SW_HIDE, ewWaitUntilTerminated, Code);
  Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
    '-NoProfile -Command "Get-Process xray,sing-box -ErrorAction SilentlyContinue | Where-Object { $_.Path -like ''' +
    ExpandConstant('{app}') + '\*'' } | Stop-Process -Force"', '', SW_HIDE, ewWaitUntilTerminated, Code);
end;

// Бриз закрыли принудительно — системный прокси Windows мог остаться указывать на него; выключаем, чтобы не пропал интернет
procedure ClearBrizProxy();
var
  Server: String;
begin
  if RegQueryStringValue(HKCU, InetKey, 'ProxyServer', Server) and (Pos('127.0.0.1:10808', Server) > 0) then
    RegWriteDWordValue(HKCU, InetKey, 'ProxyEnable', 0);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  StopBriz();
  ClearBrizProxy();
  Result := '';
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
  begin
    StopBriz();
    ClearBrizProxy();
  end;
end;
