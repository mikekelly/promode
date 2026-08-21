# Retired probes

Probes moved here are **out of the active suite** (`../probes/`, globbed by `run.sh`) but kept,
dated, as a record (M3 — supersession with provenance, never a silent delete).

## `20-shipped-plugin-marketplace-load.sh.retired`

**Retired 2026-08-20** (T-9a, `docs/design/2026-08-20-multiharness-architecture.md` §6.4, rev 7
owner ruling — no plugin packaging on any harness). This probe asked whether *this repository's*
shipped plugin loaded under its own `plugin@marketplace` pairing (root `.claude-plugin/marketplace.json`
+ `methodology/.claude-plugin/plugin.json`). Both manifests are gone; there is no pairing left to
load. Its sibling in `runbooks/verify-hook-delivery.md` (the "Live probe" section) retired
alongside it for the same reason — see that runbook's retirement note.

The underlying question this probe answered — does delivery actually work in a real session, not
just the script's simulation — does not go away; it moves to **T-9b** (this repo's own cutover
into `.claude/`), whose live-render assertion (brief chunks delivered, roster exposed, from the
project-resident form) becomes T-9b's exit check and, later, the Claude Code playbook's (T-4b)
primary verify-step.
