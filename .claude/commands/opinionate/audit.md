---
name: audit
description: "Run opinionate's central operation — the audit: proactively align a repository's codebase and practices with the opinionate methodology, by judgement, superseding conflicting content (opinionate's or the project's) with a pointer to the register row that drove it, then produce a prioritised, actionable plan. Runs via the auditor agent, which fans out parallel assessors (one per dimension) and synthesises their findings. Use when the user wants to assess opinionate alignment/fit, audit a repo against the methodology, or get a plan to bring a codebase in line with opinionate."
argument-hint: "[optional focus: an area, dimension, or repo path]"
---
<!-- opinionate-source: untagged (742bd1b-dirty, 2026-08-21) — upstream https://github.com/mikekelly/promode ; repo-relative paths cited here are upstream's, not this project's -->

Run the opinionate methodology audit by dispatching the **`auditor`** agent (via the Agent tool) — do not run the audit yourself. Brief it with the target repo (default: the current one) and any focus the user gave: $ARGUMENTS

The auditor fans out per-dimension assessors, synthesises their findings, realises each delivery goal in the project (copy a reference implementation where the harness/model point matches, derive otherwise — then verify externally, never by self-report; owner ruling 4, 2026-08-21), and returns a full report with a prioritised action plan — its own corpus (register, brief, defs) it only *proposes* changes to; other reconciling changes it proposes as a reviewable diff. When it reports back: ratify (or challenge) its prioritisation and any proposed diff, deliver the report to the user, and offer to capture the plan as tracked work (e.g. `KANBAN_BOARD.md` / `IDEAS.md`) or a saved report file.
