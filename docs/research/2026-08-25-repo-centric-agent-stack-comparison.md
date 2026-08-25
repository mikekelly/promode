# Comparison: opinionate vs the "repo-centric modular agent stack" architecture (2026-08-25)

**Provenance.** The owner shared an article, "Building a Repo-Centric Modular Agent Stack" (author/URL not provided in-session; the text names [ActiveGraph](https://activegraph.ai/) as its inspiration), and asked how close opinionate is to its guidance. This node records the comparison the main agent drew, owner-ratified for capture the same day. The article's text is not reproduced here; its ten-part summary equation is: *project substrate = canonical state + derived projections + layered instructions + role contracts + model adapters + bounded heartbeats + verification + provenance + human governance*.

**Verdict.** Independently convergent on ~8 of the 10 terms, deliberately different on one (adapters vs copies), and missing two — both already identified by the 2026-08-23 five-review bench ([synthesis](../design/2026-08-23-review-synthesis.md)) and sequenced there.

## Convergent (same architecture, independently arrived at)

| Article term | Opinionate home |
|---|---|
| Repo as the durable unit; fresh-agent reconstruction | F3; task docs' Active-State Index; board/DONE; alignment node; handoff |
| Layered instructions (global rules + role skill + project contract + task) | Register → brief + role defs → project `CLAUDE.md` graph → task doc/dispatch brief |
| Roles as executable contracts (reads/decides/produces/escalates/completes) | Def shape: deliverable, NOT-do, exit (O8); R2, O9, AUD's remit |
| Generation ≠ acceptance; self-modification never accepted on self-report | O10, O27, O28, O33; ruling 4's external-evidence rule states the same sentence |
| Human input as durable control state | Owner rulings banked verbatim (board); K3 nodes; O2 ratification; F4 ≈ the article's Chief of Staff at single-project scale |
| Session output as a state delta | P12, O19 Outcome, K2 |
| Explicit epistemic state | Register verdict lanes (`confirmed`/`diverged`/`inconclusive`/`manual-only`); market-pinned "unverified by us"; PD4 graded evidence; P14 |
| Verification as a separate layer | F8/F11 split: judged conformance + mechanical-silent checks; unprimed fresh spawns |

## Deliberately different (hold, with the why)

1. **Canonical-policy-in-one-place with thin per-tool adapters** vs opinionate's **inline copies + reconcile** (rulings 1/4). Why ours: a pointer is not loaded at the moment of use and prompts do not share (M2, F5's no-bleed); drift is handled by reconciliation against a pinned upstream (M6, the audit), not prevented by centralisation. The trade is reconcile cost for guaranteed non-voluntary delivery (M5).
2. **Event-sourced canonical layer** (history primary, state a projection) vs opinionate's **prose-canonical + git + dated supersession notes** (M3). Same affordances in practice (provenance, supersede-never-overwrite, replayable chains); no runtime dependency. A fork wanting ActiveGraph-style typed events would add it per project, not to the pack (F9).

## Gaps (real, already sequenced)

1. **Claims/findings as stateful objects** (`claim ← evidence ← method ← confidence`). The bench's "nothing stores a finding" convergent finding; the first slug-indexed field-findings record is [2026-08-24-overlay-mono-first-field-audit.md](../audits/2026-08-24-overlay-mono-first-field-audit.md). Sequence step 3 (findings records + prior-audit reads).
2. **Portfolio layer and heartbeats.** No cross-repo Chief of Staff, no scheduled reconcile loops — full heartbeat anatomy exists only in the marketing lane (`mk-loop-anatomy-or-liability`). The bench's answer: staleness flags + audit cadence first (steps 1–2), fleet roll-up deferred until ≥5 repos carry alignment nodes — the article's portfolio projection, deferred on evidence (F9, PD1).

## What this changes

Nothing is minted from this node alone: the two gaps were already owner-visible via the bench synthesis, and the two differences are ratified stances this node now documents the external counterpoint to. If a future ruling adopts either of the article's positions (central policy; typed event layer), this node is the counter-argument to supersede with a pointer (M3).
