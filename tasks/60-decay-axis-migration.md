# Task 60 — ⚙-block migration + decay-axis word-labels (T-2b)

## Brief

- **Orient** — Spec: architecture draft §2a's migration bullet (owner-ratified, incl. the self-describing word-labels ruling: `harness-pinned` / `model-pinned` / `market-pinned`, trigger visible at point of use, ⚙/⌛ retire from living surfaces). Target formats: `plugins/opinionate/docs/harness-register.md` + `model-register.md` (task 56 — read their in-file format docs; the integrity checker `scripts/check-register-integrity.sh` gates your rows). Source: `plugins/opinionate/docs/opinion-register.md` — its Harness-pinned (⚙) block, Market-pinned (⌛) block, and per-row glyph markers.
- **Specify** — (1) **Migrate observations out of the opinion register**: the ⚙ block's per-fact inventories (effort-dispatch facts (a)–(f), the O43 facts (a)–(f), probes P1–P5, `@`-import semantics, per-fact currency maps) become harness-register rows citing their findings-record/decision-node evidence; model residue (Haiku-no-effort O45(f) — already seeded, dedupe; per-model 1M windows; O13's model-reference table rows) becomes model-register rows. (2) **Formerly-⚙ opinion rows stay as opinions**, their inline fact inventories replaced by citations to the new register slugs; formerly-⌛ rows relabel `market-pinned` with trigger text (their content already lives right — the ⌛ items stay opinion-register-resident per the draft; only the glyph goes). (3) **Word-labels replace glyphs on all living surfaces** — register headers/marker legend, the two block headings, `docs/model-performance-sources.md`'s passing ⚙ references, any other living-surface glyph found by grep. **M7 anchor discipline**: heading changes must preserve GFM anchors where any living surface cites them (grep `§` citations + `#` links first; sweep citations where preservation is impossible — heading-title anchor preservation is the ratified convention). (4) Dated historical records keep their glyphs and inventories untouched (kept-rule). Success: `check-hooks.sh` green incl. `check-register-integrity.sh` (every migrated row's citation resolves), checksum guards green, grep shows no ⚙/⌛ on living surfaces outside the kept-list, an O16-style inventory in the Outcome: every fact the cut ⚙/⌛ text carried, shown surviving in a named row/home.
- **Why** — A register stating observations as opinions can't decay honestly; the migration gives every fact its correct re-verify trigger, and word-labels make the axes cold-readable (owner: a marker needing a legend is not self-describing).
- **Verified vs assumed** — Verified: formats + checker landed (task 56, green). Assumed: living `§`-citations into the two blocks are few — verify by grep, not assumption.
- **Not / exit** — NOT goals extraction (T-2); NOT new facts (migration only — a fact without existing evidence citation stays put and gets flagged); dated records untouched. Exit: committed, suites green, cut-inventory in Outcome. Parallel tasks 57/58 run in this checkout (probe dirs — disjoint): explicit-path staging; your surface: the three register files, model-performance-sources.md, any living glyph/citation homes found by grep, this doc.

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — integrity checker gates rows; M7 anchor discipline; staging discipline
- **Established facts** — task 56 formats + checker green at HEAD
- **Pending goals / next step** — CR review after; then T-2 goals extraction

## Outcome

(filled by the agent on completion)
