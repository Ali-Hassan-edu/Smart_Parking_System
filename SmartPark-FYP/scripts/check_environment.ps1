$ErrorActionPreference = 'Stop'
$tools = @(
  @{ Name = 'flutter'; Args = @('--version') },
  @{ Name = 'dart'; Args = @('--version') },
  @{ Name = 'node'; Args = @('--version') },
  @{ Name = 'npm'; Args = @('--version') },
  @{ Name = 'git'; Args = @('--version') }
)
$failed = $false
foreach ($tool in $tools) {
  $command = Get-Command $tool.Name -ErrorAction SilentlyContinue
  if (-not $command) {
    Write-Host "MISSING: $($tool.Name)"
    $failed = $true
    continue
  }
  Write-Host "FOUND: $($command.Source)"
  & $tool.Name @($tool.Args)
  if ($LASTEXITCODE -ne 0) { $failed = $true }
}
if ($failed) { exit 1 }
