# Harness probe suites

Opinionate's overriding design goal is to **optimise for the *current* harness** — its techniques
target the latest agent-CLI behaviour and decay silently as those CLIs evolve. The opinion
register marks the facts that decay with **harness-pinned** and instructs an agent to
"re-verify on any Claude Code change". Until now, re-verification meant a human or an agent
re-deriving one-off manual probes from scratch, at which point the probes evaporated again.

This directory is those probes, **crystallised** (P7): a committed, re-runnable suite per
harness, plus a dated findings record per run. It is the deterministic half of the
discovery→determinism loop for harness facts, and it is intended to become the on-harness
"verify" step of the per-harness install playbooks.

## Layout

```
scripts/probes/
  README.md                     this convention
  lib/probe.sh                  harness-agnostic: sentinels, scratch dirs, verdicts, emission
  lib/runner.sh                 harness-agnostic: probe execution, retry policy, record rendering
  test-probe-lib.sh             the guard's guard — negative controls for both libs
  <harness>/
    run.sh                      the per-harness runner (thin: identity + isolation + record path)
    lib/<harness>.sh            everything that knows what that CLI's flags mean
    test-<harness>-lib.sh       negative controls for that lib (required — see below)
    probes/NN-<question>.sh     one probe = one question = one result object
    findings/<date>-<harness>-<version>.md
```

`<harness>` today is `claude-code`; the Codex and Grok suites (tasks 50–51) slot in beside it
and share `lib/` unchanged. Anything CLI-specific belongs in `<harness>/lib/`, never in
`lib/probe.sh` — that boundary is what stops the second suite forking the convention.

**Every harness lib carries its own self-test**, wired into `scripts/check-hooks.sh` alongside
the agnostic one. This is not symmetry for its own sake: both of the worst bugs this suite has
had — a hook recorder that raced and lost payloads, a settings file the CLI silently ignored —
lived in the harness lib, produced wrong numbers in a committed record, and were found by hand
in review rather than by anything automated. `claude-code/test-cc-lib.sh` is the shape to
copy; it costs nothing to run.

## Running

```bash
scripts/probes/claude-code/run.sh                        # whole suite, writes findings/<date>-…md
PROBES_FILTER='0*.sh'  scripts/probes/claude-code/run.sh  # a subset, by filename glob
PROBES_RECORD=/tmp/x.md scripts/probes/claude-code/run.sh # record elsewhere (dry runs)
scripts/probes/test-probe-lib.sh                          # agnostic-lib self-test — free
scripts/probes/claude-code/test-cc-lib.sh                 # per-harness lib self-test — free
```

**Probes cost real money.** Each live probe drives a headless CLI turn on the cheapest model
with a tiny prompt, and each invocation is capped (`--max-budget-usd`). The Claude Code suite
is roughly $0.02 a probe. Run the whole suite on a harness upgrade, not on a whim.

## The probe contract

A probe is an executable script that answers **one** question and emits **one** result.

| in | |
|---|---|
| `$PROBE_LIB` | path to `lib/probe.sh`, to source first |
| `$PROBE_HARNESS_LIB` | path to the suite's own `<harness>/lib/*.sh`, sourced second |
| `$PROBE_ID` | stable id (the filename without `.sh`) |
| `$PROBE_WORKDIR` | a scratch directory the probe owns outright |
| `$PROBE_RESULT_FILE` | where `probe_emit` writes its JSON |

The probe scaffolds a throwaway project with random **sentinels**, drives the CLI headlessly,
parses what came back, and calls `probe_emit` exactly once.

### Four verdicts, no free text

| verdict | meaning |
|---|---|
| `confirmed` | the recorded claim held, on evidence quoted in the result |
| `diverged` | the harness does something else; the evidence says what |
| `inconclusive` | the probe could not observe the fact — an honest "we do not know", **never** a pass |
| `manual-only` | not scriptable headless; the result names the manual procedure |

`probe_emit` refuses any other word, because a typo'd verdict lands in the record as an
unactionable non-fact.

## The nine rules that make a record worth trusting

**1. Nothing observed is never a pass.** The characteristic failure of a probe suite is not a
red verdict, it is a green one produced by machinery that compared nothing — an evidence file
that was never written, a grep over an empty string, a probe that crashed before emitting.
Every verdict helper short-circuits to `inconclusive` on missing, empty or whitespace-only
evidence, the runner turns any missing/unparsable result into `inconclusive`, and
`test-probe-lib.sh` holds both to it with deliberately-broken inputs. This is the same
discipline, for the same reason, as `scripts/test-check-shared-principle-checksums.sh`.

**2. An inference is not an observation.** Rule 1's mirror image, and the easier one to
break, because the inference usually *is* the most likely reading. A verdict word carries
only what the evidence carries: if the evidence is consistent with both the claim holding and
the claim failing, the verdict is `inconclusive` no matter how strongly it leans. Where a
finding needs to state a reading beyond the evidence, label the two apart in the `observed`
line — `OBSERVED: …` then `INFERRED: …` — so a later reader can act on the first and re-check
the second. (Caught in review: a probe reported `diverged` on a binary string equally
consistent with either answer, and asserted a mechanism the evidence never showed.)

**3. Prefer recorded evidence over model testimony.** A hook's stdin, a `PreToolUse`
`tool_input`, a `SubagentStop` payload, a stream event — these are the harness's own account.
The model's prose is testimony about the harness and can be confidently wrong. Where a
question is genuinely about context membership ("did this file reach the agent?"), testimony
is the only channel there is; say so in the `observed` line so the reader can weight it.

**4. A sentinel must be unforgeable.** Random per run, and placed *only* where the mechanism
under test would have to carry it. A sentinel that also appears in the agent definition or
the dispatch prompt makes the probe a tautology that can only pass — the probe-design version
of an assertion that recomputes the expected value the way the code does.

**5. Retry `inconclusive`, never `diverged`.** Driven models are stochastic and sometimes
ignore their brief (observed live: a subagent answered "please clarify" instead of following
its definition, and a correct fact read as a divergence). So the runner retries — but only
the verdict that means *nothing was observed*. Re-rolling a `diverged` until it agrees would
make the suite incapable of ever reporting bad news. Classify an off-brief driven model as
`inconclusive`, not `diverged`; that distinction is where the policy does its work.

**6. Rule out the alternative explanation, or say you could not.** A probe measures a
mechanism only if nothing *else* could have produced the same answer. The recurring case here
is an agent asked not to read a file it holds `Read` on: a compliant-looking answer is exactly
what a non-compliant agent produces, so the probe records the actual tool calls and discards
the run if a governing file was opened. Where a fact has no independent channel at all, carry
a positive control in the same run — a second sentinel that MUST show up if the mechanism is
working — so "absent" can be told apart from "nothing worked this run". Probes 15 and 17 are
the worked examples.

**7. A stochastic fact needs a distribution, not a sample.** Anything a driven model
participates in varies run to run — the same probe has come back `confirmed` on one attempt
and empty-handed on the next with no code change between them (rule 5's ground). A
single-sample pin on a stochastic outcome is not a weak test, it is a blind one: it reports
whichever way the coin fell. Run N trials, count only the ones whose controls held, and report
the rate. A MIXED result deserves care in both directions — "sometimes" and "always" are
different facts about a guarantee, but a mixed result is just as often the PROBE being
unreliable rather than the harness. Diagnose which before writing it up: the one mixed result
this suite has produced looked like harness non-determinism and turned out to be a prompt that
had talked the agent out of reporting what it could plainly see.

**8. Never touch the real environment.** Probes build throwaway projects under `$TMPDIR` and
never write this repo or the CLI's global config. Probe isolation is itself harness-specific
and load-bearing: for Claude Code it is `--setting-sources project` (which excludes the
user's `~/.claude/settings.json` — without it, a user-level `Stop` hook fired inside a probe
and would have been misread as a harness fact) plus `--no-session-persistence`. Read
`claude-code/lib/cc.sh` before changing that flag; it also documents why `--setting-sources ""`
is *wrong* despite looking more isolated.

Known residue, so nobody mistakes it for a leak: a run can leave an empty per-project
metadata directory under `~/.claude/projects/…claude-probe-runs…` — a few KB of empty
folders, no transcripts (persistence is off), no settings touched. Delete them freely.

**9. A hand-added correction survives a re-run only if it is wrapped in the preserved-notes
markers.** `runner_write_record` (`scripts/probes/lib/runner.sh`) regenerates the whole record
from `results.jsonl` on every write — the header table, the summary, every finding. That is
correct for anything the suite itself produced, and wrong for a dated note a human or an agent
adds afterward (task 78 added two, correcting a `claim:` line that had over-reached its
`observed:` line — see `findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md`).
Wrap such a note in `<!-- PRESERVED-NOTES:START -->` / `<!-- PRESERVED-NOTES:END -->`, anywhere
in the existing record, and the next write reads that block back out and re-emits it verbatim
right after the header table, before the generated body — a fresh write with no such block adds
nothing (opt-in, not a permanent scaffold). A note left outside the markers reads as machine
output and is silently overwritten the next time this suite runs, which is the exact defect
task 78's notes hit before this convention existed. Held by `scripts/probes/test-probe-lib.sh`.

## Completeness beats tidiness

A harness-pinned fact that cannot be driven headlessly is recorded as a `manual-only` probe naming the
manual procedure — never dropped. Dropping it would quietly shrink the inventory to whatever
happened to be easy to automate, and the next reader would have no way to tell the difference
between "checked and fine" and "never checked". The `50-`+ files in the Claude Code suite are
that inventory.

## Green does not mean confirmed

`run.sh` exits non-zero only when a probe produced **no verdict at all**, i.e. when the suite
itself is broken and the record would be silently incomplete. `diverged` is the suite doing
its job. Read the record.

That question has one home: the runner flags a probe it had to fabricate a result for with
`synthetic: true`, and `runner_broken_ids` / `runner_exit_code` answer it for every harness.
Do not re-derive it in a per-harness `run.sh` by matching the runner's prose — a reworded
message would then take every suite green on a broken run, and `test-probe-lib.sh` pins the
structural version instead.

## What to do with a divergence

Divergences are reported, not acted on unilaterally: **the findings record is evidence, and
amending the opinion register is a separate, ratified change.** A probe run tells you a fact
moved; deciding what the corpus should now say about it — and which agent definitions,
guards and decision nodes move with it — is the register's own change process.

## Adding a probe

1. Pick one question with one observable answer, and name the file for the question.
2. Open with a comment saying **why the fact matters** — which register item it pins, and what
   would silently break in the corpus if it flipped. A probe whose stakes aren't written down
   gets deleted by the next person who finds it slow.
3. Scaffold, drive, parse, `probe_emit` once. Choose your verdict branches so that "the
   driven model misbehaved" lands on `inconclusive` and "the harness disagreed" on `diverged`.
4. Run it alone with `PROBES_FILTER` and read the raw artifacts under the runs directory
   before trusting a green.
