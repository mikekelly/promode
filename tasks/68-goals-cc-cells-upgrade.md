# Task 68 — upgrade the Claude Code binding cells in `goals/GOALS.md` on task 64's project-form evidence

## Brief
- **Orient** — `goals/GOALS.md` (reading rules, RECORD-SHORTHANDS, the `(caveat)` convention, the per-goal binding tables; the CC cells held `provisional` because the evidence was plugin-form — G1/G5/G6/G8/G9 were named, check all thirteen); `methodology/docs/harness-register.md` rows landed by task 64 — `cc-project-*` (five rows, probes 21–24, all `confirmed`) — and the record `scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md`; `docs/design/2026-08-20-multiharness-architecture.md` §7 rule 2 (what `verified` requires) and C12; `scripts/check-goal-citations.sh` (must stay green — it rejects a raw probe id where a slug covers the fact, and a `verified` cell resting on a `manual-only` citation without `(caveat)`).
- **Specify** — one pass over every CC cell: where a `cc-project-*` row now evidences the project-resident mechanism the cell binds, upgrade the grade to `verified` and cite the row (slug, not raw id); where the new rows do *not* cover the cell's mechanism, leave the grade and say in the cell's note why not (which fact is still plugin-form or manual-only). Add one dated line to the doc's change log / inventory naming the upgrade and its evidence. Acceptance: `scripts/check-goal-citations.sh` green; `scripts/check-hooks.sh` green; every changed cell cites a row whose `observed:` text actually covers the mechanism named in the goal (quote the covering clause in your Outcome per cell — this is the check the reviewer will redo).
- **Why** — the goals layer is the middle of the traceability spine; a cell graded below its evidence understates what the CC binding can claim (the README's harness table and the playbooks read from here), and a cell graded above it is the laundering this layer exists to prevent. Task 64 earned the upgrade; the judgement per cell is whether the row's *observed* fact is the goal's mechanism, not a neighbour of it.
- **Verified vs assumed** — *Verified:* probes 21–24 confirmed on 2.1.237 (record + rows, reviewer-approved `c61eaf7`). *Assumed:* none of the thirteen CC cells binds a mechanism that needs a Stop-hook or context-monitor probe in project form — check `cc-stop-*` rows' form before upgrading G8's kin.
- **Not / exit** — touch only `goals/GOALS.md` (and nothing under `methodology/`, `.claude/`, registers, records). Pathspec commit. Another agent is building `INSTALL.md` + `docs/opinionate/ALIGNMENT.md` + `scripts/check-alignment-node.sh` — not yours. Kill any background process before reporting. Exit: acceptance met, Outcome recorded with the per-cell evidence quotes.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — guard-green; slug not raw id; `(caveat)` rule
- **Established facts** — five `cc-project-*` rows, all confirmed; 13 goals
- **Pending goals / next step** — per-cell pass → Outcome

## Outcome
**Done 2026-08-21.** One pass over all thirteen Claude Code cells in `goals/GOALS.md`. Three
upgraded to `verified` on task 64's `cc-project-*` rows, four left below `verified` with the
reason now stated in the cell, six already `verified` on mechanisms that never depended on the
carrier form (G2, G3, G4, G7, G10, G11 — untouched). Scope amendment mid-task (task 67 landed
`57e34a1`): the three upgrades are mirrored in `docs/opinionate/ALIGNMENT.md`'s goal rows with a
dated log entry, since `check-alignment-node.sh` fails on a grade that differs from GOALS.md.

**Per-cell, with the covering `observed:` clause quoted (the reviewer's re-check):**

| cell | before → after | covering row + quoted clause, or reason left as-is |
|---|---|---|
| G1 `main-brief-delivery` | provisional → **verified** | `cc-project-resident-binding-delivers` — "a real session loaded this repository's project-resident .claude/ binding — no plugin involved — delivered all 6 brief chunk(s) as SessionStart hook output (longest 9758 chars, under the 10k cap) … with exactly the 7 hook(s) .claude/settings.json registers and no others". The cell's mechanism is the project-resident `SessionStart` hook emitting the brief in registered chunks; the clause is that mechanism, in that form, including the isolation control |
| G2 `register-availability` | verified (unchanged) | mechanism is the root `CLAUDE.md` `@`-import, not a `.claude/` carrier — no `cc-project-*` row bears on it, and none was needed |
| G3 `pre-baked-tier-ladder` | verified (unchanged) | already graded on project-form evidence (the frontmatter probe wrote `.claude/agents/`) |
| G4 `knowledge-graph-root-loads` | verified (unchanged) | orientation-file loading, not a carrier-form question |
| G5 `subagent-methodology-delivery` | provisional → **verified** | `cc-project-resident-binding-delivers` — "made all 19 agent definition(s) dispatchable by name" (the roster-scale render the cell was explicitly waiting on). Two hazards added, both `confirmed`: `cc-project-agent-names-unnamespaced` — "Project .claude/agents/ defs are exposed for dispatch under their bare frontmatter name, in one flat list with the harness's own built-ins — no project namespace prefix"; `cc-project-agent-name-colon-not-exposed` — "did NOT expose the colon-named def under any name — the colon in a project def's name: makes it undispatchable" |
| G6 `non-voluntary-capability-surfaces` | provisional → **verified** | `cc-project-command-namespace-from-path` — "the nested fixture was exposed as 'probens:nested24' and the flat one as plain 'flat24' with no prefix — a project command's namespace comes from its directory"; `cc-project-def-directed-relative-read` — "a project-resident .claude/agents/ def directed a read of `.claude/opinionate/docs/probe-routed-doc.md` and the subagent echoed the sentinel that exists only inside that file". Those are the cell's two halves. The retired `cc-plugin-root-expands-in-agent-def` citation was dropped (its own register row says it is no longer load-bearing, and the project row is its named replacement); `cc-plugin-commands-args-and-root` stays cited as the `$ARGUMENTS` residual (plugin-form; `/opinionate:audit` does use `$ARGUMENTS`), `cc-commands-model-invocable-manual` now carries `(caveat)` |
| G7 `audit-runs-off-main-context` | verified (unchanged) | nested fan-out, not a carrier-form question |
| G8 `occupancy-surfaces-at-bands` | provisional (unchanged) | **carrier half discharged, tail not.** `cc-project-resident-binding-delivers` added for the carrier — "with exactly the 7 hook(s) .claude/settings.json registers and no others" (this repo's settings register 6 `SessionStart:startup` + 1 `Stop`). Still provisional because the band arithmetic and debounce tail — `cc-stop-injection-attachment-type-manual`, `cc-compact-boundary-entry-manual`, `cc-genuine-prompt-discriminator-manual`, `per-model-context-windows-manual` — is `manual-only`/docs-read, which §7 rule 2 puts below `verified`, and no `cc-project-*` row touches it |
| G9 `install-hygiene-and-trust` | provisional (unchanged) | **partial coverage.** `cc-project-resident-binding-delivers` added for the repo-scoping half — "a real session loaded this repository's project-resident .claude/ binding — no plugin involved". Held down by the two things the record does not touch: the trust act still cites only `cc-enable#19-settings-declared-plugin-enablement` (retired plugin-enablement form, no `cc-project-*` replacement), and idempotence is unmeasured on any form |
| G10 `background-delegation-protocol` | verified (unchanged) | dispatch defaults, not a carrier-form question |
| G11 `frontier-tier-routing` | verified (unchanged) | model resolution, not a carrier-form question |
| G12 `isolated-parallel-work` | provisional (unchanged) | no `cc-project-*` row bears on worktree isolation — a dispatch-time feature; `cc-worktree-baseref-head-manual` stays `manual-only`. Reason now in the cell |
| G13 `outside-in-verification-surface` | provisional (unchanged) | no `cc-project-*` row bears on skill bundling — a harness-provisioning question; `cc-verify-skill-bundling-inconclusive` stays `inconclusive`. Reason now in the cell |

**Also changed in `goals/GOALS.md`, for coherence:** standing reading rule 1 carries the dated
line naming the three upgrades and their evidence (the doc has no separate change log); the
caveat-marker count "Three cells … G3, G7 and G10" → "Four … G3, G6, G7 and G10"; "Flagged for
the owner" item 2 restated — §8-C12 now survives only where no `cc-project-*` row reaches.

**Decisions the next agent must honour:** (a) a carrier-form record discharges only carrier-form
provisionality — G8/G12/G13 are held by facts that no re-render can move, so a future project-form
probe is not a reason to revisit them; (b) G6's `verified` covers commands being *reached* under
their cited names, not argument expansion at execution — that residual is named in the cell and
must survive any rewrite of it.

**Guards:** `scripts/check-goal-citations.sh` green (120 citations), `scripts/check-hooks.sh`
green, `scripts/check-alignment-node.sh` green (73 claims).
