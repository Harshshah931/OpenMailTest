# Starter contributions

Open an issue before starting a large change. Maintainers can copy these proposals into GitHub Issues and label suitable ones `good first issue` or `help wanted`.

| Task | Starting files | Acceptance criteria |
| --- | --- | --- |
| Improve empty-state copy | `ui/index.html`, `ui/app.js` | Clear next action, no change to storage; keyboard test. |
| Add a plain-email template | `ui/compose.js`, `tests/compose.test.cjs` | Synthetic placeholders, safe subject and HTML escaping, round-trip test. |
| Add a compatibility rule | `ui/engine.js`, `examples/` | Document client edition and evidence, test positives and negatives; no native-render claim. |
| Improve keyboard navigation | `ui/app.js`, `tests/browser.py` | Reproducible keyboard-only flow and regression test. |
| Improve technical documentation | `docs/` | Accurate Windows reproduction steps and no private data. |

Larger community projects: CID/MIME image support, real-client evidence workflows, accessible screen-reader UX, Linux/macOS packaging, independent performance benchmarks and optional local AI improvements. Discuss the scope and security boundary before implementation.
