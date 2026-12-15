# Release readiness — 0.5.0

Evidence: maintainer's Windows 0.5.0 transcript reported 55/55 tests, clean npm audit (205 packages including project), successful native two-launch smoke and NSIS build. Maintainer reported completing manual acceptance after upgrade. Local fresh extraction reran 55 core tests and offline-document Chromium integration successfully. This package changes metadata, docs and publication tooling only, not application runtime modules. Exact dependency resolutions from the maintainer lockfile are retained.

## Audit scope

Reviewed the Electron main/preload IPC boundary, custom protocol allowlist, update manifest validation and installer integrity, loopback AI endpoint, SQLite recovery policy and preview isolation tests. These are focused checks, not independent penetration testing. Browser tests cover compact layouts, emulated touch, reduced motion, and keyboard controls, not physical touch or screen reader conformance. The synthetic 251-project storage workload is not enterprise performance certification. A full accessibility and security assessment remains open. See DEPENDENCIES.md for declared licenses; binary notices must be checked before distribution.

## Gates

- [x] Core regression and offline browser tests.
- [x] Previous Windows build, audit and maintainer acceptance.
- [x] Correct Node engine metadata and include audited lockfile.
- [ ] Restore the original public update identity locally (never copy the private key into Git).
- [ ] Run a fresh Windows build with the release source; compare package integrity and verify final installer, including fresh install and uninstall/data retention in a disposable environment.
- [ ] Review staged public source and screenshots; publish source and confirm CI.
- [ ] Review distributed notices and sign the final installer manifest on the trusted maintainer machine.
- [ ] Test live signed update from an older install in an isolated Windows account or VM using synthetic data; check preservation and failure recovery. Do not downgrade the maintainer's current workspace.
- [ ] Mark the stable public release only after acceptance. Until then, source can be publicly available as an early release candidate; do not advertise production/enterprise readiness.

No repo, release, manifest or installer is created by this ZIP. The signing key must remain outside the source tree. The Windows executable is not Authenticode signed; disclose this. Keep old builds and workspace backups.
