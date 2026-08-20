# Task 61 — Root-goal restatement (M0) + repo-wide coherence sweep

## Brief

- **Orient** — Owner ruling (2026-08-20, verbatim): "the overall goal is to ensure that a methodology is inlined into a given project so that various harnesses (and models) are applied to accord with the opinion register — i.e. it's a way for people to track their opinions on methodology and ensure that they are applied across projects … It should be designed to be forked and modified in terms of opinions and then (re)applied to repos. It's essential that this is through the whole repo and nothing conflicts with this goal." Provenance homes already carrying it: the positioning node's owner-refinement block (`docs/design/2026-08-20-opinionate-positioning.md` header) and the README (task 59, second pass). Canonical opinion home: register row **M0** (`owner-preferences-root`).
- **Specify** — (1) **Restate M0** in the opinion register to the ruling above (fork→modify-opinions→(re)apply-to-repos as the intended lifecycle; register = tracked opinions; projects = unit of application; harnesses+models = varying substrate applied in accord), updating M0's homes column and syncing every listed home (CM, README refs, register preamble, CMO's M0 edition) per the sync runbook — rationale travels (M3). (2) **Root `CLAUDE.md`**: rewrite the identity framing — line 1's "This is a plugin repository" and the "What is Opinionate?" paragraph — to the ruling (the plugin is the Claude Code *binding*, not the identity); generalise the "optimise for the *current* harness" overriding-goal paragraph to *each supported harness and model, at its current version, per the harness/model registers* (cite them — they exist now); keep the 50-line cap; `AGENTS.md` is a symlink, no separate edit. (3) **Conflict sweep**: grep living surfaces for framings that contradict the goal — single-harness identity claims, component-first "is a plugin" statements, any fork story not shaped fork→modify→reapply — fix mechanically where the fix is name/framing-level, and **flag (never silently rewrite) anything where the fix would change a ratified decision's substance**. Dated historical records untouched (kept-rule). Success: `check-hooks.sh` green (M0 edits touch checksummed/guarded surfaces — verify the guards), sweep findings listed in the Outcome with fixed-vs-flagged split.
- **Why** — The root goal is the trace-target for every other clause (PD5 applied to the repo itself); a corpus whose root file contradicts its ratified goal trains every future session on the wrong thesis.
- **Verified vs assumed** — Verified: the ruling is the owner's words; positioning + architecture both ratified. Assumed: task 60's register migration has landed before this dispatches (checked at dispatch time — do not run concurrently with a register-editing sibling).
- **Not / exit** — NOT new positioning prose beyond the ruling (the ratified positioning + owner refinement are the wording sources); NOT the register decay-axis work (task 60's); dated records untouched. Exit: committed, suites green, Outcome carries the sweep inventory.

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — **blocked on task 60 landing** (same-file collision on the register); explicit-path staging vs tasks 57/58
- **Established facts** — owner ruling recorded here + positioning node; README second pass in flight carries it
- **Pending goals / next step** — dispatch after task 60 + its review land

## Outcome

(filled by the agent on completion)
