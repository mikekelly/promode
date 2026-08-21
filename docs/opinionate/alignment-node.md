# The alignment node — spec

Every project opinionate is installed into carries **one** alignment node at
`docs/opinionate/ALIGNMENT.md`, linked from the project's root orientation file. It is the only
place a later reconcile learns two things it cannot re-derive: **which upstream SHA this project
was last aligned against**, and **what the install actually wrote**. Ratified shape:
[`docs/design/2026-08-20-multiharness-architecture.md`](../design/2026-08-20-multiharness-architecture.md)
§3; this doc is that section made precise enough to check, and
[`scripts/check-alignment-node.sh`](../../scripts/check-alignment-node.sh) is the check.

**Why a graph node and not a dotfile.** Audit state lives in the knowledge base, never in a
bespoke `.opinionate/state.json` (K1/O35). Agents orient on the graph before working, so a node
is read by construction; a parallel store is read only by whatever remembers it exists. And the
node's prose head is what a *human* reads to understand the install — a JSON file is not that.

**Why a fenced block inside the prose.** The fence is the deterministic surface: agents orient on
the node like any graph node, and a checker extracts the fence and parses it strictly. Structure
inside markdown, fence-aware extraction, is this repo's existing pattern rather than a new
convention (M7's extractor lineage, O12).

## What never goes in it

**Machine- and user-scoped facts.** A harness's trust grant — the Claude Code trust dialog's
record, Codex `trust_level`, Grok `trusted_folders.toml` — is a fact about *one machine and one
person*, not about the repo. Recording it as repo state means a collaborator's fresh clone
inherits a lie. The node records that a goal **requires** a user trust step
(`install: blocked-user-step`, with a note saying so); verify steps re-derive the machine-local
truth live, every time.

**Anything the graph already carries.** Binding grades are *cited* from
[`goals/GOALS.md`](../../goals/GOALS.md), never restated differently. Per-goal provenance URLs are
not copied here — the playbook carries them, and a fork of provenance rots.

## The two status axes, never conflated

| axis | whose knowledge | vocabulary |
|---|---|---|
| `binding` | **upstream's** knowledge about the harness — copied verbatim from `goals/GOALS.md` | `verified` · `provisional` · `degraded` · `unbound` |
| `install` | **this project's** state | `absent` · `installed-unverified` · `verified` · `blocked-user-step` · `blocked-provisional` · `drifted` · `stale` |

Conflating them is how "we installed it" gets read as "we know it works". They move
independently and often disagree: a goal can be `binding: provisional` (upstream's evidence for
the mechanism is below record grade) while its `install: verified` (a verify step exercised it
here), and the reverse is just as common.

`install: verified` means **a verify step exercised the installed carrier, on the harness version
recorded in `harness.<target>.version_last_verified`, on the date in
`upstream.reconciled_at`** — an audit record with a pin, never a guarantee. Anything installed but
not exercised is `installed-unverified`, and the difference is the whole point of recording both.

## The fence — format

One ```` ```yaml opinionate-alignment ```` fence, opened once and closed. The layout is
**deliberately flat**: dotted scalar keys, and the two collections as column-0 sequences of
one-line flow mappings. Flat is what lets a strict parser be a page of bash with no `yq`
dependency, while the block stays real YAML that a consumer on another toolchain can parse
properly. Nesting is what would force a stateful, indentation-sensitive parser — and it is where a
hand-edit silently mis-indents.

```yaml opinionate-alignment
schema: 1
upstream.url: https://github.com/<owner>/opinionate
upstream.runbook: https://raw.githubusercontent.com/<owner>/opinionate/<ref>/INSTALL.md
upstream.ref: main
upstream.tag: none
upstream.sha: <full 40-hex sha the copies came from>
upstream.reconciled_at: <YYYY-MM-DD>
audited_up_to: <full 40-hex sha — this project's HEAD at the last reconcile>
targets: [claude-code]
harness.claude-code.version_last_verified: 2.1.237
goals:
- {harness: claude-code, goal: G1, slug: main-brief-delivery, binding: provisional, install: verified}
artifacts:
- {path: .claude/agents/auditor.md, sha256: <64-hex>}
```

**Keys.** The scalar vocabulary is **closed** — `schema`, `upstream.{url,runbook,ref,tag,sha,
reconciled_at}`, `audited_up_to`, `targets`, and `harness.<target>.version_last_verified` — and
the checker fails on anything else. That is deliberate: a typo'd key silently ignored is how state
quietly stops being recorded while the node still looks complete. Required: `schema`,
`upstream.url`, `upstream.ref`, `upstream.sha`, `upstream.reconciled_at`, `audited_up_to`,
`targets`, plus a `version_last_verified` for every declared target.

**`goals:` entries** carry the id **and** the slug (`goal: G1, slug: main-brief-delivery`) because
`goals/GOALS.md` heads each goal with both — citing both is what turns a renumber on one side or a
rename on the other into a build failure instead of a silent mis-citation. Coverage is **complete**:
every declared target × every goal in `GOALS.md`. An omitted row reads as "not applicable" where
the honest answer is a state word, so omission is a failure (V5). An optional `note:` tail carries
one clause of context; a `blocked-user-step` or `blocked-provisional` row **must** carry one,
because a blocked state that does not name what blocks it hands the next reconcile an unexplained
stop.

**A `note:` value is always a double-quoted scalar** — `note: "…"` — and that is the one place the
"real YAML" claim above was nearly lost. Inside a flow mapping a bare `,` is an entry separator, so
an unquoted note containing a comma parses, in a real YAML parser, as a truncated note plus a
spurious null key: the strict bash reader and the YAML consumer would then disagree about recorded
state, and the closed-key-vocabulary property would silently not hold on the YAML side. Quoting
closes that for every flow-mapping metacharacter at once (`,` `:` `{` `}`), where banning one
character would only close the instance someone happened to notice. The note may not itself contain
a `"`. For the same reason an artifact `path` may not contain a comma; the checker refuses to parse
such a row rather than reading half of it.

**`artifacts:` entries are derived, never hand-typed.** The set comes from the install's own map
(`scripts/inline-map.sh` on Claude Code — the single place that decides what an install writes)
and each hash is taken from the file on disk. The checker asserts set equality in both directions:
a mapped artifact missing from the manifest is invisible to drift detection; a manifest entry the
map no longer writes is a retired artifact left recorded (M6's stale-artifact rule). Regenerate
with `./scripts/check-alignment-node.sh --write-manifest` after re-inlining.

**The `audited_up_to` anchor must be an ancestor of HEAD.** It is what makes a later reconcile's
narrowing deterministic (C10): diff the register between `upstream.sha` and the new upstream SHA,
diff the project since `audited_up_to`, judge outward from the changed rows. An anchor off the
current history makes that diff describe work that never happened. The checker fails — never skips
— when the anchor is missing from the repository, because a skip would make the check vacuous in
exactly the unattended environment (CI, a shallow clone) it exists to guard.

## Deliberately not in the fence

- **A merged config file** (Claude Code's `.claude/settings.json`) is **not** a manifest artifact.
  It is produced by merging a fragment into a file the project co-owns, so a whole-file hash would
  report drift on every legitimate project edit. What opinionate owns there is the hook events it
  declares, and those are compared per event, not per file.
- **A per-artifact `goal:` tag.** It cannot be derived from the install map, and a hand-typed
  column is exactly the kind of claim that rots while reading as authoritative. Goal state is
  tracked per target in `goals:`; the manifest's one job is drift.
- **A per-goal date.** `upstream.reconciled_at` stamps the state and the log carries the history;
  a second date per row is unverifiable by construction and duplicates both (K5).
- **History.** Git plus the append-only log carry what changed and why. The fence holds only
  *current* state.

## The log

Append-only, newest first, one dated entry per reconcile run: what it did, what it found, what it
left blocked. Supersede, never overwrite — the same discipline the rest of the graph follows
(K2/K3).

## When the manifest outgrows the node

At a few dozen artifacts it reads fine inline. If it grows past readability, move **only** the
manifest to a linked sub-node (`docs/opinionate/ALIGNMENT-MANIFEST.md`) — still in the graph, so
the graph-residency constraint holds. Not split pre-emptively: one node until a real one needs
two.
