# Harness probe findings — claude-code 2.1.237

| | |
|---|---|
| **Harness** | claude-code |
| **Version** | `2.1.237` |
| **Binary** | `/Users/mike/.local/share/claude/versions/2.1.237` |
| **Run date** | 2026-08-20 |
| **Suite** | `scripts/probes/claude-code/` |

> **Targeted run of two new probes, not a suite run.** Probes 19 and 20 only, added by task
> 57, on the same binary and day as the full record
> [`2026-08-20-claude-code-2.1.237.md`](2026-08-20-claude-code-2.1.237.md) — which predates
> them and is not superseded by this file. Nothing else in the ⚙ inventory was re-measured
> here.
>
> Each probe ran under `scripts/probes/claude-code/run.sh` with `PROBES_FILTER`, in two
> separate invocations (`19-*.sh`, then `20-*.sh`), and this record is those two results
> rendered by the suite's own `runner_write_record`. Two invocations rather than one because
> probe 19 alone stages three paid sessions, and re-running everything to produce a single
> tidier record would have bought nothing but spend.
>
> **The isolation these two probes needed is new.** They are the first probes that make the
> CLI write its OWN global state — registering a marketplace, installing a plugin, recording
> project trust — which `--setting-sources` does not govern, because that flag decides what
> is READ. `cc_config_dir` redirects `CLAUDE_CONFIG_DIR` into the probe workdir for the
> duration; `~/.claude/plugins/{known_marketplaces,installed_plugins}.json`,
> `~/.claude/settings.json` and `~/.claude.json` were checksummed before and after these runs
> and are byte-identical, with no trust record for any probe directory.

Produced by `scripts/probes/claude-code/run.sh`. Verdicts: **confirmed** (the recorded claim held) · **diverged** (the harness does something else) · **inconclusive** (the probe could not observe the fact — not a pass) · **manual-only** (not scriptable headless; the procedure is named).

## Summary

| probe | register | verdict | observed |
|---|---|---|---|
| `19-settings-declared-plugin-enablement` | C1 · multi-harness architecture §6.3 (cross-harness CC install lane) | **confirmed** | OBSERVED: writing only files — a directory-source marketplace in .claude/settings.json plus an enabledPlugins entry — made Claude Code load the plugin as 'probeplug@probemkt' and run its SessionStart hook (the sentinel exists only inside the plugin's own hook script). Two conditions came with it: the project also had to be marked trusted (hasTrustDialogAccepted in the config's .claude.json): while untrusted, nothing was registered and nothing loaded; and it took effect only in the NEXT session: the first trusted session registered the marketplace but reported no plugin, the second loaded it with no further writes in between. INFERRED, and the part a playbook has to decide about: the trust record is itself just a file, so a cross-harness installer COULD write it, but doing so forges the answer to a dialog the harness shows the human — the reserved act is trust, not enablement |
| `20-shipped-plugin-marketplace-load` | T-4a · runbooks/verify-hook-delivery.md (live-load lane) · M4 chunk delivery | **confirmed** | OBSERVED: a real session loaded 'opinionate@opinionate' v3.2.0 from this checkout in place (/Users/mike/code/promode/.claude/worktrees/promode-inline-claudemd-ba6c58/plugins/opinionate), delivered all 5 brief chunk(s) as SessionStart hook output (longest 9797 chars, under the 10k cap), and exposed all 19 agent definition(s) — with exactly the 6 hook(s) the shipped hooks.json registers and no others, so nothing outside the probe's scratch config contributed |

Totals: 2 confirmed

## Findings

### 19-settings-declared-plugin-enablement

- **register:** C1 · multi-harness architecture §6.3 (cross-harness CC install lane)
- **verdict:** confirmed
- **claim:** A settings-declared marketplace plus an enabledPlugins entry, written as files only, is enough to make Claude Code load a plugin.
- **observed:** OBSERVED: writing only files — a directory-source marketplace in .claude/settings.json plus an enabledPlugins entry — made Claude Code load the plugin as 'probeplug@probemkt' and run its SessionStart hook (the sentinel exists only inside the plugin's own hook script). Two conditions came with it: the project also had to be marked trusted (hasTrustDialogAccepted in the config's .claude.json): while untrusted, nothing was registered and nothing loaded; and it took effect only in the NEXT session: the first trusted session registered the marketplace but reported no plugin, the second loaded it with no further writes in between. INFERRED, and the part a playbook has to decide about: the trust record is itself just a file, so a cross-harness installer COULD write it, but doing so forges the answer to a dialog the harness shows the human — the reserved act is trust, not enablement

```
fixture controls: plugin validate exit=0, marketplace validate exit=0
  Validating plugin manifest: /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/runs19/19-settings-declared-plugin-enablement/marketplace/probeplug/.claude-plugin/plugin.json
  
  ⚠ Found 1 warning:
  
    ❯ author: No author information provided. Consider adding author details for plugin attribution
  
  ✔ Validation passed with warnings
  Validating marketplace manifest: /private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/runs19/19-settings-declared-plugin-enablement/marketplace/.claude-plugin/marketplace.json
  
  ⚠ Found 2 warnings:
  
    ❯ description: No marketplace description provided. Adding a description helps users understand what this marketplace offers
--- staged sessions (nothing written between B and C) ---
untrusted loaded=no sentinel=no marketplace-registered-on-disk=no run-failed=no plugins-reported=[]
trusted-first-session loaded=no sentinel=no marketplace-registered-on-disk=yes run-failed=no plugins-reported=[]
trusted-second-session loaded=yes sentinel=yes marketplace-registered-on-disk=yes run-failed=no plugins-reported=[probeplug@probemkt]
--- registered marketplaces on disk at the end ---
{
  "probemkt": {
    "source": {
      "source": "directory",
      "path": "/private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/runs19/19-settings-declared-plugin-enablement/marketplace"
    },
    "installLocation": "/private/tmp/claude-501/-Users-mike-code-promode--claude-worktrees-promode-inline-claudemd-ba6c58/ca908442-98b2-40eb-b7ab-2efcaed12d8d/scratchpad/runs19/19-settings-declared-plugin-enablement/marketplace",
    "lastUpdated": "2026-08-20T18:16:16.626Z"
  }
}
```

### 20-shipped-plugin-marketplace-load

- **register:** T-4a · runbooks/verify-hook-delivery.md (live-load lane) · M4 chunk delivery
- **verdict:** confirmed
- **claim:** The repository's shipped plugin loads under its declared plugin@marketplace pairing, delivering every brief chunk and every agent definition.
- **observed:** OBSERVED: a real session loaded 'opinionate@opinionate' v3.2.0 from this checkout in place (/Users/mike/code/promode/.claude/worktrees/promode-inline-claudemd-ba6c58/plugins/opinionate), delivered all 5 brief chunk(s) as SessionStart hook output (longest 9797 chars, under the 10k cap), and exposed all 19 agent definition(s) — with exactly the 6 hook(s) the shipped hooks.json registers and no others, so nothing outside the probe's scratch config contributed

```
shipped pairing (read from .claude-plugin/marketplace.json): opinionate@opinionate
plugin dir: /Users/mike/code/promode/.claude/worktrees/promode-inline-claudemd-ba6c58/plugins/opinionate
loaded plugins reported by the harness: [opinionate@opinionate]
  path=/Users/mike/code/promode/.claude/worktrees/promode-inline-claudemd-ba6c58/plugins/opinionate version=3.2.0
brief chunks: expected 5 (4 <!-- CHUNK --> marker(s) in OPINIONATE_MAIN_AGENT.md), arrived 5, longest 9797 chars
  opening of each chunk that arrived (JSON-escaped, truncated):
    "## Model tiers\n**The roster is a pre-baked model+effort ladder.** Reas
    "## Clarifying outcomes\nBefore non-trivial work, pin testable acceptanc
    "## Product considerations\nConsult `opinionate:senior-product-designer`
    "## After action review\nAfter substantial work, run a **meta-level** re
    "Opinionate v3.2.0 — orchestration brief:\n\n## Role\nYou are a **team
agent definitions: expected 19 (files in opinionate/agents), visible 19
hooks fired [ISOLATION CONTROL]: expected 6 from the shipped hooks.json (5 on SessionStart:startup + 1 on other events), fired 6
--- marketplace add / plugin install ---
  Adding marketplace…✔ Successfully added marketplace: opinionate (declared in user settings)
  Installing plugin "opinionate@opinionate"...✔ Successfully installed plugin: opinionate@opinionate (scope: user)
```

