# Windows PowerShell 5.1 / PowerShell 7; no administrator rights, no GitHub login.
# Builds a candidate, not a published release. Does not install it or publish files.
[CmdletBinding()]
param(
    [string]$Repository = '',
    [string]$KeyDirectory = (Join-Path $HOME 'OpenMailTest-Release-Keys')
)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
if ($env:OS -ne 'Windows_NT' -or -not [Environment]::Is64BitOperatingSystem) { throw 'Windows x64 is required.' }
if (-not (Get-Command node.exe -ErrorAction SilentlyContinue) -or -not (Get-Command npm.cmd -ErrorAction SilentlyContinue)) { throw 'Install Node.js 24 LTS from https://nodejs.org/ and reopen PowerShell.' }
$NodeVersion = & node.exe -p process.versions.node
if ($LASTEXITCODE -ne 0) { throw 'Node version check failed.' }
$NodeArch = & node.exe -p process.arch
if ($LASTEXITCODE -ne 0) { throw 'Node architecture check failed.' }
$NodeTarget = '{0}:{1}' -f ($NodeVersion.Split('.')[0]), $NodeArch
if ($LASTEXITCODE -ne 0 -or $NodeTarget -ne '24:x64' -or [version]$NodeVersion -lt [version]'24.15.0') { throw "Expected Node.js 24.15.0 or later in the 24.x series, x64; found $NodeTarget." }
function Invoke-Npm {
    $Arguments = @($args)
    Write-Host "`n> npm $($Arguments -join ' ')" -ForegroundColor Cyan
    & npm.cmd @Arguments
    if ($LASTEXITCODE -ne 0) { throw "npm $($Arguments -join ' ') failed with exit $LASTEXITCODE. No release was published." }
}
Invoke-Npm run check
Invoke-Npm test
if (-not (Test-Path -LiteralPath 'package-lock.json')) { Invoke-Npm install --package-lock-only --ignore-scripts }
Invoke-Npm audit
Invoke-Npm ci
Invoke-Npm audit
Invoke-Npm run test:native
if ($Repository) {
    # Store the private signing key outside the source directory; only public configuration enters Git.
    & node.exe scripts/init-release.cjs $Repository ([IO.Path]::GetFullPath($KeyDirectory))
    if ($LASTEXITCODE -ne 0) { throw 'Release identity setup failed; no installer published.' }
    Invoke-Npm test
}
Invoke-Npm run dist:win
$Version = (Get-Content -LiteralPath 'package.json' -Raw | ConvertFrom-Json).version
$Installer = Join-Path $PSScriptRoot "dist\OpenMailTest-$Version-win-x64.exe"
if (-not (Test-Path -LiteralPath $Installer -PathType Leaf)) { throw 'Expected installer missing.' }
Write-Host "`nCandidate built: $Installer" -ForegroundColor Green
Get-FileHash -LiteralPath $Installer -Algorithm SHA256 | Format-List
Write-Host 'Next: install and verify the candidate on Windows; review the generated lockfile and audit results before committing. Do not publish or sign until release gates pass.'
