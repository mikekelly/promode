# Task 51 — Grok Build probe suite

## Brief

- **Orient** — Follows the probe-suite convention minted by task 49. Evidence base: [docs/research/2026-08-20-harness-surfaces-survey.md](../docs/research/2026-08-20-harness-surfaces-survey.md) §2 — docs-derived, unverified on a binary, and read from `main` while the installed binary re-versioned from 0.2.106 to **grok 1.0.5**: doc/binary skew is expected and every mismatch is a finding, not an annoyance. Useful native tooling: `grok inspect` (lists loaded instruction files + token counts). Headless: verify the non-interactive invocation (`--agents <JSON>` is documented for inline defs) as a first step.
- **Specify** — A `scripts/probes/grok/` suite + dated findings record answering, at minimum: (1) do orientation files (AGENTS.md/CLAUDE.md/project rules) reach a spawned subagent session? (2) can a **primary-session agent definition** (`.grok/agents/*.md`, or `GROK_AGENT`) carry the orchestration system prompt — the candidate binding for main-agent-only brief delivery, given `SessionStart` stdout is documented-ignored; confirm the stdout-ignored fact while at it; (3) the `.grok/agents/*.md` frontmatter schema in practice (docs have no dedicated page — establish the working field set empirically); (4) **Claude-compat bleed**: in a scratch project shaped like a Claude Code promode install (`CLAUDE.md`, `.claude/rules/`, `.claude/agents/`, `.claude/skills/`), exactly which pieces does Grok pick up (use `grok inspect`), incl. whether `~/.claude/hooks.json` compat actually fires; (5) model/effort resolution across spawn override → role → persona → parent, and whether personas' `<system-reminder>` injection works as documented; (6) `web_fetch` URL-entry: can a pasted GitHub raw URL be fetched and followed under default config; (7) project-hook trust-gating non-interactively (`--trust` / `trusted_folders.toml`). Success: findings record with per-probe verdicts + raw evidence, stamped grok version.
- **Why** — Grok inverts Claude Code/Codex on the injection question (isolation free, injection absent), so its playbook binding is genuinely different — probe 2 decides it. Probe 4 matters beyond the playbook: Grok's compat mode reads Claude-shaped files, so any repo carrying a Claude Code promode install is *already* partially loaded by Grok — the cross-harness-bleed constraint must be measured, not guessed.
- **Verified vs assumed** — Verified: survey §2 accurately quotes the `main`-branch docs (2026-08-19). Assumed until this task: that grok 1.0.5 matches those docs at all (major version jump since); that headless mode supports subagent spawning; that the auth tier permits the needed features.
- **Not / exit** — Do NOT run grok against this repo's real checkout until probe 4 establishes what it slurps — scratch dirs first, always; do NOT write the playbook; global `~/.grok` config untouched except additive `promode-probe-*`-namespaced files, removed after (residue recorded); minimal runs — real tokens on the user's xAI account. Escalate on auth/entitlement blocks. Exit: suite + findings record committed, Outcome recorded below.

## State (Active-State Index)

- **Unresolved errors** — none
- **Open constraints** — blocked on task 49's convention; scratch-first rule (probe 4 before any in-repo use); token-cost discipline
- **Established facts** — grok 1.0.5 installed + auth'd (binary was 0.2.106 at research time — skew expected); survey §2 is the docs baseline
- **Pending goals / next step** — dispatch after task 49 lands; can run in parallel with task 50

## Outcome

(filled by the agent on completion)
