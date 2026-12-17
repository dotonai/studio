# Dot on AI Studio - installer for Windows 10 and 11.
# Installs the app into %LOCALAPPDATA%\Programs\Dot on AI Studio. Asks for no admin rights.
# The app then sets up everything else itself on first launch (Node.js, the video engine, your Claude sign-in).
#
#   irm https://raw.githubusercontent.com/dotonai/studio/main/install.ps1 | iex
#   To remove: & ([scriptblock]::Create((irm https://raw.githubusercontent.com/dotonai/studio/main/install.ps1))) -Remove

param([switch]$Remove, [switch]$Status)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest is many times faster without its progress bar
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Repo    = 'dotonai/studio'
$Release = if ($env:DOTONAI_RELEASE_URL) { $env:DOTONAI_RELEASE_URL } else { "https://github.com/$Repo/releases/latest/download" }
$Apps    = if ($env:DOTONAI_APPS_DIR) { $env:DOTONAI_APPS_DIR } else { Join-Path $env:LOCALAPPDATA 'Programs' }
$AppDir  = Join-Path $Apps 'Dot on AI Studio'
$Exe     = Join-Path $AppDir 'Dot on AI Studio.exe'
$Studio  = Join-Path $env:USERPROFILE 'Dot on AI Studio'
$Data    = Join-Path $env:APPDATA 'Dot on AI Studio'
$StartMenu = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Dot on AI Studio.lnk'
$Desktop   = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Dot on AI Studio.lnk'

function Say($t)  { Write-Host $t -ForegroundColor White }
function Ok($t)   { Write-Host "  + $t" -ForegroundColor Green }
function Fail($t) {
  Write-Host "  x $t" -ForegroundColor Red
  Write-Host ''; Write-Host 'Paste this into Claude Code for help:'; Write-Host "  Fix Dot on AI Studio for me: https://github.com/$Repo"
  throw 'Dot on AI Studio could not be installed.'
}
function Fetch($name, $to) {
  if ($Release -like 'file://*') { Copy-Item (Join-Path ($Release -replace '^file://', '') $name) $to }
  else { Invoke-WebRequest -UseBasicParsing -Uri "$Release/$name" -OutFile $to -TimeoutSec 600 }
}
# the installer notes the version it put in place; the exe's own version field is only a fallback
function VersionOf($exe) { $f = Join-Path (Split-Path $exe) 'dotonai-version.txt'; if (Test-Path $f) { (Get-Content $f -Raw).Trim() } elseif (Test-Path $exe) { (Get-Item $exe).VersionInfo.ProductVersion } else { 'none' } }
# quit only the copy this script replaces
function QuitApp { Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path.StartsWith($AppDir, [StringComparison]::OrdinalIgnoreCase) } | ForEach-Object { $_.CloseMainWindow() | Out-Null; Start-Sleep 2; if (-not $_.HasExited) { $_.Kill() } } }
function Shortcut($lnk) {
  $s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
  $s.TargetPath = $Exe; $s.WorkingDirectory = $AppDir; $s.IconLocation = "$Exe,0"; $s.Description = 'Dot on AI Studio'; $s.Save()
}

if ($Status) {
  Say 'Dot on AI Studio - status'
  Write-Host "  App:        $(if (Test-Path $Exe) { "$(VersionOf $Exe) in $Apps" } else { 'not installed' })"
  Write-Host "  Windows:    $([Environment]::OSVersion.Version) ($env:PROCESSOR_ARCHITECTURE)"
  Write-Host "  Videos:     $(if (Test-Path "$Studio\Videos") { (Get-ChildItem "$Studio\Videos" -Directory).Count } else { 0 }) in $Studio\Videos"
  Write-Host "  Engine:     $(if (Test-Path "$Studio\.engine\.installed.json") { 'ready' } else { 'not set up yet' })"
  return
}

if ($Remove) {
  Say 'Removing Dot on AI Studio'
  QuitApp
  foreach ($p in @($AppDir, $StartMenu, $Desktop, (Join-Path $Studio '.engine'), $Data)) { if (Test-Path $p) { Remove-Item -Recurse -Force $p } }
  Ok 'App, shortcuts, video engine and app settings removed'
  Ok "Your videos are still in $Studio\Videos. Delete that folder yourself if you want them gone."
  return
}

Say 'Dot on AI Studio - install'
$build = [Environment]::OSVersion.Version
if ($build.Major -lt 10 -or ($build.Major -eq 10 -and $build.Build -lt 17763)) { Fail "Windows 10 (version 1809) or newer is needed. This PC has $build." }
$arch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
if ($arch -eq 'AMD64') { Ok 'Windows PC (64-bit)' }
elseif ($arch -eq 'ARM64') { Ok 'Windows on ARM (the app runs through Windows emulation)' }
else { Fail "This PC has a 32-bit Windows ($arch). Dot on AI Studio needs 64-bit Windows." }
$free = [math]::Floor((Get-PSDrive ($env:USERPROFILE.Substring(0, 1))).Free / 1GB)
if ($free -lt 3) { Fail "Only $free GB free. The studio needs about 3 GB." }
Ok "Windows $($build.Major) (build $($build.Build)), $free GB free"

$tmp = Join-Path ([IO.Path]::GetTempPath()) ('dotonai-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
  try { Fetch 'manifest.json' "$tmp\manifest.json" } catch { Fail 'Could not reach the download page. Check your internet connection.' }
  $m = Get-Content "$tmp\manifest.json" -Raw | ConvertFrom-Json
  $pkg = $m.packages | Where-Object { $_.platform -eq 'win32' -and $_.arch -eq 'x64' } | Select-Object -First 1
  if (-not $pkg) { Fail 'There is no download for Windows yet.' }
  $have = VersionOf $Exe
  if ($have -eq $m.version) { Ok "Dot on AI Studio $($m.version) is already installed" }
  else {
    Write-Host "  Downloading Dot on AI Studio $($m.version) ..."
    try { Fetch $pkg.name "$tmp\app.zip" } catch { Fail 'Download failed. Check your internet connection and try again.' }
    if ((Get-FileHash "$tmp\app.zip" -Algorithm SHA256).Hash.ToLower() -ne $pkg.sha256) { Fail 'The download did not match its checksum. Try again.' }
    Ok 'Download checked (SHA-256)'
    try { Expand-Archive "$tmp\app.zip" "$tmp\x" -Force } catch { Fail 'Could not unpack the download.' }
    QuitApp
    New-Item -ItemType Directory -Force -Path $Apps | Out-Null
    if (Test-Path "$AppDir.old") { Remove-Item -Recurse -Force "$AppDir.old" }
    if (Test-Path $AppDir) { Rename-Item $AppDir 'Dot on AI Studio.old' }
    try { Move-Item "$tmp\x\Dot on AI Studio" $AppDir }
    catch { if (Test-Path "$AppDir.old") { Rename-Item "$AppDir.old" 'Dot on AI Studio' }; Fail "Could not copy the app into $Apps." }
    if (Test-Path "$AppDir.old") { Remove-Item -Recurse -Force "$AppDir.old" }
    Set-Content -Path (Join-Path $AppDir 'dotonai-version.txt') -Value $m.version -Encoding ascii
    Ok "Installed Dot on AI Studio $($m.version) in $Apps"
  }
  Shortcut $StartMenu; Shortcut $Desktop
  Ok 'Shortcuts in the Start menu and on the desktop'
} finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }

if (-not $env:DOTONAI_NO_OPEN) { Start-Process $Exe }
Write-Host ''
if (-not $env:DOTONAI_NO_OPEN) { Say 'Done. Dot on AI Studio is open.' } else { Say 'Done. Dot on AI Studio is installed.' }
Write-Host '  It finishes the setup itself in about three minutes. Next lesson: First launch.'
