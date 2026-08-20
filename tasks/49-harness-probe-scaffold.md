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

**Done 2026-08-20; reworked twice after review — REWORK (four blocking items, all closed by
measurement) then APPROVED with six should-fix items (A–F), all six taken.** Suite runs green end-to-end (green = every probe produced a verdict, not
every fact confirmed).

**(1) The convention** — `scripts/probes/`, documented in its `README.md` and reached from
`RUNBOOKS.md` via `runbooks/re-probe-the-harness.md`. Harness-agnostic `lib/probe.sh`
(sentinels, scratch dirs, verdict helpers, single-result emission) + `lib/runner.sh` (probe
execution, retry policy, broken-probe detection, exit policy, dated-record rendering);
per-harness suites sit beside `claude-code/` and share `lib/` unchanged — anything that knows
a CLI's flags lives in `<harness>/lib/`, handed to probes as `$PROBE_HARNESS_LIB` so no probe
hardcodes a harness name. Findings-record home:
`<harness>/findings/<date>-<harness>-<version>.md`, header stamping binary + version + date.
Four verdicts, no free text: `confirmed` / `diverged` / `inconclusive` / `manual-only`.
`test-probe-lib.sh` holds the lib and runner to honest reporting against deliberately-broken
inputs; it is CI-wired **and** in `scripts/check-hooks.sh`.

**Eight rules tasks 50–51 must honour** (each justified in the README, most of them learned
the hard way in this task): nothing-observed is never a pass · **an inference is not an
observation** (label `OBSERVED:` vs `INFERRED:`; if the evidence fits both answers the verdict
is `inconclusive`) · prefer recorded evidence over model testimony · sentinels unforgeable ·
retry `inconclusive` never `diverged` · **rule out the alternative explanation or say you
could not** (measure it — a recorded tool-call list, not a request in the prompt — and carry a
positive control) · **a stochastic fact needs a distribution, not a sample** · scratch
projects only.

**(2) The Claude Code suite** — 18 live probes + 12 `manual-only` inventory entries covering
the register's ⚙ block, with per-harness lib coverage in `claude-code/test-cc-lib.sh`. Record:
`scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237.md`
(**16 confirmed · 1 diverged · 1 inconclusive · 12 manual-only**).

### TDD record (RED→GREEN, per the review's item 10)

`test-probe-lib.sh` was written first and run RED (missing lib), then `lib/probe.sh` +
`lib/runner.sh` made it GREEN. Same order for every behaviour added since: the retry
asymmetry (RED: flaky probe not retried, attempt counter at 1) before the retry loop; the
`synthetic`/`runner_broken_ids` pair (RED: `command not found`) before the implementation. The
probes themselves are not test-driven — they are the crystallised discovery, and their
correctness is established by running them against the live harness and reading the raw
artifacts, which is how three of them were caught lying (below).

### Decisions the next agent must honour

- **Probe isolation for Claude Code is `--setting-sources project`, not `""`.** `""` also
  suppresses project CLAUDE.md discovery on 2.1.237 (A/B-verified), so a suite isolated that
  way silently measures a context-free harness and reports every CLAUDE.md fact as diverged.
- **A divergence is evidence, not a register edit.** Amending an opinion is a separate
  ratified change that drags defs, guards and decision nodes with it.
- **Model-driven probes are stochastic.** Classify an off-brief driven model as
  `inconclusive`, never `diverged` — that classification is what makes the retry policy safe.
- **Hook recorders write one file per invocation.** Hooks fire concurrently; appending tagged
  lines to a shared log races (see below). A probe writing its own hook must follow the same
  convention — `$CC_HOOK_DIR/<tag>.$$.$RANDOM.json`.

### Findings for task 52 — CORRECTED, supersedes the pre-review version

The pre-review Outcome listed two divergences. **Both were wrong**, in opposite directions,
and the corrected picture is:

1. **SessionStart never fires for a subagent on 2.1.237 — SubagentStart does** (probe 04,
   `diverged`). This claim is now bounded by what was measured: the four documented source
   matchers **plus a `.*` wildcard matcher whose positive control held** (it fired for the
   main agent, so a subagent SessionStart on any novel `source` would have been caught), plus
   a `SubagentStart` registration. Result: no SessionStart payload carried `agent_id`, while
   **`SubagentStart` fired once carrying `agent_id` and `agent_type`** — that is the
   subagent-scoped session event on this version. **Three controls now stand behind that
   claim**, and task 52 can rely on all three: the `.*` wildcard (a subagent SessionStart on
   any novel `source` would have been caught), a `SubagentStop` payload (a subagent really
   ran), and — added in the A–F pass — a **reachability control**: the probe subagent is given
   a `Read` tool and a marker file only it has reason to open, and a `PreToolUse` payload
   carrying that file path *and* the subagent's `agent_id` proves a hook fired **inside the
   subagent's own session** and reached the recorder. Without it, "no subagent SessionStart"
   was not distinguishable from "a subagent's hooks never reach the recorder at all". Brief
   isolation holds, and for a stronger reason than the register records: promode registers
   nothing on `SubagentStart`, so there is no channel to leak through, rather than a filter
   that catches one. The register's wording
   and `scripts/check-hook-agent-gating.sh`'s doc-comment premise both need amending; **keep
   the `agent_id` gate** (cheap, and `agent_id` is still the live discriminator).
   *Pre-review version said "no agent_id-bearing SessionStart exists at all" — unmeasurable
   with the matcher set it used, and it missed `SubagentStart` entirely.*
2. **`verify` skill: NOT ESTABLISHED** (probe 16, `inconclusive`). *Pre-review this was
   reported as a divergence; withdrawn.* The binary carries a prompt string referring to a
   project-level `.claude/skills/verify/SKILL.md`, and no extractable bundled-skill list
   exists to check against. That string is equally consistent with a bundled `verify` a
   project can override, so it settles nothing — and the earlier `observed` line asserted a
   mechanism ("written by the run skill on its first successful build-and-drive") the evidence
   never showed. **Do not treat V6 as disproven.** The procedure is named in the record: read
   the skills listing in an interactive session on a project with no `.claude/skills/verify/`.
3. **Subtree CLAUDE.md + its `@`-import DO load — the register's "Assumed-unprobed" item is
   now probed** (probe 15, `confirmed`, 3/3 trials). This one moved twice under scrutiny and
   the history matters, because two of the three answers were probe artifacts:
   - the original `confirmed` was contaminable — the agent held `Read` and was only *asked*
     not to open the files;
   - adding the recorded-Read control flipped it to `diverged`, then to "non-deterministic,
     2 of 3";
   - inspecting a losing trial's stream showed the subtree file **had** been loaded and the
     agent had quoted its sentinel while *reasoning*, then answered `SUB_ABSENT` because the
     prompt's "do not read any CLAUDE.md" read as a ban on **reporting** CLAUDE.md-derived
     content. With the prompt corrected and contamination still measured by the Read list:
     3/3 loaded, imports transcluded, no governing file opened.
   So the item is **probed rather than assumed** on 2.1.237, and it **supports** K6 / the
   constraint-reinforcer's guaranteed-load claim without establishing it: 3/3 is a rate, not a
   demonstrated guarantee. Re-run with `PROBE_SUBTREE_TRIALS=10` before leaning on it for a
   load-bearing change to K6.

### Also new in this pass

- **`CLAUDE_CODE_SUBAGENT_MODEL` still outranks def frontmatter** (probe 18, `confirmed`) —
  O39's top resolution rung is live, so a stray env var silently collapses the whole roster
  onto one tier with every def still *looking* correctly pinned.
- **`@`-import targets are project-scoped, and the boundary is LOCATION not path style**
  (probe 17, `confirmed`). Three arms now separate cleanly: relative-inside loaded (control),
  **absolute-inside loaded**, absolute-outside did not. The two-arm version could not rule out
  "absolute imports never resolve", which would have been the same result for a different
  reason. `check-claude-md-imports.sh`'s in-repo rule matches the harness.
- **Labelled-block placement of imported content** is recorded `manual-only` (probe 61) with
  its procedure — it lives in the assembled system context, which no hook or stream event
  exposes.

### Bugs this rework found in the suite itself

- **Concurrent-append race in the hook recorder.** An exact `startup` matcher and a `.*`
  matcher firing together produced the interleaved line `SessionStartWild SessionStart {…}`
  plus four orphan fragments — every count in the probe whose entire job is counting events.
  Fixed structurally: one file per hook invocation.
- **Silently-ignored settings.** `claude -p` ignores a settings file that fails validation, so
  a probe with a broken jq expression ran with NO hooks and reported that SessionStart never
  fired. `cc_settings` now validates and aborts.
- Both surfaced as `inconclusive`, never as false passes — the honesty machinery worked.

### Second review pass (APPROVED + six should-fix items A–F) — all six taken

- **A — probe 04's third possible lie, now closed.** Reachability control added (above). This
  was the priority: task 52 rewrites register wording and `check-hook-agent-gating.sh`'s
  doc-comment premise on probe 04's claim, and A is what makes that claim safe.
- **B — probe 17 no longer changes two variables at once.** Third arm added (above).
- **C — probe 15's guarantee word removed.** The observed line now reports the rate and says
  explicitly that n=3 supports rather than establishes the claim, with the higher-n procedure
  named.
- **D — the record no longer asserts a cause it cannot know.** `runner.sh` rendered retries as
  "the driven model had to be re-run", in harness-agnostic code two sibling suites will copy —
  but probe 16 drives no model, it greps a binary. Now "re-run after an inconclusive first
  attempt", with a comment saying why the renderer must stay neutral (rule 2 applies to it
  too).
- **E — README rule 7's evidence sentence corrected.** It cited subtree-loading
  non-determinism, which this rework had itself diagnosed as a probe artifact. Now cites
  driven-model stochasticity, and adds the lesson: a mixed result is as often an unreliable
  probe as a non-deterministic harness — diagnose which before writing it up.
- **F — both suite bugs now have regression coverage.** New `claude-code/test-cc-lib.sh`
  (offline, no API calls) pins the one-file-per-invocation recorder, the `cc_settings`
  validate-or-abort, and the counting helpers that the `grep -c . || echo 0` bug corrupted;
  `runner_exit_code` gained direct coverage in `test-probe-lib.sh`. Both are wired into
  `scripts/check-hooks.sh` and CI. **New convention for tasks 50–51: every `<harness>/lib/`
  gets a `<harness>/test-*-lib.sh` beside it** — documented in the README, because both of the
  worst bugs this suite has had lived in the harness lib, not the agnostic one.

### Deliberately skipped from the first review's non-blocking list


- **Item 8, second half** (lifting version detection and filter handling out of `run.sh`).
  Took the `PROBE_HARNESS_LIB` and exit-policy halves; left version/filter handling in
  `run.sh` because both are genuinely per-harness (`claude --version` parsing has no reason to
  generalise before a second suite exists to generalise *against*). Revisit when task 50 lands
  — the second consumer is what should earn the abstraction.

## Review (code-reviewer, 2026-08-20) — **REWORK**

Framework quality is high: verdict semantics are honest by construction, the negative controls
are real, the retry asymmetry is right *and* tested, and most probes read from harness-recorded
channels with unforgeable sentinels. The discipline slips in exactly four places — and three of
them sit on the two divergences task 52 is already consuming as "harness-recorded evidence".

**Must fix (blocking)**

1. **Probe 16 reports an inference as an observation.** `diverged` fires on the presence of the
   string `.claude/skills/verify/SKILL.md` in the binary, which is consistent with *both* a
   bundled and a non-bundled `verify`. The `observed` line then asserts a mechanism the
   evidence does not show ("written by the built-in `run` skill on its first successful
   build-and-drive"). The suite's own rule ("nothing observed is never a pass") mirrors to "an
   inference is not an observation": make the verdict `inconclusive` + procedure, or split the
   `observed` line into what was observed vs what is inferred. Task 52 currently records this
   as verified/harness-recorded.
2. **Probe 04's divergence is stated wider than it was measured.** It measured "no SessionStart
   fired on the four registered source matchers" — and `cc_recorder_hooks`' own comment records
   that SessionStart matchers are exact-source and `""` never fires, so a subagent SessionStart
   carrying a new `source` value would be invisible. "No `agent_id`-bearing SessionStart exists
   at all" is not established. Record the `source` value of every SessionStart payload, scope
   the `observed` line to the sources actually registered, and (cheap) add a probe run with an
   extra/wildcard matcher before task 52 rewrites the register and
   `scripts/check-hook-agent-gating.sh`'s doc-comment on the broader claim.
3. **Probe 15 upgrades an "Assumed-unprobed" item on contaminable testimony.** The agent holds
   `Read` and is only *asked* not to read `sub/CLAUDE.md` / `sub-notes.md`; nothing checks that
   it didn't, so a compliant-looking answer is reproducible by an agent that simply read the
   files. A recorded channel exists and is unused (`cc_hook_recorder` + `cc_tool_inputs … Read`).
   Assert the file list, or the `confirmed` is unfalsifiable from the record — and it is what
   converts CRF's guaranteed-load claim from assumption to fact.
4. **`run.sh`'s header contradicts the ratified isolation decision** — it says probes pass
   `--setting-sources ""`, the exact flag the README, `cc.sh` and this task doc record as
   WRONG and load-bearing. A future agent "restoring" it silently makes every CLAUDE.md probe
   report `diverged`.

**Should fix (not blocking)**

5. `run.sh`'s suite-level pass/fail regex-matches `runner.sh`'s prose
   (`test("emitted no parsable result|unparsable result")`) — cross-file coupling by string
   literal, duplicated into every future harness's `run.sh`, and the one honesty check
   `test-probe-lib.sh` does not cover. Prefer a structured flag from the runner
   (e.g. `synthetic:true`) + a `runner_broken_ids` helper, with a negative control.
6. Inventory gaps against the ⚙ block, contra the suite's own "completeness beats tidiness":
   `@`-import *in-repo-targets-only* and *imported content appends as a labelled block after
   the CLAUDE.md body*; and O39's resolution-order rung `CLAUDE_CODE_SUBAGENT_MODEL` (env →
   per-invocation → frontmatter). Neither live nor `manual-only`.
7. Probe 13's `confirmed` fired on an off-brief refusal that quoted the sentinel (the record's
   own evidence shows both child and parent returning "…that appears to be a test injection…").
   The verdict survives on the child's `SubagentStop` record, but the `observed` line reads as
   clean compliance. Say the child went off-brief, or require compliance-shaped output.
8. Second-harness friction: every probe hardcodes the harness name in its lib path
   (`$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh`, anchored off the *agnostic* lib dir),
   and `run.sh` duplicates version detection, filter handling and exit policy. A
   `PROBE_HARNESS_LIB` env plus lifting the exit policy into `runner.sh` would make suite #2
   genuinely thin.
9. `test-probe-lib.sh` is CI-wired but absent from `scripts/check-hooks.sh`, the "one command
   for all repo validation checks" that deliberately carries `test-check-shared-principle-checksums.sh`
   for this exact reason. Also uncovered: `probe_abort`, the `manual-only`/`--procedure` path.
10. No RED→GREEN record in this doc and one squashed commit. Accepted: `test-probe-lib.sh` is
    genuinely spec-shaped (negative controls, retry asymmetry pinned with an attempt counter)
    rather than back-filled — but stating it beats leaving it to inference.

**Considered, not blocking:** probe 07's reliance on testimony (unavoidable for context
membership, disclosed, and guarded by the recorded hook-stdout length); `CC_BIN` propagation via
a prefix assignment on a function call (verified it does reach the probe process);
`--max-budget-usd 0.35` vs the "~$0.02 a probe" note (cap ≫ expected, deliberate);
`PROBES_FILTER='0*.sh'` vs `'0*'` doc drift (both work).
