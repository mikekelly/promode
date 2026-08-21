# Task 65 — Goals extraction: `goals/GOALS.md` (T-2)

## Brief

- **Orient** — Spec: architecture draft rev 7 `docs/design/2026-08-20-multiharness-architecture.md` **§2** (goals = a new layer in the traceability spine: register opinion → goal → install step → verify step → alignment status; the ~11-row seed inventory with per-harness bindings; the §2 citation rule — bindings cite **harness-register slugs** wherever one exists, raw probe ids only slug-less with a second-consumer minting trigger; provisional grades per §7) and §6.5's G-row updates (G1/G6/G9 after the inlining rulings). Paths after task 63: register + analysis registers under `methodology/docs/`. Precondition: task 63 landed (paths final); task 64 may run in parallel (disjoint surface).
- **Specify** — Author `goals/GOALS.md`: harness-free goal rows (slug, statement, the register rows it serves, **why**), each with a per-harness binding table (Claude Code / Codex / Grok) whose cells carry binding grade (`verified` / `provisional` / `degraded` / `unbound`) and cite harness-register slugs (or model-register slugs, or a findings-record probe id where no slug exists — then add a TODO-mint note); Grok cells cite the provisional rows honestly; **the CC project-form cells are `provisional` until task 64's live-render record lands (C12)** — say so per cell, never upgrade from the plugin-form evidence. Only delivery-mechanics opinions decompose into goals; pure-opinion rows travel in the role prompts unchanged — the inventory must state, for every harness-pinned/model-pinned register row, whether it decomposed or was ruled out and why. Add the register's pointer paragraph to the goals layer (one idea, one home — the register cites, never forks). Extend `scripts/check-register-integrity.sh` (or a sibling, TDD) to verify goal-binding citations resolve to existing register slugs — red fixture first. Success: every goal cites real slugs; checker green; `check-hooks.sh` green; Outcome inventory of decomposed vs ruled-out rows.
- **Why** — Goals are what the runbook and playbooks cite; a playbook step with no goal is superfluous or the goals are stale (PD5 applied to the framework itself) — and the slug-citation rule is what keeps every binding currency-checked rather than silently rotting.
- **Verified vs assumed** — Verified: §2's seed table (CTO, ratified); analysis registers live with integrity checking. Assumed: §2's seed inventory is complete — audit every harness-pinned/model-pinned row, don't trust the seed.
- **Not / exit** — NOT the playbooks or `INSTALL.md` (T-4b/5b/T-3 consume this); NOT new register opinions (a goal needing a missing opinion → flag for the owner); no prose forked from the register or findings. Exit: committed with **explicit pathspecs**, checkers green, Outcome recorded. CR review follows (the reviewer checks loss/fork/citation discipline).

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — blocked on task 63; pathspec commits; C12 provisional discipline
- **Established facts** — rev 7 §2 is the spec; 36 harness/model-register rows exist with per-fact dates
- **Pending goals / next step** — high-level-worker (authoring) + mid-level-engineer (checker) or one senior-engineer; then CR; T-3 + playbooks follow

## Outcome

(filled by the agent on completion)
