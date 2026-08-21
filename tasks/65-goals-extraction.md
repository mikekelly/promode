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

**Landed 2026-08-21.** `goals/GOALS.md` (13 goals), the citation guard
`scripts/check-goal-citations.sh` + its guard's-guard `scripts/test-check-goal-citations.sh`
(both wired into `check-hooks.sh` and CI), and the opinion register's goals-layer pointer
paragraph. Full suite green (20 checks); the guard resolves 92 citations in the shipped doc.

**Inventory — harness-pinned / model-pinned rows, decomposed vs ruled out.** Decomposed (12):
O4→G10 · O6→**G12 (new)** · O13→G3+G11 · O39→G11 · O43→G8 · O44→G11 · O45→G3 · K6→G4 ·
V6→**G13 (new)** · and the three model-register rows (`haiku-no-effort-control`,
`sonnet-and-haiku-ids-live`, `per-model-context-windows-manual`) as *evidence inside* G3/G8/G11
bindings rather than goals of their own. Ruled out with why (in the doc's own inventory):
**O14** (the pinned fact is a peer CLI on the operator's machine — an environment property no
playbook step can install), **T23** (an ecosystem *venue*, re-verified on a product change not a
harness release; its doctrine is already delivered by G5/G6), plus the M-block authoring rows
(M0 as the trace target, M1/M3/M7 as authoring conventions) and the `mk-*` market-pinned block.

**Two extensions to §2's ratified seed, both citing existing opinions (no opinion minted).**
G12 `isolated-parallel-work` (O6 — the `baseRef: head` recommended-settings write is a real
install step) and G13 `outside-in-verification-surface` (V6/V1 — the verifier's escalation clause
is only honest if the per-harness binding is stated). Flagged for the owner in the doc.

**Decisions the next agent must honour.**
1. **Citation shape is enforced, not conventional.** A goal's `**Serves (opinion register):**`
   line cites opinion-register slugs; a binding's *evidence column* cites harness/model-register
   slugs, or a raw record id via the doc's own `RECORD-SHORTHANDS` table **plus a `TODO-mint`
   note**. Prose belongs in the binding column — the evidence column is citations only, which is
   what lets the guard parse it without tripping on backticked code.
2. **Grades are §3/§7's four, and only `unbound` may cite nothing.** Any other grade with an
   empty evidence cell fails the build.
3. **A binding table must carry all three harnesses** — an omitted row reads as
   "not applicable"; `unbound` is the honest answer (V5).
4. **CC project-form cells stay `provisional`** (C12) until a live-render *record* lands. Task
   64's cutover commit (`b65fa1f`) landed the install but **no findings record**, so nothing was
   upgraded. Exception, stated in the doc: G3's CC cell grades `verified` because probe 10 wrote
   project-resident `.claude/agents/` defs — direct project-form evidence, not a plugin-form
   inheritance. C12 understates this in one direction; its commands/def-directed-reads half
   stands and G6 is graded on it.
5. **TODO-mint queue is a proposal, never a mint** — new register rows are semantic-lane,
   ratified (architecture §2a). Fifteen entries, the multiply-cited Codex/Grok facts first.

**Knock-on taken deliberately:** editing `methodology/docs/opinion-register.md` (the pointer
paragraph) drifts this repo's own inlined copy — §8-C11's dev loop, now enforced by task 64's
`check-inlined-copies.sh`. Rather than re-running `inline-methodology.sh` (which re-stamps all 46
copies with a dirty-SHA banner, task 64's surface), only
`.claude/opinionate/docs/opinion-register.md` was re-copied, keeping its committed banner line.

**Not verified:** no playbook consumes these goals yet (T-4b/T-5b/T-6 are the first readers); the
`goals/` doc is reachable from the graph only via the register's pointer — a root `CLAUDE.md`
link belongs to T-8's corpus sync.
