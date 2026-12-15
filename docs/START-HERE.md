# Start here — Windows desktop handoff

This is OpenMailTest **0.5.0 source**, not a prebuilt installer. Windows x64, Node.js 24.15.0 or later in the 24.x series and internet for development dependency downloads are required. The installed core works offline. Do not use an Administrator terminal or disable Windows security.

## Windows contributor checks

For a first contribution, [fork the repository](https://github.com/Harshshah931/OpenMailTest/fork) and clone your fork with Git. Open a regular PowerShell terminal in the folder containing `package.json` and `package-lock.json`. Check the tools first.

```powershell
git --version
node --version
npm.cmd --version
```

The Node version must be at least `v24.15.0` and below `v25.0.0`. After installing or switching Node, reopen PowerShell and check again. Using `npm.cmd` selects the Windows command launcher without changing PowerShell's execution policy.

Run each command separately and stop at the first failure.

```powershell
npm.cmd ci --ignore-scripts
npm.cmd run check
npm.cmd test
```

The first command installs the locked dependencies without running install scripts. The syntax check should print `JavaScript syntax checks passed.` The core test summary should show zero failures. These checks use synthetic data and need no mailbox, paid service or release signing key.

For desktop development, run `npm.cmd ci` without `--ignore-scripts` to complete the Electron setup before `npm.cmd start`. The packaging and upgrade steps below are separate from the contributor checks.

If setup fails, [file a bug report](https://github.com/Harshshah931/OpenMailTest/issues/new?template=bug.yml). Include the app and Windows versions, the three tool versions above, the first failing command, what you expected and the relevant error text. Remove local usernames, paths and secrets. Use invented examples instead of real messages or workspace exports.

## Upgrade a maintainer's existing 0.4.0 installation

1. In the installed app, export a fresh workspace backup and keep it outside both source directories. Do not uninstall the app or delete its data, old source or release-signing key.
2. Extract this ZIP to the Desktop as `OpenMailTest-v0.5.0`, beside the previous `OpenMailTest-v0.4.0` source folder. Keep them separate.
3. Open a fresh PowerShell 5.1 terminal and run:

```powershell
$Project = Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'OpenMailTest-v0.5.0'
Set-Location -LiteralPath $Project -ErrorAction Stop
Unblock-File -LiteralPath '.\Prepare-Windows.ps1'
Unblock-File -LiteralPath '.\Prepare-Upgrade.ps1'
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Prepare-Upgrade.ps1
```

The helper verifies old/new app identity, copies only the public trust configuration, checks it against the existing private key without copying the key, reuses the existing audited dependency lockfile, refreshes it for the new version, audits, tests and builds the new candidate. The existing source and installed app remain unchanged. The private signing key is never included in the ZIP or copied to the new project. Do not recreate it. Stop if any gate fails; do not run forced audit fixes.

4. Send the build result, including SHA-256, for review. When approved, close the installed app and run `dist\OpenMailTest-0.5.0-win-x64.exe` as a per-user upgrade (same installation location). Do not uninstall the old application first. Verify all prior email projects, snapshots, reports, notes and preview preferences before doing anything destructive. Compare fresh exported backup records; then test all three modes. An unsigned publisher warning is possible; do not bypass security controls.
5. Do not publish or sign yet. Actual installed upgrade and live GitHub update verification are distinct remaining gates.

## Fresh source installation (no prior release identity)

Open a new terminal in the extracted folder, unblock `Prepare-Windows.ps1`, then run `powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Prepare-Windows.ps1`. This local build does not configure an official update source. For first official maintainer setup see RELEASING.md. Normal users should install a reviewed executable once a release is published, not Node or source files.

## Release-source handoff

For the maintainer-only release-source ZIP, extract as `OpenMailTest-v0.5.0-Release` beside the existing 0.5.0 source. Run `Prepare-Publication.ps1` from that folder. It preserves the original public trust configuration and audited lockfile, and builds a new candidate without installing or publishing it. See RELEASE-READINESS.md.
