# Codex CLI — playbook

**You are here from [`INSTALL.md`](../INSTALL.md) §5.** This document is the Codex half of that
runbook: what carries each goal on this harness, what silently goes wrong here, how to prove by
**external evidence** that a realisation is actually working, and what opinionate ships that you
may reuse. It states **one** opinion of its own and names it as such — the trust rule in
§"Trust gates & user steps", an application of `rule-of-two` (O11) and `hook-only-install-hygiene`
(M6) to a capability the probes measured. Everything else here cites: the opinions are rows in
[`methodology/docs/opinion-register.md`](../methodology/docs/opinion-register.md), the goals are
[`goals/GOALS.md`](../goals/GOALS.md), and the facts are
[`methodology/docs/harness-register.md`](../methodology/docs/harness-register.md) +
[`model-register.md`](../methodology/docs/model-register.md) over the probe records. Everything
below cites; nothing below restates.

## Header — provenance and currency

| | |
|---|---|
| harness | Codex CLI (`codex`) |
| evidence stamps | `codex-cli 0.148.0`, measured 2026-08-20 |
| records this playbook binds on | [`scripts/probes/codex/findings/2026-08-20-codex-cli-0.148.0.md`](../scripts/probes/codex/findings/2026-08-20-codex-cli-0.148.0.md) (14 confirmed · 1 inconclusive · 1 manual-only) and its [run notes](../scripts/probes/codex/findings/2026-08-20-codex-cli-0.148.0-run-notes.md) |
| suite that produced them | [`scripts/probes/codex/`](../scripts/probes/codex/) — `PROBES_FILTER='07-*.sh' scripts/probes/codex/run.sh` runs one probe; never run a probe file directly (the credential scrub belongs to `run.sh` — run notes, "Residue") |
| reference grades today | of 13 goals: 6 `verified`, 4 `degraded`, 3 `unbound` — per `goals/GOALS.md`, which is canonical; a disagreement with this line means this line is stale |

**Currency rule.** Every grade and every hazard below is stamped `codex-cli 0.148.0`. On a newer
binary the playbook still applies, but each `verified` decays to *"verified on 0.148.0"* — re-probe
per [`runbooks/re-probe-the-harness.md`](../runbooks/re-probe-the-harness.md) rather than reading
today's date onto an older measurement. The harness's own protocol is generated, not remembered:
`codex app-server generate-json-schema --out <dir>` writes the schema set from the binary in front
of you, so shapes are checked against your version (run notes, "The channel that changed what this
suite can ask").

**Two things to know before reading a block.**

1. **The grade grades a *reference implementation*, never the goal** (architecture
   [§0.2](../docs/design/2026-08-20-multiharness-architecture.md), owner ruling 4). **No Codex
   reference implementation exists in `methodology/` today** — the tree holds Claude Code
   realisations. So a Codex cell's grade reads as *"the mechanism named in that cell is evidenced
   at codex-cli 0.148.0"*, and **every goal below is realised by deriving its carrier**: there is no
   Codex carrier to copy, and inventing one would be a claim nobody measured. Each block still names
   the CC reference and its point, because a derivation reads it — for the methodology *text*, which
   is harness-free — while building a Codex carrier for it. Reusing that prose *inside* a derived
   carrier is not the copy rung: the copy rung copies a realisation whose point matches, and no
   Codex realisation exists to match. **This is a statement about carriers, not about every file the
   install writes:** a harness-free file placed byte-for-byte still has a reference to compare
   against, so a Codex manifest is normally **mixed** — derived carriers, copied harness-free files
   — and the `realised:` tag is per entry (see "What the alignment node records").
2. **Citation status.** The harness register carries exactly two `codex-*` slugs today —
   `codex-role-pins-model-and-effort` and `codex-hook-trust-is-separate-act`. Every other Codex
   fact is cited by raw probe id (`cx#NN-…`, resolving through `goals/GOALS.md`'s record-shorthand
   table) because no row has been minted yet; `goals/GOALS.md` §TODO-mint queue is the standing
   proposal list, and minting is a ratified act, not something this playbook or an install may do.

## Trust gates & user steps — read before any step that writes into `.codex/`

Two independent gates stand in front of a Codex install. Both are file writes, and that is exactly
why the rule below exists.

| gate | what it gates | evidence |
|---|---|---|
| **project trust** — `[projects."<abs path>"] trust_level = "trusted"` in `$CODEX_HOME/config.toml` | every project-scoped `.codex/` layer: `.codex/config.toml` is inert without it, and a repo-shipped `.codex/hooks.json` does not fire | `cx#10-project-config-is-trust-gated`, `cx#11-project-hooks-are-trust-gated` |
| **hook trust** — `[hooks.state."<hook key>"] trusted_hash = "<currentHash>"` in `$CODEX_HOME/config.toml` | command hooks, *including the user's own*, on a home that has reviewed nothing; writing a hook and enabling it are two separate acts here | `codex-hook-trust-is-separate-act`, `cx#12-hook-trust-gate-and-headless-act`, `cx#13-hook-trust-persisted-act` |

**The rule — opinionate never writes a trust record the human did not grant.** Probe 13 established
that hook trust *is* persistable by file write, and probe 10 that project trust is too. That makes
the record **forgeable**, not delegable: writing it fabricates the answer to a review the harness
shows the human, and it would then execute repo-shipped code nobody approved. So the install
**stops at the human act** and surfaces it — the same reserved act as the Claude Code trust dialog
and Grok `--trust`. This is architectural, not etiquette: an installer following instructions
fetched from a URL, self-granting the gate that decides whether fetched code runs, is the textbook
injection shape (`rule-of-two` / O11, `hook-only-install-hygiene` / M6, architecture §8-C1, and
`INSTALL.md`'s instruction-source note). A capability the probes measured is not a licence to use
it.

**This is an opinion, and it declines the record's own conclusion — stated so nobody has to
reconstruct why.** Run notes §3a reads the same measurement the other way: *"opinionate's C1
asymmetry (install writes files, enablement needs a human) does **not** have to become Codex's — for
the user-level surface, which is the surface the brief-delivery hook would use"*. That is a fair
reading of what the harness permits — and the trailing clause is quoted rather than dropped because
it is what makes §3a consequential: the exemption covers the single most important hook in the
install, not a corner case. This playbook
disagrees about what opinionate should therefore do, because O11's human gate is structural rather
than a workaround for a missing capability, and the reserved act is what makes an install
reviewable on every harness alike (M6). The measurement is not in dispute — only the conclusion
drawn from it — and if the owner ratifies §3a's reading instead, the fix is this section, not the
record.

**What the human does, and what you do around it.**

1. You write the files (`.codex/agents/*.toml`, `.codex/hooks.json`, `AGENTS.md`, skills) — file
   writes need no gate and are reviewable as a diff.
2. You **tell the human exactly which two grants are needed and what each one lets run**, then stop.
   The human grants them in their own `$CODEX_HOME` — through Codex's own interactive review, or by
   their own decision to write the keys.
3. You **read the state back** and record what you observed: `codex app-server --listen stdio://` →
   `hooks/list` reports every hook Codex resolved for a cwd with `key`, `currentHash`, `trustStatus`
   (`managed|untrusted|trusted|modified`), `source`, `sourcePath`. It needs no credentials and costs
   nothing. `trustStatus: trusted` is the evidence the grant happened; your own belief is not.
4. Never `--dangerously-bypass-hook-trust` as an install outcome. It is per-invocation
   (`cx#12-hook-trust-gate-and-headless-act`), so it does not persist, and a flag the human must
   remember is the opposite of a structural delivery (`owner-preferences-root` / M0).

**Three properties of hook trust that bite an updater** (`cx#13-hook-trust-persisted-act`). Two are
observed: the key is Codex's own hook identity (`<hooks.json path>:<event>:<block index>:<hook
index>`), and the hash is **not** the sha256 of `hooks.json` — so neither can be derived offline and
both are read back from `hooks/list`. The third, **content-boundness** — edit `hooks.json` and
`trustStatus` flips to `modified`, so every re-install re-enters the gate — comes from that probe's
**manual-procedure prescription** ("re-run after ANY `hooks.json` edit"), not from its `observed:`
line, which measured one write and one flip: treat it as the procedure the record prescribes rather
than as a measured transition, and plan for a re-grant on every hook change rather than being
surprised by a silently dead hook.

**Named honestly: the project-scoped composition is UNPROBED.** Probe 13 measured a **user-level**
`hooks.json`. A repo-shipped `.codex/hooks.json` sits behind **both** gates, and nobody has run the
pair together (run notes, "Facts a Codex install playbook should take from this run" §3b). The live
risk is **ordering**: if `hooks/list` will not resolve an untrusted project's hooks at all, the
read-back cannot precede the project-trust write, and a sequence built on the user-level procedure
**deadlocks** — it needs a hash it cannot read until it performs a write it sequenced after the
read. Do not generalise the user-level procedure to repo-shipped hooks. If you hit this, the
honest outcomes are: stage the files, report the ordering question as the blocker, and record the
goal `installed-unverified` with a note. The fix is a two-gate probe with the ordering as its
question — not a guess in this file.

## The carriers, and the channels that evidence them

**Carriers** — what Codex actually offers, and what each one means for placement:

| carrier | property that decides how it is used | evidence |
|---|---|---|
| `AGENTS.md` chain | root-down, and **broadcast**: a subagent is assembled with the project instruction chain, so nothing main-agent-only may live here — ever | `cx#01-agents-md-chain-merge-and-override`, `cx#02-agents-md-reaches-subagent` |
| `SessionStart` hook | fires for the **main session only**, with no `agent_id` filter needed — the brief's channel | `cx#03-sessionstart-fires-for-subagent` |
| `SubagentStart` hook | injects into the **child alone**, matchable on `agent_type` — a per-role channel Claude Code has no counterpart for | `cx#04-subagentstart-injection-is-subagent-only` |
| `.codex/agents/*.toml` roles | `developer_instructions` reach the spawned child, and the file pins **model and effort** per role | `codex-role-pins-model-and-effort`, `cx#05-project-local-agent-roles` |
| `Stop` hook | fires main-session-only, but its stdout is **not** a model-visible channel and forces no continuation | `cx#14-stop-hook-injection-semantics` |
| skills (`$CODEX_HOME/skills`, `<project>/.codex/skills`, `<project>/.agents/skills`) | register and surface headless with **no trust act**, at user + two repo scopes — a listing, and standing context every session pays for | `cx#15-skills-surface-headless` |

**Channels** — how you get evidence that is *not* an agent's self-report:

- **`codex debug prompt-input`** — renders the assembled prompt without an API call. Free. Use it
  for anything about what reached the context: orientation chain, skills listing, project config.
- **`codex app-server --listen stdio://`** — local JSON-RPC, honours `$CODEX_HOME`, needs no
  credentials. `hooks/list` and `skills/list` report the harness's *own view* of its configuration.
  Free. This is the only channel that separates "the hook did not fire" from "the hook was never
  resolved, or resolved untrusted" — a driven run shows only effect (run notes, same section).
- **Session rollouts** (`$CODEX_HOME/sessions/…/rollout-*.jsonl`) — the harness's recorded stream:
  developer prompt items (what a hook or a role actually injected), `turn_context` (the model and
  effort a session really ran on), and the tool-call record. This is the sentinel channel.
- **A recorder hook** — a hook script that appends its stdin payload to a file under the project's
  scratch path. What the probe suite uses to prove firing.

**Three honesty rules, inherited from the suite ([`scripts/probes/README.md`](../scripts/probes/README.md)) — they govern every "Verify" line below.**

1. **Sentinels must be unforgeable.** The thing you look for must exist *only* if the mechanic
   fired — a random token minted for this check, embedded in the realised artifact, found in a
   harness-recorded stream.
2. **Testimony is last, and never alone.** An agent saying it read the doc is the weakest channel,
   and it is the channel this suite has already caught being wrong (`cx#07-subagent-nesting-depth`).
3. **Nothing observed is never a pass, and an absence needs a control.** Before reading an absence
   as evidence, prove the channel would have shown a presence — the suite runs a
   recorder-reachability control first and reports `inconclusive` when even the main agent's
   payload never arrived, because hook firing was observed to be imperfectly reliable and the cause
   was never isolated (run notes, "Observed but not isolated"). Carry that control into your verify
   steps: **an unexplained silence is `installed-unverified`, not a failure and never a pass.**

Where a check is replayable, crystallise it into the project's own script — that is what
`INSTALL.md` §6 means by crystallise. Where it is a one-off manual observation, the dated line in
the alignment-node log is the honest ceiling, recorded as such and never rounded up.

## The goals

Order and ids follow [`goals/GOALS.md`](../goals/GOALS.md). Every goal has a block, including the
ones this harness cannot realise — `unbound` is a row, never an omission. In every block below:
**Reference** names what opinionate ships for Claude Code and the point it was measured at;
**Realise** derives the carrier, for the reason in the header — tagging each file it writes per
entry, not per harness.

---

### G1 `main-brief-delivery` — Codex reference grade: `verified`

**Goal:** `goals/GOALS.md` §G1. Serves `principles-live-in-multiple-homes` (M2),
`principle-complete-brief` (M4), `delegate-by-default` (O1), `hook-only-install-hygiene` (M6).

**Hazards**

- `cx#03-sessionstart-fires-for-subagent` — SessionStart is main-session-only here, so isolation
  needs no filter; do not port Claude Code's gate and then treat the gate as the proof.
- `cx#09-additional-context-threshold` — injected context is truncated by **middle-elision**: an
  oversized brief still opens and closes correctly while its middle sections vanish, so the failure
  is quieter than a dropped tail and a size check that reads head and tail passes over it. The
  per-handler `additionalContextLimit: 0` opt-out is what makes a whole brief arrive.
- `cx#02-agents-md-reaches-subagent` — the orientation chain is broadcast, so the brief may never
  be moved into `AGENTS.md` "to avoid the hook"; that trades a truncation risk for a leak.
- `cx#11-project-hooks-are-trust-gated` + `codex-hook-trust-is-separate-act` — a repo-shipped hook
  is inert until both gates are granted, and it fails **silently**: no payload, no error.

**Verify by external evidence.** Mint a sentinel that exists only inside the delivered brief —
including one placed in its **middle**, which is the only way to catch elision. Then: (a)
`hooks/list` shows the SessionStart hook resolved with `trustStatus: trusted`; (b) the main
session's rollout carries the head, middle and tail sentinels as developer prompt items; (c) a
spawned child's rollout carries **none** of them, with a control proving that child's rollout was
readable at all (probe 03's shape: main payload recorded, `SubagentStart`/`SubagentStop` recorded
for the child). Self-report by the main agent that "the brief loaded" is not evidence.

**Reference.** [`methodology/OPINIONATE_MAIN_AGENT.md`](../methodology/OPINIONATE_MAIN_AGENT.md)
(the brief text — harness-free) plus its Claude Code carrier
[`methodology/hooks/opinionate-main-context.sh`](../methodology/hooks/opinionate-main-context.sh) +
[`settings.hooks.json`](../methodology/hooks/settings.hooks.json), graded `verified` at
`claude-code 2.1.237` on `cc-project-resident-binding-delivers`, `cc-hook-output-10k-truncation`.
Model half: **not a factor** — the carrier facts are harness-pinned on both sides.

**Realise — derive.** Build the Codex carrier: a SessionStart handler emitting the brief, with
`additionalContextLimit: 0` on that handler. The CC reference's *chunking* is a response to a
different cap and does not port as a mechanism; what ports is M4's rule that a principle is never
demoted to a pointer to fit. Node: the handler and its script are `realised: derived`; if the
handler reads the brief from a file placed byte-for-byte from
`methodology/OPINIONATE_MAIN_AGENT.md`, that file is `realised: copied` and stays hash-comparable.

---

### G2 `register-availability` — Codex reference grade: `degraded`

**Goal:** `goals/GOALS.md` §G2. Serves `owner-preferences-root` (M0), `llm-wiki-graph` (K1).

**Hazards**

- `cx#01-agents-md-chain-merge-and-override` — a directory's `AGENTS.override.md` silently
  **replaces** its sibling `AGENTS.md`, so writing the instruction into such a directory is a no-op
  with no error: detect before writing.
- A per-chain size cap is documented but **not probed here** (`goals/GOALS.md` §G4 Codex cell says
  so explicitly) — re-check it against your binary rather than citing a row for it.
- The degradation itself: an instruction to read is a weaker carrier than transclusion — it can be
  skipped. That is why the grade is `degraded`, and it is the honest ceiling, not a defect to hide.

**Verify by external evidence.** Consumers need nothing here — this goal has no consumer binding
by construction. For a **framework-dev** repo on Codex: `codex debug prompt-input`, rendered from
the working directory in question, carries the instruction's sentinel in the `AGENTS.md` prompt
item. That evidences the *instruction arriving*, which is all a `degraded` carrier can claim; that
it was **followed** is behaviour, and the honest check for it is the register slug appearing in the
work product, judged at diff review.

**Reference.** The Claude Code realisation is the root `CLAUDE.md` `@`-import, guarded by
`scripts/check-claude-md-imports.sh`, `verified` at `claude-code 2.1.237`
(`cc-import-transcluded-into-subagent`, `cc-import-in-repo-only`,
`cc-import-silent-drop-missing-target`). It does **not** transfer: the import mechanic is
Claude-Code-pinned. Model half: **not a factor**.

**Realise — derive.** One orientation line in the repo's own `AGENTS.md` chain directing a
work-time read of the register before corpus-touching work. Node: `realised: derived`.

---

### G3 `pre-baked-tier-ladder` — Codex reference grade: `verified`

**Goal:** `goals/GOALS.md` §G3. Serves `model-effort-ladder` (O13), `effort-pinned-per-def` (O45).

**Hazards**

- `cx#10-project-config-is-trust-gated` — repo-local roles were measured **in an explicitly trusted
  project**; untrusted, the project-scoped layer is inert, so the roster silently is not there.
- `cx#05-project-local-agent-roles` records that upstream `openai/codex#15250` reports repo-local
  roles *not* honoured and did not reproduce here — treat a non-loading roster as a live upstream
  question, and check the trust condition first.
- Model half is a **factor** here and under-recorded (architecture §8-C15): the model register
  carries **no Codex model rows at all**, so the ids a role pins are yours to verify against your
  account, never assumed from the record's own observed values.

**Verify by external evidence.** Spawn one child per rung and read the **recorded `turn_context`**
in that child's rollout: it carries the model and effort the session actually ran on. Contrast it
against the main session's `turn_context` as a control — that difference is what makes the reading
a measurement rather than an echo of what you configured (probe 06's shape). Crystallise as a
script: rungs are a fixed list, so this replays.

**Reference.** [`methodology/agents/*.md`](../methodology/agents/) frontmatter `model:` + `effort:`,
`verified` at `claude-code 2.1.237` (`cc-frontmatter-model-and-effort-live`), shaped by
`cc-effort-param-silently-discarded`. On Codex that shaping fact does not apply — this carrier is
**better than the reference**: a role file resolves both halves with no silent-discard hazard
(`codex-role-pins-model-and-effort`).

**Realise — derive.** One `.codex/agents/<role>.toml` per rung, each pinning `model` and
`model_reasoning_effort`. The tier *judgement* is O13's; only the carrier is new. Node:
`realised: derived`.

---

### G4 `knowledge-graph-root-loads` — Codex reference grade: `verified`

**Goal:** `goals/GOALS.md` §G4. Serves `llm-wiki-graph` (K1), `mirror-critical-rules-inline` (K6),
`orient-before-acting` (K7).

**Hazards**

- `cx#01-agents-md-chain-merge-and-override` — the override-suppression no-op again, and here it is
  the *install's* hazard: a subtree launchpad written beside an existing `AGENTS.override.md` never
  loads and never says so.
- `cx#02-agents-md-reaches-subagent` — broadcast: K6's mirroring is cheap here, and the same fact
  is the standing prohibition on main-agent-only content in orientation.
- The documented size cap is not probed on this version (as in G2) — re-check, do not cite.

**Verify by external evidence.** `codex debug prompt-input` from the repo root, and again from a
subtree directory that carries a launchpad: each render carries that file's sentinel, and the
root's sentinel is the control proving the chain assembled at all. Free, replayable, no API call —
crystallise it.

**Reference.** None to copy on any harness: the graph root is the **project's own** file
(bootstrap-if-absent). Claude Code's evidence (`cc-claude-md-reaches-subagent`,
`cc-subtree-claude-md-transclusion`, `verified` @ 2.1.237) is a fact about that harness, not an
artifact. Model half: **not a factor**.

**Realise — derive.** `AGENTS.md` at the root, and where the project also carries `CLAUDE.md`, read
the shared-surface register below before writing either. Node: `realised: derived`.

---

### G5 `subagent-methodology-delivery` — Codex reference grade: `verified`

**Goal:** `goals/GOALS.md` §G5. Serves `opinions-not-tutorials` (M1), `no-voluntary-invocation`
(M5), `principles-live-in-multiple-homes` (M2).

**Hazards**

- `cx#02-agents-md-reaches-subagent` — orientation is broadcast, so role methodology placed there
  reaches **every** role: the per-role carrier is the role file, never the chain.
- `cx#10-project-config-is-trust-gated` — untrusted, the repo's roles are inert (see G3).
- `codex-hook-trust-is-separate-act` — if you use `SubagentStart` as the second channel, it is a
  command hook and carries the hook-trust gate with all of the trust section's consequences.

**Verify by external evidence.** Per role: a sentinel unique to that role's
`developer_instructions`, found in **that child's** rollout as a developer prompt item, with a
second role's sentinel absent from it (probe 05's two-role shape — one arm is the control). If you
also inject via `SubagentStart`, probe 04's shape is the check: the injected sentinel appears in the
child's rollout and **nowhere** in the main session's, while a `SessionStart` control sentinel does
appear in the main one — proving a leak would have been visible.

**Reference.** [`methodology/agents/*.md`](../methodology/agents/) — 19 definitions, `verified` at
`claude-code 2.1.237` (`cc-project-resident-binding-delivers`). The **methodology text in them is
harness-free and is what a derivation reuses**; the frontmatter carrier is not. Model half: **not a
factor** for the carrier (the tier pins are G3's).

**Realise — derive.** Role files carrying each definition's body as `developer_instructions`,
optionally plus an `agent_type`-matched `SubagentStart` injection. Coverage of the opinions in
derived prose is judged, not gated (architecture §8-C14): the spec is the **homes column** of the
opinion register for that role, and the audit's report lists per role the slugs it believes it
covered — a claim to review. Node: `realised: derived`.

---

### G6 `non-voluntary-capability-surfaces` — Codex reference grade: `degraded`

**Goal:** `goals/GOALS.md` §G6. Serves `no-voluntary-invocation` (M5), `one-idea-one-home` (K5).

**Hazards**

- `cx#15-skills-surface-headless` — repo-scoped skills register **while the project is untrusted**,
  unlike `.codex/config.toml` and `.codex/hooks.json`, so a clone's skill descriptions enter the
  context window on the first `codex` run in it; and each one is standing context every session
  pays for.
- The degradation: skills are a **listing**, i.e. exactly the voluntary invocation M5 rejects. The
  def-directed half binds cleanly; the command half has no non-voluntary analogue here. Do not
  paper over that by shipping the commands as skills and calling the goal met.

**Verify by external evidence.** For the def-directed half: a sentinel unique to the routed doc,
found in the **child's rollout** as a recorded file-read result — the recorded read, not the child
saying it read it (honesty rule 2). For any skill surface you do ship: `skills/list` reports scope
and path structurally, and `codex debug prompt-input` shows the description entering the prompt —
which is also the measurement of what it costs every session.

**Reference.** [`methodology/commands/`](../methodology/commands/) (`verified` @ 2.1.237 on
`cc-project-command-namespace-from-path`; note `cc-commands-model-invocable-manual` is
`manual-only` and stays a caveat, not a fact) and the routed docs in
[`methodology/docs/`](../methodology/docs/) reached by def-directed relative reads
(`cc-project-def-directed-relative-read`) — the **routed** docs specifically, which is the
harness-free subset: `methodology/docs/` also holds `agent-knowledge-wiki.md` and
`main-agent-delivery.md`, neither of them routed and both densely Claude-Code-specific.
Model half: **not a factor**.

**Realise — derive.** Routed-doc reads instructed from each role's `developer_instructions`; the doc
**prose** travels unchanged. For the command half, record the gap by name rather than substituting
a listing — a named gap is V5's finding, and `degraded` is the grade that says so. Node: the
instruction carrier is `realised: derived`, and each routed doc placed byte-for-byte from
`methodology/docs/` is `realised: copied` — it has a reference, so it stays hash-comparable.

---

### G7 `audit-runs-off-main-context` — Codex reference grade: `degraded`

**Goal:** `goals/GOALS.md` §G7. Serves `audit-fan-out` (O36), `delegate-by-default` (O1).

**Hazards**

- `cx#07-subagent-nesting-depth` is **`inconclusive`** — never cite it as confirmed, and never build
  on its lean. It leans toward nesting being unavailable, which would mean an in-subagent fan-out
  cannot port; but the trials disagreed about *why* nothing spawned, and the only separating signal
  is child testimony.
- A live **docs-vs-behaviour gap**: the orchestration prompt the main agent receives states that
  sub-agents can spawn their own sub-agents, which is the opposite of what was observed. An agent
  reading its own instructions here will believe the mechanism exists.

**Verify by external evidence.** For the degraded realisation (a main-session foreground batch):
each assessor's own rollout exists and carries its per-role sentinel, and the main session's rollout
records the dispatches. For the nesting question itself, the honest check is **not** another driven
trial: the live lead the run notes name is the `tool_search_call` / `tool_search_output` pair — the
harness's own record of which tools a session's search returned. If a child can be induced to run
that search, the recorded output answers "was the spawn tool ever offered?" without testimony, for
one turn. Until someone runs it, this stays `inconclusive` and the batch stays foreground.

**Reference.** [`methodology/agents/auditor.md`](../methodology/agents/auditor.md), `verified` at
`claude-code 2.1.237` on `cc-nested-fanout-works`, with `cc-fanout-notification-bubbling-manual`
(`manual-only`, so a caveat and never provenance) beside it. The nesting fact is precisely what does
not transfer. Model half: **not a factor**.

**Realise — derive.** The auditor's dimensions, rubric and synthesis are harness-free and travel;
the fan-out shape becomes a main-session foreground batch, and the definition must say so — an
auditor whose prose assumes it can nest will silently do the work in one context. Node:
`realised: derived`.

---

### G8 `occupancy-surfaces-at-bands` — Codex reference grade: `degraded`

**Goal:** `goals/GOALS.md` §G8. Serves `context-pressure-advisory` (O43).

**Hazards**

- `cx#14-stop-hook-injection-semantics` — `Stop` fires, and main-session-only, but its stdout is
  **not** model-visible and forces no continuation: an advisory written to stdout reaches nobody,
  silently. The `systemMessage` wire field is the candidate route and is **unprobed** — treat it as
  a hypothesis to measure, not a mechanism to ship on.
- Model half is a **factor** and unrecorded: the band denominator is a context window, and
  `per-model-context-windows-manual` is a `manual-only` row about Anthropic models. There is no
  Codex-model row anywhere in the model register, so the window must be sourced per model, dated,
  and recorded — never inferred.
- Run notes, "Observed but not isolated": hook firing was seen to be imperfectly reliable, cause
  never isolated. An advisory that must fire once per session inherits that residual.

**Verify by external evidence.** Two separate assertions, and do not let one stand in for the other:
(a) **fired** — a recorder proves the `Stop` payload arrived, and no payload carries an `agent_id`
while `SubagentStop` does (probe 14's shape gives you the once-per-orchestrator property); (b)
**reached someone** — whatever route you chose, evidenced on its own channel. If no route can be
evidenced, the honest state is `installed-unverified` with a note, never `verified`.

**Reference.** [`methodology/hooks/context-monitor.sh`](../methodology/hooks/context-monitor.sh),
`provisional` at `claude-code 2.1.237`: its carrier is verified but its band/debounce tail rests on
`cc-stop-injection-attachment-type-manual`, `cc-compact-boundary-entry-manual` and
`cc-genuine-prompt-discriminator-manual`, all `manual-only`. Its **injection** mechanism
(`cc-stop-injection-forces-continuation`) is exactly what Codex does not do.

**Realise — derive.** The band arithmetic and the advisory's judgement (fact only, never a gate)
port; the delivery does not. Node: `realised: derived`.

---

### G9 `install-hygiene-and-trust` — Codex reference grade: `verified`

**Goal:** `goals/GOALS.md` §G9. Serves `hook-only-install-hygiene` (M6), `rule-of-two` (O11),
`owner-preferences-root` (M0).

**Hazards** — the whole trust section above is this goal's hazard list. In one line each:
`cx#10-project-config-is-trust-gated` (project layers inert until granted),
`cx#11-project-hooks-are-trust-gated` (a cloned repo's hooks do not execute — the property that
makes cloning safe), `codex-hook-trust-is-separate-act` + `cx#12-hook-trust-gate-and-headless-act`
(writing a hook is not enabling it; the only per-invocation lever is a bypass flag),
`cx#13-hook-trust-persisted-act` (grant is content-bound and its key/hash cannot be computed
offline — and its scope is **user-level only**; the project-scoped composition and its ordering risk
are unprobed, run notes §3b).

**Verify by external evidence.** `hooks/list` for the target cwd: every hook opinionate wrote is
resolved, from the expected `sourcePath`, with `trustStatus: trusted` after the human's grant and
`untrusted`/`modified` before it. Structural, free, and it is the one reading that distinguishes
"did not fire" from "was never resolved". Then re-run the whole install: idempotence means the
second run writes nothing and reports the same state — **unmeasured on any harness today**
(`goals/GOALS.md` §G9 Claude Code cell), so measure it here rather than assuming it.

**Reference.** This repo's own copy-rung machinery —
[`scripts/inline-methodology.sh`](../scripts/inline-methodology.sh),
[`inline-map.sh`](../scripts/inline-map.sh),
[`check-inlined-copies.sh`](../scripts/check-inlined-copies.sh), the alignment node and
[`check-alignment-node.sh`](../scripts/check-alignment-node.sh) — `provisional`, and explicitly
**this repo's own realisation of the copy rung**, legitimate because this repo sits at the probed
Claude Code point (architecture §0.5). It is **not** a consumer requirement and this playbook does
not present it as one: a project that derives writes its own check.

**Realise — derive.** File writes staged as a reviewable diff, the two grants surfaced and stopped
on, the read-back recorded. Node: `realised: derived`; the goal's install state is
`blocked-user-step` with a note until the grants exist.

---

### G10 `background-delegation-protocol` — Codex reference grade: `unbound`

**Goal:** `goals/GOALS.md` §G10. Serves `fire-and-forget-background-delegation` (O4),
`steer-resume-vs-fresh-spawn` (O5).

**Hazards.** None recorded — and that *is* the hazard: the evidence cell is empty because nothing
here is evidence for a binding. No probe covers dispatch asynchrony or a notification wake on
Codex. Writing orchestration prose that assumes the Claude Code protocol would import a harness
fact that nobody measured on this one.

**Verify by external evidence — what you must build.** No probe exists. The check is: dispatch a
child whose work takes measurably longer than one turn, and read the **main session's rollout** for
whether it continued before the child's completion, and whether a completion event was recorded.
Sentinel both sides with tokens minted for the run. The main agent's account of whether it "waited"
is not evidence — it is the single least reliable channel for exactly this question.

**Reference.** The brief's §background-delegation
([`methodology/OPINIONATE_MAIN_AGENT.md`](../methodology/OPINIONATE_MAIN_AGENT.md)), `verified` at
`claude-code 2.1.237` on `cc-dispatch-defaults-to-background`. The *opinion* (O4/O5) is harness-free;
the fact underneath it is not, and O4's "never opt out" phrasing is a consequence of a default that
has not been measured here. Model half: **not a factor**.

**Realise — derive.** State the protocol as the opinion, and state the harness fact as unmeasured
in the derived prose, so the orchestrator does not act on a borrowed default. Node:
`realised: derived`, install `installed-unverified` with a note until the check above runs.

---

### G11 `frontier-tier-routing` — Codex reference grade: `verified`

**Goal:** `goals/GOALS.md` §G11. Serves `informed-tier-consent` (O39), `frontier-lift-execution`
(O44), `model-effort-ladder` (O13).

**Hazards**

- The inherit half is **docs-only**: omitting a role's model key is documented to take the parent's
  value, and only the explicit pin was probed (`codex-role-pins-model-and-effort`,
  `goals/GOALS.md` §G11 Codex cell). Do not build inherit seats on it without checking it.
- O39's consent check needs an agent to read **its own model**. That signal has no Codex evidence at
  all, and O39's own rule governs: where the model cannot be determined, the check **does not fire**
  — never fabricate a model to have something to say.
- Model half is a **factor**, and no Codex model rows exist in the model register (as in G3): ids
  are yours to verify, dated, against your account.

**Verify by external evidence.** The child's recorded `turn_context` model field, against a main
session running a different model as control (probe 06's shape). For an inherit seat, the same
reading with the parent's model varied across two runs — that variation is the measurement; a single
run cannot distinguish inheritance from a coincidence.

**Reference.** `model: inherit` frontmatter in the C-suite + elite-worker definitions plus the
brief's §model-tiers consent text, `verified` at `claude-code 2.1.237`
(`cc-frontmatter-model-and-effort-live`, `cc-model-override-honoured`), with
`cc-env-override-outranks-frontmatter` as the hazard that one stray environment variable collapses
the roster.

**Realise — derive.** Role-file pins for the fixed rungs; the inherit seats only once the omit-key
behaviour is checked on your binary. Node: `realised: derived`.

---

### G12 `isolated-parallel-work` — Codex reference grade: `unbound`

**Goal:** `goals/GOALS.md` §G12. Serves `worktree-isolation-conditional` (O6).

**Hazards.** None recorded; nothing probed, nothing documented in the record. The trap is the
inverse of a missing feature: O6's **forbidding** half ("never for chained or dependent work")
needs no mechanism and still applies unchanged, so the absence of isolation does not suspend the
opinion — it removes the option the opinion's other half recommends.

**Verify by external evidence — what you must build.** If the project builds its own isolation
(separate checkouts driven by the orchestrator, say), the check is that two concurrent runs wrote
into different working trees and neither observed the other's uncommitted state — read from the
filesystem and from git, not from either agent's account of where it was working. If the project
builds nothing, there is nothing to verify and the honest record is the gap.

**Reference.** Claude Code's is a **recommended setting**, not an artifact —
`worktree.baseRef: head`, `provisional` because its only row is `cc-worktree-baseref-head-manual`
(`manual-only`). Nothing here to copy even at a matching point. Model half: **not a factor**.

**Realise — derive, or record the gap.** Either is legitimate; inventing a Codex isolation feature
is not. Node: `realised: derived` where something was built, otherwise no artifact row and the goal
recorded with a note naming the gap.

---

### G13 `outside-in-verification-surface` — Codex reference grade: `unbound`

**Goal:** `goals/GOALS.md` §G13. Serves `verify-via-verify-skill` (V6),
`running-app-is-the-proof` (V1).

**Hazards**

- No verify-equivalent has been identified on Codex. `cx#15-skills-surface-headless` is cited in
  this cell as a **candidate carrier only** — a surface a future probe would test, never a binding.
  Reading it as one would ship a verifier that believes it has a driving surface.
- V6's escalation clause is therefore **load-bearing here, not a fallback**: with no surface, the
  verifier escalates rather than substituting a self-report — and a self-report is precisely what a
  verifier without a surface will otherwise produce.

**Verify by external evidence.** Whatever app-driving surface the project supplies, the evidence is
the same shape as V1 demands: the running app recorded doing the thing — process output, a request
log, a screenshot, an artifact on disk — carrying a sentinel minted for the run. The verifier's
report is the *presentation* of that evidence, never the evidence.

**Reference.** [`methodology/agents/verifier.md`](../methodology/agents/verifier.md) plus Claude
Code's built-in `/verify` skill, `provisional` — its row
`cc-verify-skill-bundling-inconclusive` is **`inconclusive`** and settles nothing even there. Model
half: **not a factor**.

**Realise — derive.** Port the verifier's discipline (V1–V5, R6) with the harness-specific surface
named as absent, so the escalation clause fires on first use instead of being quietly skipped.
Node: `realised: derived`.

---

## Shared-surface register — files this install writes that other harnesses read

The rule: **a file carries only what is safe under the union of its readers' semantics.**

| file | readers | what that forces |
|---|---|---|
| `AGENTS.md` (chain) | Codex (broadcast, `cx#02-agents-md-reaches-subagent`) and Grok (broadcast, `gk#03-orientation-reaches-subagent`) | nothing main-agent-only, ever — the brief never goes here, on any harness |
| `CLAUDE.md`, if the repo carries one | Claude Code (`cc-claude-md-reaches-subagent`) and Grok (`gk#01-orientation-files-discovered`, `gk#02-claude-compat-bleed`) | a Grok session in this repo loads **both** orientation files: keep them non-contradictory, and keep nothing Grok-critical behind a Claude-Code `@`-import (`grok-claude-import-not-followed-provisional`) |
| `.claude/` tree, if present | Grok reads much of it including `settings.json` hooks (`gk#02-claude-compat-bleed`), with no per-project opt-out (architecture §8-C3) | a Codex-only install must not "tidy" a repo's Claude Code artifacts; and anything it does add there must fail closed off-harness |
| `.codex/hooks.json`, `.codex/config.toml` | Codex only, and only when trusted (`cx#10`, `cx#11`) | safe to write ahead of the grant — they are inert, which is the property that makes staging them reviewable |
| `<project>/.codex/skills`, `<project>/.agents/skills` | Codex, **registering while untrusted** (`cx#15-skills-surface-headless`) | the one Codex surface that is live in a fresh clone with no grant: write here only what you would accept a stranger's clone loading |

## First run vs later runs

Straight from `INSTALL.md` §7 rule 5 and architecture §8-C10 — restated here only because the Codex
lane's cheap structural channels tempt the shortcut:

- **First run has no anchors and reads everything, by design.** There is no `audited_up_to`, so
  there is nothing to narrow against. Do not substitute "what looks opinionate-shaped" for the pass.
- **Later runs narrow first, then judge.** Diff the register between the node's `upstream.sha` and
  the SHA you pinned this run, and diff the project since `audited_up_to`. Both halves: a conflict
  can arise from project content written under an **unchanged** row just as easily as from a row
  that moved, so a clean register diff is never "nothing to align".
- **Narrowing is deterministic; conflict-finding is judgement.** A changed row names where content
  *might* now conflict — a search hint, never a proof that nothing else does.
- **Currency is part of the narrowing here.** If the binary's version is newer than `0.148.0`, every
  grade above decays to its stamp and the re-probe is the fix — not a re-read of this file.

## What the alignment node records at the end

Per [`docs/opinionate/alignment-node.md`](../docs/opinionate/alignment-node.md) — that spec is
canonical; this is only what is Codex-specific about filling it in.

- `targets:` includes `codex`, and `harness.codex.version_last_verified:` carries the binary version
  you actually ran against (`0.148.0` today).
- **One `goals:` row per goal, all thirteen** — omission reads as "not applicable" where the honest
  answer is a state word. `binding:` is copied from `goals/GOALS.md`'s Codex cell (`verified` ×6,
  `degraded` ×4, `unbound` ×3 today); `install:` is this project's own state.
- **`install: blocked-user-step` is the normal Codex outcome for G9 until the human grants the two
  gates**, and such a row **must** carry a `note:` saying which grant is outstanding.
  `blocked-provisional` is retired — a reference's grade blocks nothing.
- **Trust grants are never recorded in the node.** They are machine- and user-scoped; recording one
  as repo state means a collaborator's fresh clone inherits a lie. Verify steps re-derive the local
  truth live, every time, through `hooks/list`.
- **`realised:` is per entry, not per harness — a Codex manifest is normally mixed.** The tag is
  written by whichever step produced the file (rev 8 §0.3(a)), and the two cases part on one
  question: *is there a reference whose bytes this file is supposed to equal?* Every **carrier** on
  this harness is `derived` — the hook scripts, the role files, the `AGENTS.md` content — because no
  Codex realisation exists to copy, so the reconcile re-judges those against the register delta and
  must never hash-compare or "fix" them by copying; a derived carrier reported as drift is a bug in
  the reconcile, not a finding about the project. But a **harness-free file placed byte-for-byte** —
  one of the **routed mechanics docs** — `discovery-to-determinism.md` and its two companions,
  `reference-conformance.md`, `gherkin-style.md`, the ten `marketing-*.md`; NOT everything under
  [`methodology/docs/`](../methodology/docs/), which also holds `agent-knowledge-wiki.md` and
  `main-agent-delivery.md`, both densely Claude-Code-specific and neither a file an install places
  — or the brief text if your carrier
  reads it from its own file rather than embedding it — *does* have a reference, and is
  `realised: copied` so that drift in it is still caught. Tagging such a file `derived` would retire
  exactly the drift detection the field exists for: the node's checker skips hash comparison
  entirely for `derived` rows ([`alignment-node.md`](../docs/opinionate/alignment-node.md), the
  `realised:` section).
- The log entry is dated and names what was verified, on which channel, and what was left blocked —
  including any check whose honest ceiling was a one-off observation rather than a crystallised
  script.

## What is provisional or inconclusive on this harness today

Dated 2026-08-20 against `codex-cli 0.148.0`, from the record and its run notes. **No step above
treats any of these as settled**, and none may be cited as provenance for a `verified` claim.

- **`cx#07-subagent-nesting-depth` — `inconclusive`.** Whether a subagent can spawn its own
  subagent is *not answered*. It leans unavailable; the trials disagreed about why, the harness's
  own orchestration prompt says the opposite, and the only separating signal is child testimony.
  G7 degrades to a foreground batch because of this, and the settle is the recorded
  `tool_search_call` / `tool_search_output` lead, not another driven trial.
- **The project-scoped two-gate composition — UNPROBED** (run notes §3b). Probe 13's procedure was
  measured on a **user-level** `hooks.json`; the ordering question (does `hooks/list` resolve an
  untrusted project's hooks?) decides whether an installer sequence even terminates. Named as a
  deadlock risk, not designed around.
- **What Codex's `currentHash` is taken over — not established** (`cx#13-hook-trust-persisted-act`).
  The run falsifies the naive file-hash derivation without showing what the hash *is* over. That is
  enough for the install consequence (read it back, never compute it) and nothing more.
- **`Stop`'s alternative delivery route — unprobed** (`cx#14-stop-hook-injection-semantics`). The
  `systemMessage` wire field is a candidate; the supporting observation about the binary's wire
  types is corroborating, explicitly not a measurement.
- **Public URL egress and `web_search` — `manual-only`**
  (`cx#50-manual-public-url-and-web-search`). `cx#08-url-content-reaches-agent` measured the
  sandbox/network half against a **loopback** fixture; DNS and public egress are unmeasured, which
  is why `INSTALL.md` §1 offers the cross-install fallback rather than assuming a fetch works here.
- **The `AGENTS.md` per-chain size cap — documented, not probed** on this version. Re-check against
  your binary before relying on a chain fitting.
- **Hook firing was observed to be imperfectly reliable, cause never isolated** (run notes). This is
  recorded as an observation, not a verdict — and it is why an absence needs a control before it is
  read as anything.
- **No Codex rows exist in the model register.** Every model-dependent claim on this harness (G3,
  G8, G11) is yours to verify and date; the register offers nothing to cite, and C15's warning
  applies literally — "the model matches" is, for the rest of the blocks, *not a claim anyone made*.
- **Only two `codex-*` slugs exist in the harness register.** Every other citation above is a raw
  probe id awaiting a mint (`goals/GOALS.md` §TODO-mint queue). A raw id resolves to the record but
  carries no currency stamp of its own — read the record's date, which is the header's date.

## Rollback / remove

De-targeting Codex is the inverse desired-state — *ensure absent* — so a repo does not keep residue
that a later reader mistakes for a live install (`hook-only-install-hygiene` / M6):

1. Remove the artifacts the node's manifest lists for this target: `.codex/agents/*.toml`,
   `.codex/hooks.json`, any `.codex/config.toml` keys the install added, any skills it wrote under
   `<project>/.codex/skills` or `<project>/.agents/skills`, and the `AGENTS.md` content it added
   — **content it added**, not the file: a project's own orientation is not opinionate's to delete
   (`INSTALL.md` §7 rule 4).
2. Tell the human which `$CODEX_HOME/config.toml` entries are now stale — the `[projects."…"]`
   trust grant and any `[hooks.state."…"]` entries for the removed hooks. **You do not edit their
   home config**: the same reservation that stops you granting a gate stops you revoking one.
   `hooks/list` shows the leftover entries so the human can act on evidence.
3. Drop `codex` from the node's `targets:`, remove its `goals:` rows and manifest entries, and log
   the removal with its date. A target removed silently reads, next reconcile, as a target that was
   never installed.
