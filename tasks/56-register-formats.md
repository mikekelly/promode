# Task 56 — Mint the analysis-register formats + integrity checker (T-2a)

## Brief

- **Orient** — Spec: `docs/design/2026-08-20-multiharness-architecture.md` **§2a** (row shape, three decay axes with owner-ratified self-describing word-labels — `harness-pinned` / `model-pinned` / `market-pinned`, trigger visible at point of use, no glyphs), §1 (locations: `plugins/opinionate/docs/harness-register.md` + `model-register.md`), the §2 citation rule, and the C6 integrity-checker recommendation. The model register's source-selection surface is `docs/model-performance-sources.md` (committed); performance rows must cite entries in it.
- **Specify** — Three deliverables. (1) The two register files with format documented in-file (header: purpose, row shape, decay-axis labels, the index-not-fork rule — *no observation prose; a row needing more than a line is quoting evidence and belongs in the record*, the two row-writing lanes) and **seed rows only where evidence already exists and citation is mechanical** (e.g. a handful of harness rows citing existing findings-record probes, a model row for Haiku-no-effort-control citing its record) — full ⚙-block migration is task T-2b, NOT this task. (2) `scripts/check-register-integrity.sh`, TDD (red first): every row's citation resolves (findings file + probe id exist; model-performance source entry exists — a performance row citing an org absent from the sources node FAILS), verified-as-of present and well-formed, verdict grade from the allowed vocabulary; wire into `check-hooks.sh` + CI beside the existing guards, with a `test-check-register-integrity.sh` proving red-capability against broken fixtures. (3) A one-line link to each register from the root `CLAUDE.md` graph (and link `docs/model-performance-sources.md` in — it is currently unlinked, a K1 gap). Success: suite green, checker red-capable, formats cold-readable.
- **Why** — Convention-before-content (O22): T-2b's migration and every goal/playbook row cite these formats; the checker makes C6's index-drift a CI failure instead of a review hope.
- **Verified vs assumed** — Verified: §2a is owner-ratified incl. word-labels; sources node committed. Assumed: none load-bearing.
- **Not / exit** — NOT the ⚙-block migration (T-2b); NOT goals extraction; no register row without a resolving citation. Exit: committed, suite green, Outcome recorded.

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — parallel tasks 57/58/59 in this checkout: explicit-path staging, retry on index.lock; your surface: the two register files, the checker + its test, check-hooks.sh (one line), CLAUDE.md (link lines), this doc
- **Established facts** — rename sweep landed (living name is opinionate); suite green at HEAD
- **Pending goals / next step** — T-2b migration follows this

## Outcome

(filled by the agent on completion)
