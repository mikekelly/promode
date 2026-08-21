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
just the script's simulation — does not go away; it moved, and **its successor now exists**:
[`../probes/21-project-resident-inline-delivery.sh`](../probes/21-project-resident-inline-delivery.sh),
added by T-9b (2026-08-21), asks the same question of the project-resident `.claude/` binding —
brief chunks delivered, whole roster dispatchable, exactly the registered hooks and no others.
Record: [`../findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md`](../findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md).
It ships alongside [`../probes/22-project-agent-def-directed-read.sh`](../probes/22-project-agent-def-directed-read.sh),
which covers the mechanism the plugin form never needed: the repo-relative def-directed doc read
that replaced `${CLAUDE_PLUGIN_ROOT}` (§8-C12). The same live-render assertion is the Claude Code
playbook's (T-4b) primary verify-step.

**One assertion did not survive the retarget, and the reason is a finding.** Probe 20 could count
the roster by filtering `startswith("opinionate:")`, because the plugin pairing namespaced every
def. A project-resident def gets no prefix — there is no project namespace — so probe 21 asserts
*containment* (every def file dispatchable by name) instead of a count, and the exposed names sit
flat beside the harness's built-ins. Whether a colon may appear in a project def's name at all is
a separate question, measured by [`../probes/23-project-agent-name-with-colon.sh`](../probes/23-project-agent-name-with-colon.sh)
rather than assumed. See the successor record's C12 note.
