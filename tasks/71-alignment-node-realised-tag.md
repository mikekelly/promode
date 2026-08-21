# Task 71 — T-3b: alignment-node `realised: copied|derived` + retire `install: blocked-provisional`

## Brief
- **Orient** — rev 8 §0 tweakable 3 + §3 (`docs/design/2026-08-20-multiharness-architecture.md`), the decision node `docs/decisions/2026-08-21-reference-implementations-not-compiled-defaults.md` (C13: derived realisations have no upstream record), the node spec `docs/opinionate/alignment-node.md`, this repo's instance `docs/opinionate/ALIGNMENT.md`, `scripts/check-alignment-node.sh` + `test-check-alignment-node.sh` (task 67, reviewer-approved form), `scripts/inline-map.sh`.
- **Specify** — TDD: (1) every `artifacts:` manifest entry carries `realised: copied|derived`; `copied` entries are hash-compared as today; `derived` entries are **never** hash-compared against upstream (no upstream bytes exist) — the guard records them and the reconcile re-judges them against the register delta; red fixtures for a missing tag, an unknown value, and a `derived` entry that would otherwise read as drifted. (2) `install: blocked-provisional` removed from the install-state vocabulary (nothing blocks on a reference's grade under ruling 4); the guard rejects it; this repo's G13 row re-stated to the state that is true (the author decides from the row's facts and says why). (3) Spec + instance + `--write-manifest` updated (the writer emits `realised: copied` for everything `inline-map.sh` maps — this repo copies by construction). Acceptance: guard + test green, `check-hooks.sh` green, spec says why each field exists (M3).
- **Why** — without the tag every derived artifact reads as `drifted` on the next reconcile and gets clobbered by a copy — the exact failure the ruling's "never mandated" exists to prevent.
- **Verified vs assumed** — *Verified:* rev 8 ratified 2026-08-21 (task 69). *Assumed:* no consumer node exists yet, so the vocabulary change has no migration — state it in the spec anyway (P16).
- **Not / exit** — after task 67 is closed (shared files); pathspec commits; no `.claude/` edits; kill background processes before reporting; Outcome recorded.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — after 67 closes
- **Established facts** — see rev 8 §0.3
- **Pending goals / next step** — blocked on 67

## Outcome
