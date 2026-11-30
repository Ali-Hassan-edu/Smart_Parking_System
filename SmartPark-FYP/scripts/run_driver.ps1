param([string] $Device)
$ErrorActionPreference = 'Stop'
if (-not $Device) {
  Write-Host 'Pass -Device with an id from flutter devices. Example: .\scripts\run_driver.ps1 -Device emulator-5554'
  exit 1
}
$Root = Split-Path -Parent $PSScriptRoot
Set-Location (Join-Path $Root 'apps/smartpark')
flutter run -d $Device -t lib/main_dev.dart
