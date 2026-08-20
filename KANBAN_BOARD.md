# Kanban board

Flow view only — one-line cards (title + link to the task's doc where one exists); the column owns
status. Detail lives in task docs (the brief's §task-docs mechanics), raw ideas in [IDEAS.md](IDEAS.md), completed
work in [DONE.md](DONE.md).

## Doing
- Register formats + integrity checker (T-2a) — [task 56](tasks/56-register-formats.md)
- CC enablement probe + renamed-plugin load verify (T-4a) — [task 57](tasks/57-cc-enablement-probe.md)
- Codex gap probes: hook-trust, Stop injection, skills (T-5a) — [task 58](tasks/58-codex-gap-probes.md)
- README rewrite from ratified positioning (T-0c) — [task 59](tasks/59-readme-rewrite.md)

## Ratified 2026-08-20 (owner: "just go") — remaining §9 queue from the [architecture draft](docs/design/2026-08-20-multiharness-architecture.md)
- Create + seed `opinionate` repo (T-0a) — **blocked: needs empty private repo or gh CLI** (owner)
- **Root-goal restatement (M0) + coherence sweep — owner ruling** — [task 61](tasks/61-root-goal-coherence.md) — after 60 lands (register collision)
- Goals extraction (T-2) — after T-2b
- CC + Codex playbooks (T-4b/5b) — after 57/58 + T-2
- Promode archive pointer (T-0d) — after 59 + repo seeded
- Real-consumer reconcile (T-7) — **owner-designated target: `~/code/overlay-mono`** (existing CLAUDE.md/AGENTS.md/.claude — exercises never-clobber + real goals; this repo's self-dogfood secondary) · corpus sync + decision node (T-8) — tail

## Ready
- Grok record completion — **user-gated**: owner is arranging a paid Grok account; then run `scripts/probes/grok/run.sh` (lands the nine account-refused rows + probes 12/13; converts task 51's [DEV-RUN]/[NO PASS] claims) — see [run notes](scripts/probes/grok/findings/2026-08-20-grok-1.0.5-run-notes.md)
- Add worktree.baseRef: "head" to .claude/settings.json (O6) — see [audit](docs/audits/2026-07-07-methodology-audit.md)
- Fix M6 phantom home — drop "(migration note)" at opinion-register.md:18 (M6) — see [audit](docs/audits/2026-07-07-methodology-audit.md)
- Remove 2 stale worktrees: lucid-agnesi (safe), amazing-dirac (--force, needs confirm) (O6) — see [audit](docs/audits/2026-07-07-methodology-audit.md)
- Write opinionate's own docs/product/PERSONAS.md (PD3 on itself) — **routes to CPO** (positioning F2; README currently names the gap in its honesty ledger)
- Positioning follow-ups: seed docs/marketing/ from the ratified node (F3) · name-collision sweep (F4)
- Run external A/B of the core efficacy thesis (O32 outward)
- Harden engineer-def commit/report discipline (P12/P17 AAR finding)
- Runtime-verify CTO inherit + sub-Fable consent check in a fresh session
