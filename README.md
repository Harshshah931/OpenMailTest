<p align="center"><img src="ui/icon.png" width="88" alt="OpenMailTest logo"></p>
<h1 align="center">OpenMailTest</h1>
<p align="center"><strong>Write, design and test emails. Keep your work on your device.</strong></p>
<p align="center">Free · MIT licensed · Local-first · Windows desktop</p>
<p align="center"><a href="https://github.com/Harshshah931/OpenMailTest/releases/tag/v0.5.0"><strong>Download for Windows x64 (v0.5.0)</strong></a> · <a href="CONTRIBUTING.md">Contribute</a> · <a href="https://github.com/Harshshah931/OpenMailTest/issues">Browse issues</a></p>

OpenMailTest is an open-source email studio for students, professionals, marketers and developers. Write a normal email, build a branded design without code, or inspect existing HTML — all in one workspace, without a mailbox login or paid API.

![Visual email studio with synthetic sample](docs/canvas.png)

> **Early public release (v0.5.0).** Core tests, browser integration, native Windows smoke tests, maintainer acceptance, and isolated uninstall/reinstall data-retention tests passed. The public installer and signed metadata were verified against the local release assets before publication. Live release-to-release updating, full license compliance review and independent security/accessibility assessment remain open.

## Get started

- **Windows users:** Visit the [v0.5.0 release](https://github.com/Harshshah931/OpenMailTest/releases/tag/v0.5.0), download `OpenMailTest-0.5.0-win-x64.exe` from Assets, and run the installation wizard. No Node.js required to run the installed app. The installer is not Authenticode signed; Windows may warn about the unsigned publisher. Do not disable security protections.
- **Developers:** Install Node.js **24.15.0 or later in the 24.x series** and Git. For a first checkout in PowerShell, follow the [Windows contributor checks](docs/START-HERE.md#windows-contributor-checks). To run the desktop app from source, use the full setup below.

```sh
git clone https://github.com/Harshshah931/OpenMailTest.git
cd OpenMailTest
npm ci
npm run check
npm test
npm start
```

Windows x64 is the tested desktop target. The initial setup needs internet; core editing works offline. The source-only browser harness is for local development, not hosting. See [contributing](CONTRIBUTING.md) for tests and [Windows build](docs/START-HERE.md) for packaging.

## One workspace, three modes

| Mode | What you can do |
| --- | --- |
| Compose | Write regular emails, use templates, check basic writing issues, copy or export text. |
| Visual builder | Arrange blocks, apply templates, edit on a canvas, customize styles, undo and redo, generate HTML. |
| Developer studio | Import and edit HTML, inspect simulated device and dark-mode previews, run compatibility heuristics, save reports. |

![Composer using a synthetic draft](docs/composer.png)

![Design template gallery](docs/templates.png)

## Built around local ownership

- Searchable projects, autosave, named versions, notes, assistant replies and reports in SQLite.
- Portable workspace export and recovery, safety snapshots before restore and update.
- Isolated previews block remote resources by default. Optional local Ollama integration requires explicit consent and a separately installed model.
- Versioned, signed GitHub update metadata and user-approved installer updates. Startup checking is opt-in; real release-to-release update testing is still a gate.

## What OpenMailTest does not do

Preview profiles are browser simulations, **not actual Gmail, Outlook or Apple Mail rendering**. Native evidence is manually attached by an operator. Source checks and basic writing suggestions are heuristics, not deliverability, grammar, security or accessibility certification. The app does not send mail. Embedded images may not render in real clients. Exported HTML/EML may retain unsafe or remote references; inspect before use. Local data and exports are not encrypted by the app. The optional local AI service is independently installed and its behavior cannot be guaranteed. See [security](SECURITY.md) and [data recovery](docs/DATA.md).

## Help build OpenMailTest

Contributions from first-time contributors and experienced developers are welcome. Start with [contributor tasks](docs/GOOD-FIRST-ISSUES.md), read [CONTRIBUTING.md](CONTRIBUTING.md), and open an issue or a focused pull request with synthetic test data. See the [architecture](docs/ARCHITECTURE.md) for the main modules.

If this project is useful to you, consider starring it on GitHub, sharing feedback, or contributing a fix. Stars are appreciated, never required.

## Development and release

| Command | Purpose |
| --- | --- |
| `npm run check` | JavaScript syntax checks |
| `npm test` | Core, storage and security regression tests |
| `npm run test:native` | Native Electron smoke test |
| `npm run dev:web` | Local developer harness |
| `npm run dist:win` | Windows x64 NSIS review candidate |

See [verification history](docs/VERIFICATION.md), [dependency inventory](docs/DEPENDENCIES.md), and [maintainer release procedure](docs/RELEASING.md). Normal users receive reviewed releases, not arbitrary commits from contributors.

## License

[MIT](LICENSE). Third-party runtime and tools retain their own licenses.
