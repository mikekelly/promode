# Task 57 — Claude Code enablement probe + renamed-plugin load verification (T-4a)

## Brief

- **Orient** — Spec: architecture draft §6/C1 + §9 T-4a. Convention: `scripts/probes/README.md` rules + `scripts/probes/claude-code/` as home suite (extend it, follow its lib/guard patterns incl. abort-guard placement + the line-order assertion in the test lib). Open risk inherited from task 55: the renamed plugin (`plugins/opinionate`, `opinionate@opinionate` marketplace/plugin pairing) has never been live-loaded.
- **Specify** — Extend the Claude Code probe suite with: (1) **enablement-by-file-write**: in a scratch project, can a settings-declared marketplace + enabledPlugins entry (written as files only, no interactive act) cause the plugin to load in a fresh `claude -p` session? Evidence harness-recorded (the hook injection appearing is the load signal — sentinel in the brief chunk); answer decides whether the CC playbook's cross-install lane ends in a user step (C1). (2) **renamed-plugin load**: does THIS checkout's `opinionate@opinionate` pairing actually load — brief delivered, all 5 chunks, defs visible? (Adapt `runbooks/verify-hook-delivery.md`'s procedure to headless where possible.) Findings-record rows per convention; if (1) lands `diverged`/`inconclusive`, that is the finding — never force it.
- **Why** — C1's honest scope ("install from any harness ends at harness-reserved acts") is falsifiable only by this probe; and shipping a renamed plugin nobody ever loaded would be the exact claims-outrun-evidence failure this corpus keeps hunting.
- **Verified vs assumed** — Verified: suite conventions, binary 2.1.237-era (re-stamp whatever `claude --version` reports at run time). Assumed: `claude -p` with `--setting-sources project` isolation suffices (task 49's discovery: never `""`).
- **Not / exit** — NOT the CC playbook (T-4b); no ~/.claude mutation (scratch settings only); minimal paid runs. Exit: probes + dated findings record committed, suite green, Outcome recorded. Parallel tasks 56/58/59 in this checkout: explicit-path staging; your surface is `scripts/probes/claude-code/**` + this doc.

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — staging discipline; token cost
- **Established facts** — rename landed; plugin-load unverified since rename (reviewer-flagged)
- **Pending goals / next step** — T-4b CC playbook gates on this

## Outcome

**Done, reworked once.** Both probes committed and green; both verdicts `confirmed`. Record:
`scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237-plugin-enablement.md`
(targeted two-probe run on `claude 2.1.237`, re-stamped at run time; the full
`2026-08-20-claude-code-2.1.237.md` record predates these probes and is not superseded).

### The two answers

- **`19-settings-declared-plugin-enablement` — confirmed.** A `directory`-source marketplace
  in `.claude/settings.json` plus an `enabledPlugins` entry, **written as files only**, does
  make Claude Code load a plugin and run its hooks. Two conditions travel with it, both
  observed across a four-stage run (untrusted, untrusted-again, trusted, trusted-again):
  1. **the project must be trusted** — `hasTrustDialogAccepted` in the config dir's
     `.claude.json`. **This is isolated, not inferred:** TWO untrusted sessions registered
     nothing, and the first session after the trust record was written registered
     immediately. The earlier three-stage version could not tell this from the session lag
     below, and said so as fact — that was the review's blocker 1;
  2. **it lands a session late** — the marketplace registers in one session and the plugin's
     hook first actually runs in the next, with nothing written in between.
- **`20-shipped-plugin-marketplace-load` — confirmed.** A real session loaded
  `opinionate@opinionate` v3.2.0 **from this checkout in place**, delivered **all 5** brief
  chunks (longest 9797 chars, under the 10k cap) and exposed **all 19** agent definitions,
  firing exactly the 6 hooks `hooks.json` registers and no others. Task 55's open risk — a
  renamed plugin nobody had ever loaded — is closed.

### Constraints this records for whoever writes the CC playbook (T-4b)

- **C1's caveat survives, relocated.** Enablement itself is *not* a reserved act; **trust**
  is. A cross-harness installer can write every enablement file, but the last one
  (`hasTrustDialogAccepted`) answers a dialog the harness shows the human. Treat "write the
  trust record on the user's behalf" as a decision the playbook makes explicitly. The probe
  labels it `INFERRED` and does not settle it.
- **Never verify an install in the session that wrote it**, and **never verify by listing.**
  The four-stage run caught the plugin appearing in the session's plugin inventory a session
  *before* any of its hooks ran. An install step that checks "is the plugin listed?" can
  report success while the plugin is inert. Verify on a component actually firing, in a
  fresh session.
  - **Caveat (rule 7):** the listing-vs-hook ordering **differed between two runs of this
    probe** — the first trusted session listed the plugin in one run and not the other. The
    probe therefore keys its verdict off the hook sentinel (stable across both) and reports
    the gap as a hazard to design against, not a pinned fact. A playbook should be robust to
    either ordering rather than depending on one.
- **`--setting-sources` governs reads only.** It is no protection against the CLI writing its
  own global state; `cc_config_dir` (new, in the CC lib) is.

### TDD record (RED→GREEN)

Following `tasks/49-harness-probe-scaffold.md`'s precedent. The lib changes are code and were
test-driven; the probes are crystallised discovery, established by running them live and
reading the raw artifacts (which is how two probe bugs below were caught).

| behaviour | RED | GREEN |
|---|---|---|
| `cc_config_dir` | `cc_config_dir: command not found` | helper added |
| `cc_isolated` env contract (`CLAUDE_CONFIG_DIR` set, `CLAUDE_SECURESTORAGE_CONFIG_DIR` set-but-**empty**, cwd) | asserted against an env-dumping fake binary; failed with the helper missing | helper added |
| escape guard (config dir outside `$PROBE_WORKDIR`, incl. `$HOME/.claude`) | `' ran=no'` — no verdict emitted | guard + `probe_abort` |
| `cc_trust_project` merge semantics (right key, unrelated keys and other projects preserved) | `cc_trust_project: command not found` | helper added |
| abort-placement guard | `command not found`, then a synthetic violating fixture matched at the expected line | guard added |
| **guard resolves wrappers** (review blocker 2) | the committed fixture `wrapper-probe.sh` — probe 19's *actual* pre-fix shape, `a="$(stage untrusted)"` — went unflagged by the direct-match regex | transitive closure over locally-defined functions; fixture now flags line 6, and a redirection-captured twin stays clean |
| set-but-empty `CC_CONFIG_DIR` refused | `' ran=yes'` — isolation silently dropped, the CLI ran against the real config | `${VAR+set}` check before the emptiness test |
| `cc_config_dir` rejects escaping names before `mkdir` | escaping name accepted **and** the directory created outside the workdir | name validated first |
| `cc_trust_project` refuses an *existing* foreign dir | already passed — assertion added to document the case, not to fix it | — |

Two bugs the RED steps did **not** catch, both found by reading raw artifacts after a live run
(the reason probes are validated against the harness rather than mocked):

- probe 20 counted brief chunks by lines of raw hook output, so a multi-line chunk counted as
  many — it reported `0 of 5` and would have reported a plausible wrong number in other
  shapes. Fixed to one JSON-escaped line per chunk, re-verified offline against the saved
  stream before spending another turn.
- the wrapper-resolving guard's first awk let a **one-liner** function definition run to EOF,
  sweeping the rest of the probe into its "body" and misclassifying `line() { cat …; }` as an
  isolation carrier.

### Follow-ups outside this task's staging surface (flagged, not done)

- **`scripts/probes/README.md` rule 8** still describes CC isolation as `--setting-sources
  project` + `--no-session-persistence` and never mentions `cc_config_dir` — the larger
  omission, since rule 8 is where a new probe author looks. Same file's cost line still says
  "roughly $0.02 a probe"; probe 19 stages four paid sessions. The cost note *is* corrected in
  `claude-code/run.sh`, which is in surface.
- **Crystallise the isolation claim** (review's non-blocking): have `run.sh` checksum the real
  `~/.claude` config either side of a run and fail on a change, so "nothing was written"
  stops being operator testimony. Noted in the record's preamble too.
- `runbooks/verify-hook-delivery.md` §"Live probe" describes by hand what probe 20 now
  automates; its `jq '.[-1].result'` assumes an array, but `-p --output-format json` returns a
  **single object** on 2.1.237.
- `cc_settings` aborts from inside `$(...)` in probes 01–18, where the abort is swallowed. It
  degrades to `inconclusive`, so it costs a misleading `observed` line, never a false pass —
  the placement guard covers only the isolation helpers and says so in-line.
- Probe 20's `exp_other` counts every non-`SessionStart` hook registered, whether or not it
  can fire headlessly; adding e.g. a `PreToolUse` entry to `hooks.json` would pin the probe at
  `inconclusive`. Safe direction (never a false pass), left as-is with this note.

## Review — REWORK (2026-08-20, code-reviewer)

Probe 20 is sound and its numbers check out against the tree (4 `<!-- CHUNK -->` markers + 1 = 5;
19 defs in `plugins/opinionate/agents/`; 5 `SessionStart:startup` + 1 `Stop` = 6; `opinionate@opinionate`
v3.2.0) — every asserted count comes from a harness-recorded channel, and the `got_path == plugdir`
equality is what makes "this checkout in place" a claim rather than a hope. Three things block.

**1 (spec, rule 2/6) — probe 19's trust prerequisite is asserted as OBSERVED but never isolated.**
Stage A is untrusted *and* the first session; stage B is trusted *and* the second session. Two
variables move together, and this probe's own second finding — settings effects land from the NEXT
session — is exactly the alternative explanation: registration lagging one session regardless of
trust predicts A=nothing / B=registered identically. The `cond` string nonetheless states "the
project also had to be marked trusted … while untrusted, nothing was registered and nothing loaded"
inside the `OBSERVED:` half, and the same unisolated mechanism is repeated as fact in `cc_trust_project`'s
header comment, in this doc's Outcome, and in the findings record. It is the load-bearing sentence
for T-4b (it would tell a playbook to forge a trust-dialog answer). Fix either way: add an
untrusted-**second**-session arm before granting trust (~one extra Haiku turn) and make `cond`
three-way off it the way `timing` is already assembled from its stages; or move the trust condition
into the `INFERRED:` half and say the run could not tell it apart from a first-session effect.

**2 (standards) — the new abort-placement guard misses the probe it shipped with.** `a="$(stage untrusted)"`
(lines 123/127/129) runs `cc_run` → `cc_isolated` inside a command substitution through one level of
indirection, and `substitution_violation`'s regex only matches a *direct* `$(cc_…)`, so the guard
reports clean. The consequence is worse than the `cc_settings` exclusion this task documents:
`probe_abort` writes `inconclusive` and exits the subshell, the probe carries on, and the final
`probe_emit` overwrites the result file (last write wins) with the `else` branch — a **false
`diverged`**, which the runner never retries and the record prints as a harness fact. Fix: capture
each stage by redirection (`stage untrusted > "$proj/stage-a.txt"`), and/or teach the guard to resolve
wrapper functions. Either way the self-test's closing line ("no probe hides an isolation refusal
inside a subshell") currently over-claims.

**3 (standards, P2/O26) — no RED→GREEN evidence.** Three new lib helpers, a new guard and ~10 new
assertions landed with no failing-test-first record in the diff or this doc. The precedent on this
exact surface is `tasks/49-harness-probe-scaffold.md` §"TDD record (RED→GREEN)". Add the equivalent.

### Non-blocking (considered, recorded)

- `exp_other` in probe 20 counts every non-`SessionStart` hook registered, whether or not it can fire
  in a headless turn; adding e.g. a `PreToolUse` entry to `hooks.json` would pin the probe at
  `inconclusive` forever. Safe direction (never a false pass), but worth narrowing or commenting.
- Probe 20's counts are working-tree-dependent; putting the checkout's git rev in the evidence block
  would tell a later reader which tree loaded.
- `cc_config_dir` `mkdir -p`s before any scratch check, so a `..` argument creates a directory outside
  the workdir (the run is still refused afterwards). `cc_isolated` treats `CC_CONFIG_DIR` set-but-empty
  as "no redirect" — that silently drops isolation rather than refusing it.
- `trust_escape`'s only negative case is a non-existent path; the existing-directory-outside case is
  covered for `cc_isolated` (`$HOME/.claude`) but not for `cc_trust_project`.
- `scripts/probes/README.md` rule 8 still describes CC isolation as `--setting-sources project` +
  `--no-session-persistence` and never mentions `cc_config_dir`. Out of this task's staging surface,
  but a bigger omission than the "$0.02 a probe" line already flagged — add it to the follow-ups.
- The "~/.claude checksummed before and after, byte-identical" line in the record is operator
  testimony with no committed artifact; crystallising it as a control in `run.sh` would make the
  isolation claim self-checking on every future run. Relatedly, the record says it is two invocations
  "rendered by the suite's own `runner_write_record`" — true only via a manual `results.jsonl` merge
  the note does not describe, so a reader following it reproduces two records, not this one.
- Probe 19's `confirmed` against a claim that needed a third file write (the trust record) is
  defensible — the claim's scope is "files only, no interactive act", and the trust record is a file —
  but that reading depends on issue 1 being settled.
- Record hygiene is otherwise right: it declines to supersede `2026-08-20-claude-code-2.1.237.md`,
  the `-plugin-enablement` suffix matches the `-probe15-n10` precedent, and the summary prose matches
  the staged-session evidence line for line.
- Provenance: the content landed in `f3034d3` under an unrelated commit message, with `ea351d5`
  recording why. Accepted given the concurrent siblings; noted so an AAR is not surprised by the log.

## Review pass 2 — APPROVED (2026-08-20, code-reviewer, on `a8ce712`)

All three blockers closed on evidence, not narration.

**B1 closed — the confound is genuinely excluded.** The record carries a real re-run (new runs
dir, new timestamps, re-ordered chunk arrivals), and its four stage lines are the discriminator:
`untrusted-first` and `untrusted-second` both register nothing, `trusted-first` registers
immediately. The session-lag alternative predicted registration by the second session with trust
playing no part — it is falsified, so the trust sentence is now earned rather than assumed. `cond`
is assembled four-way off `reg_stage` (including an explicit "TRUST GATES NOTHING HERE" branch that
would have fired had the second untrusted session registered), and `implication` is derived from the
same answer instead of being asserted once and reused. `cc_trust_project`'s header no longer restates
the claim from a two-stage run.

**The new n=2 listing finding is rule-7-honest.** The verdict keys off the hook sentinel (stable
across both runs); the listing/hook gap is reported as "in this run", explicitly flagged as one
sample whose ordering has differed, and pinned nowhere — not in the register, not as a fact in the
Outcome. That is the right handling for a stochastic observation that nothing downstream depends on.

**B2 closed — verified by executing the shipped guard, not by reading it.** Extracted
`substitution_violation` and ran it against fixtures: probe 19's pre-fix shape flags (line 6), a
two-level wrapper-of-a-wrapper flags (the fixpoint closure works, not just one hop), a non-carrier
one-liner (`line() { cat …; }`) followed by a carrier does **not** false-flag, and all 20 shipped
probes are clean in their current working-tree state. The awk one-liner fix is load-bearing, not
decorative: removing the `if ($0 ~ /\}[[:space:]]*$/) exit` makes `line`'s "body" swallow the next
function definition and misclassify it as a carrier — reproduced directly. The closing assertion now
matches what the guard checks.

**B3 closed.** RED→GREEN table per the task-49 precedent, and it records the two bugs the RED steps
did *not* catch — including probe 20's `0 of 5` line-counting bug — which is the more useful half.

Cheap items all taken: set-but-empty `CC_CONFIG_DIR` refused, `cc_config_dir` validates before
`mkdir` (with an assertion that nothing is created), `trust_escape` gains the existing-foreign-dir
case, probe 20 stamps the checkout rev with a dirty flag, the record discloses the manual
`results.jsonl` merge and marks the `~/.claude` checksum as operator testimony with the
crystallisation carried as a follow-up.

### Two non-blocking notes for whoever touches this next (not rework)

- **The confirmed branch still requires the unstable signal.** `elif [ "$c_load" = yes ] && [ "$c_sent" = yes ]`
  gates `confirmed` on the plugin *listing* as well as the hook sentinel, while the code's own comment
  says the verdict keys off the sentinel because the listing has moved between runs. A run with
  `sentinel=yes, loaded=no` at the final stage would fall through to the `reg_stage` branch and emit
  `diverged` with "no session ever loaded the plugin" — false, and never retried. Both observed runs
  had the listing appearing *earlier* than the hook, so the path is unlikely; gating `confirmed` on
  `c_sent` alone (with the listing reported in the evidence) would close it.
- **`cc_config_dir` is now an abort site called in substitution form** (`CC_CONFIG_DIR="$(cc_config_dir)"`,
  probes 19 and 20) and is not in the guard's carrier list. It is saved by the new set-but-empty
  refusal — a swallowed abort yields an empty `CC_CONFIG_DIR`, which `cc_isolated` then refuses as a
  plain command — so the composition is safe today. Adding `cc_config_dir` to the carrier set would
  make that structural rather than incidental.
- If the listing-vs-hook ordering ever becomes load-bearing for the T-4b playbook, characterise it
  the way `2026-08-20-claude-code-2.1.237-probe15-n10.md` did rather than promoting the n=2 note.
