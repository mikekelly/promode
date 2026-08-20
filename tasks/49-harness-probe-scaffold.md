# Task 49 — Harness probe-suite scaffold + Claude Code suite

## Brief

- **Orient** — Context: promode is exploring a multi-harness redesign (design goals + per-harness install playbooks, distributed by URL — conversation of 2026-08-20). Playbooks need *live-verified* harness constraints; the register's Harness-pinned (⚙) block is the Claude Code inventory of such facts, last verified against Claude Code 2.1.202–2.1.217 — the installed binary is now **2.1.237**, so a re-probe is due on its own merits. Read: the opinion register's "Harness-pinned (⚙)" block (`plugins/promode/docs/opinion-register.md`), and [docs/research/2026-08-20-harness-surfaces-survey.md](../docs/research/2026-08-20-harness-surfaces-survey.md) for what the sibling suites (tasks 50–51) will need — the conventions minted here must serve them too.
- **Specify** — Two deliverables. (1) **The probe-suite convention**: a committed layout under `scripts/probes/<harness>/` where each probe is a small deterministic script (scaffold a scratch project with sentinel strings → drive the CLI headless → parse → emit a finding), plus a per-harness runner that executes the suite and writes a **dated findings record** (one markdown file per run, stamping CLI binary + version, date, per-probe verdict: confirmed / diverged / inconclusive, with raw evidence quoted). Decide and document the findings-record home and format — this is a corpus convention, so it's minted here, before tasks 50–51 consume it (O22). (2) **The Claude Code suite**: probes covering the register's ⚙ inventory that can be driven headless (`claude -p` etc.) — at minimum: CLAUDE.md reach into subagents, SessionStart `agent_id` gating, the effort-dispatch constraint facts (a)–(f), `model: inherit` resolution, `@`-import semantics, hook-output 10k cap behaviour, Stop-hook facts, probes P1–P5 where scriptable. A ⚙ fact that cannot be scripted headless is recorded in the findings record as "manual-only" with the manual procedure named — not silently dropped. Success: `scripts/probes/claude-code/run.sh` (or equivalent) runs green end-to-end and a findings record for 2.1.237 exists.
- **Why** — Discovery must harden into determinism (P7): one-off manual probes evaporate; a committed suite is re-runnable on every harness upgrade, and it *becomes* the on-harness "verify" half of the future install playbooks. The convention is minted here so the Codex/Grok suites don't force a retrofit sweep.
- **Verified vs assumed** — Verified today (2026-08-20, 2.1.237 era, informal session probes): CLAUDE.md + `@`-imports reach subagents; SessionStart brief withheld from subagents; docs state no exclusion knob exists and project-local SessionStart hooks receive `agent_id`. Assumed: the remaining ⚙ facts still hold on 2.1.237 (changelog unchecked); `claude -p` headless is sufficient to drive every probe.
- **Not / exit** — Do NOT probe Codex or Grok (tasks 50–51); do NOT modify `~/.claude` global config — probes run against scratch projects in a temp dir, with any probe-local settings scoped there; do NOT rewrite the register (report divergences in the findings record; the register update is a separate dispatch). Exit: suite committed, findings record for 2.1.237 committed, conventions documented (a short README in `scripts/probes/`), Outcome recorded below.

## State (Active-State Index)

- **Unresolved errors** — none
- **Open constraints** — probes must be cheap (small prompts, minimal runs — they burn real tokens); scratch dirs only; never mutate this repo's state or global harness config
- **Established facts** — installed: claude 2.1.237; register ⚙ facts last verified 2.1.202–2.1.217
- **Pending goals / next step** — dispatch to senior-engineer; tasks 50–51 consume the convention minted here

## Outcome

(filled by the agent on completion)
