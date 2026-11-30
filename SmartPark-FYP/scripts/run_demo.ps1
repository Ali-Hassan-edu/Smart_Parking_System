$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
Set-Location (Join-Path $Root 'apps/smartpark')
flutter run -d chrome -t lib/main_demo.dart --dart-define=API_BASE_URL=http://localhost:5000
