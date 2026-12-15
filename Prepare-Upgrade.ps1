# Builds 0.5.0 in a new source directory, preserving the original source and release identity.
# Does not install, sign, publish, restore, or touch the existing app's data directory.
[CmdletBinding()]
param([string]$PreviousSource=(Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'OpenMailTest-v0.4.0'),[string]$KeyDirectory=(Join-Path $HOME 'OpenMailTest-Release-Keys'))
$ErrorActionPreference='Stop'
Set-Location -LiteralPath $PSScriptRoot
$old=(Resolve-Path -LiteralPath $PreviousSource).Path
if ($old -eq $PSScriptRoot) { throw 'Extract the candidate into its own new folder, not over your existing source.' }
$oldPackage=Get-Content -LiteralPath (Join-Path $old 'package.json') -Raw | ConvertFrom-Json
$newPackage=Get-Content -LiteralPath 'package.json' -Raw | ConvertFrom-Json
if ($oldPackage.version -ne '0.4.0' -or $newPackage.version -ne '0.5.0' -or $oldPackage.build.appId -ne $newPackage.build.appId -or $oldPackage.productName -ne $newPackage.productName) { throw 'Unexpected application identity or source version. No changes made.' }
$oldConfig=Join-Path $old 'src\release-config.json'
$trust=Get-Content -LiteralPath $oldConfig -Raw | ConvertFrom-Json
if ($trust.repository -notmatch '^[A-Za-z0-9_.-]+/OpenMailTest$' -or $trust.publicKey -notmatch 'BEGIN PUBLIC KEY' -or $trust.channel -ne 'stable') { throw 'Original trusted release configuration is missing or invalid.' }
if (-not (Test-Path -LiteralPath (Join-Path $KeyDirectory 'private.pem') -PathType Leaf)) { throw 'Original signing identity must be recovered before upgrading. Never generate a replacement key for existing installations.' }
$newTrust=Get-Content -LiteralPath 'src\release-config.json' -Raw | ConvertFrom-Json
if ($newTrust.publicKey -and ($newTrust.publicKey -ne $trust.publicKey -or $newTrust.repository -ne $trust.repository)) { throw 'Candidate has a different release identity. Stopping.' }
# Copy only public trust config, never key material; confirm it matches the original key via init-release.
Copy-Item -LiteralPath $oldConfig -Destination 'src\release-config.json'
& node.exe scripts/init-release.cjs $trust.repository ([IO.Path]::GetFullPath($KeyDirectory))
if ($LASTEXITCODE -ne 0) { throw 'Existing release identity could not be verified. No installer built.' }
$oldLock=Join-Path $old 'package-lock.json'
if (-not (Test-Path -LiteralPath $oldLock -PathType Leaf)) { throw 'Previous audited lockfile missing; do not regenerate without reviewing dependency changes.' }
if (-not (Test-Path -LiteralPath 'package-lock.json')) { Copy-Item -LiteralPath $oldLock -Destination 'package-lock.json' }
& npm.cmd install --package-lock-only --ignore-scripts
if ($LASTEXITCODE -ne 0) { throw 'Could not refresh candidate lockfile.' }
& npm.cmd audit
if ($LASTEXITCODE -ne 0) { throw 'Dependency audit failed; do not bypass it.' }
& powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File (Join-Path $PSScriptRoot 'Prepare-Windows.ps1') -Repository $trust.repository -KeyDirectory $KeyDirectory
if ($LASTEXITCODE -ne 0) { throw 'Candidate preparation failed; existing installation untouched.' }
Write-Host 'Candidate only. Export a fresh workspace backup and close the installed app before manually installing the candidate. Do not uninstall the old app or publish yet.' -ForegroundColor Green
