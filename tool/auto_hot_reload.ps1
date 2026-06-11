param(
  [string]$Device = 'chrome'
)

$ErrorActionPreference = 'Stop'

function New-FlutterProcess {
  param(
    [string]$ProjectRoot,
    [string]$TargetDevice
  )

  $flutterArgs = New-Object System.Collections.Generic.List[string]
  $flutterArgs.Add('run')
  $flutterArgs.Add('-d')
  $flutterArgs.Add($TargetDevice)

  if ($TargetDevice -eq 'chrome') {
    $profileDir = Join-Path $ProjectRoot '.dart_tool\chrome_hot_reload_profile'
    if (-not (Test-Path $profileDir)) {
      New-Item -ItemType Directory -Path $profileDir | Out-Null
    }

    $flutterArgs.Add('--web-port')
    $flutterArgs.Add('7357')
    $flutterArgs.Add("--web-browser-flag=--user-data-dir=$profileDir")
    $flutterArgs.Add('--web-browser-flag=--disable-extensions')
  }

  $flutterCommand = Get-Command flutter -ErrorAction SilentlyContinue
  if (-not $flutterCommand) {
    $flutterCommand = Get-Command flutter.bat -ErrorAction SilentlyContinue
  }

  if (-not $flutterCommand) {
    throw "Flutter command not found in PATH. Run 'flutter --version' in this terminal first, or add Flutter to PATH."
  }

  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = $flutterCommand.Source
  $psi.WorkingDirectory = $ProjectRoot
  $psi.UseShellExecute = $false
  $psi.RedirectStandardInput = $true
  $psi.RedirectStandardOutput = $true
  $psi.RedirectStandardError = $true
  $psi.CreateNoWindow = $false
  $escapedArgs = $flutterArgs | ForEach-Object {
    if ($_ -match '\s') {
      '"' + ($_ -replace '"', '\"') + '"'
    }
    else {
      $_
    }
  }
  $psi.Arguments = ($escapedArgs -join ' ')

  $process = New-Object System.Diagnostics.Process
  $process.StartInfo = $psi
  $process.EnableRaisingEvents = $true

  $null = Register-ObjectEvent -InputObject $process -EventName OutputDataReceived -Action {
    if ($EventArgs.Data) {
      Write-Host $EventArgs.Data
    }
  }

  $null = Register-ObjectEvent -InputObject $process -EventName ErrorDataReceived -Action {
    if ($EventArgs.Data) {
      Write-Host $EventArgs.Data -ForegroundColor Red
    }
  }

  [void]$process.Start()
  $process.BeginOutputReadLine()
  $process.BeginErrorReadLine()

  return $process
}

function Get-ReloadAction {
  param(
    [string]$ChangedPath
  )

  $extension = [System.IO.Path]::GetExtension($ChangedPath).ToLowerInvariant()
  $fileName = [System.IO.Path]::GetFileName($ChangedPath).ToLowerInvariant()

  if ($fileName -eq 'pubspec.yaml' -or $fileName -eq 'pubspec.yml') {
    return 'R'
  }

  switch ($extension) {
    '.dart' { return 'r' }
    '.yaml' { return 'R' }
    '.yml' { return 'R' }
    '.arb' { return 'R' }
    '.json' { return 'R' }
    default { return $null }
  }
}

function Get-WatchedFilesSnapshot {
  param(
    [string]$ProjectRoot
  )

  $snapshot = @{}

  $roots = @(
    (Join-Path $ProjectRoot 'lib'),
    (Join-Path $ProjectRoot 'test'),
    (Join-Path $ProjectRoot 'assets')
  ) | Where-Object { Test-Path $_ }

  foreach ($root in $roots) {
    Get-ChildItem -Path $root -File -Recurse | ForEach-Object {
      $snapshot[$_.FullName] = $_.LastWriteTimeUtc.Ticks
    }
  }

  $pubspecPath = Join-Path $ProjectRoot 'pubspec.yaml'
  if (Test-Path $pubspecPath) {
    $snapshot[$pubspecPath] = (Get-Item $pubspecPath).LastWriteTimeUtc.Ticks
  }

  return $snapshot
}

$projectRoot = Split-Path -Parent $PSScriptRoot
$pendingCommand = $null
$lastEventAt = $null
$debounceMilliseconds = 900
$snapshot = Get-WatchedFilesSnapshot -ProjectRoot $projectRoot

Write-Host "Starting Flutter with automatic hot reload on save for device '$Device'..." -ForegroundColor Cyan
Write-Host 'Dart changes trigger hot reload. Config changes trigger hot restart.' -ForegroundColor DarkGray
Write-Host 'Press Ctrl+C to stop.' -ForegroundColor DarkGray

$flutterProcess = New-FlutterProcess -ProjectRoot $projectRoot -TargetDevice $Device

try {
  while (-not $flutterProcess.HasExited) {
    $newSnapshot = Get-WatchedFilesSnapshot -ProjectRoot $projectRoot
    $changedPaths = New-Object System.Collections.Generic.List[string]

    foreach ($path in $newSnapshot.Keys) {
      if (-not $snapshot.ContainsKey($path) -or $snapshot[$path] -ne $newSnapshot[$path]) {
        [void]$changedPaths.Add($path)
      }
    }

    foreach ($path in $snapshot.Keys) {
      if (-not $newSnapshot.ContainsKey($path)) {
        [void]$changedPaths.Add($path)
      }
    }

    if ($changedPaths.Count -gt 0) {
      $dominantAction = $null
      foreach ($changedPath in $changedPaths) {
        $action = Get-ReloadAction -ChangedPath $changedPath
        if ($action -eq 'R') {
          $dominantAction = 'R'
          break
        }
        if ($action -eq 'r' -and -not $dominantAction) {
          $dominantAction = 'r'
        }
      }

      if ($dominantAction) {
        if ($pendingCommand -ne 'R') {
          $pendingCommand = $dominantAction
        }
        $lastEventAt = Get-Date
        $changedSummary = ($changedPaths | ForEach-Object { [System.IO.Path]::GetFileName($_) } | Select-Object -Unique) -join ', '
        Write-Host "Change detected: $changedSummary -> queued '$pendingCommand'" -ForegroundColor Yellow
      }

      $snapshot = $newSnapshot
    }

    if ($pendingCommand -and $lastEventAt) {
      $elapsed = ((Get-Date) - $lastEventAt).TotalMilliseconds
      if ($elapsed -ge $debounceMilliseconds) {
        Write-Host "Sending '$pendingCommand' to Flutter..." -ForegroundColor Green
        $flutterProcess.StandardInput.WriteLine($pendingCommand)
        $flutterProcess.StandardInput.Flush()
        $pendingCommand = $null
        $lastEventAt = $null
      }
    }

    Start-Sleep -Milliseconds 200
  }
}
finally {
  if (-not $flutterProcess.HasExited) {
    $flutterProcess.Kill()
  }
}
