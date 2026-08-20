# Kanban board

Flow view only — one-line cards (title + link to the task's doc where one exists); the column owns
status. Detail lives in task docs (the brief's §task-docs mechanics), raw ideas in [IDEAS.md](IDEAS.md), completed
work in [DONE.md](DONE.md).

## Doing
- Rename sweep: promode → opinionate on living surfaces (T-0b) — [task 55](tasks/55-rename-sweep.md)

## Ratified 2026-08-20 (owner: "just go") — §9 queue from the [architecture draft](docs/design/2026-08-20-multiharness-architecture.md)
- Create + seed `opinionate` repo (T-0a) — **blocked: needs empty private repo or gh CLI** (owner)
- Register formats + integrity checker (T-2a) — after 55
- ⚙-block migration to analysis registers, word-labels (T-2b) — after T-2a
- Goals extraction (T-2) — after T-2b
- CC enablement probe (T-4a) · Codex gap probes (T-5a) — after 55
- CC + Codex playbooks (T-4b/5b) — after gates
- README rewrite from ratified positioning (T-0c) — after 55
- Dogfood reconcile (T-7) · corpus sync + decision node (T-8) — tail

## Ready
- Grok record completion — **user-gated**: owner is arranging a paid Grok account; then run `scripts/probes/grok/run.sh` (lands the nine account-refused rows + probes 12/13; converts task 51's [DEV-RUN]/[NO PASS] claims) — see [run notes](scripts/probes/grok/findings/2026-08-20-grok-1.0.5-run-notes.md)
- Add worktree.baseRef: "head" to .claude/settings.json (O6) — see [audit](docs/audits/2026-07-07-methodology-audit.md)
- Fix M6 phantom home — drop "(migration note)" at opinion-register.md:18 (M6) — see [audit](docs/audits/2026-07-07-methodology-audit.md)
- Remove 2 stale worktrees: lucid-agnesi (safe), amazing-dirac (--force, needs confirm) (O6) — see [audit](docs/audits/2026-07-07-methodology-audit.md)
- Add check-shared-principle-checksums.sh + wire into check-hooks.sh & CI (P2,P11) — methodology-lead — see [audit](docs/audits/2026-07-07-methodology-audit.md)
- Write opinionate's own docs/product/PERSONAS.md (PD3 on itself)
- README honesty pass — outcome claims → flagged hypotheses (PD4/PD6)
- Run external A/B of the core efficacy thesis (O32 outward)
- Harden engineer-def commit/report discipline (P12/P17 AAR finding)
- Runtime-verify CTO inherit + sub-Fable consent check in a fresh session
