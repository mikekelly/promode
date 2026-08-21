# The alignment node — spec

Every project opinionate is installed into carries **one** alignment node, **inside the project's
own knowledge graph** and linked from its root orientation file. `docs/opinionate/ALIGNMENT.md` is
the default *where the project already has a `docs/` tree*; a project whose graph is rooted
elsewhere (`knowledge/`, say — task 74's consumer has no `docs/` directory at all) puts the node
under **its** root, because creating a competing top-level tree in a repo that deliberately does
not have one is K1's "integrate, don't fence" broken by the spec (finding I-6; the runbook step is
[`INSTALL.md`](../../INSTALL.md) §9, and the checker takes the path as `NODE_FILE=`). What is
invariant is *one* node, in the graph, linked from the root — not its path. It is the only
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
| `install` | **this project's** state | `absent` · `installed-unverified` · `verified` · `blocked-user-step` · `met-no-artifact` · `drifted` · `stale` |

Conflating them is how "we installed it" gets read as "we know it works". They move
independently and often disagree: a goal can be `binding: provisional` (upstream's evidence for
the mechanism is below record grade) while its `install: verified` (a verify step exercised it
here), and the reverse is just as common.

**`met-no-artifact` — the goal is realised here and nothing was installed to carry it** (added
2026-08-21, task 77, closing task 74's finding I-7). Some goals are met by how the project works
rather than by a file: the Claude Code playbook tells a *consumer* to record G2
`register-availability` as met by the audit's own fetch of the register at the pinned SHA —
"derive nothing and copy nothing" — and there is no artifact to point at, by design. The
vocabulary had no word for that, so the first real consumer recorded `installed-unverified`,
which claims a carrier is in place and merely unexercised when nothing is in place and nothing is
pending. The token takes the **same mandatory `note:`** as `blocked-user-step`, for the same
reason: a goal claimed met with no artifact and no sentence naming what meets it is an
unfalsifiable claim that the next reconcile inherits and cannot re-derive.

**Not-applicable is deliberately NOT a second token.** A goal whose mechanism this project does
not use (G12 `isolated-parallel-work` in a project that never dispatches isolated work) is
`absent` **plus a note saying why nothing needs to install it** — already expressible, and the
honest reading: nothing here realises it. Reaching for `met-no-artifact` there would claim a
realisation that did not happen, which is the same conflation of the two axes this section exists
to prevent, one word further on.

**`install: blocked-provisional` is retired (rev 8 §0.3(b), task 71).** Under owner ruling 4 a
reference's grade no longer gates a project: a `provisional` reference is copied-or-derived and
then externally verified like any other, so a row's install state has nothing left to couple to
its binding grade. The token's former cases are covered by `installed-unverified` plus the
mandatory `note:` — the carrier is in place, unexercised, and the note says why it hasn't been.
The checker rejects the token outright rather than accepting it as a synonym, because a silently
accepted retired token is exactly the kind of state that quietly stops meaning what it says. No
consumer node has ever carried this token — the vocabulary change ships with no migration to run
(P16).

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
- {path: .claude/agents/auditor.md, sha256: <64-hex>, realised: copied}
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
one clause of context; a `blocked-user-step` row and a `met-no-artifact` row **must** each carry
one, because a blocked state that does not name what blocks it — or a met state that names nothing
that meets it — hands the next reconcile an unexplained stop or an unfalsifiable claim.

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

**Every `artifacts:` entry carries `realised: copied|derived` (rev 8 §0.3(a), task 71) — why the
field exists at all.** A `copied` entry has a reference to compare against: if the reference moved,
re-copy; if the on-disk bytes disagree with the manifest's recorded hash and the reference did not
move, the project edited its copy, and that is a finding. A `derived` entry has no reference —
there are no upstream bytes for it (C13: a derivation realises the goal from the goal, its hazards,
and the opinion register's homes column, not from a template) — so there is nothing honest to
compare its hash against; the reconcile re-judges it against the *register delta* instead, and
being derived is never itself a finding. Untagged, a derived artifact reads as `drifted` on the
next reconcile exactly like an edited copy would, and the reconcile then "fixes" it by re-copying —
clobbering a deliberate derivation with a reference that was never its source. The checker
therefore requires the tag on every row, rejects a value outside `copied`/`derived`, and skips the
hash comparison entirely for `derived` rows: it still asserts the file exists (an artifact the
install claims to have written must be on disk), just never that its bytes match what was recorded
at the last write. `--write-manifest` (Claude Code's writer, driven by `scripts/inline-map.sh`)
always emits `realised: copied` for every path it writes, because everything that map names is, by
construction, copied from a reference — a project that derives writes those rows by other means,
never through this map. Provenance stays in the log, never only there: the log is for humans, and
the reconcile's drift comparison is mechanical and runs before any human reads it, so log-only
provenance is provenance the comparison cannot see (the rejected alternative, rev 8 §0.3).

**The manifest<->map set-equality check applies in only one direction to a `derived` row.** Every
path `scripts/inline-map.sh` names must still appear in the manifest, `copied` or `derived` — that
direction is untouched. But a `derived` row is exempt from the *other* direction ("every manifest
path must be one the map writes"): a derivation has no reference to have been copied from (C13),
so it necessarily sits at a path the map does not name — that is what a *correct* `derived` row
looks like, not a retired artifact left recorded (M6's stale-artifact rule is about `copied` claims
the install no longer makes; it was never about paths the map never claimed in the first place).

**`--write-manifest` never downgrades or drops an existing `derived` row.** The writer only knows
how to copy — it walks `scripts/inline-map.sh` and regenerates a `realised: copied` row for every
path the map names, on Claude Code. Left unguarded, regenerating the whole `artifacts:` block from
that map alone would silently erase or re-tag any hand-written `derived` row, since by the rule
above those rows sit at paths the map never mentions. That is the same false positive the tag
exists to prevent, one documented post-inline step later: derive, run `--write-manifest`, lose the
tag, read as drift, get "fixed" by a re-copy that clobbers the derivation. So the writer preserves
every existing `realised: derived` row byte-for-byte — path, hash, and tag all untouched, the hash
never recomputed against a non-existent upstream — merging it into the regenerated block rather
than treating regeneration as a clean slate.

**`realised:` is a self-asserted claim, not independently derived data.** Unlike the hash (checked
against the file on disk) or the goal/binding pair (checked against `goals/GOALS.md`), nothing
verifies that a row tagged `copied` was actually copied from a reference, or that a row tagged
`derived` was actually derived rather than hand-edited after a copy. Flipping a row from `copied` to
`derived` disables its drift detection by design — that is the whole point of the tag — which also
means a mis-tagged `copied` row silently stops being checked. This repo carries a second,
independent guard over the same claim: `scripts/check-inlined-copies.sh` compares every
`methodology/`-mapped file to its `.claude/` copy directly, so a wrongly `derived`-tagged row here
would still be caught there. A consumer project has no such second guard — the `realised:` tag is
the only place that claim is recorded, and nothing enforces its truth beyond whoever writes the
row.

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
