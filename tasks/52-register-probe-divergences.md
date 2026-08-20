# Task 52 — Amend register ⚙ facts for the two 2.1.237 probe divergences

## Brief

- **Orient** — Task 49's probe run (findings record: `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md`; task doc: [49](49-harness-probe-scaffold.md)) found two divergences between the opinion register's Harness-pinned facts and Claude Code 2.1.237 behaviour. Sync runbook: `runbooks/sync-a-shared-principle.md`; register: `plugins/promode/docs/opinion-register.md`.
- **Specify** — Two amendments, each syncing **all** homes of the touched fact (M2/M3 — rationale travels; grep for cross-references before declaring done):
  1. **SessionStart never fires for a subagent on 2.1.237** — subagents get no SessionStart at all, so brief isolation holds by a *stronger* property than the register records (no event to leak through, rather than a filtered one). Amend: the register's O43/M5-adjacent wording where it describes the `agent_id`-gated SessionStart mechanism; the doc-comment premise in `scripts/check-hook-agent-gating.sh`; any decision-node cross-refs (`docs/decisions/2026-07-context-monitor.md` provenance noted in the findings record). **Do NOT remove the `agent_id` gate in `plugins/promode/hooks/promode-main-context.sh`** — it stays as belt-and-braces (cheap; `agent_id` remains the documented discriminator on `SubagentStop`); record that decision where you amend.
  2. **`verify` is not a bundled skill on 2.1.237** — it's a *project* skill at `.claude/skills/verify/SKILL.md`, written by the built-in `run` skill on first successful build-and-drive. Pending ratification (see State), amend V6's "the harness's built-in `/verify` skill" wording + `plugins/promode/agents/verifier.md`'s corresponding clause so the verifier's first move in a repo without the skill is to grow it via `run` (or drive the app directly), escalating only when that fails — not escalating on mere absence.
  Every amendment cites the findings record as provenance with the date + binary version.
- **Why** — A register that states a superseded harness fact trains agents to build on it (the exact decay the ⚙ discipline exists to catch); and a verifier that escalates on every fresh repo is a broken default. Divergences were deliberately *not* acted on by the probe task (a divergence is evidence, not a register edit) — this task is the ratified-change half.
- **Verified vs assumed** — Verified: both divergences, live, harness-recorded evidence, 2.1.237 (see findings record for per-probe evidence). Assumed: no other home of these two facts exists beyond those greppable by slug/keyword — verify by search, not by this list.
- **Not / exit** — Do NOT re-run probes; do NOT amend any other register item; item 2 blocked until the user ratifies the V6 rewording (recommendation is drafted — await the main agent's go). Exit: amendments committed, homes-synced, Outcome recorded.

## State (Active-State Index)

- **Unresolved errors** — none
- **Open constraints** — **ON HOLD (2026-08-20): task 49 got a REWORK whose blocking findings hit both divergences' evidence** — probe 16's `diverged` verdict overreaches its evidence (mechanism claim was inference) and probe 04 established only "no SessionStart on the four registered source matchers", not "none at all". This brief's divergence statements must be re-checked against the CORRECTED findings record before dispatch; amend the brief if the rework changes either claim. Item 2 (V6/verifier) additionally requires user ratification before execution
- **Established facts** — gate stays (belt-and-braces decision recorded above); original findings record (494c079) is superseded by the rework's regenerated record
- **Pending goals / next step** — blocked on task 49 rework + re-review; then re-check brief against corrected record; then dispatch (item 2 only after ratification)

## Outcome

(filled by the agent on completion)
