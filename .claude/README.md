# `.claude/` — this repo's own opinionate install

**This directory is not hand-maintained. It is generated.** Everything under
`agents/`, `commands/opinionate/` and `opinionate/` is a **real copy** of the templates in
[`../methodology/`](../methodology), written by
[`../scripts/inline-methodology.sh`](../scripts/inline-methodology.sh), plus the hook
registrations that script merges into `settings.json` from
`../methodology/hooks/settings.hooks.json`.

## Why a copy, and not a symlink

Opinionate has no plugin packaging on any harness (architecture rev 7,
[`§6.4`](../docs/design/2026-08-20-multiharness-architecture.md)): every consumer receives the
methodology as text copied into its own files. **This repo is the first consumer of that
form** — which only means something if it eats the same meal it serves. A symlinked dogfood
would run something no consumer runs, so the copy is real. The price is challenge **C11**:
two copies of every template inside one repo.

## The dev loop (the one thing to remember)

```
edit methodology/<file>        # the source of truth — ALWAYS here
./scripts/inline-methodology.sh # re-inline + re-stamp
# the change is live in your NEXT session (hook + agent changes take effect a session late)
```

**Editing a file in here directly is the mistake.**
[`../scripts/check-inlined-copies.sh`](../scripts/check-inlined-copies.sh) fails loudly on it
in CI: every inlined file must byte-match its template modulo the one
`opinionate-source:` provenance banner line, with no missing copies, no orphans and no
symlinks. That friction is deliberate — the first consumer must never be the one that drifts.

## What is where, and why

| path | source | why here |
|---|---|---|
| `settings.json` | merged from `methodology/hooks/settings.hooks.json` | the harness reads hook registrations only from here |
| `opinionate/OPINIONATE_MAIN_AGENT.md` | `methodology/` | the main-agent brief the SessionStart hook delivers, in 6 chunks |
| `opinionate/hooks/` | `methodology/hooks/` | the delivery hook + the context-pressure Stop hook |
| `opinionate/docs/` | `methodology/docs/` | routed mechanics docs + the three registers, reached by def-directed reads |
| `opinionate/scripts/` | `methodology/scripts/` | the transcript inspector `agent-analyzer` runs |
| `agents/` | `methodology/agents/` | the harness discovers subagents only from here |
| `commands/opinionate/` | `methodology/commands/` | the subdirectory is what keeps `/opinionate:audit` namespaced — flat would be `/audit` |

The retired plugin form left an `enabledPlugins` entry in `settings.json` pointing at a
pairing whose manifests no longer exist; the cutover removed it.

**On the `-dirty` suffix in these banners.** Most stamps here read `<sha>-dirty`, and that is
structural rather than a warning: this repo generates its copies from its own *working tree*,
so the copy is always taken before the commit that contains it exists. In a consumer the
suffix would be meaningful (someone reconciled from a modified checkout); here it is constant
and carries no signal. **Read C8 staleness from the sha, never from the suffix** — the sha
names the upstream state a file was actually copied from, and a file keeps its own stamp until
its body changes, so a stale copy shows an old sha rather than an old suffix.

## Evidence that this actually works

Not asserted — measured, in a real session:
[`../scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md`](../scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md)
(probes 21 + 22: all six brief chunks delivered under the 10k cap, all 19 defs dispatchable,
exactly the registered hooks and no others, and repo-relative def-directed doc reads
resolving). Re-run it after any change to the delivery machinery — the runbook is
[`../runbooks/verify-hook-delivery.md`](../runbooks/verify-hook-delivery.md).
