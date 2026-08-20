# Task 50 — Codex probe suite

## Brief

- **Orient** — Follows the probe-suite convention minted by task 49 (`scripts/probes/` README + the Claude Code suite as the exemplar). Evidence base: [docs/research/2026-08-20-harness-surfaces-survey.md](../docs/research/2026-08-20-harness-surfaces-survey.md) §1 — every Codex fact there is docs-derived and unverified on a binary. Installed: codex-cli 0.148.0, authenticated. Headless driving: `codex exec` (verify the exact non-interactive invocation as a first step).
- **Specify** — A `scripts/probes/codex/` suite + dated findings record answering, at minimum: (1) does a spawned subagent receive the AGENTS.md instruction chain? (sentinel in scratch-project AGENTS.md, subagent instructed to report it); (2) does `SessionStart` fire for a subagent's own session, and does `SubagentStart` injection reach only the subagent? (the brief-isolation facts); (3) are repo-local `.codex/agents/*.toml` custom roles actually honoured (docs-vs-behaviour gap reported in openai/codex#15250), incl. `model` + `model_reasoning_effort` per role; (4) subagent nesting depth; (5) URL-entry reality: under default config (network off, `web_search = cached`), can a pasted GitHub raw URL's content reach the agent at all, and what minimal config change makes it work; (6) the ~2,500-token `additionalContext` threshold + `additionalContextLimit` override; (7) trust-gating in practice: which project-local layers (`.codex/config.toml`, hooks, agents) load before vs after the project is trusted, and what the trust act is non-interactively. Success: findings record with per-probe verdicts + raw evidence, stamped codex-cli version.
- **Why** — These seven facts are the load-bearing inputs to a Codex install playbook (main-agent-only brief delivery, roster-as-role-defs, URL distribution entry). The survey shows the docs cannot answer 1–4; building the playbook on assumptions violates the whole point of the redesign.
- **Verified vs assumed** — Verified: survey facts labelled [D] are what the docs *say* (accurately quoted — the researcher curl-verified against summariser fabrication). Assumed until this task: that any of it matches binary behaviour; that `codex exec` supports the needed headless flows; that the auth session permits subagent spawning and hooks.
- **Not / exit** — Do NOT write the playbook (separate task, post-CTO-draft); do NOT touch `~/.codex` global config except additively with `promode-probe-*`-namespaced files, removed after the run (record any residue in the findings record); scratch projects in a temp dir only; keep runs minimal — real tokens on the user's OpenAI account. Escalate (stop and report) if auth/entitlement blocks a probe — never work around it. Exit: suite + findings record committed, Outcome recorded below.

## State (Active-State Index)

- **Unresolved errors** — none
- **Open constraints** — token-cost discipline on any re-run; probe 50 (public-URL / `web_search` modes) is still unmeasured by design and needs a manual pass
- **Established facts** — see Outcome; the suite is committed and re-runnable, and `scripts/probes/codex/findings/2026-08-20-codex-cli-0.148.0.md` is the evidence
- **Pending goals / next step** — done; the Codex install playbook (separate task, post-CTO-draft) consumes the findings record + run notes

## Outcome

**Delivered** — `scripts/probes/codex/` following the task-49 convention: `run.sh`, `lib/codex.sh`,
`test-codex-lib.sh` (wired into `scripts/check-hooks.sh`), 12 live/free probes + 1 `manual-only`,
and two findings files. **11 confirmed · 1 inconclusive · 1 manual-only** on codex-cli 0.148.0.

Reworked after review (two blockers, three should-fixes; verdict counts above are post-rework).
Blocker 1: `probe_abort`'s `exit 0` exits only the subshell when a helper is called inside
`$( … )`, so a scaffolding failure in probe 09 fell through to the closing `else` and emitted
`diverged`, overwriting the honest `inconclusive` — rule 1 inverted. Fixed in the lib
(`codex_abort` marks the filesystem, `codex_abort_check` re-exits at top level) so all twelve
probes inherit it, not just 09; pinned by `test-codex-lib.sh`. Blocker 2: probe 07 downgraded
from `diverged` to `inconclusive` (below).

### Constraints the next agent must honour

- **`AGENTS.md` is a broadcast surface.** A subagent's own `world_state` carries the project
  instruction chain verbatim, with no inherited parent history (probe 02, clean `fork_turns:
  "none"` fork). Main-agent-only content must NOT live in `AGENTS.md` — the Codex brief needs a
  hook, not a file. This is the opposite shape from Claude Code, where `CLAUDE.md` reaches
  subagents and the hook does the withholding.
- **`SessionStart` is main-session-only; `SubagentStart` injects into the child alone**
  (probes 03, 04). So a Codex port gets TWO delivery channels rather than one channel plus a
  gate: the brief on `SessionStart`, per-role orientation on `SubagentStart` matched by
  `agent_type`. No `agent_id` filter is needed.
- **Two independent trust gates stand in front of any install.** Project trust
  (`[projects."<abs path>"] trust_level = "trusted"` in `$CODEX_HOME/config.toml`) gates every
  project-scoped `.codex/` layer (probes 10, 11). Hook trust separately gates command hooks
  even at user level, and the only headless lever found is the per-invocation
  `--dangerously-bypass-hook-trust` (probe 12) — **not** a viable install outcome for a user
  who runs plain `codex`. Closing that is an open question for the playbook.
- **A Codex roster can ship in the repo, and can pin model AND effort per role** (probes 05,
  06): repo-local `.codex/agents/*.toml` load in a trusted project (openai/codex#15250 does not
  reproduce), and a role's `model` + `model_reasoning_effort` both take effect. This is
  materially better than Claude Code, where per-dispatch `effort` is silently discarded (O45)
  and the ladder must be pre-baked as definitions.
- **Nesting is UNRESOLVED, leaning unavailable** (probe 07, `inconclusive`). Every trial has
  the child failing to delegate and returning the NOSPAWN word, while the orchestration prompt
  the main agent receives promises the opposite. But the only signal separating "blocked" from
  "declined" is child testimony — the channel this suite has already caught being wrong in this
  same direction — on a single trial. README rule 2 makes that `inconclusive` however strongly
  it leans. **Do not build the playbook on the lean**: settle it first by reading a child
  session's tool list directly, or with the N-trial companion the probe's procedure names. If
  it holds, in-subagent fan-out (the auditor pattern) does not port to Codex.
- **Hook-injected context truncates in the MIDDLE, and `additionalContextLimit: 0` lifts it**
  (probe 09). M4's chunking rule ports, but its failure mode is quieter: an oversized brief
  loses its middle sections while still opening and closing correctly.
- **URL content is not an entry point out of the box** (probe 08); one sandbox knob
  (`-s workspace-write` + `sandbox_workspace_write.network_access=true`) opens it. Scope:
  loopback only.

### Decisions that shape the suite

- **Isolation is a scratch `$CODEX_HOME` per probe, not flags.** It redirects config, hooks,
  agents, skills and sessions wholesale, so the brief's "namespaced additive files in `~/.codex`,
  removed after" was never needed and nothing was written to the real home. Credentials cannot
  be redirected, so each scratch home holds a 0600 `auth.json` copy that `run.sh` scrubs on exit.
- **`codex debug prompt-input` is a free, recorded evidence channel** (no API call) for anything
  about the main session's assembled prompt. Probes 01 and 10 cost nothing.
- **Evidence is rollout files, not model prose.** Observed live: a subagent whose rollout
  demonstrably carried an injected sentinel still answered "ABSENT".
- **Every absence probe runs a reachability control first.** Hook firing was observed to be
  intermittent, and subagent hooks do not fire at all for a custom `agent_type` — so probes
  locate children from the rollout directory when hooks do not name them.

### Not verified / assumptions

Public-URL + `web_search` modes (probe 50) — manual-only by design. Subagent nesting (probe 07)
— unresolved, see above. The `~/.codex` mtimes that moved during the run are attributed to the
user's pre-existing ChatGPT desktop `codex app-server`, not proven so. The committed record is
eleven rows from one full pass plus re-runs of probes 07 and 09, disclosed in the run notes.
Full detail: `findings/2026-08-20-codex-cli-0.148.0-run-notes.md`.
