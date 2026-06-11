$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$profileDir = Join-Path $projectRoot '.dart_tool\chrome_hot_reload_profile'

if (-not (Test-Path $profileDir)) {
  New-Item -ItemType Directory -Path $profileDir | Out-Null
}

Write-Host 'Starting Flutter on Chrome with an isolated debug profile...'
Write-Host 'Use "r" in this terminal for hot reload and "R" for hot restart.'

flutter run `
  -d chrome `
  --web-port 7357 `
  --web-browser-flag="--user-data-dir=$profileDir" `
  --web-browser-flag="--disable-extensions"
