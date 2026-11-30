$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'check_environment.ps1')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& (Join-Path $PSScriptRoot 'install_dependencies.ps1')
exit $LASTEXITCODE
