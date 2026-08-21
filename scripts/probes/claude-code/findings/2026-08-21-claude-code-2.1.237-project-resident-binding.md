# Harness probe findings — claude-code 2.1.237

| | |
|---|---|
| **Harness** | claude-code |
| **Version** | `2.1.237` |
| **Binary** | `/Users/mike/.local/share/claude/versions/2.1.237` |
| **Run date** | 2026-08-21 |
| **Suite** | `scripts/probes/claude-code/` |

<!-- PRESERVED-NOTES:START -->

> **Targeted run of four new probes, not a suite run.** Probes 21–24 only, added by task 64
> (T-9b), on the same binary as the 2026-08-20 records — which predate them and are not
> superseded by this file. Nothing else was re-measured here.
>
> **What these exist for.** Rev 7 of the multi-harness architecture retired all plugin
> packaging: the Claude Code binding is now a project-resident `.claude/` tree written by real
> copy, and this repo is its first consumer. Challenge **C12** names the cost — that form is
> *less probed* than the plugin form it replaces. Probe 21 is the retargeted successor to
> retired probe 20 (shipped-plugin marketplace load). Probe 22 measures the repo-relative
> def-directed doc read that replaced `${CLAUDE_PLUGIN_ROOT}`. Probes 23 and 24 were added in
> review round 2 and are described below.
>
> **How to reproduce.** Each probe ran under `scripts/probes/claude-code/run.sh` with
> `PROBES_FILTER` (`21-*.sh`, `22-*.sh`, then `2[34]-*.sh`), and the resulting
> `<id>.result.json` files were concatenated into one `results.jsonl` and rendered by the
> suite's own `runner_write_record` — the merge is a manual step, so re-running the filters
> separately yields separate records, not this one. Probe 21 was run twice: the first run
> flagged `diverged` on its own assertion (it inherited the plugin probe's
> `startswith("opinionate:")` counting logic and so counted the harness's six built-ins as
> extra defs). The assertion was corrected to containment — every def file dispatchable by
> name — and re-run; only the corrected run is recorded here.
>
> **Trust, and what these probes did NOT do.** Probe 19 established that a project's own
> `.claude/settings.json` only takes effect once the directory is trusted, and can go live a
> session late. Probe 21 therefore writes a `hasTrustDialogAccepted` record for **its own
> scratch project inside its own scratch config dir** (`cc_trust_project` refuses to write
> anywhere outside `$PROBE_WORKDIR`) and runs a warm-up session before the measured one. No
> trust record was written for this repo or for the user's real config — trust remains the one
> reserved human act (§6.3 rule 5). Probes 22–24 need no trust: `.claude/agents/` and
> `.claude/commands/` load without it.
>
> ---
>
> ### Round 2 (2026-08-21): two claims that had outrun their evidence
>
> **The first version of this record stated as fact something no probe here had measured** —
> that the harness "reserves `:` for plugin-scoped identifiers and rejects a def whose `name:`
> contains one". Probes 21 and 22 established that project defs load and dispatch under their
> *bare* names; neither ever wrote a colon into a `name:` field. The rejection half was
> doc-research and inference in the grammar of observation, and it was load-bearing: task 66
> swept ~145 occurrences of `opinionate:<agent>` out of the corpus citing it. A review caught
> it. **Probe 23 now measures it**, and this is what the harness actually does:
>
> - Two defs, same directory, same shape, same model pin, differing only in the colon. The
>   bare-named control **loaded**; the colon-named def was **absent from `init.agents` under
>   any name** — not renamed, not truncated, not present-but-unusable — and a dispatch aimed
>   at the name as written came back `NO_SUCH_AGENT`.
> - **The drop is silent.** `stderr` carried no complaint about the name (only an unrelated
>   stdin-timing warning). Read the fact precisely: what is measured is that the def is *not
>   exposed*, with no diagnostic. Whether the loader parses and refuses it or never considers
>   it is **not** distinguished by this probe, and "rejects" should be read as "does not
>   expose", not as an account of the loader's internals.
> - The bare-names ruling therefore stands on measured ground, but note what the probe does
>   **not** say: it does not say bare names are the right design. That rests on simpler,
>   non-harness grounds (the prefix was a plugin-namespace artifact; the plugin is retired; a
>   name the roster never exposes is an unresolvable dispatch) and remains a maintainer call.
>
> **The second, same class:** the command-namespacing layout rule in `scripts/inline-map.sh`
> was graded "verified" on an observation probe 21 made *in passing* while asking a different
> question — nothing failed if it stopped being true. **Probe 24 now measures it** with a flat
> command as the discriminator: the nested fixture was exposed as `probens:nested24`, the flat
> one as plain `flat24` with no prefix. The inventory field is `slash_commands`. So the
> namespace does come from the directory, and `/opinionate:audit` and `/opinionate:handoff`
> survive the cutover — now with a red-capable probe behind the claim instead of a sighting.
>
> **C12 status after this run.** Four legs `confirmed` for the project-resident form:
> hook-delivered brief (all six chunks, longest 9,758 chars, under the 10k cap, banner
> readable), def-directed repo-relative doc reads, project-def naming, and command
> namespacing. Subagent isolation of the brief is `confirmed` structurally — probe 04
> (SessionStart never fires for a subagent's own session) plus probe 21's hook count, which
> saw exactly the registered hooks fire and no others.
>
> **Dated note (2026-08-21, task 78's reviewer — added beside the paragraph above, which is left
> as written).** The C12-status paragraph offers "probe 21's hook count, which saw exactly the
> registered hooks fire and no others" as corroboration of **subagent isolation**. It is not, and
> the distinction matters because this record is what a later reader will cite. Probe 21 counted
> the hooks that fired in a MAIN session; a count of 7-out-of-7 in the main session says the
> settings file registers what it claims and nothing extra, which is a real and useful fact — but
> it observes no subagent at all, so it cannot speak to what a subagent receives. The structural
> claim rests on **probe 04 alone** (`SessionStart` never fires for a subagent's own session,
> measured across the four documented sources plus a `.*` wildcard matcher with a holding positive
> control), and probe 04 was run against the plugin form, not this one. Read the isolation leg as
> confirmed by probe 04 and untouched by probe 21 — one probe's worth of evidence, not two.
>
> **The finding that survives all four probes — dispatch names lose their namespace.** All 19
> defs load and are dispatchable, but under `.claude/agents/` they are exposed *bare*
> (`senior-engineer`, `code-reviewer`, …), in one flat list beside the harness's own built-ins
> (`Explore`, `Plan`, `general-purpose`, `statusline-setup`, and any user-level agents), and
> per probe 23 no prefix can be restored on that roster. Commands are unaffected (probe 24).
> The corpus sweep is task 66.
>
> **Dated note (2026-08-21, task 78 item 8 — about the GENERATED lines below, which are left
> exactly as rendered).** Probes 23 and 24 state `claim:` lines that reach past their own
> `observed:` lines, and both are corrected **in the probe scripts**, not here:
>
> - **`### 23-project-agent-name-with-colon`** reads *"Claude Code **rejects** a project `.claude/agents/` definition
>   whose name: contains a colon"*. What was measured is the roster: the colon-named def was **not
>   exposed** under any name, beside a bare-named positive control that was. That cannot tell a
>   loader which parses and refuses from one that never looks, so "rejects" asserts a mechanism the
>   run did not observe. Read it as **not exposed**, which is also how the register row is named
>   (`cc-project-agent-name-colon-not-exposed`) and how `scripts/inline-map.sh` already cites it.
> - **`### 24-project-command-namespacing`** reads *"…is **invoked as** `/<dir>:<name>`"*. What was measured is the
>   session's **command inventory** — the nested fixture was *exposed as* `probens:nested24`,
>   the flat one as `flat24`. Nothing in this run invoked either. Read it as **exposed as**.
>
> Why the lines are not simply edited: this file is machine-rendered by
> `scripts/probes/lib/runner.sh` from `results.jsonl`, so its `claim:` lines are the probe
> scripts' `CLAIM=` strings as they stood at run time. Hand-editing them here would make the
> record disagree with the run that produced it and assert a wording no execution ever emitted —
> the same over-claim in a worse place. The scripts now carry the corrected wording, and the next
> run of this suite renders it; until then this note is the correction, and the `observed:` lines
> below have always been accurate.

<!-- PRESERVED-NOTES:END -->

Produced by `scripts/probes/claude-code/run.sh`. Verdicts: **confirmed** (the recorded claim held) · **diverged** (the harness does something else) · **inconclusive** (the probe could not observe the fact — not a pass) · **manual-only** (not scriptable headless; the procedure is named).

## Summary

| probe | register | verdict | observed |
|---|---|---|---|
| `21-project-resident-inline-delivery` | T-9b · multi-harness architecture §6.3/§6.4 · §8-C12 · M4 chunk delivery | **confirmed** | OBSERVED: a real session loaded this repository's project-resident .claude/ binding — no plugin involved — delivered all 6 brief chunk(s) as SessionStart hook output (longest 9758 chars, under the 10k cap) and made all 19 agent definition(s) dispatchable by name, with exactly the 7 hook(s) .claude/settings.json registers and no others. The dispatch names the session exposes are recorded in the evidence: the exposed names carry NO namespace prefix — the first live observation of what the project form does to the roster's names (C12) |
| `22-project-agent-def-directed-read` | §8-C12 · M5 non-voluntary surfaces · DOC-d2d/DOC-refcon/DOC-gherkin routed reads | **confirmed** | OBSERVED: a project-resident .claude/agents/ def directed a read of `.claude/opinionate/docs/probe-routed-doc.md` and the subagent echoed the sentinel that exists only inside that file — the repo-relative def-directed read resolves in the project form, so the routed mechanics docs still reach agents after ${CLAUDE_PLUGIN_ROOT} was removed (C12's other half) |
| `23-project-agent-name-with-colon` | §8-C12 · task 64 finding 1 · task 66 bare-dispatch-names sweep | **confirmed** | OBSERVED: with both defs in the same directory, the harness exposed the bare-named control (probe23-bare-SENT_0JLK8BPFUY) and did NOT expose the colon-named def under any name — the colon in a project def's name: makes it undispatchable, so a plugin-style prefix cannot be restored on a project-resident roster |
| `24-project-command-namespacing` | §8-C12 · scripts/inline-map.sh command-namespacing layout rule · M5 non-voluntary surfaces | **confirmed** | OBSERVED: the nested fixture was exposed as 'probens:nested24' and the flat one as plain 'flat24' with no prefix — a project command's namespace comes from its directory, which is why opinionate's commands are inlined under .claude/commands/opinionate/ and keep the /opinionate:audit and /opinionate:handoff names the corpus cites |

Totals: 4 confirmed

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

### 23-project-agent-name-with-colon

- **register:** §8-C12 · task 64 finding 1 · task 66 bare-dispatch-names sweep
- **verdict:** confirmed
- **claim:** Claude Code rejects a project .claude/agents/ definition whose name: contains a colon (':' being reserved for plugin-scoped identifiers).
- **observed:** OBSERVED: with both defs in the same directory, the harness exposed the bare-named control (probe23-bare-SENT_0JLK8BPFUY) and did NOT expose the colon-named def under any name — the colon in a project def's name: makes it undispatchable, so a plugin-style prefix cannot be restored on a project-resident roster

```
def under test : .claude/agents/probe23-colon.md  name: opinionate:probe23-SENT_0JLK8BPFUY
positive control: .claude/agents/probe23-bare.md   name: probe23-bare-SENT_0JLK8BPFUY
both defs sit in the SAME directory, same shape, same model pin — the colon is the only difference

roster the harness exposed (init.agents):
  Explore Plan claude claude-code-guide general-purpose probe23-bare-SENT_0JLK8BPFUY statusline-setup 

colon-named def present verbatim: no
bare-named control present      : yes
any OTHER roster entry carrying this run sentinel (a renamed form): none

dispatch attempt aimed at the colon name as written.
SubagentStop.last_assistant_message (harness-recorded): <no SubagentStop payload — no subagent completed>
--- final result text (model testimony, corroboration only) ---
NO_SUCH_AGENT

DONE

--- stderr (a load-time complaint about the name would surface here) ---
Warning: no stdin data received in 3s, proceeding without it. If piping from a slow command, redirect stdin explicitly: < /dev/null to skip, or wait longer.
```

### 24-project-command-namespacing

- **register:** §8-C12 · scripts/inline-map.sh command-namespacing layout rule · M5 non-voluntary surfaces
- **verdict:** confirmed
- **claim:** A project command's name comes from its path: .claude/commands/<dir>/<name>.md is invoked as /<dir>:<name>, while a flat .claude/commands/<name>.md is /<name>.
- **observed:** OBSERVED: the nested fixture was exposed as 'probens:nested24' and the flat one as plain 'flat24' with no prefix — a project command's namespace comes from its directory, which is why opinionate's commands are inlined under .claude/commands/opinionate/ and keep the /opinionate:audit and /opinionate:handoff names the corpus cites

```
fixtures:
  .claude/commands/probens/nested24.md  (nested — expected /probens:nested24)
  .claude/commands/flat24.md            (flat, the discriminator — expected /flat24)

init inventory field present: slash_commands
command inventory the session exposed:
  __remote-workflow agents artifact-capabilities artifact-design artifact-diagramming auto-mode-setup autocompact batch claude-api clear code-review color compact config context dataviz debug deep-research design design-consent design-revoke design-sync doctor effort extra-usage fast fewer-permission-prompts flat24 goal heapdump import init insights list-agents loop mcp model probens:nested24 recap reload-skills rename run run-skill-generator schedule security-review simplify team-onboarding ultrareview update-config usage usage-credits verify workflow-launch-exec 

nested exposed as `probens:nested24` : yes
nested exposed as bare `nested24`    : no
flat exposed as bare `flat24`        : yes
flat exposed with any prefix         : none
```

