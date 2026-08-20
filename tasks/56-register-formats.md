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

Done. Three deliverables landed, commit `299f011`:

1. **`plugins/opinionate/docs/harness-register.md`** — row shape `slug | claim | citation |
   verified-as-of | verdict`, format documented in-file (purpose, row shape, decay axis,
   the two write lanes). 9 seed rows, all citing existing findings/run-notes text: 5 from
   `claude-code-2.1.237.md` (confirmed + one diverged), 2 from `codex-cli-0.148.0.md`, 2
   `provisional` from `grok-1.0.5-run-notes.md`'s dev-run/no-pass rows.
2. **`plugins/opinionate/docs/model-register.md`** — same shape plus a `class` column
   (mechanism/performance/docs-read/calibration per C7a). One seed row: `mechanism` /
   Haiku-no-effort-control, citing probe `51-manual-haiku-no-effort-control`. No
   `performance`-class row seeded — mining one is explicitly out of this task's scope (NOT
   new probing/self-run benchmarks), and no existing prose in `docs/model-performance-
   sources.md` is a ready-to-cite single claim without editorializing one into being.
3. **`scripts/check-register-integrity.sh`** + **`scripts/test-check-register-integrity.sh`**
   (TDD: built against a stub that passed everything, confirmed the test caught the stub's
   false passes for the right reason, then implemented the real resolver — 11/11 fixture
   assertions green). Checks per row: column count matches the documented shape; citation's
   file exists under `REPO_ROOT` and its fragment resolves (probe id literally present in a
   findings/run-notes file; GFM-slugified heading match for `docs/model-performance-
   sources.md`, which is what makes a performance row citing an absent org a FAILURE);
   `verified-as-of` non-empty and well-formed; `verdict` in the inherited vocabulary
   (`confirmed`/`diverged`/`inconclusive`/`manual-only`/`provisional`); model-register `class`
   in its vocabulary. Wired into `check-hooks.sh`'s guard list and into
   `.github/workflows/hook-output-limits.yml`'s "Test the checkers" step. `check-hooks.sh`
   green end to end (all sibling guards + this one).
4. Root **`CLAUDE.md`** — extended the existing "How this knowledge graph works" paragraph
   (no new line, file stays at 49 lines / under the 50-line cap) with links to both new
   registers and to the previously-unlinked `docs/model-performance-sources.md`.

**Not verified / assumptions:** did not independently re-verify the cited probe claims
themselves (trusted the committed findings records as ground truth, per the architecture
spec's "the record stays the evidence" rule) — only that the citations *resolve*, which is
this task's actual contract. Concurrent sibling tasks (57/58/59) were touching
`scripts/probes/codex/lib/codex.sh` in the same checkout during this run; staged and
committed only this task's own paths (`git add <path>...`, no `-A`/`-u`), confirmed via
`git status --porcelain` immediately before commit that no foreign path was staged.
