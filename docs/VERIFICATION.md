# Verification report — 2026-12-14

## Actually run in this handoff

- Node 22.16.0 / npm 10.9.2, Linux: `npm run check` passed.
- `npm test`: 23 tests passed, zero failures. SQLite persistence, revision restoration, backup/restore, saved views, full native SQLite snapshot, SQL parameter binding, input validation, source hashes, operator evidence, signature validation, tampering and downgrade rejection.
- Chromium 144.0.7559.96 + Python Playwright: offline-document integration test passed. It exercised the generated interface and actual Node SQLite store via a test bridge, not the native Electron shell. It checked source CSS, isolated passive preview, stripped script/link/remote image, viewport width, Outlook approximation, dark mode, report save, assistant, revisions, reopening and project search. Synthetic screenshot in `docs/workspace.png`.
- Normal loopback browser navigation was blocked by the managed browser policy (`ERR_BLOCKED_BY_ADMINISTRATOR`). The offline document test uses no browser network navigation and is not evidence that the full loopback harness works under that policy.

## Not verified / release blockers

- npm registry DNS unavailable (`EAI_AGAIN`): Electron and builder were not installed, no lockfile generated, no dependency audit performed, and no actual Windows installer compiled.
- Electron 45.7.0 and electron-builder 26.18.0 were selected from stable public package/release listings at preparation time. Recheck security advisories and stable patch releases before packaging; no claim of zero vulnerabilities.
- Native Electron protocol/IPC, close handshake, download dialogs, user-data location, native restore dialogs, shortcut and NSIS installation/upgrade/uninstall are implemented/configured but untested on a Windows machine.
- No maintainer repository, release key or official GitHub release is configured. No live updater download or execution tested. Signature validation tests use temporary synthetic key pairs only.
- Optional Ollama integration is implemented but not tested against a real model. Native email client testing is operator-assisted only; no real Gmail/Outlook/Apple Mail rendering verified. Other OS packages and beta channel not included.
- Browser profiles and accessibility/compatibility rule coverage are intentionally limited; not an exhaustive compatibility dataset or full WCAG suite. No native client automation, full MIME import, remote image fetching, delivery testing, cryptographic proof of actual-client evidence, or app data encryption.

## Windows acceptance checklist

- [ ] Generate lockfile, review full dependency tree/license/advisories, commit lockfile; clean `npm ci` succeeds.
- [ ] `npm run check`, `npm test`, ordinary browser integration test pass.
- [ ] Start native app; confirm UI, sandbox/CSP, zero renderer network traffic from adversarial emails, export/import, local images, all tools, native close flush, restart persistence and no arbitrary IPC.
- [ ] Create large workspace and verify backup safety, native restore cancel/confirm, data retention and failure recovery. Try offline, damaged and oversized inputs.
- [ ] Verify manual EML export on permitted native installed client, record limitations, do not use personal mailbox data.
- [ ] Build NSIS installer; verify shortcut, no admin requirement, launch, normal uninstall with retained data, clean upgrade, no destructive migration.
- [ ] Establish official repository and signed release identity. Test signed update from prior packaged version; verify bad signature, bad checksum, interrupted network, stale version, user cancellation and data preservation.
- [ ] Test optional installed local-only Ollama model; prove requests are local for the chosen service configuration.
- [ ] Review project license, privacy statement, contributor docs, and publishing inventory; no private data or credentials in source or release assets.

This report distinguishes completed checks from gates. The user receives source, not a verified executable or production release.

## 0.1.1 follow-up verification (2026-12-14)

- Re-ran the full syntax check and 34 dependency-free Node tests: all passed (23 original tests plus 8 installer-download tests and 3 release-identity tests). Node 22.16.0 in the preparation environment. See `core-test-output.txt`.
- Re-ran the offline Chromium document integration suite: passed, using synthetic data.
- Confirmed Electron 45.7.0 and electron-builder 26.18.0 are published stable package versions; no full dependency audit was possible. npm registry DNS still returned `EAI_AGAIN`.
- Fixed native iframe navigation handler to use current Electron event fields, serialized update checks/installation, hardened downloaded file creation and added explicit validation of download integrity and redirects.
- Added Windows one-command preparation, synthetic key-identity initialization tests, a native two-launch smoke harness, disposable CI installer smoke harness and optional source publication bootstrap. These Windows/Electron paths remain **unexecuted** here, including the PowerShell script itself.
- GitHub connector returned 404 for the intended repository and does not expose repository creation or release publishing. No repository, tag, real signing key, installer, lockfile, audit result or official release was created.
- Real native-client fidelity and actual installed-app upgrade/cancellation/history preservation still require acceptance testing; preview modes remain heuristic.

## 0.1.2 interface review

- Extracted the supplied 0.1.1 archive and independently reran its 34 core tests and JavaScript syntax checks. Both passed.
- Refined the desktop workspace and compact layouts. The preview now fits its panel by scaling the display while keeping the iframe's actual CSS width; actual-size mode permits scrolling. Added line wrapping, severity filtering, accessible toggle labels, a save status announcement and Ctrl+S. No storage schema change.
- Re-ran all 34 Node tests and syntax checks on 0.1.2; all passed. See `core-test-output.txt`.
- Offline Chromium integration passed, including the prior workflows and assertions for preview fit at 1000px window width, exact 640px viewport, no horizontal overflow in fit mode, actual size, wrap toggling, 390px compact layout, severity filtering, app theme switching and keyboard save. See `browser-test-output.txt` and the synthetic screenshot in `workspace.png`. Compact layout is a browser stress check, not an Android app or supported desktop window minimum.
- npm ping again failed with `EAI_AGAIN`; no lockfile, dependency audit or Electron installation was possible. Normal localhost browser navigation was retried and again blocked (`ERR_BLOCKED_BY_ADMINISTRATOR`). No Windows runtime, installer, live upgrade, actual email client or real Ollama verification was performed. Existing Windows acceptance and publication gates remain mandatory.

## 2026-12-15 — final source handoff recheck

- Fresh extraction of the previous 0.1.2 archive passed ZIP integrity checks.
- Node 22.16.0 / npm 10.9.2 on Linux: syntax checks and all 34 core tests passed again, with zero failures. See refreshed `core-test-output.txt`.
- Offline Chromium document integration suite passed again with the actual disposable SQLite store; refreshed `browser-test-output.txt` and synthetic `workspace.png`. Desktop and compact screenshots were visually inspected. This is not a native Electron test.
- A fresh `npm view` request failed with DNS `EAI_AGAIN`. No Electron dependencies, lockfile, dependency audit, Windows executable, live updater, or native-client rendering verification could be completed here.
- No application code or version was changed for this handoff. Added Windows desktop setup instructions in `START-HERE.md`, refreshed test evidence and repackaged the reviewed source. No signing key or user workspace was included. The earlier Windows/public release gates remain open.

## 0.2.0 expanded studio — 2026-12-15

- Baseline 0.1.2: maintainer's Windows PowerShell logs showed 34 passing core tests, npm audit reporting zero known vulnerabilities after upgrading Electron Builder to `27.0.0-alpha.17` with the node-gyp override `13.2.0`, successful two-launch native smoke and a successful NSIS build. The maintainer manually installed and verified project creation, preview/editing, settings, analysis, notes, saved versions, restore, reports and export. Those results apply to **0.1.2**, not to 0.2.0.
- 0.2.0 source: all **46/46** dependency-free Node tests and JavaScript syntax checks passed with Node 22.16.0 on Linux. New tests cover Unicode/no-code round trips, escaped content, malformed input, size bounds, block order, links, writing checks, subject folding, persisted no-code metadata and backup/restore, missing releases and loopback model status. See `core-test-output.txt`.
- Expanded offline Chromium document test passed against actual disposable Node SQLite store. Covers existing workflows, normal composer, templates, literal markup isolation, visual builder block movement (drag and accessible buttons), local raster embedding, unsafe link rejection, source-mode switch, focus mode, history toggle, reopen, safe mode replacement/restoration, saved writing review report and 390px layout. See `browser-test-output.txt`. This is not a native Electron test; the offline document bridge substitutes for native IPC. Screenshots use synthetic content only.
- Restored the maintainer's actual exported 0.1.2 workspace into a disposable in-memory SQLite database using the 0.2.0 source. JSON-normalized record comparison was exact: 1 project, 6 revisions, 3 messages, 2 reports, 0 captures and 0 settings. Verified that report hashes matched saved revision HTML. No user workspace, original signing identity, personal data or backups are bundled in this source. This is a storage/backup compatibility test, not an installed-app upgrade test.
- Reused the known Windows-compatible prerelease packaging pins and migrated `fileOptions.files` config; included a multi-size ICO, fixed the PowerShell 5.1 version-check quoting, grouped settings, and added `Prepare-Upgrade.ps1` for a separate source folder, public trust verification and audited lockfile reuse. New lockfile generation/audit, actual Windows icon, native smoke including composer, fresh install/upgrade and live GitHub update remain unexecuted here. npm registry DNS still unavailable; no new executable, official release or signed manifest supplied. User must retain prior source and key; do not create a new trust identity. The local AI connection test uses mock responses; real Ollama not exercised.
- Contrast and writing feedback are limited heuristics. No full grammar model, arbitrary HTML-to-block conversion, native Gmail/Outlook/Apple Mail automation, guaranteed email deliverability, or account integration is claimed. Actual client data-URL rendering varies.

## 0.3.0 design and readability candidate — 2026-12-15

- Baseline 0.2.0 Windows logs: 46 passing core tests, npm audit reported zero known vulnerabilities, native smoke passed and NSIS built. User screenshots demonstrate installed upgrade, existing email and settings retained, composer, visual builder, image insertion, and a dark-mode readability defect. These are prior-version results.
- Candidate: Node 22.16.0 syntax checks and 48/48 core tests passed; offline-document Chromium integration suite passed. This test uses an isolated local Node/SQLite bridge and actual rendered DOM; it is not a packaged Electron run. See current core and browser logs.
- Verified generated dark-mode heading, paragraph and CTA computed colors, desktop and compact layouts, mouse and emulated touchscreen block reordering, touch taps and minimum target height, reduced-motion preference. Pointer reordering was revised after a browser regression and rerun successfully. Physical touch hardware is not verified.
- Restored previously supplied 0.1.2 export into a disposable SQLite workspace and compared JSON-normalized records exactly (1 project, 6 revisions, 3 messages, 2 reports). No database or backup is bundled. New legacy authoring tests check exact old serialization recognition and preserve content/snapshot during explicit styling upgrade. Actual 0.2.0 to 0.3.0 installed-app upgrade is pending; the latest three-project backup was not available here.
- No new runtime or build dependency added. Windows package lock must be refreshed from the maintainer's existing audited 0.2.0 lockfile and audited again. Native Electron, Windows installer, signed live GitHub update, native client rendering and Ollama runtime remain unverified for this candidate.
- Design scope: softer surfaces, clearer visual hierarchy, hover/press and focus states, touch-friendly controls, drag auto-scroll, dialog layout, legacy no-code dark-style upgrade, alt/embedded-image findings and existing assistant improvements. Full canvas direct editing, undo/redo, additional design templates, large-scale performance/accessibility audits and enterprise readiness are not claimed.

## 0.4.0 authoring improvements candidate

- Prior 0.3.0 Windows maintainer logs recorded 48 tests passing, zero known npm vulnerabilities, successful native smoke test and installer build. The installed upgrade and explicit dark-mode improvement were visually confirmed by the maintainer. These are not 0.4.0 native results.
- Node 22.16.0 syntax checks and 52 core tests passed. Offline Chromium document workflow passed against disposable SQLite: composer and visual undo/redo, template gallery selection and safety revision, existing authoring, mouse and emulated touch interactions. Latest logs replace previous logs in this archive. Native Electron 0.4.0 and installed upgrade are pending.
- Restored the supplied earlier 0.1.2 export into memory and compared all records exactly (1 project, 6 revisions, 3 messages, 2 reports). The latest three-project workspace is not available for offline verification. No private data or keys bundled.
- Session undo/redo supports no-code editing, groups rapid edits to the same field, bounds memory per stack and clears on project reload or raw source modification. Named saved versions persist independently. Template selection saves a prior version and requires confirmation. Template cards are illustrative, not exact email-client previews.
- No dependencies or database schema changed. Prior audited lockfile must be refreshed and audited on Windows. Direct preview editing, richer per-block typography/style customization, advanced writing AI, physical touch, enterprise performance/accessibility review and signed live updates remain future work.

## 0.5.0 canvas and styling candidate

- Maintainer v0.4.0 Windows logs showed 52/52 tests, npm audit with zero known vulnerabilities, native smoke and NSIS candidate build. Maintainer confirmed template, dark-mode and undo/redo interactions in installed app.
- This candidate: Node 22.16.0/Linux syntax check and 55 core tests; offline Chromium document integration passed including model-only canvas editing, undo, font/alignment styling and prior mouse/touch, isolation, dark-mode and persistence checks. The editable canvas is separate from the passive sandboxed email preview, not arbitrary imported HTML editing.
- Independent v0.4.0 serializer comparison on plain, visual and all four template models, both legacy and current serialization, matched exactly. An earlier exported user workspace was restored in disposable SQLite and compared after JSON normalization; no user data included. Existing database schema unchanged.
- In-memory workload: 251 synthetic projects (including a large embedded-image payload fixture), multiple histories and notes; backup round-trip compared exactly. This is a storage correctness/scale smoke test, not a UI latency or enterprise benchmark.
- New design settings are optional and strictly bounded. Existing generated source without settings is unchanged. Black/white ink selection for styled backgrounds is an aid, not a complete accessibility assessment. Canvas text inputs never render user HTML; the email preview remains sandboxed. Basic rule-based writing checks added; no full grammar model or sending service.
- New Windows audit, native build, installation, installed-upgrade verification, physical touch, screen-reader testing, systematic performance/security audit, real-client rendering and live signed GitHub release update remain unverified. No enterprise-readiness claim. No private signing key, workspace, lockfile or Windows installer included. No new dependencies.

## 0.5.0 public-source handoff

See [release readiness](RELEASE-READINESS.md) for current status, which supersedes older pending statements above. All previous application modules remain unchanged. Exact dependency resolutions from the maintainer lockfile are included; root Node engine corrected. Fresh release-source Windows build and live updater remain pending.
