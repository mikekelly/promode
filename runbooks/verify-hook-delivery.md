# Runbook: Verify hook delivery (10k cap + isolation + chunk registration)

What this is: how to confirm the main-agent brief still ships correctly after editing the brief
(`methodology/OPINIONATE_MAIN_AGENT.md`) or the hooks (`methodology/hooks/`). Two tiers: a
**scripted** tier that runs in seconds on every push, and a **live-render** tier that costs a
couple of real sessions and is the only one that can see whether Claude Code still *runs* any
of it. The scripted tier defers to a script — the script *is* the check.

**This runbook is the *reference verification* of the Claude Code realisation of the
main-agent-orientation goal** (owner ruling 4, 2026-08-21): a project that **copied** the
reference hook and brief runs it as-is; a project that **derived** its own realisation re-derives
the sentinel check this describes — assert that its mechanism *fired*, recorded by the harness,
carrying a sentinel only its own artifact contains. The check below is crystallised because this
finding is replayable, which is what "deterministic" names here — never a requirement imposed on
a consumer.

**Since T-9b (2026-08-21) this repo delivers the brief from its own inlined `.claude/`**, not
from `methodology/` directly. Editing a reference implementation is therefore two steps, and the first is
easy to forget:

```
./scripts/inline-methodology.sh   # re-copy + re-stamp .claude/ from methodology/
./scripts/check-hooks.sh          # then verify
```

`check-inlined-copies.sh` (inside the runner) fails if you skip the first — deliberately: the
edit is not live in your own next session until `.claude/` carries it.

## The one command

```
./scripts/check-hooks.sh
```

Green means every hook-delivery invariant holds. CI runs exactly this on every push and PR
(`.github/workflows/hook-output-limits.yml`), so a red local run is a red CI run.

## The invariants it enforces

`check-hooks.sh` runs a family of sibling checks (each owns one invariant, each exits non-zero
on violation). The five that bear on delivery:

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
4. **On-harness guard** — [`scripts/check-hook-on-harness-guard.sh`](../scripts/check-hook-on-harness-guard.sh):
   every hook script exits 0 **silently** on a payload that is not the Claude Code event shape
   it was written for. Inlined into a project's `.claude/settings.json`, these scripts became a
   shared surface — Grok reads and executes those hooks too, with no per-project opt-out — so a
   non-Claude-Code session in any repo carrying an inlined binding will invoke them, and the
   brief is main-agent-only. The check's second leg is a negative control: the same script on
   its *real* event must still work, or a check that reached no script at all would report
   "fails closed" while measuring nothing.
5. **This repo is aligned** — [`scripts/check-inlined-copies.sh`](../scripts/check-inlined-copies.sh):
   `.claude/` byte-matches `methodology/` modulo the one `opinionate-source:` provenance banner
   — this repo's own check on its own (copy) realisation, not a consumer rule (rev 8 §0.5) —
   with no missing copies, no orphans, no symlinks, and no copy left carrying the reference's
   unstamped placeholder. Red here almost always means "you edited a reference implementation
   under `methodology/` and forgot to re-inline",
   or "you edited `.claude/` directly" — see the two-step above.

## When to run it

- After any edit to the brief or to anything under `methodology/hooks/` — **after re-inlining**,
  not before (the two-step above).
- After adding, renaming or retiring anything under `methodology/agents/`, `commands/` or `docs/`:
  the alignment check is what catches a copy that was never written or an orphan left behind.
- As the verify step in [cut-a-release.md](cut-a-release.md), [add-a-subagent.md](add-a-subagent.md),
  and [sync-a-shared-principle.md](sync-a-shared-principle.md) when those touch the brief.
- The live-render tier below only when the **delivery machinery** changed — it spends real money.

## Live-render tier — the only evidence that Claude Code still runs any of this

**Why the scripted tier is not enough.** `check-hooks.sh` SIMULATES delivery: it runs the hook
the way Claude Code would and inspects what comes out. It cannot see whether Claude Code still
invokes it, whether a `.claude/agents/` def is something this harness dispatches, or whether a
def's repo-relative doc read resolves. Everything the scripts assert can be perfectly green
while the binding delivers nothing at all.

**Run it:**

```
PROBES_FILTER='2[12]-*' ./scripts/probes/claude-code/run.sh
```

Two probes, both driving real sessions against a **real copy** of this repo's `.claude/` tree
in a scratch project (with a scratch-only trust record and a warm-up session, because a
project's settings need trust and can go live a session late — probe 19):

- **`21-project-resident-inline-delivery`** — every brief chunk arrives as SessionStart hook
  output and is under the 10k cap; every `.claude/agents/` def is dispatchable by name;
  **exactly** the hooks `.claude/settings.json` registers fire and no others (the isolation
  control — a developer's real `~/.claude` carries its own hooks, so a higher count means
  something leaked in and no number in the run can be attributed to the binding).
- **`22-project-agent-def-directed-read`** — a project-resident def's repo-relative read of
  `.claude/opinionate/docs/<doc>.md` reaches the subagent, which is the only channel the routed
  mechanics docs have (M5: non-voluntary surfaces).

Costs a few cents of real model spend. **Run it after any change to the delivery machinery
itself** — the hook scripts, the settings fragment, the chunk markers, the inlining map — not
after every brief edit, which the scripted tier already covers. The current record:
[`../scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md`](../scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md).

**Verify on firing, never on listing.** Probe 19's session-lag hazard, generalised: a plugin
was once *listed* in a session's inventory a full session before its hook ever ran. So a verify
step asserts a hook actually emitted and a def actually loaded in a live render — never that a
file exists or an inventory names it. Both probes above are built that way.

### Predecessor — RETIRED (T-9a, 2026-08-20, rev 7 §6.4)

This tier used to drive a real session against the **shipped plugin** via `--plugin-dir` /
`plugin@marketplace` (probe 20's manual twin). Rev 7's owner ruling removed all plugin
packaging — there is no `.claude-plugin/`, no marketplace pairing, and no `--plugin-dir` target
any more — so that lane retired *as a lane* (record kept here, dated, per M3 — not silently
deleted), together with its scripted twin
`scripts/probes/claude-code/retired/20-shipped-plugin-marketplace-load.sh.retired`. The need it
served did not retire; it moved to the two probes above, which are its successors.

## See also

- Runner: [`scripts/check-hooks.sh`](../scripts/check-hooks.sh)
- Re-inline this repo's own install: [`scripts/inline-methodology.sh`](../scripts/inline-methodology.sh)
  (map: [`scripts/inline-map.sh`](../scripts/inline-map.sh); what and why: [`.claude/README.md`](../.claude/README.md))
- Live-render probes: [`scripts/probes/claude-code/probes/`](../scripts/probes/claude-code/probes/) 21 + 22
- CI: [`.github/workflows/hook-output-limits.yml`](../.github/workflows/hook-output-limits.yml)
- Hub: [`RUNBOOKS.md`](../RUNBOOKS.md)
