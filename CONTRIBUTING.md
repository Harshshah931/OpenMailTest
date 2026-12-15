# Contributing

Students, developers and email specialists are welcome. Use issues for proposals, discuss the rule basis, and keep PRs small and testable.

1. Fork the public repository; clone your fork and make a feature branch from `main`.
2. Install Node.js 24.15.0 or later within 24.x. In PowerShell, follow the [Windows contributor checks](docs/START-HERE.md#windows-contributor-checks) for syntax checks, core tests and setup troubleshooting. For the full desktop setup, run `npm ci`, `npm run check` and `npm test`.
3. Change only the relevant modules. Add a synthetic fixture and a regression test. For compatibility rules, include the client edition, source, observation date, uncertainty and a reproducible example. Do not mark a browser approximation as native evidence.
4. Run the Chromium integration suite; run `npm run test:native` and the Windows packaging gates when editing native code. Include exact test output and any unverified paths in the PR.
5. Submit a PR describing the change, privacy implications, compatibility impact and migration requirements. Maintainers review and merge; releases are separately approved and signed.

Do not commit personal emails, real recipient addresses, company templates without permission, credentials, key files, mailbox screenshots, browser profiles, local SQLite files, or backup exports. Use example.invalid addresses and invented content. Respect third-party licenses. No contributor may publish or sign an official release without explicit maintainer authorization.

## Good first issues

- Add a compatibility rule with a source and fixture.
- Add keyboard shortcuts and screen-reader tests.
- Improve dark-mode approximation with documented limits.
- Add MIME multipart import and safe CID image support.
- Improve profile-specific transformations based on authorized native test evidence.
- Add native Linux/macOS packages and corresponding verified update targets.

Contributions are licensed under MIT. Be respectful, constructive and inclusive; report security issues privately rather than posting sensitive proof of concept in a public issue.

For no-code authoring changes, retain read compatibility with the `omt-author-v1` model and backup format. Treat the encoded comment as untrusted, keep generated text escaped, and add tests for round-trips, invalid links, explicit conversion, snapshots and both older and newer source formats. Do not add mandatory AI services or network calls.

See [starter contributions](docs/GOOD-FIRST-ISSUES.md) and our [community code of conduct](CODE_OF_CONDUCT.md).
