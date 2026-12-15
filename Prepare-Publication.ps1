# Fresh release-source staging folder; never touches installed application data.
[CmdletBinding()]
param([string]$PreviousSource=(Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'OpenMailTest-v0.5.0'))
$ErrorActionPreference='Stop'
Set-Location -LiteralPath $PSScriptRoot
$Old=(Resolve-Path -LiteralPath $PreviousSource).Path
if ($Old -eq $PSScriptRoot) { throw 'Use a separate release source folder.' }
$Repo='Harshshah931/OpenMailTest'
$KeyDir=Join-Path $HOME 'OpenMailTest-Release-Keys'
$OldConfig=Join-Path $Old 'src\release-config.json'
$Trust=Get-Content -LiteralPath $OldConfig -Raw | ConvertFrom-Json
if ($Trust.repository -cne $Repo -or $Trust.publicKey -notmatch 'BEGIN PUBLIC KEY' -or $Trust.channel -cne 'stable') { throw 'Original release identity missing or unexpected.' }
if (-not (Test-Path -LiteralPath (Join-Path $KeyDir 'private.pem') -PathType Leaf)) { throw 'Recover your original key. Do not create a new key.' }
$Existing=Get-Content -LiteralPath 'src/release-config.json' -Raw | ConvertFrom-Json
if ($Existing.publicKey -and ($Existing.publicKey -cne $Trust.publicKey -or $Existing.repository -cne $Repo)) { throw 'Different release identity found.' }
Copy-Item -LiteralPath $OldConfig -Destination 'src/release-config.json'
& node.exe scripts/init-release.cjs $Repo $KeyDir
if ($LASTEXITCODE -ne 0) { throw 'Signing identity verification failed.' }
$LockBefore=(Get-FileHash -LiteralPath 'package-lock.json' -Algorithm SHA256).Hash
Unblock-File -LiteralPath '.\Prepare-Windows.ps1'
& powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Prepare-Windows.ps1 -Repository $Repo -KeyDirectory $KeyDir
if ($LASTEXITCODE -ne 0) { throw 'Release build failed.' }
if ((Get-FileHash -LiteralPath 'package-lock.json' -Algorithm SHA256).Hash -ne $LockBefore) { throw 'Lockfile changed: review before publication.' }
Write-Host 'Release-source build complete. No public repo or release has been published. Review the build, then publish source separately.' -ForegroundColor Green
