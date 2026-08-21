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
