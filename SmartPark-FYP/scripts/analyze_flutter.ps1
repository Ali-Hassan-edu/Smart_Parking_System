$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
Set-Location (Join-Path $Root 'apps/smartpark')
flutter analyze
exit $LASTEXITCODE
