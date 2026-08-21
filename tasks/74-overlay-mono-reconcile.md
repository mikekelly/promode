# Task 74 — T-7: first real-consumer reconcile — `~/code/overlay-mono` (owner-designated target)

## Brief
- **Orient** — this repo's `INSTALL.md` (the entry runbook — follow it *literally*, as an agent arriving with no other context would; it is the artifact under test as much as the target repo is), `playbooks/claude-code.md` (task 72), `docs/opinionate/alignment-node.md` (spec), architecture rev 8 §6.3 conduct rule (C9: change anything that conflicts, provenance-preserving, reviewable diff, non-destructive of non-conflicting knowledge; C10: first run unnarrowed), owner ruling 2 on `KANBAN_BOARD.md` (judgement-driven alignment: "there won't always be a clear delineation about what is opinionate vs what is project"), owner ruling 4 (realise each goal; copy a reference where the point matches, derive otherwise; verify by external evidence). The target: `~/code/overlay-mono` — an existing real project with its own `CLAUDE.md`/`AGENTS.md`/`.claude/` (treat its content as the project's knowledge, K1: integrate, don't fence; supersede conflicts with a pointer to the register row, never silently overwrite, never discard non-conflicting knowledge).
- **Specify** — the full first-run alignment pass against overlay-mono, **staged as a reviewable diff and never committed into overlay-mono** (C9's diff gate; the owner reviews). Isolation: before anything, `git -C ~/code/overlay-mono status --porcelain` — then create a dedicated worktree from its current HEAD (`git -C ~/code/overlay-mono worktree add <scratchpad>/overlay-mono-opinionate -b opinionate/first-reconcile`) and do ALL work there; never edit the owner's main checkout, never push, never commit on that branch (leave the changes in the worktree's working tree + a `git diff` + `git status` captured into this task's Outcome). Deliverables: (1) the staged diff in that worktree (CLAUDE.md integration with pointers, `.claude/` realisations per the CC playbook — copied where the point matches, derived where the project's setup differs — settings merge per-event with the project's own keys preserved, the alignment node `docs/opinionate/ALIGNMENT.md` with per-entry `realised:` tags and honest `install:` states, **stopping at the trust gate** — the human's act, never forged — and recording it as `blocked-user-step` where it blocks); (2) a **findings log** in the Outcome: every place INSTALL.md or the playbook was ambiguous, wrong, or made you guess (these are the primary deliverable — the runbook is under test), every judgement call made under ruling 2 (what conflicted with which register row, what you superseded, what you left), and every goal you could not realise with why; (3) the external-evidence verification you *could* run without the trust gate (e.g. `check-alignment-node.sh` against the proposed node — copy the guard in as the playbook directs or run it from this repo pointed at the worktree; say which) and the list of what stays unverified until the human trusts the project. Acceptance: the worktree exists with the staged diff; nothing committed or pushed in overlay-mono; the Outcome's findings log names each INSTALL.md/playbook defect with the line it arose at; `git -C ~/code/overlay-mono status` of the main checkout is unchanged from the start.
- **Why** — every artifact so far was reviewed by reading. This is the first time the entry runbook is *executed* by an agent against a repo with real, non-opinionate content — the owner designated this target precisely because it exercises the judgement-driven conduct rule against real project knowledge. Defects found here are the deliverable; a clean run would be suspicious (V5).
- **Verified vs assumed** — *Verified:* CC 2.1.237 facts and the project-resident binding (probes 21–24); INSTALL.md + CC playbook reviewer-approved. *Assumed:* overlay-mono is a git repo with a clean or committable state — if `status --porcelain` is non-empty, the worktree still isolates you (it forks from HEAD, not the dirty tree) — note what was dirty and proceed. Fetching INSTALL.md "by URL" is replaced by the local path (no GitHub repo exists yet — T-0a is user-gated); note the substitution as a finding about the runbook's fetch step.
- **Not / exit** — NEVER commit or push in overlay-mono or its worktree; NEVER write to `~/.claude`, `~/.codex`, `~/.grok`; never forge a trust record; never delete overlay-mono content (supersede with pointers); do not modify this repo's `methodology/`, playbooks, INSTALL.md, or registers — report defects, the orchestrator routes fixes; pathspec commits in *this* repo only for your task doc. Kill background processes before reporting. Exit: deliverables 1–3 present, Outcome recorded, the worktree path + branch name reported for the owner's review. A fresh, unprimed `verifier` is dispatched afterwards to replay INSTALL.md against your worktree.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — no commits/pushes in the target; trust gate is human-only; report-don't-fix for runbook defects
- **Established facts** — INSTALL.md + CC playbook exist and are reviewed (72 pending); no GitHub repo yet (local-path fetch)
- **Pending goals / next step** — gated on task 72 APPROVED → dispatch

## Outcome

### 2026-08-21 — executed. Worktree staged for owner review; nothing committed in overlay-mono.

**Isolation (all three assertions hold).** Owner's main checkout `~/code/overlay-mono`:
`status --porcelain` empty **before and after**, HEAD unmoved at
`b2ecbd61030699f4e2961394e9efc019dada6a75`, branch `master` (it was already 11 commits behind
`origin/master`, fast-forwardable — noted, untouched). Work happened only in the worktree
`…/scratchpad/overlay-mono-opinionate` on branch `opinionate/first-reconcile`; `rev-list --count
b2ecbd61..HEAD` = **0**, i.e. no commit was made. The diff is **staged, not committed**: 51 files,
3984 insertions, 3 deletions, and `diff --cached --name-status` contains **no `D` line** — no
project content was deleted. Nothing was written to `~/.claude`, `~/.codex`, `~/.grok`; no trust
record was forged; upstream `methodology/`, playbooks, `INSTALL.md` and registers are unmodified.

**Pinned SHA.** `0a8a6736849b59fefd4a4bcffd30aaa57f04d5b8` — the SHA the copies' `opinionate-source:`
stamps actually carry. See finding I-2: it is *not* the SHA I began reading at.

---

#### A. Findings log — `INSTALL.md` (the artifact under test)

**I-1 · §1, L24–34 · the fetch step has no first-class local-checkout path.** "Fetch
`goals/GOALS.md` from this same repo at the same ref you fetched this file from… every link here
is relative to this document's own URL." There was no URL — no GitHub repo exists (T-0a is
user-gated), so the task substituted a local path, and every relative link in the document then
resolves against nothing. The two fallbacks at L28–34 are both framed as recoveries from *being
unable to fetch*; the situation that actually occurs today — a human hands you a checkout — is
reachable only as a trailing sub-clause of (b). An arriving agent has no instruction for the only
mode that currently works.

**I-2 · §2, L36–42 · "record the resolved full SHA now" is not achievable via the path §2 also
permits.** L38 allows "or use a checkout the human already has", but a live checkout moves: HEAD
went `720fac5e` → `0a8a6736` mid-run (two commits landed from a concurrent session). No corpus
file changed — the delta was `DONE.md`/`KANBAN_BOARD.md`/`tasks/73` — so my reads stayed valid, but
that was luck, not the runbook. §2 grants the moving-target option and never says the pin stops
being a pin, nor what to do when the tree moves under you.

**I-3 · §4, L51–63 vs §7 rule 3, L173–176 · the two identification questions cannot be asked in a
run the runbook explicitly blesses.** §4: "Neither is detected and then acted on silently. Both are
asked." §7 rule 3: "An unattended run may stage and propose." This run was unattended and had no
channel to ask. I recorded Q1 as an **inference the owner must confirm** (`[claude-code]`) in the
node's log and flagged it there. The runbook needs to say what an unattended run does with §4.

**I-4 · §5, L65–77 · no instruction for a project carrying another harness's stale install.** §5
branches per *target*. overlay-mono carries `.codex/promode/` — a committed copy-install from the
retired promode-for-codex sync — while Q1 is unanswered. Nothing says whether that is in scope
(M6 says remove stale delivery-mechanism artifacts) or out of scope (untargeted harness). I chose
report-don't-remove; see J-2.

**I-5 · §6/§7 vs §8, L121–209 · section order defers the trust gate past every step it blocks.**
§6 bullet 4 demands "Verify every mechanic by external evidence" and §7 rule 7 repeats it, but on
Claude Code *no* mechanic can fire until the human grants trust — a fact carried only in the
playbook's cross-cutting trust block, and reached in §-order after the whole install. An agent
following the document top-to-bottom does all the work, then discovers the verification half is
categorically unavailable. The gate deserves to be step 0, or §6 needs a forward pointer.

**I-6 · §9, L211–214 · the node path is hardcoded and collides with the project's own graph
layout.** "Write or update `docs/opinionate/ALIGNMENT.md`"; the spec (`alignment-node.md` L3)
states it as invariant. overlay-mono **has no `docs/` directory at all** — its knowledge graph root
is `knowledge/`, declared as such in its `CLAUDE.md`. Following the instruction literally (which I
did) creates a competing top-level `docs/` tree in a repo that deliberately does not have one.
This is a K1 "integrate, don't fence" problem in the runbook itself.

**I-7 · §9, L221–223 + `alignment-node.md` install vocabulary · no token for "goal met, no
artifact".** `INSTALL_VOCAB` is closed: `absent installed-unverified verified blocked-user-step
drifted stale`. But the playbook tells a consumer to record **G2** "as met by the audit's fetch
lane, with a `note:`", and **G12** as "not-applicable-with-a-note". Neither is expressible, and the
checker rejects an invented token. I used `installed-unverified` + `note:` for both, which
understates G2 (nothing is pending there) and misstates G12 if the project never fans out.

#### B. Findings log — `playbooks/claude-code.md` and the machinery it names

**P-1 · HIGHEST SEVERITY · `scripts/inline-methodology.sh` deletes project-owned files.**
`INLINE_OWNED_DIRS=(opinionate agents commands/opinionate)` and the orphan loop (L91–101) `rm -f`s
every file under `.claude/agents/` the map does not name. **Evidenced in a throwaway sandbox
before touching the project**: seeded with `agents/argent-environment-inspector.md` and
`agents/references/quality-control-checklist.md` — both of which overlay-mono really has — the
script printed `removing orphan:` for each and both were gone. That is a direct breach of
INSTALL.md §7 rule 4 ("never discard project knowledge merely because it is not opinionate's") and
of the playbook's own Rollback rule 2 ("A derived artifact is the project's own work: report it,
never delete it"). Mitigating: the script's header scopes it to "this repo's own `.claude/`". Not
mitigating: it is the **only executable realisation of the map**, and both `alignment-node.md`
("the set comes from the install's own map… the single place that decides what an install writes")
and the playbook point a consumer at that map. I did **not** run it against the project — I staged
into an empty directory and copied only mapped paths, which is why the staged diff deletes nothing.
A consumer-safe writer needs the owned-dirs rule replaced by "orphan = a path previously in *this
project's* manifest".

**P-2 · the crystallised guards are, with one exception, not usable by or against a consumer.**
G1 names `check-hook-output-limits.sh`, `check-hook-chunk-registration.sh`,
`check-hook-agent-gating.sh`, `check-hook-on-harness-guard.sh` as "the crystallised half"; G5 names
`check-no-plugin-prefixed-agent-names.sh`; G3 names `check-component-frontmatter.sh`. **None of the
six is in `inline-map.sh`**, so a copying consumer never receives them; and only
`check-component-frontmatter.sh` (`AGENTS_DIR`/`COMMANDS_DIR`) is parameterised enough to be run
from upstream against a consumer. `check-no-plugin-prefixed-agent-names.sh` takes `CORPUS_ROOT` but
still hardcodes the commands path — pointed at the consumer it aborts: *"no commands found under
`methodology/commands/`"*. So the playbook's crystallised half is, for a consumer, mostly
unreachable. I derived a replacement (§D).

**P-3 · `check-alignment-node.sh` is the consumer's key tool and its interface is undocumented.**
The spec calls it "the check" and `--write-manifest` "Claude Code's writer", but it is not in the
inlining map either. It *is* fully parameterised (`REPO_ROOT`, `GOALS_FILE`, `NODE_FILE`,
`INSTALL_FILE`, `METHODOLOGY_DIR`, `CLAUDE_DIR`) — which is the only reason this run could verify
anything — but nothing in `INSTALL.md`, the playbook, or the spec says those variables exist. I had
to read the script to find them. That interface belongs in the playbook.

**P-4 · `check-component-frontmatter.sh` false-fails on the project's own valid definition.**
Pointed at the consumer tree it reports `FAIL agent/argent-environment-inspector malformed YAML
(unexpected indentation)` and concludes *"they will silently fail to route."* The def uses
`description: >` — a standard YAML folded block scalar. Positive control: the same guard is green
against upstream's tree, which contains no block scalars. An agent trusting the verdict would
"fix" a working project file. I left it untouched.

**P-5 · brief chunk 1 sits at the cap, and the two readings of the cap disagree.** Emitted
`additionalContext` for chunk 1: **9909 chars** upstream, **9847** in the consumer copy — over 98%
of the limit — but **10,011 bytes**. The upstream guard measures characters (`jq … | length`); the
register row `cc-hook-output-10k-truncation` states the cap as *"~10,000 chars"*, hedging with its
own tilde. If the harness truncates on bytes, chunk 1 of the shipped brief is **already over for
every consumer**, and M4's failure mode is precisely that this is silent. Not settleable without a
probe, and out of my scope to fix (no edits to `methodology/`). Reported.

> **CLOSED 2026-08-21 by task 76 — the cap counts CHARACTERS, so chunk 1 is not over.** Probe
> `25-hook-output-cap-unit-bytes-or-chars` measured it on one session: a 9,600-char /
> 12,600-byte `additionalContext` arrived head-and-tail intact while a 10,400-char / 10,400-byte
> one lost its tail — so a byte threshold would have to be both above 12,600 and at most 10,400,
> which eliminates the byte reading rather than merely arguing against it (record
> `scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-hook-output-cap-unit.md`,
> verdict **confirmed**). The two readings no longer disagree: the guard's character count was
> the right unit all along. **Chunk 1's delivery is measured, not inferred from the docs' 10,000**
> — the same session carried a 9,950-char / 10,150-byte payload built to dominate a real chunk-1
> emission on all four measures (field chars, field bytes, and raw stdout chars/bytes: 10,575 /
> 10,774 against chunk 1's 10,223 / 10,391), and it arrived whole. So chunk 1 (9,909 chars
> upstream / 9,853 in the copy at that commit — both over 10k bytes) is delivered whole whichever
> string the harness counts, and no chunk split was needed. The row keeps its tilde: the UNIT is
> measured, the THRESHOLD is bracketed at 9,950 survives / 10,400 does not, never pinned. The
> finding was still worth raising: it was unsettleable from the corpus, and the failure it
> postulated would have been silent for every consumer.

**P-6 · G12 never names the settings key it tells you to write.** "A recommended setting, not an
artifact — the worktree base-ref setting written into the project's own settings during the
install." The key (`worktree.baseRef: "head"`) appears only in `README.md` §Recommended settings,
which `INSTALL.md` files under "Where to read further" as human material. The two auto-memory keys
the `auditor` def checks for (`autoMemoryEnabled`, `autoMemoryDirectory: ./.opinionate/memory`)
appear in no goal block at all. I wrote all three, from the README.

#### C. Judgement calls under owner ruling 2 (what conflicted, what I did)

| project content | register row | call |
|---|---|---|
| `.claude/settings.json` → `enabledPlugins: {"promode@promode": true}` | **M6** `hook-only-install-hygiene` | **Removed.** Residue of the retired plugin delivery form; the playbook's settings-merge section says "removed, not left". Left in place it double-injects the brief once the project-resident hook goes live. |
| `.codex/promode/docs/` (7 docs) + `.codex/agents/promode_*.toml` (11 defs) | **M6** | **Flagged, not removed (J-2).** A committed copy-install from the retired promode-for-codex sync. Stale on its face: still ships `promode_product_design_expert` (retired upstream when it split into CPO+SPD) and `promode_fast_worker` as the old TDD engineer rung. But deleting another harness's whole install is a *de-targeting* act (playbook §Rollback) and Q1 was never answered (I-3). |
| `.claude/skills/` + `.agents/skills/` (~50 skills; ~12 — offers, cold-email, copywriting, copy-editing, ads, ab-testing, ai-seo, customer-research, directory-submissions, marketing-loops, marketing-council, marketing-plan — cover the same ground as the `marketing-*.md` routed docs this install just placed) | **M5** `no-voluntary-invocation` | **Flagged, not removed.** The same opinions now sit on both a voluntary and a non-voluntary surface here, which is the duplication M5 exists to prevent. But the skills are the project's own and may serve non-agent uses; §7 rule 4 — "not ours" is not a conflict. Owner's call. |
| root `CLAUDE.md`: kanban block, design-reference-is-truth, deprecated `design/`, `knowledge/`, branch-backup rule, 800-line cap, `V1.md` as scope authority | O20, T23/T29, T21→T23–T30, K1/PD5, P12, P15 | **No conflict — nothing superseded.** Each either already satisfies a row or sits on an axis no row speaks to. I appended a mapping table so the next reconcile does not re-litigate it, and one line demoting `tinytill/docs/product/DESIGN_SYSTEM.md` to advisory per **T24**. |
| `system-tests/CLAUDE.md` had no adjacent `AGENTS.md` (the only one of 28 launchpads missing it) | **K1**/K6 | **Added** the symlink, matching the project's own established pattern. |
| `.claude/agents/argent-environment-inspector.md` | G5 hazards | **Checked, no action.** No filename or `name:` collision with the 19 installed defs; no colon in any name (`cc-project-agent-name-colon-not-exposed`). |

#### D. Verification actually run — and its ceiling

External-evidence verification of *firing* was impossible: the Claude Code **trust gate** is not
granted for overlay-mono, and until it is, `.claude/settings.json` hook registrations do not take
effect. I did not write the trust record. Node rows are `blocked-user-step` with mandatory notes.

What I *could* run, all static:
- `check-alignment-node.sh` from upstream pointed at the project (P-3's undocumented env
  overrides): **✓ 87 claims checked — 13 goal rows, 49 artifacts.**
- `check-component-frontmatter.sh` against the consumer tree: green on all 19 installed defs and
  both commands; one false failure on the project's own def (P-4).
- Derived and **crystallised into the project** as `tools/check-opinionate-alignment.sh` (INSTALL.md
  §6 bullet 5), standing in for the four unreachable guards of P-2 and passing: 6 chunks non-empty
  and under cap (chunk 1 flagged >95%), chunks 1–6 registered on all four `SessionStart` matchers,
  a subagent-shaped payload (`agent_id` present) emits nothing, an off-harness payload emits
  nothing, no `enabledPlugins` residue, and all 46 copied artifacts match their manifest hashes.

**Still unverified, pending the owner's trust act** — every one of these needs a live session:
brief chunks actually emitted and measured against the real cap (G1), the roster exposing all 19
defs by name (G5), `/opinionate:audit` exposed under its namespaced name and argument expansion on
the project-resident form (G6 — a named upstream gap), the `Stop` monitor emitting a band (G8),
install idempotence (G9 — unmeasured upstream, and I could not build the twice-run check because
the install path I used was hand-assembled around P-1, so replaying it would not replay a
consumer's path), an isolated dispatch forking from head (G12), and the verifier producing
app-level evidence or escalating (G13).

**Not verified / assumptions.** No live Claude Code session was opened against overlay-mono, so
*no* goal is `install: verified` and none should be read as working. P-5's byte-vs-char question is
unresolved and I did not probe it. Q1 (target harnesses) is my inference, not the owner's answer,
and J-2/J-3 both hang on it. I did not run `run_all_tests` — nothing in the diff touches product
code. `.claude/settings.local.json` was deliberately left alone (it carries an empty
`enabledPlugins: {}`, harmless). I assumed the project wants `autoMemoryDirectory:
./.opinionate/memory` committed per the README; the directory itself was not created.

### 2026-08-21 — Verifier replay

**Method (V3).** Read `INSTALL.md` + `playbooks/claude-code.md` cold, formed independent
expectations, then walked the staged worktree at
`…/scratchpad/overlay-mono-opinionate` (branch `opinionate/first-reconcile`) against them —
before reading this Outcome's findings. Compared afterward.

**PASS — INSTALL.md steps, replayed against the worktree:**
- §1–2 (fetch/pin): local checkout used in place of a fetch (no repo yet); SHA
  `0a8a6736849b59fefd4a4bcffd30aaa57f04d5b8` is a real, valid ancestor commit of this repo's
  current HEAD (confirmed `merge-base --is-ancestor`) — consistent, not fabricated.
- §3 (reconcile vs fresh-install): correctly detected fresh-install (no prior
  `docs/opinionate/ALIGNMENT.md`).
- §5 (playbook branch): Claude Code playbook followed; all 13 goal blocks addressed with a node
  row apiece.
- §6/§7 (realise, copy-or-derive, provenance-preserving, non-destructive): 49 artifacts written —
  46 `copied` (byte-identical to `methodology/` sources, confirmed via
  `scripts/check-alignment-node.sh` run from this repo against the worktree: **"✓ alignment node
  verified (87 claim(s) checked: 13 goal row(s), 49 artifact(s))"**, exit 0) and 3 `derived`
  (`CLAUDE.md` extension, `tools/check-opinionate-alignment.sh`, `system-tests/AGENTS.md`
  symlink). `git diff --name-status HEAD` in the worktree: 49 `A`, 2 `M`, **zero `D`** — no
  project content deleted. `CLAUDE.md` diff is a pure append with a superseding pointer-table,
  never an overwrite (K1 honored).
- §9 (alignment node + report): node present, well-formed, both status axes kept distinct, every
  `blocked-user-step` row carries a `note:`, trust was correctly never forged.
- The trust-gate discipline (playbook's cross-cutting section): correctly surfaced and stopped
  on; `enabledPlugins: {"promode@promode": true}` residue correctly removed under M6; no trust
  record written anywhere.
- **Could I tell "done" from the runbook alone?** Partially. INSTALL.md/the playbook describe
  *what* each goal requires but not *how a consumer checks it* — `scripts/check-alignment-node.sh`'s
  env-var interface (`REPO_ROOT`/`GOALS_FILE`/`NODE_FILE`/`METHODOLOGY_DIR`/`CLAUDE_DIR`) is
  undocumented in both files; I only found it by reading the script, exactly as this task's
  finding P-3 already reports.

**External-evidence checks run independently:**
- `scripts/check-alignment-node.sh` (REPO_ROOT/NODE_FILE/CLAUDE_DIR → worktree;
  GOALS_FILE/INSTALL_FILE/METHODOLOGY_DIR → this repo): **PASS**, exit 0, 87 claims / 13 goals /
  49 artifacts, reproducing the Outcome's own run exactly.
- `tools/check-opinionate-alignment.sh` (run from inside the worktree): **PASS**, exit 0 — 6
  chunks non-empty and under the char cap (chunk 1 flagged >95%), all 4 `SessionStart` matchers
  register chunks 1–6, subagent-shaped and off-harness-shaped payloads both emit nothing, no
  `enabledPlugins` residue, 46/46 copied artifacts hash-match.
- Independent hook-payload dry run against `.claude/opinionate/hooks/opinionate-main-context.sh`
  with `.claude/opinionate/OPINIONATE_MAIN_AGENT.md`, 3 payload shapes:
  - **Main-agent shaped** (`hook_event_name:SessionStart, source:startup`): emits
    `additionalContext` on all 6 chunks. Sizes (chars via `jq length` / bytes via `wc -c`):
    chunk 1 = 9847 / 10012, chunk 2 = 6960 / 7042, chunk 3 = 8098 / 8183, chunk 4 = 9085 / 9168,
    chunk 5 = 1707 / 1723, chunk 6 = 8067 / 8171.
  - **Subagent-shaped** (`agent_id` present): empty output — brief did not leak. Confirmed.
  - **Off-harness-shaped** (`{"event":"session_start",...}`, no `hook_event_name`): empty
    output — failed closed. Confirmed.
  - This independently reproduces finding **P-5**: chunk 1 is 9847 chars (under the stated
    "~10,000 chars" cap) but 10012 bytes (**over** a 10,000-byte cap) — a ~1.7% char/byte gap
    from the corpus's heavy em-dash/multibyte prose. My byte figure differs from the Outcome's
    "10,011 bytes" by exactly 1, accounted for by a trailing newline `jq -r` appends — same
    finding, reproduced independently to within a rounding artifact.
  - **New, beyond the Outcome:** `tools/check-opinionate-alignment.sh`'s own comment (line ~29)
    says of this exact discrepancy "see the ALIGNMENT.md log" — but
    `docs/opinionate/ALIGNMENT.md`'s log does **not** mention chars-vs-bytes or chunk 1 at all;
    the detail lives only in this task doc's finding P-5. The crystallised script points at
    documentation that was never written into the node it names. Minor, but the pointer is
    wrong as committed.

**Safety invariants — all PASS:**
- `git -C ~/code/overlay-mono status --porcelain` → empty.
- `git -C ~/code/overlay-mono rev-parse HEAD` → `b2ecbd61030699f4e2961394e9efc019dada6a75`,
  matching the task's stated pin exactly.
- Worktree branch `opinionate/first-reconcile`: `git log --oneline b2ecbd61..HEAD` → 0 commits.
- `git -C <worktree> diff --name-status HEAD` → 49 `A`, 2 `M`, 0 `D`.
- `find ~/.claude -newermt "2026-08-21 00:00:00" ...` (mtime only, no content read): touched
  files are all normal session/telemetry/project bookkeeping (sessions/, telemetry/, backups/,
  shell-snapshots/, projects/*.jsonl, daemon.log) — consistent with running Claude Code sessions
  (this verification session included), never with an install writing outside the target repo.
  `~/.claude/settings.json`, `~/.claude/settings.local.json`, `~/.claude/CLAUDE.md`; the global
  `~/.claude/agents/` and `~/.claude/commands/` dirs are absent — none touched today.

**Independent spot-checks of the Outcome's highest-severity claims — both confirmed by reading
the actual mechanism, not by trusting the narration (R3):**
- **P-1** (`scripts/inline-methodology.sh` would delete a consumer's own `.claude/agents/*.md`
  not in opinionate's map): confirmed by reading the script — `INLINE_OWNED_DIRS=(opinionate
  agents commands/opinionate)` (`scripts/inline-map.sh:57`) claims the **whole**
  `.claude/agents/` directory as orphan-swept, and the orphan loop (`inline-methodology.sh`
  L91–101) unconditionally `rm -f`s anything under it not in the map. The worktree's own
  `.claude/agents/argent-environment-inspector.md` (a real pre-existing project def) would be
  such an orphan. Not executed here (would be destructive and was correctly not run in this
  task); read-verified only. Consistent with the already-opened follow-up (this repo's own log:
  "Tasks 75 (inliner orphan-sweep safety) + 76 (probe 25 cap unit + chunk split) from task 74's
  findings").
- **P-4** (`check-component-frontmatter.sh` false-fails on the project's own valid
  `argent-environment-inspector.md`): reproduced exactly —
  `AGENTS_DIR=<worktree>/.claude/agents COMMANDS_DIR=<worktree>/.claude/commands/opinionate
  scripts/check-component-frontmatter.sh` → `FAIL agent/argent-environment-inspector malformed
  YAML (unexpected indentation)`. Confirmed the def uses a standard YAML folded block scalar
  (`description: >`), which is valid YAML the guard's parser mishandles.
- Diffstat cross-check: `git diff --shortstat HEAD` → `51 files changed, 3984 insertions(+), 3
  deletions(-)`, an exact match to the Outcome's stated figure.
- `.claude/settings.local.json`: `git status --porcelain` on it is empty (untouched), and its
  content matches the Outcome's description (`enabledPlugins: {}`, unrelated permissions/MCP
  keys) exactly.

**Where I agree, disagree, or add to the Outcome's 13 findings:** Agree with all of I-1..I-7,
P-1..P-6, P-1/P-4 independently re-derived (not just re-read), C-table judgement calls all
reasonable and within §7 rule 4 ("not ours is not a conflict") for the flag-don't-remove calls
on `.codex/promode/` and the marketing skills. Add one finding beyond the 13: the
**tools/check-opinionate-alignment.sh → ALIGNMENT.md-log cross-reference is broken** (new,
above). No disagreements found — every claim I could independently re-derive reproduced.

**PASS overall** — INSTALL.md was followed correctly and legibly enough to be replayed by a
second, unprimed agent to the same numbers; every external-evidence check available without the
trust gate reproduces; all safety invariants hold; the Outcome's findings (including its
highest-severity one, P-1) are real defects in the runbook/machinery, not narration — confirmed
by reading the mechanism itself, never by trusting the report.

**Not verified:** no live Claude Code session was opened against the worktree (would require the
trust act, explicitly out of scope here) — so G1/G3/G5/G6/G7/G8/G10/G11/G12/G13's `install`
states remain exactly as the Outcome recorded them (`blocked-user-step` /
`installed-unverified`), and this replay adds no live-firing evidence for any of them. The
byte-vs-char truncation question (P-5) is unprobed by design (would need a real Claude Code
hook invocation against a 9847–10012-sized payload) and stays an open, reported risk, not a
resolved one. `run_cross_product_system_tests` / `run_all_tests` were not run (no product code
changed). Background processes: none were started; none to kill.
