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
function Test-InstalledLaunchAndClose {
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

}
function Assert-NoAppProcess {
    for ($i=0; $i -lt 40; $i++) {
        if (-not (Get-Process OpenMailTest -ErrorAction SilentlyContinue)) { return }
        Start-Sleep -Milliseconds 500
    }
    throw 'Application processes still running after normal close.'
}
try {
    Test-InstalledLaunchAndClose
    Assert-NoAppProcess
    Write-Host 'Fresh installation, shortcuts and normal close passed.'
    foreach ($name in @('LICENSE.electron.txt','LICENSES.chromium.html')) {
        $built = Join-Path (Join-Path (Get-Location).Path 'dist\win-unpacked') $name
        $installed = Join-Path $InstallDir $name
        if (-not (Test-Path -LiteralPath $built -PathType Leaf) -or -not (Test-Path -LiteralPath $installed -PathType Leaf)) { throw "Missing distributed notice: $name" }
        if ((Get-Item -LiteralPath $installed).Length -eq 0 -or (Get-FileHash -LiteralPath $built).Hash -cne (Get-FileHash -LiteralPath $installed).Hash) { throw "Notice mismatch: $name" }
    }
    Write-Host 'Installed Electron and Chromium notice files match packaged notices.'
    # Seed synthetic data only after the installed process has exited.
    $env:OMT_CI_DB = Join-Path $DataDir 'workspace.sqlite'
    $seed = @'
const {Store}=require('./src/store.cjs');
const assert=require('node:assert/strict');
const s=new Store(process.env.OMT_CI_DB);
try {
  assert.equal(s.list().length,0);
  const p=s.create('CI retention fixture','<h1>Synthetic retention fixture</h1>');
  s.message(p.id,'note','Synthetic note');
  s.revision(p.id,'Synthetic revision');
  s.setting('theme','light');
} finally {s.close();}
'@
    node.exe -e $seed
    if ($LASTEXITCODE -ne 0) { throw 'Synthetic workspace seed failed.' }
    $dbHash = (Get-FileHash -LiteralPath $env:OMT_CI_DB).Hash
    $uninstallers = @(Get-ChildItem -LiteralPath $InstallDir -Filter 'Uninstall*.exe' -File)
    if ($uninstallers.Count -ne 1) { throw 'Expected exactly one uninstaller.' }
    $u = Start-Process -FilePath $uninstallers[0].FullName -ArgumentList '/S' -Wait -PassThru
    if ($u.ExitCode -ne 0) { throw "Uninstaller failed: $($u.ExitCode)" }
    if (Test-Path -LiteralPath $App) { throw 'Application executable remained after uninstall.' }
    if (-not (Test-Path -LiteralPath $env:OMT_CI_DB -PathType Leaf) -or (Get-FileHash -LiteralPath $env:OMT_CI_DB).Hash -cne $dbHash) { throw 'Uninstall changed or deleted the workspace database.' }
    Write-Host 'Uninstall retained the exact synthetic workspace database.'
    $p = Start-Process -FilePath $Installer -ArgumentList '/S' -Wait -PassThru
    if ($p.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $App)) { throw 'Reinstallation failed.' }
    Test-InstalledLaunchAndClose
    Assert-NoAppProcess
    $verify = @'
const {Store}=require('./src/store.cjs');
const assert=require('node:assert/strict');
const s=new Store(process.env.OMT_CI_DB);
try {
  const rows=s.list();assert.equal(rows.length,1);
  const p=s.get(rows[0].id);
  assert.equal(p.title,'CI retention fixture');
  assert.equal(p.html,'<h1>Synthetic retention fixture</h1>');
  assert.ok(p.messages.some(m=>m.body==='Synthetic note'));
  assert.ok(p.revisions.some(r=>r.label==='Synthetic revision'));
  assert.equal(s.settings().theme,'light');
} finally {s.close();}
'@
    node.exe -e $verify
    if ($LASTEXITCODE -ne 0) { throw 'Reinstalled workspace verification failed.' }
    Write-Host 'Installer smoke passed: fresh install, notices, normal close, uninstall, reinstall and synthetic data retention.'
} finally {
    # CI-only cleanup of this disposable test process; installed files are discarded with the runner.
    Get-Process OpenMailTest -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
}
