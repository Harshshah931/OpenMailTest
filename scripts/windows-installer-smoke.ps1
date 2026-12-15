# Run ONLY on a disposable Windows GitHub-hosted runner with no existing OpenMailTest.
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_OS -ne 'Windows') { throw 'This installer smoke test is intended only for a disposable Windows CI runner.' }
Set-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
$Version = (Get-Content package.json -Raw | ConvertFrom-Json).version
$Installer = (Resolve-Path "dist\OpenMailTest-$Version-win-x64.exe").Path
$InstallDir = Join-Path $env:LOCALAPPDATA 'Programs\OpenMailTest'
$DataDir = Join-Path $env:APPDATA 'OpenMailTest'
if ((Test-Path $InstallDir) -or (Test-Path $DataDir) -or (Get-Process OpenMailTest -ErrorAction SilentlyContinue)) { throw 'Existing installation or data found; refusing to modify it.' }
$p = Start-Process -FilePath $Installer -ArgumentList '/S' -Wait -PassThru
if ($p.ExitCode -ne 0) { throw "Installer failed: $($p.ExitCode)" }
$App = Join-Path $InstallDir 'OpenMailTest.exe'
if (-not (Test-Path -LiteralPath $App)) { throw 'Installed executable not found.' }
$Desktop = [Environment]::GetFolderPath('DesktopDirectory')
$Programs = [Environment]::GetFolderPath('Programs')
if (-not (Test-Path (Join-Path $Desktop 'OpenMailTest.lnk'))) { throw 'Desktop shortcut missing.' }
if (-not (Test-Path (Join-Path $Programs 'OpenMailTest.lnk'))) { throw 'Start menu shortcut missing.' }
try {
    if (-not (Get-Process OpenMailTest -ErrorAction SilentlyContinue)) { Start-Process -FilePath $App | Out-Null }
    $window = $null
    for ($i=0; $i -lt 60; $i++) {
        $window = Get-Process OpenMailTest -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle -like '*OpenMailTest*' } | Select-Object -First 1
        if ($window -and (Test-Path (Join-Path $DataDir 'workspace.sqlite'))) { break }
        Start-Sleep -Milliseconds 500
    }
    if (-not $window -or -not (Test-Path (Join-Path $DataDir 'workspace.sqlite'))) { throw 'Packaged application did not open a window and workspace database.' }
    if (-not $window.CloseMainWindow()) { throw 'Could not request normal window close.' }
    if (-not $window.WaitForExit(20000)) { throw 'Packaged app failed normal close.' }
    Write-Host 'Installer smoke passed: installed executable, shortcuts, desktop window, workspace database and normal close.'
} finally {
    # CI-only cleanup of this disposable test process; installed files are discarded with the runner.
    Get-Process OpenMailTest -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
}
