# Security policy

This source is a development candidate. Do not use confidential production mail until native security and release gates are complete. After publication, report vulnerabilities through GitHub private vulnerability reporting (enable it in repository settings). Include synthetic reproduction steps, affected version and impact; avoid private mail or credentials. Do not publicly disclose exploitable issues before coordination with maintainers.

## Boundaries

- Renderer: sandbox, context isolation, no Node integration, fixed preload bridge and validated main-frame sender. Custom protocol only serves enumerated packaged UI files. No permission requests, arbitrary web navigation, popups or remote renderer requests.
- Imported HTML: allowlisted elements/attributes, stripped navigation and active content, sandboxed srcdoc, restrictive preview CSP. No automatic network loads. This is defense in depth, not a guarantee against browser engine vulnerabilities. Exported source remains untrusted.
- Persistence: parameterized SQLite queries, bounded individual inputs, transactional restoration, local safety snapshots. App-level encryption is not implemented.
- Updates: immutable compiled-in repository and Ed25519 public key; signed manifest binds version, repository, platform, exact asset, size and SHA-256; HTTPS host allowlist and explicit native confirmation. Downgrade/equal-version checks. The installer is never executed directly from an unsigned commit. An OS-trusted code-signing certificate is not provided.
- Local AI: fixed loopback endpoint and explicit per-request consent. Use only a trusted local service and installed offline model. No arbitrary URL, tool calls, or automatic execution of model output. OpenMailTest cannot verify how a separately installed service processes data.

## Remaining gates

Dependency lock/audit and license review; native Electron IPC, CSP/protocol and sandbox adversarial tests; native UI and close/quit tests; installer lifecycle, data preservation and signed release download end-to-end. No security audit or production-readiness claim is made. Keep Electron updated and apply supported security patches.
