# Architecture

```text
Electron native window (Windows first)
  renderer: ui/index.html + app.js + app.css
    compose.js: deterministic no-code model, escaped HTML generation, basic review
    engine.js: source rules, allowlisted simulated previews, rule assistant
    sandboxed iframe: passive imported email only
  preload: fixed IPC methods
  main.cjs: custom protocol, window lifecycle, dialogs, permission and request policy
    operations.cjs: whitelisted operations
    store.cjs: SQLite projects, revisions, messages, reports, evidence, settings
    updater.cjs: GitHub stable releases, signed metadata and verified download
    ollama.cjs: explicit fixed loopback request (optional)
```

Node's built-in `node:sqlite` keeps the core dependency-free; Electron bundles Chromium and Node. This differs from the earlier proposed Tauri/React/Rust stack: one JavaScript codebase is simpler to test and contribute to in the available environment. No frontend package registry dependencies are needed. Electron has a larger runtime than Tauri. The desktop shell is separate from the local browser development harness.

The core operations validate inputs and bind SQL parameters. Reports reference an SHA-256 of the source and automatically keep a snapshot. Revisions are immutable rows; restoration snapshots the current draft. Draft save operations are queued; normal native window close requests a flush acknowledgement. Sudden power loss or crash before acknowledged autosave may lose recent input. Full SQLite backups are separate from portable JSON exports, which have a 100 MiB character bound for input validation. No enforced subscription or per-project quota; individual HTML source is capped at 2 Mi characters, embedded images at 900 KB and evidence at 5 MiB.

## Compatibility basis

Rules are conservative heuristics. Before strengthening a rule, consult and document sources such as [Can I Email](https://www.caniemail.com/), [Gmail CSS support](https://developers.google.com/gmail/design/css), and native synthetic tests. Outlook approximation replaces selected modern layout properties; other targets use Chromium baseline. Dark approximation is a deliberately visible color transformation, not a claim of exact Gmail or Outlook dark mode. Remote images, scripts, SVG, forms, link navigation and remote fonts are not loaded in the preview. Actual images can be embedded locally; exporting data URLs does not establish that all native clients support them.

## No-code authoring

The canonical generated HTML contains a versioned, base64-encoded authoring comment. This keeps the existing database/backup schema unchanged and preserves structured editing across save, reopen, duplicate, snapshots and restore. The comment is data, not executable code; it is parsed only if the model validates and generates exactly the saved HTML. Manual HTML edits keep the project in developer mode and remove stale internal markers; arbitrary imported HTML is never converted silently. HTML/EML exports strip the reserved authoring marker. Portable workspace backups intentionally retain it and are private. Generated content is escaped; only supported embedded raster data URLs and safe link schemes are generated. Draft size is capped at 2 MiB; visual images have a 250 KB per-file UI limit. No-code modes are single-column block designs, not a full WYSIWYG or general HTML round-trip parser. Writing review is heuristic and cannot verify facts, grammar, tone or actual delivery. Contrast analysis covers selected inline colors and approximate dark-mode behavior only.

## Data model

`projects` owns the current source, timestamps and view preferences. `revisions` holds immutable source checkpoints. `messages` stores questions, assistant replies and notes. `reports` and `captures` store source digests and metadata. Cascading delete removes rows for that project. `settings` holds the UI theme, optional model name and opt-in update checks. Data stays in the OS app user-data directory. No server, API token or account is necessary.

## Release model

Only reviewed code, tested and versioned installers are published. The release manifest is signed offline. Users optionally check on launch, inspect notes, approve installation, and can decline indefinitely. No arbitrary `git pull`, no shell commands assembled from remote metadata, no app downgrade through updater. Stable channel only; beta channel and signed key rotation need design and tests before release. See release gates.
