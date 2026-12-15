# Release and updater procedure

**Do not publish 0.5.0 until the release gates pass.** This archive contains a placeholder public configuration and no private keys. For an existing 0.4.0 maintainer installation, use `Prepare-Upgrade.ps1` to preserve the original public trust identity; never generate a replacement key. For a first official installer, establish the repository and release identity so installed users trust the correct key.

## One-time maintainer setup

1. Choose the official GitHub owner and repository name `OpenMailTest`; the repository need not exist until the first source push. After preparation and review, either create the public repository in GitHub and push reviewed source, or run the optional `Publish-Source.ps1 -Repository OWNER/OpenMailTest` with authenticated GitHub CLI. The script asks for explicit publication confirmation, stages curated source paths, and publishes source only. It refuses an existing local Git repository; review the inventory and diff before publishing. Enable private vulnerability reporting, protect main, require PR review and CI where your account supports it, and avoid secrets in PR builds.
2. On a trusted maintainer computer, initialize the release identity and build the review candidate with this one-time command, replacing the owner with your real GitHub owner:

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Prepare-Windows.ps1 -Repository 'YOUR-GITHUB-OWNER/OpenMailTest'
```

The script creates the Ed25519 private key in `$HOME\OpenMailTest-Release-Keys` (or an explicit `-KeyDirectory` outside the repository), embeds only the public key and repository, then builds. Existing keys are reused only if they match the configured trust identity. It refuses to rotate a missing key or switch repositories. Alternatively run `npm run release:init -- OWNER/OpenMailTest "$HOME/OpenMailTest-Release-Keys"` before building. Protect the private key with Windows account permissions, disk encryption and an independent offline backup; never upload it, paste it into chat, or put it in Git or CI. Key rotation requires a separately reviewed trust transition.

## Each release

- Review merged code. Bump `package.json` and lockfile versions together; use stable SemVer `X.Y.Z`.
- `npm ci`, `npm run check`, `npm test`, `npm audit`, browser test, `npm run test:native` and adversarial tests. Review third-party licenses and audit findings; do not ignore unresolved relevant advisories.
- Build on a trusted Windows x64 runner or local maintainer machine: `npm run dist:win`. Independently check generated installer, fresh install, shortcut, normal close, upgrade, uninstall/data preservation and backup/restore. Add trusted Windows code signing when available; manifest signing is not a substitute for Authenticode.
- Write `release-notes.txt` outside the source tree; sign final installer metadata locally. Never sign an artifact from an untrusted PR.

```powershell
$Version = (Get-Content package.json -Raw | ConvertFrom-Json).version
npm run release:sign -- "dist/OpenMailTest-$Version-win-x64.exe" "$HOME/OpenMailTest-Release-Keys/private.pem" "$HOME/release-notes.txt"
```

Upload exactly these three files together to a draft release tagged `vX.Y.Z`:

- `OpenMailTest-X.Y.Z-win-x64.exe`
- `update-manifest.json`
- `update-manifest.sig`

Check the tag/version and artifacts independently. Publish as a non-prerelease only after acceptance; mark it latest. Never overwrite published assets with different bytes. Test an installed older signed-config app checking, declining and then approving the update. It must verify metadata, reject tampered/wrong-key assets, preserve old workspace data, and remain usable after network interruption. GitHub `latest` only points to stable releases. Do not publish a higher version until a rollback/recovery plan is documented.

The provided CI workflow builds only review artifacts when manually dispatched and runs native and installed-app smoke tests on the disposable Windows runner. It does not publish or sign. Signed-release checking is implemented but live GitHub, installer launch and Windows security warning behavior remain unverified here.
