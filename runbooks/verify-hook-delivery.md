# Runbook: Verify hook delivery (10k cap + isolation + chunk registration)

What this is: how to confirm the main-agent brief still ships correctly after editing the brief
(`methodology/OPINIONATE_MAIN_AGENT.md`) or the hooks (`methodology/hooks/`). This runbook
defers to a script — the script *is* the check.

## The one command

```
./scripts/check-hooks.sh
```

Green means all three hook-delivery invariants hold. CI runs exactly this on every push and PR
(`.github/workflows/hook-output-limits.yml`), so a red local run is a red CI run.

## The three invariants it enforces

`check-hooks.sh` runs three sibling checks (each owns one invariant, each exits non-zero on
violation):

1. **10k cap** — [`scripts/check-hook-output-limits.sh`](../scripts/check-hook-output-limits.sh):
   every hook output string (each brief chunk) stays under Claude Code's 10,000-char limit, or it is
   silently truncated to a preview and the tail is dropped. Fix a red here by adding/moving a
   `<!-- CHUNK -->` marker at a section boundary in the brief.
2. **Brief isolation** — [`scripts/check-hook-agent-gating.sh`](../scripts/check-hook-agent-gating.sh):
   the brief reaches the **main agent only**. The isolation itself is *structural* on Claude Code
   2.1.237 (probed 2026-08-20): `SessionStart` never fires for a subagent's own session, and the
   subagent-scoped event that does fire — `SubagentStart` — has no opinionate hook registered on it.
   The hook still withholds the brief whenever stdin carries an `agent_id` (a subagent), and this
   check still asserts that: it is belt-and-braces against a regression of undocumented behaviour,
   so read a green here as "the second layer holds", not as the proof of isolation.
3. **Chunk registration** — [`scripts/check-hook-chunk-registration.sh`](../scripts/check-hook-chunk-registration.sh):
   every `<!-- CHUNK -->`-delimited part is registered in `settings.hooks.json` (chunks `1..N`,
   where N = number of markers + 1, in each matcher). Miss one and the tail is silently dropped
   while the size check still passes — so this check exists to catch that gap.

## When to run it

- After any edit to the brief or to anything under `methodology/hooks/`.
- As the verify step in [cut-a-release.md](cut-a-release.md), [add-a-subagent.md](add-a-subagent.md),
  and [sync-a-shared-principle.md](sync-a-shared-principle.md) when those touch the brief.

## Live-load lane — RETIRED (T-9a, 2026-08-20, rev 7 §6.4)

This section used to drive a real session against the shipped plugin via `--plugin-dir` /
`plugin@marketplace` (probe 20's manual twin) to confirm delivery beyond what the script
simulates. Rev 7's owner ruling removed all plugin packaging — there is no `.claude-plugin/`,
no marketplace pairing, and no `--plugin-dir` target any more, so this lane retires *as a lane*
(record kept here, dated, per M3 — not silently deleted). The scripted probe it mirrored,
`scripts/probes/claude-code/retired/20-shipped-plugin-marketplace-load.sh.retired` (retired with the plugin form), retires alongside it
for the same reason (see the probe's own retirement note).

The underlying need — confirm delivery in a **real session**, not just the script's simulation —
does not go away; it moves. T-9b (this repo's own cutover into `.claude/`) is where a real
project-resident copy first exists to probe, and the live-render assertion (brief chunks
delivered, roster exposed, from the project-resident form) becomes T-9b's own exit check and,
later, the Claude Code playbook's (T-4b) primary verify-step. Until T-9b lands, this runbook's
live-session confirmation is `blocked-provisional` (§7 vocabulary) — the scripted check above is
the only delivery evidence this repo has.

## See also

- Runner: [`scripts/check-hooks.sh`](../scripts/check-hooks.sh)
- CI: [`.github/workflows/hook-output-limits.yml`](../.github/workflows/hook-output-limits.yml)
- Hub: [`RUNBOOKS.md`](../RUNBOOKS.md)
