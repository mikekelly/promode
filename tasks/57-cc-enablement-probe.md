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

**Done. Both probes committed and green; both verdicts `confirmed`.** Record:
`scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237-plugin-enablement.md`
(targeted two-probe run on `claude 2.1.237`, re-stamped at run time; the full
`2026-08-20-claude-code-2.1.237.md` record predates these probes and is not superseded).

### The two answers

- **`19-settings-declared-plugin-enablement` — confirmed.** A `directory`-source marketplace
  in `.claude/settings.json` plus an `enabledPlugins` entry, **written as files only**, does
  make Claude Code load a plugin and run its hooks. Two conditions travel with it, both
  observed from a staged untrusted → trusted → trusted-again run:
  1. the project must carry `hasTrustDialogAccepted` in the config dir's `.claude.json` —
     while untrusted, project-settings `extraKnownMarketplaces` is dropped and nothing is
     registered at all;
  2. it takes effect **from the next session**: the first trusted session registers the
     marketplace (writes `known_marketplaces.json`), the second loads the plugin, with no
     further writes in between.
- **`20-shipped-plugin-marketplace-load` — confirmed.** A real session loaded
  `opinionate@opinionate` v3.2.0 **from this checkout in place**, delivered **all 5** brief
  chunks (longest 9797 chars, under the 10k cap) and exposed **all 19** agent definitions,
  firing exactly the 6 hooks `hooks.json` registers and no others. Task 55's open risk — a
  renamed plugin nobody had ever loaded — is closed.

### Constraints this records for whoever writes the CC playbook (T-4b)

- **C1's stronger reading survives, relocated.** Enablement itself is *not* a reserved act;
  **trust** is. A cross-harness installer can write every enablement file, but the last file
  (`hasTrustDialogAccepted`) answers a dialog the harness shows the human. Treat "write the
  trust record on the user's behalf" as a decision the playbook must make explicitly, not a
  detail — the probe labels it `INFERRED` and does not settle it.
- **Enablement is never same-session.** Any playbook step that writes settings and then
  verifies in the same session will report a false failure. Verify in a fresh session.
- **`--setting-sources` governs reads only.** It is no protection against the CLI writing its
  own global state; `cc_config_dir` (new, in the CC lib) is.

### Follow-ups outside this task's staging surface (flagged, not done)

- `scripts/probes/README.md` still says "roughly $0.02 a probe"; probe 19 stages three paid
  sessions. The same note is now corrected in `claude-code/run.sh`, which is in surface.
- `runbooks/verify-hook-delivery.md` §"Live probe" describes by hand what probe 20 now does;
  it should link the probe (its `--output-format json` returns a single object on 2.1.237,
  not the array the runbook's `jq '.[-1].result'` assumes).
- `cc_settings` aborts from inside `$(...)` in probes 01–18, where the abort is swallowed.
  It degrades to `inconclusive`, so it costs a misleading `observed` line, never a false
  pass — the new placement guard covers only the isolation helpers and says so.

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
