# Explicit maintainer action. Publish only reviewed source, not an executable or signed release.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$Repository)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
if ($Repository -notmatch '^[A-Za-z0-9_.-]+/OpenMailTest$') { throw 'Use OWNER/OpenMailTest.' }
if (Test-Path -LiteralPath '.git') { throw 'Existing Git repository found. Review and push it manually; this bootstrap only handles fresh source.' }
if (-not (Get-Command git.exe -ErrorAction SilentlyContinue) -or -not (Get-Command gh.exe -ErrorAction SilentlyContinue)) { throw 'Git and authenticated GitHub CLI are required. Alternatively create the repository in GitHub and push reviewed source manually.' }
function Invoke-Checked([string]$Command, [string[]]$CommandArgs) {
    & $Command @CommandArgs
    if ($LASTEXITCODE -ne 0) { throw "$Command failed with exit code $LASTEXITCODE." }
}
$Owner = $Repository.Split('/')[0]
$Login = & gh.exe api user --jq '.login'
if ($LASTEXITCODE -ne 0 -or $Login -ine $Owner) { throw 'Authenticate GitHub CLI as the intended repository owner. Do not share tokens.' }
$Config = Get-Content -LiteralPath 'src/release-config.json' -Raw | ConvertFrom-Json
if ($Config.repository -ine $Repository -or -not $Config.publicKey -or $Config.publicKey -notmatch 'BEGIN PUBLIC KEY') { throw 'Configure the official release identity first using Prepare-Windows.ps1.' }
if (-not (Test-Path -LiteralPath 'package-lock.json')) { throw 'Generate and review the lockfile with Prepare-Windows.ps1 first.' }
Invoke-Checked 'npm.cmd' @('run','check')
Invoke-Checked 'npm.cmd' @('test')
Invoke-Checked 'npm.cmd' @('audit')
Invoke-Checked 'npm.cmd' @('run','test:native')
$Answer = Read-Host "Publish reviewed MIT-licensed source to PUBLIC GitHub repository $Repository? Type PUBLISH to proceed"
if ($Answer -cne 'PUBLISH') { throw 'Publication cancelled.' }
Invoke-Checked 'git.exe' @('init','-b','main')
# A curated path list prevents accidentally staging workspace files or the installer.
Invoke-Checked 'git.exe' @('add','--','.gitignore','.github','LICENSE','README.md','CONTRIBUTING.md','SECURITY.md','package.json','package-lock.json','Prepare-Windows.ps1','Prepare-Upgrade.ps1','Publish-Source.ps1','Prepare-Publication.ps1','CODE_OF_CONDUCT.md','CHANGELOG.md','src','ui','scripts','tests','examples','docs','build')
$Staged = & git.exe diff --cached --name-only
if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect staged files.' }
if ($Staged | Where-Object { $_ -match '(?i)(^|/)(node_modules|dist|backups|\.env[^/]*)(/|$)|\.(pem|key|pfx|sqlite[^/]*|db[^/]*|log|exe|zip)$|\.omt-backup\.json$' }) { throw 'Unexpected private/generated file in staged inventory. Review before publishing.' }
Invoke-Checked 'git.exe' @('diff','--cached','--check')
Write-Host 'Review staged filenames and confirm no personal data or secrets:'
$Staged | Write-Host
if ((Read-Host 'Type CONFIRM to publish this inventory') -cne 'CONFIRM') { throw 'Publication cancelled; files are staged locally only.' }
Invoke-Checked 'git.exe' @('commit','-m','Initial OpenMailTest open-source release candidate')
Invoke-Checked 'gh.exe' @('repo','create',$Repository,'--public','--source=.','--remote=origin','--push','--description','Local-first open-source email development and testing studio')
Write-Host "Source published at https://github.com/$Repository. No executable or official release has been published."
