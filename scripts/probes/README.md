# Harness probe suites

Promode's overriding design goal is to **optimise for the *current* harness** — its techniques
target the latest agent-CLI behaviour and decay silently as those CLIs evolve. The opinion
register marks the facts that decay with **⚙ (harness-pinned)** and instructs an agent to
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
    probes/NN-<question>.sh     one probe = one question = one result object
    findings/<date>-<harness>-<version>.md
```

`<harness>` today is `claude-code`; the Codex and Grok suites (tasks 50–51) slot in beside it
and share `lib/` unchanged. Anything CLI-specific belongs in `<harness>/lib/`, never in
`lib/probe.sh` — that boundary is what stops the second suite forking the convention.

## Running

```bash
scripts/probes/claude-code/run.sh                        # whole suite, writes findings/<date>-…md
PROBES_FILTER='0*.sh'  scripts/probes/claude-code/run.sh  # a subset, by filename glob
PROBES_RECORD=/tmp/x.md scripts/probes/claude-code/run.sh # record elsewhere (dry runs)
scripts/probes/test-probe-lib.sh                          # the self-test — no API calls, free
```

**Probes cost real money.** Each live probe drives a headless CLI turn on the cheapest model
with a tiny prompt, and each invocation is capped (`--max-budget-usd`). The Claude Code suite
is roughly $0.02 a probe. Run the whole suite on a harness upgrade, not on a whim.

## The probe contract

A probe is an executable script that answers **one** question and emits **one** result.

| in | |
|---|---|
| `$PROBE_LIB` | path to `lib/probe.sh`, to source first |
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

## The five rules that make a record worth trusting

**1. Nothing observed is never a pass.** The characteristic failure of a probe suite is not a
red verdict, it is a green one produced by machinery that compared nothing — an evidence file
that was never written, a grep over an empty string, a probe that crashed before emitting.
Every verdict helper short-circuits to `inconclusive` on missing, empty or whitespace-only
evidence, the runner turns any missing/unparsable result into `inconclusive`, and
`test-probe-lib.sh` holds both to it with deliberately-broken inputs. This is the same
discipline, for the same reason, as `scripts/test-check-shared-principle-checksums.sh`.

**2. Prefer recorded evidence over model testimony.** A hook's stdin, a `PreToolUse`
`tool_input`, a `SubagentStop` payload, a stream event — these are the harness's own account.
The model's prose is testimony about the harness and can be confidently wrong. Where a
question is genuinely about context membership ("did this file reach the agent?"), testimony
is the only channel there is; say so in the `observed` line so the reader can weight it.

**3. A sentinel must be unforgeable.** Random per run, and placed *only* where the mechanism
under test would have to carry it. A sentinel that also appears in the agent definition or
the dispatch prompt makes the probe a tautology that can only pass — the probe-design version
of an assertion that recomputes the expected value the way the code does.

**4. Retry `inconclusive`, never `diverged`.** Driven models are stochastic and sometimes
ignore their brief (observed live: a subagent answered "please clarify" instead of following
its definition, and a correct fact read as a divergence). So the runner retries — but only
the verdict that means *nothing was observed*. Re-rolling a `diverged` until it agrees would
make the suite incapable of ever reporting bad news. Classify an off-brief driven model as
`inconclusive`, not `diverged`; that distinction is where the policy does its work.

**5. Never touch the real environment.** Probes build throwaway projects under `$TMPDIR` and
never write this repo or the CLI's global config. Probe isolation is itself harness-specific
and load-bearing: for Claude Code it is `--setting-sources project` (which excludes the
user's `~/.claude/settings.json` — without it, a user-level `Stop` hook fired inside a probe
and would have been misread as a harness fact) plus `--no-session-persistence`. Read
`claude-code/lib/cc.sh` before changing that flag; it also documents why `--setting-sources ""`
is *wrong* despite looking more isolated.

Known residue, so nobody mistakes it for a leak: a run can leave an empty per-project
metadata directory under `~/.claude/projects/…claude-probe-runs…` — a few KB of empty
folders, no transcripts (persistence is off), no settings touched. Delete them freely.

## Completeness beats tidiness

A ⚙ fact that cannot be driven headlessly is recorded as a `manual-only` probe naming the
manual procedure — never dropped. Dropping it would quietly shrink the inventory to whatever
happened to be easy to automate, and the next reader would have no way to tell the difference
between "checked and fine" and "never checked". The `50-`+ files in the Claude Code suite are
that inventory.

## Green does not mean confirmed

`run.sh` exits non-zero only when a probe produced **no verdict at all**, i.e. when the suite
itself is broken and the record would be silently incomplete. `diverged` is the suite doing
its job. Read the record.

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
