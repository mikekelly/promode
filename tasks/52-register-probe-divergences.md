# Task 52 — Register amendments from the 2.1.237 probe findings

> Re-scoped 2026-08-20 after task 49's full review cycle (REWORK → fixes → APPROVED → should-fix batch). The original brief's two "divergences" resolved in opposite directions; this brief supersedes it against the corrected findings record.

## Brief

- **Orient** — Source of truth: `scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md` (regenerated after the should-fix batch, commit `de35cd2`) + the probes themselves for evidence detail. Sync runbook: `runbooks/sync-a-shared-principle.md`; register: `plugins/promode/docs/opinion-register.md`. Cite the findings record (date + binary version) as provenance in every amendment.
- **Specify** — Three amendments, each syncing **all** homes of the touched fact (M2/M3 — rationale travels; find homes by grep, not from this list; likely homes include root `CLAUDE.md`, the register's ⚙ block, `scripts/check-hook-agent-gating.sh` doc comments, `plugins/promode/docs/main-agent-delivery.md`, `docs/decisions/2026-07-context-monitor.md` cross-refs):
  1. **SessionStart/SubagentStart (probe 04, the one `diverged`).** On 2.1.237 SessionStart never fires for a subagent's own session (bounded claim, three controls: wildcard matcher, subagent-ran, recorder-proven-reachable-from-inside via a PreToolUse payload carrying the child's `agent_id`); the subagent-scoped event is now **`SubagentStart`, carrying `agent_id` + `agent_type`**; promode registers nothing on `SubagentStart` (review-verified against `hooks.json`). Amend every home that presents the `agent_id` gate as *the* isolation mechanism: isolation is now structural (no subagent SessionStart exists to leak through); the gate in `promode-main-context.sh` **stays, unchanged**, as belt-and-braces (cheap; guards a regression of this undocumented behaviour; `agent_id` remains the documented discriminator elsewhere) — record that decision + why where you amend. Note the one residual named in the probe: reachability was proven for a PreToolUse hook, not a SessionStart-family hook.
  2. **Subtree `CLAUDE.md` + imports: assumed-unprobed → probed (probe 15).** The register's ⚙ "Assumed-unprobed" paragraph (CRF's guaranteed-load claim rests on it) can now cite live evidence — but n=3 is a rate, not a guarantee. **Before amending, run probe 15 alone with `PROBE_SUBTREE_TRIALS=10`** (its own procedure names this; use the suite's filter mechanism; ~10 cheap subagent runs) and cite the resulting rate. If any trial fails uncontaminated, that is a finding to report, not smooth over.
  3. **⚙ currency refresh.** Update the register's currency block: the 2026-08-20 findings record for 2.1.237 is now the freshest verification evidence. Map probes → register facts honestly: facts the 16 `confirmed` probes cover get the new date; the 12 `manual-only` facts stand on their old dated evidence (say so — do not launder them to the new date); probe 16's `inconclusive` leaves V6 untouched (neither confirmed nor disproven — the earlier V6-amendment idea is withdrawn, record that in the Outcome). Fold in probe 17's refinement (the `@`-import boundary is **location, not path style** — absolute paths inside the project load; `@../` escape untested, named in the probe) and probe 18's re-verification of the `CLAUDE_CODE_SUBAGENT_MODEL`-outranks-frontmatter order.
  After amendments: `scripts/check-hooks.sh` green.
- **Why** — A register stating superseded harness facts trains agents to build on them — the exact decay ⚙ exists to catch; and this is the first register update driven by the new probe suite, so its provenance pattern (cite the findings record) sets the precedent the multi-harness redesign depends on. Divergence evidence was deliberately kept out of the probe task (a divergence is evidence, not a register edit); this is the ratified-change half.
- **Verified vs assumed** — Verified: everything above marked with a probe number, live on 2.1.237, harness-recorded (see the record's per-probe evidence + disclosed testimony-reliance notes). Assumed: the home lists above are complete — verify by grep; that no consumer outside this repo depends on the old "gate does the isolating" wording.
- **Not / exit** — Do NOT touch `promode-main-context.sh`'s gate logic; do NOT amend any register item the record doesn't evidence; do NOT re-run the full probe suite (only the probe-15 trials run above — real tokens). Concurrent-work rule: tasks 50/51 are writing `scripts/probes/{codex,grok}/` in this same checkout — stage only your own paths explicitly (`git add <paths>`, never `-A`/`-u`); retry on transient `index.lock`. Exit: amendments committed, homes-synced, checks green, Outcome recorded.

## State (Active-State Index)

- **Unresolved errors** — none
- **Open constraints** — probe-15 n=10 run before flipping the assumed-unprobed note; staging discipline (shared checkout)
- **Established facts** — findings record final at `de35cd2` (16 confirmed · 1 diverged · 1 inconclusive · 12 manual-only); gate stays; V6 stands
- **Pending goals / next step** — dispatch now; unblocked by 49's closure

## Outcome

(filled by the agent on completion)
