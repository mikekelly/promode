# Task 91 — post-AAR sync under owner ruling 9 (findings generalised to opinion altitude)

## Brief
- **Orient** — `KANBAN_BOARD.md` §Owner rulings item 9 (verbatim, incl. the refinement: a procedure-shaped finding is a symptom of an opinion gap at altitude; three outcomes) and the AAR outcomes (a)–(f) recorded there; `docs/audits/2026-08-21-wave-aar-evidence.md` (the evidence per finding); register rows O30 `aar-meta-and-actionable`, O6 `worktree-isolation-conditional`, F8, T2, F5, F7, O38, M2; the brief `methodology/OPINIONATE_MAIN_AGENT.md` §after-action-review and §background-delegation (worktree bullet) — chunk sizes via `scripts/check-hook-output-limits.sh`; `methodology/agents/agent-analyzer.md` (AAR evidence role); `runbooks/sync-a-shared-principle.md`; `scripts/check-shared-principle-checksums.sh` (engineer body ×2, worker body ×4, §reporting ×7, §behavioural-authority ×5, §TDD ×3, "Maintaining orientation" ×4 — any edit to a family member must be applied to every member); `goals/GOALS.md` G12 (isolation, per-harness how). Ready nits to fold in: the register's placement rule gains a half-line that id no longer implies position in a block with a non-foundation head (O49); `scripts/check-hook-chunk-boundaries.sh`'s fence tracker — a lone `~~~` inside a backtick fence sticks the toggle (apply CommonMark's open/close rule, red-first).
- **Specify** — (1) **O30** gains ruling 9's clause at opinion altitude (a procedure-shaped finding is a symptom; three outcomes; the procedure is the clue not the rule), `derives-from` += F6, F9; dated note (M3); the brief §after-action-review and `agent-analyzer.md` carry it in their own voices (decisions, not mechanics). (2) **O6** restated: isolation is the *default* for parallel work — one task, one isolated checkout from current head, merged back deliberately; the shared tree is for chained work done serially — harness-free (slug unchanged; dated note quoting the old text; `· mechanism: → G12`); the brief's worktree bullet follows (this reference implementation's mechanism — `worktree.baseRef: "head"` — stays named there, ruling 4). (3) Run **(a), (b), (e), (f)** through the three outcomes and record the verdict per finding in the Outcome: (a) "a deterministic checker must be shown able to fail on the real tree" vs T2 — does T2 reach the engineer defs and cover guards, or is it a homes fix / a one-clause sharpening of T2?; (b) "a durable record's claims about itself are measured when written" vs F8/P1 — P1 is in SE/ME/WK; is the durable-record case a sharpening of P1 (one clause, durable records only) or already held?; (e) "a negative result is evidence only when the instrument was shown able to produce a positive" vs F8/P1 — same test; (f) "a role executes its own brief; nested dispatch only for a bounded sub-question" vs F5/F7/O38 and the engineer body — held, unhomed, or missing? Mint or sharpen **only at altitude**, never a procedure; a homes fix is a homes-column edit + the def sentence; "held" means no edit and the evidence cited. (4) (d) no change. (5) The two Ready nits. Re-inline + `./scripts/check-alignment-node.sh --write-manifest` in the same commit as any `methodology/` edit; all guards green; `CLAUDE.md` ≤ 50 lines if touched.
- **Why** — the wave's AAR produced six procedure-shaped findings; ruling 9 says the reflex to write them down is F6's tutorial trap by another door, and that each is a symptom of an opinion gap to be found at altitude — this task is the first application of that rule, and its per-finding verdicts are the precedent.
- **Verified vs assumed** — *Verified:* the rulings and AAR evidence. *Assumed:* the three-outcome test is applied by reading the failing role's actual prompt (the def / the delivered brief), not the register alone — state which prompt you read per finding.
- **Not / exit** — no playbook edits; pathspec commits (one per numbered item); `date` before dating; no `git stash`; you are the only agent writing; kill background processes; Outcome recorded with the per-finding verdict table. Fresh reviewer, then main-agent ratification (O33).

## State (Active-State Index)
- **Unresolved errors** — none · **Open constraints** — altitude only; checksum families; M4 · **Established facts** — ruling 9; outcomes (a)–(f) · **Pending goals / next step** — dispatch

## Outcome

### Item 4 — finding (d), receipt-confirmed steers: **no change** (outcome 1)

Verdict recorded before the rest of the Outcome, since "no change" is a result that has to be
written down to be a decision rather than an omission.

- **Failing role: none.** (d) is the one AAR item that proposes *keeping* a practice, so ruling 9's
  three outcomes resolve at (1) without an edit: the wave's own evidence is 24 receipt-confirmation
  requests, 24 confirmations (`docs/audits/2026-08-21-wave-aar-evidence.md` §4), against 2 pre-wave
  incidents (1 lost, 1 delivered-but-unacted) before the practice existed — a clean before/after that
  says the gap it was designed for is closed.
- **Nothing minted, nothing sharpened.** The mechanism it guards against is already banked as a
  harness fact (`harness-register.md` row `cc-sendmessage-queued-to-running-agent-lost-manual`, cited
  from O5's mechanism clause) and the brief's §background-delegation already states the queued-to-next-
  tool-round behaviour. A register row saying "ask for receipt confirmation" would be the procedure
  ruling 9 forbids — the opinion above it (O5: re-use established context; F8: the confirmation is the
  evidence that the steer landed) is already stated and already reaches the orchestrator.
- **Deliberately not taken:** the evidence pass's §5 suggestion of a pointer from `B§background-delegation`
  to "the wave AAR transcript-derived confirmation rate" as a citable precedent. It is a mechanism
  pointer into a dated audit doc, it costs brief budget under M4, and the practice it would justify is
  already the default behaviour — flagged here rather than added.
