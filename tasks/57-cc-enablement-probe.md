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

(filled by the agent on completion)
