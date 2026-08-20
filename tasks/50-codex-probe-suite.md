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
probes inherit it, not just 09. Blocker 2: probe 07 downgraded from `diverged` to
`inconclusive` (below).

Second review pass found the guard MISPLACED in probe 08 — above the only aborting
substitutions, so it protected nothing while three prose homes asserted the invariant held.
The failure path mattered: with empty paths, `cd ""` succeeds and `CODEX_HOME=""` would point a
real `codex` run at the user's own `~/.codex`, a rule-8 isolation break feeding a verdict.
Guard moved, and the ordering invariant is now **asserted per probe file** in
`test-codex-lib.sh` rather than living in prose — verified red-capable against the actual
pre-fix probe 08, which it flags at exactly the offending lines. P7: prose is what failed, so
the rule became a check.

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
- **Nesting is UNRESOLVED, leaning unavailable** (probe 07, `inconclusive`). No trial has
  produced a nested spawn, but the trials disagree on why: some had the child return the NOSPAWN
  word it was given for "no spawn tool available", another had it simply answer the innermost
  question itself without attempting to delegate — which is what a model that merely DECLINED
  looks like. The orchestration prompt the main agent receives promises the opposite of the
  lean, and the only signal separating blocked from declined is child testimony, through the
  channel this suite has already caught being wrong in this same direction. README rule 2 makes
  that `inconclusive`. **Do not build the playbook on the lean**: settle it first by reading a
  child session's tool list directly, or with the N-trial companion the probe's procedure names.
  If it holds, in-subagent fan-out (the auditor pattern) does not port to Codex.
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

### Review of rework 2 (eab18db) — APPROVED

All four findings from the pass below are closed; the record needs no regeneration.

- **Blocking finding closed.** Probe 08's guard now sits below the three `$( … )` assignments and
  above every consumer of those paths; the inline comment describes the file as it actually is.
- **Placement invariant now enforced, and the formulation holds.** "Last abort-capable call
  before last guard" is *not* weaker than pairwise for the property that matters: every scaffold
  call is ≤ `max(scaffold)`, so `max(scaffold) < max(guard)` guarantees each one has a guard
  textually after it. Verified red-capable against the real artifact, not the test's own fixture —
  running `guard_violations` over the pre-fix probe 08 recovered from git reproduces the review
  finding verbatim ("abort-capable call at line 71 is AFTER the last guard at line 65"), and all
  thirteen current probes pass.
- **Residual, non-blocking (recommendation).** Line order is a proxy for execution order. A
  scaffolding function defined above the last guard but *called* below it — probe 09's shape, if a
  third `run_one` arm were ever added after line 81 — would pass the check while unguarded. One
  sentence in the invariant comment naming that gap would stop the next maintainer over-trusting
  it; a real execution-order analysis in bash would be disproportionate (T18).
- **Should-fixes closed.** `spawn_clause` is built from `any_spawn` and used in both branches;
  the NOSPAWN over-claim is corrected in both reader-facing homes and reframed so the
  disagreement *between* trials carries the point — stronger than what was asked, since it makes
  the "declined" hypothesis concrete and thereby earns the `inconclusive` rather than merely
  softening a claim.
- **No-re-run call is sound, checked per change.** The abort marker is written only on an abort
  path and the check is a no-op without it (pinned by the healthy-run test); the probe 08 move
  relocates a call that is a no-op on success; the watchdog only changes how a hung process is
  reaped, adding at most ~2s latency and touching no stream, rollout or payload. Probe 07's
  refactor is text-preserving for the recorded case: with `any_spawn=0` the new `spawn_clause`
  renders byte-identically to the committed row's observed line, so the record still matches what
  today's code would emit.

### Review of the rework commit (2c8d671) — REWORK (superseded by the pass above)

Blocker 2 (probe 07 downgrade) is **closed**: verdict, header prose, record row, run notes and
the constraints block above all agree, the lean survives labelled INFERRED, and every
non-`nested` branch is now `inconclusive`. Blocker 1 (abort across command substitution) is
**closed in the lib but not in probe 08**:

1. **BLOCKER — `codex_abort_check` is a no-op in probe 08.** Its guard sits at line 65, *above*
   `home="$(codex_home home)"` / `proj_a=`/`proj_b=` at lines 69–71 — the only aborting
   substitutions in that file. The three `probe_abort` calls above the guard are top-level, where
   `exit` already works, so the inline comment ("probe_abort inside a `$( … )` assignment above")
   describes a construct that is not there. The invariant asserted in `lib/codex.sh`, the run
   notes and the commit message ("every probe calls codex_abort_check at TOP LEVEL once its
   scaffolding is built") is therefore false for 1 of 12. Today the empty-path fallout is caught
   by `codex_failed` (the `> "$proj/stream.jsonl"` redirection to `/stream.jsonl` fails, so no
   stream exists) — but that safety depends on `/` being unwritable. Where it is writable (root
   in a container), `cd "" && CODEX_HOME="" codex exec -C ""` runs against the **real** `~/.codex`,
   breaking README rule 8 and producing a verdict from a contaminated run. Fix: move the guard
   below line 71 and correct the comment.
2. **SHOULD-FIX — probe 07's `denied` branch prose can contradict its own number.** Line 146 says
   "its own rollout records no spawn_agent call at all (any_spawn=$any_spawn)" on a branch
   reachable with `any_spawn=1` (child called spawn_agent, receiver never started, child then
   reported no tool). Gate the clause on `any_spawn`.
3. **SHOULD-FIX — "every trial … returning the NOSPAWN word" overstates.** Stated in the
   constraints block below and in the run notes' closing section, but probe 07's own header
   (lines 53–56) and the run notes' cost section record a trial that answered DEEP itself and
   returned no NOSPAWN. Say "every trial failed to delegate; the recorded trial returned NOSPAWN".
4. **RECOMMENDED (P7) — pin the guard-placement invariant.** A line-order assertion in
   `test-codex-lib.sh` (every `codex_home`/`codex_project`/top-level `codex_hooks` precedes a
   `codex_abort_check`) would have caught finding 1 and keeps the invariant true for probe 13.
5. **Non-blocking, stated reasons.** (a) The watchdog's `kill -9 "$pid"` targets the subshell, so
   reaching `codex` relies on bash eliding the fork for the last command — pre-existing, not a
   regression, and the orphaned-`sleep` fix is a real improvement. (b) The 11 merged rows predate
   the lib changes; not a provenance defect because both changes are inert on a successful run
   (the watchdog only fires on timeout, the marker only on scaffolding failure) — one sentence in
   the run notes would close it. (c) Record totals verified by count: 11 confirmed · 1
   inconclusive · 1 manual-only across 13 rows; rows 07 and 09 match the probes as now written.

### Not verified / assumptions

Public-URL + `web_search` modes (probe 50) — manual-only by design. Subagent nesting (probe 07)
— unresolved, see above. The `~/.codex` mtimes that moved during the run are attributed to the
user's pre-existing ChatGPT desktop `codex app-server`, not proven so. The committed record is
eleven rows from one full pass plus re-runs of probes 07 and 09, disclosed in the run notes.
Full detail: `findings/2026-08-20-codex-cli-0.148.0-run-notes.md`.
