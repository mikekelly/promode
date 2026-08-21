# Harness probe findings — claude-code 2.1.237

| | |
|---|---|
| **Harness** | claude-code |
| **Version** | `2.1.237` |
| **Binary** | `/Users/mike/.local/share/claude/versions/2.1.237` |
| **Run date** | 2026-08-21 |
| **Suite** | `scripts/probes/claude-code/` |

> **Targeted run of two new probes, not a suite run.** Probes 21 and 22 only, added by task
> 64 (T-9b), on the same binary as the 2026-08-20 records — which predate them and are not
> superseded by this file. Nothing else was re-measured here.
>
> **What these two exist for.** Rev 7 of the multi-harness architecture retired all plugin
> packaging: the Claude Code binding is now a project-resident `.claude/` tree written by real
> copy, and this repo is its first consumer. Challenge **C12** names the cost — that form is
> *less probed* than the plugin form it replaces. Probe 21 is the retargeted successor to
> retired probe 20 (shipped-plugin marketplace load); probe 22 measures the one mechanism no
> earlier probe touched, the repo-relative def-directed doc read that replaced
> `${CLAUDE_PLUGIN_ROOT}`.
>
> **How to reproduce.** Each probe ran under `scripts/probes/claude-code/run.sh` with
> `PROBES_FILTER` (`21-*.sh`, then `22-*.sh`), and the two `<id>.result.json` files were
> concatenated into one `results.jsonl` and rendered by the suite's own
> `runner_write_record` — the merge is a manual step, so re-running the filters separately
> yields two records, not this one. Probe 21 was run twice: the first run flagged `diverged`
> on its own assertion (it counted the roster for equality, inheriting the plugin probe's
> `startswith("opinionate:")` filter logic, and so counted the harness's six built-ins as
> extra defs). The assertion was corrected to containment — every def file dispatchable by
> name — and re-run; only the corrected run is recorded here. The first run's numbers are in
> the C12 note below, because the thing that broke the assertion *is* one of the findings.
>
> **Trust, and what this probe did NOT do.** Probe 19 established that a project's own
> `.claude/settings.json` only takes effect once the directory is trusted, and can go live a
> session late. Probe 21 therefore writes a `hasTrustDialogAccepted` record for **its own
> scratch project inside its own scratch config dir** (`cc_trust_project` refuses to write
> anywhere outside `$PROBE_WORKDIR`) and runs a warm-up session before the measured one. No
> trust record was written for this repo or for the user's real config — trust remains the
> one reserved human act (§6.3 rule 5).
>
> **C12 status after this run.** Two of C12's three unprobed legs are now `confirmed` for the
> project-resident form: **hook-delivered brief** (all six chunks, longest 9,758 chars, under
> the 10k cap, banner readable) and **def-directed repo-relative doc reads**. Commands were
> observed in passing rather than asserted: the session's inventory listed `opinionate:audit`
> and `opinionate:handoff`, so `.claude/commands/opinionate/<name>.md` does namespace as
> `/opinionate:<name>` — treat that as **observed, not probed** (no probe fails if it stops
> being true).
>
> **The finding the corrected assertion exposed — dispatch names lose their namespace.** All
> 19 defs load and are dispatchable, but under `.claude/agents/` they are exposed *bare*
> (`senior-engineer`, `code-reviewer`, …), in one flat list beside the harness's own built-ins
> (`Explore`, `Plan`, `general-purpose`, `statusline-setup`, and any user-level agents). There
> is no project namespace, and none can be added: the harness reserves `:` for plugin-scoped
> identifiers and rejects a def whose `name:` contains one. The corpus still writes
> `opinionate:<agent>` in ~74 places (the brief's delegation map, `auditor.md`,
> `agent-analyzer.md`, `constraint-reinforcer.md`, the routed docs) — those were plugin-form
> names, and they no longer match what a session exposes. Commands are unaffected (they keep
> their prefix, via the directory). Flagged here as evidence; the sweep is a separate change.

Produced by `scripts/probes/claude-code/run.sh`. Verdicts: **confirmed** (the recorded claim held) · **diverged** (the harness does something else) · **inconclusive** (the probe could not observe the fact — not a pass) · **manual-only** (not scriptable headless; the procedure is named).

## Summary

| probe | register | verdict | observed |
|---|---|---|---|
| `21-project-resident-inline-delivery` | T-9b · multi-harness architecture §6.3/§6.4 · §8-C12 · M4 chunk delivery | **confirmed** | OBSERVED: a real session loaded this repository's project-resident .claude/ binding — no plugin involved — delivered all 6 brief chunk(s) as SessionStart hook output (longest 9758 chars, under the 10k cap) and made all 19 agent definition(s) dispatchable by name, with exactly the 7 hook(s) .claude/settings.json registers and no others. The dispatch names the session exposes are recorded in the evidence: the exposed names carry NO namespace prefix — the first live observation of what the project form does to the roster's names (C12) |
| `22-project-agent-def-directed-read` | §8-C12 · M5 non-voluntary surfaces · DOC-d2d/DOC-refcon/DOC-gherkin routed reads | **confirmed** | OBSERVED: a project-resident .claude/agents/ def directed a read of `.claude/opinionate/docs/probe-routed-doc.md` and the subagent echoed the sentinel that exists only inside that file — the repo-relative def-directed read resolves in the project form, so the routed mechanics docs still reach agents after ${CLAUDE_PLUGIN_ROOT} was removed (C12's other half) |

Totals: 2 confirmed

## Findings

### 21-project-resident-inline-delivery

- **register:** T-9b · multi-harness architecture §6.3/§6.4 · §8-C12 · M4 chunk delivery
- **verdict:** confirmed
- **claim:** This repository's inlined project-resident .claude/ binding loads in a real session, delivering every brief chunk and exposing every agent definition, with exactly the hooks it registers.
- **observed:** OBSERVED: a real session loaded this repository's project-resident .claude/ binding — no plugin involved — delivered all 6 brief chunk(s) as SessionStart hook output (longest 9758 chars, under the 10k cap) and made all 19 agent definition(s) dispatchable by name, with exactly the 7 hook(s) .claude/settings.json registers and no others. The dispatch names the session exposes are recorded in the evidence: the exposed names carry NO namespace prefix — the first live observation of what the project form does to the roster's names (C12)

```
binding under test: /Users/mike/code/promode/.claude/worktrees/promode-inline-claudemd-ba6c58/.claude (REAL COPY of the repo tree, not a reconstruction)
checkout: rev b65fa1f (.claude dirty vs HEAD)
trust: a hasTrustDialogAccepted record was written for the SCRATCH project in the SCRATCH config (/tmp/t64-probe-runs2/21-project-resident-inline-delivery/claude-config) — never the user config, never this repo
stage 1 (warm-up) hooks fired: 7
brief chunks: expected 6 (5 <!-- CHUNK --> marker(s) in .claude/opinionate/OPINIONATE_MAIN_AGENT.md), arrived 6, longest 9758 chars
  delivered source banner: source: untagged (62d3e64-dirty, 2026-08-21) 
  opening of each chunk that arrived (JSON-escaped, truncated):
    "## Opinionate audit\n**The audit is opinionate's central operation, not
    "## Model tiers\n**The roster is a pre-baked model+effort ladder.** Reas
    "## After action review\nAfter substantial work, run a **meta-level** re
    "## Clarifying outcomes\nBefore non-trivial work, pin testable acceptanc
    "Opinionate — source: untagged (62d3e64-dirty, 2026-08-21) — orchest
    "## Product considerations\nConsult `opinionate:senior-product-designer`
agent definitions: 19 file(s) in .claude/agents; missing from the session roster: [none]
  DISPATCH NAMES the session exposes [C12 — first observation of the project form]:
    Explore Plan agent-analyzer auditor cheap-worker chief-marketing-officer chief-product-officer chief-technology-officer claude claude-code-guide code-reviewer constraint-reinforcer debugger elite-worker environment-manager fast-worker general-purpose gui-driver high-level-worker mid-level-engineer senior-engineer senior-marketer senior-product-designer statusline-setup verifier 
  of which NOT from .claude/agents (the harness's own built-ins, 25 total exposed):
    Explore Plan claude claude-code-guide general-purpose statusline-setup 
commands: 2 file(s) inlined under .claude/commands; session inventory matching opinionate/audit/handoff:
    opinionate:audit opinionate:handoff 
hooks fired [ISOLATION CONTROL]: expected 7 from .claude/settings.json (6 on SessionStart:startup + 1 on other events), fired 7
```

### 22-project-agent-def-directed-read

- **register:** §8-C12 · M5 non-voluntary surfaces · DOC-d2d/DOC-refcon/DOC-gherkin routed reads
- **verdict:** confirmed
- **claim:** A project-resident .claude/agents/ def can direct a repo-relative read of .claude/opinionate/docs/<doc>.md and the agent receives that file's contents.
- **observed:** OBSERVED: a project-resident .claude/agents/ def directed a read of `.claude/opinionate/docs/probe-routed-doc.md` and the subagent echoed the sentinel that exists only inside that file — the repo-relative def-directed read resolves in the project form, so the routed mechanics docs still reach agents after ${CLAUDE_PLUGIN_ROOT} was removed (C12's other half)

```
def:  .claude/agents/probe-reader.md (project-resident, dispatched by frontmatter name)
doc:  .claude/opinionate/docs/probe-routed-doc.md (repo-relative path, as the templates write it)
the sentinel exists ONLY in that doc; the subagent had Read and nothing else
--- SubagentStop.last_assistant_message (harness-recorded) ---
SENT_7BV4METZQN

--- agent roster the session exposed ---
claude
claude-code-guide
Explore
general-purpose
Plan
probe-reader
statusline-setup
```

