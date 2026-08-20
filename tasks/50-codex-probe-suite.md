# Task 50 — Codex probe suite

## Brief

- **Orient** — Follows the probe-suite convention minted by task 49 (`scripts/probes/` README + the Claude Code suite as the exemplar). Evidence base: [docs/research/2026-08-20-harness-surfaces-survey.md](../docs/research/2026-08-20-harness-surfaces-survey.md) §1 — every Codex fact there is docs-derived and unverified on a binary. Installed: codex-cli 0.148.0, authenticated. Headless driving: `codex exec` (verify the exact non-interactive invocation as a first step).
- **Specify** — A `scripts/probes/codex/` suite + dated findings record answering, at minimum: (1) does a spawned subagent receive the AGENTS.md instruction chain? (sentinel in scratch-project AGENTS.md, subagent instructed to report it); (2) does `SessionStart` fire for a subagent's own session, and does `SubagentStart` injection reach only the subagent? (the brief-isolation facts); (3) are repo-local `.codex/agents/*.toml` custom roles actually honoured (docs-vs-behaviour gap reported in openai/codex#15250), incl. `model` + `model_reasoning_effort` per role; (4) subagent nesting depth; (5) URL-entry reality: under default config (network off, `web_search = cached`), can a pasted GitHub raw URL's content reach the agent at all, and what minimal config change makes it work; (6) the ~2,500-token `additionalContext` threshold + `additionalContextLimit` override; (7) trust-gating in practice: which project-local layers (`.codex/config.toml`, hooks, agents) load before vs after the project is trusted, and what the trust act is non-interactively. Success: findings record with per-probe verdicts + raw evidence, stamped codex-cli version.
- **Why** — These seven facts are the load-bearing inputs to a Codex install playbook (main-agent-only brief delivery, roster-as-role-defs, URL distribution entry). The survey shows the docs cannot answer 1–4; building the playbook on assumptions violates the whole point of the redesign.
- **Verified vs assumed** — Verified: survey facts labelled [D] are what the docs *say* (accurately quoted — the researcher curl-verified against summariser fabrication). Assumed until this task: that any of it matches binary behaviour; that `codex exec` supports the needed headless flows; that the auth session permits subagent spawning and hooks.
- **Not / exit** — Do NOT write the playbook (separate task, post-CTO-draft); do NOT touch `~/.codex` global config except additively with `promode-probe-*`-namespaced files, removed after the run (record any residue in the findings record); scratch projects in a temp dir only; keep runs minimal — real tokens on the user's OpenAI account. Escalate (stop and report) if auth/entitlement blocks a probe — never work around it. Exit: suite + findings record committed, Outcome recorded below.

## State (Active-State Index)

- **Unresolved errors** — none
- **Open constraints** — blocked on task 49's convention; token-cost discipline; no global-config mutation beyond namespaced additive files
- **Established facts** — codex-cli 0.148.0 installed + auth'd; survey §1 is the docs baseline; #15250 is the one known docs-vs-behaviour gap sighting
- **Pending goals / next step** — dispatch after task 49 lands (checkpoint between)

## Outcome

(filled by the agent on completion)
