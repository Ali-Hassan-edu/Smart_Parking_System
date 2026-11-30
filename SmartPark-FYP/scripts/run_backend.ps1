$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
Set-Location (Join-Path $Root 'backend')
if (-not (Test-Path 'node_modules')) {
  Write-Host 'backend/node_modules is missing. Run scripts/install_dependencies.ps1 first.'
  exit 1
}
npm start
