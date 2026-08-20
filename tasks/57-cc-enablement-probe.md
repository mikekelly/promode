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
