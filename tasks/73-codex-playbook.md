# Task 73 — T-5b: the Codex playbook (`playbooks/codex.md`)

## Brief
- **Orient** — architecture rev 8 `docs/design/2026-08-20-multiharness-architecture.md`: §0.4 (ratified playbook shape — one block per goal: goal → known hazards → how to verify by external evidence → reference implementation(s) + grade → realisation rule), §0.1 (what "the harness/model point matches" means), §0.3 (`realised: copied|derived` — task 71 is landing the node schema now), §4 (template, as amended), §6.3 (CC steps — the model for what a Codex section must cover — + conduct rule C9/C10), §7 (provisional facts), §8 C1 (trust gate), C10, C13–C15; `INSTALL.md` (the entry runbook that routes here — §5/§6 and the conduct rules); `goals/GOALS.md` (13 goals, Codex cells with grades + citations — the grade is the *reference's*); `methodology/docs/harness-register.md` (every Codex row — `cx-*`/`codex-*` slugs — is a hazard or a verification fact; probes cited by id) + `model-register.md`; `scripts/probes/codex/` (suite + `2026-08-20-codex-0.148.0.md` record + run-notes — 14 confirmed · 1 diverged · 1 inconclusive; hook trust is a **user-level** file-writable act via `[hooks.state."<key>"] trusted_hash` read back through `codex app-server hooks/list`; the project-scoped two-gate composition is UNPROBED with a named ordering/deadlock risk — run-notes 3b; Stop fires main-only but its stdout is not model-visible; skills are an ungated file-write surface; nesting inconclusive); the reference implementations themselves: `methodology/OPINIONATE_MAIN_AGENT.md`, `methodology/agents/*.md`, `methodology/commands/`, `methodology/hooks/` (`settings.hooks.json`, both scripts), `methodology/docs/`; `scripts/inline-methodology.sh` + `inline-map.sh` (this repo's copy-rung tooling — a reference, not a mandate); `docs/opinionate/alignment-node.md`; owner rulings 1–4 on `KANBAN_BOARD.md`; the trust decision context: task 58's record + run-notes (the `trusted_hash` mechanism is file-writable — the **decision** this playbook must make and record: opinionate never forges a trust record the human did not grant; the file-write path is documented as what the harness does, the install stops at the human act — C1) and `runbooks/verify-hook-delivery.md`.
- **Specify** — `playbooks/codex.md`, cold-readable by an agent arriving from `INSTALL.md` with no other context. For **each of the 13 goals**: the goal (cite its id + slug, one line — never restate GOALS.md's text), the Codex hazards (cite `cx-*`/codex register rows by slug; state the hazard's consequence in one clause each), how to verify the realisation by external evidence (name the probe id(s) and what the harness-recorded signal is; where no probe exists, say what an agent must build — sentinel, subprocess, recorded stream — and that self-report is not evidence), the reference implementation(s) in `methodology/` with their grade from GOALS.md and the register rows that define the point they were probed at (the model half explicitly "not a factor" where that is true — C15), and the realisation rule (copy where the point matches — cheapest rung, never mandated; derive otherwise; what the alignment node records — `realised: copied|derived`). Then the cross-cutting sections the per-goal blocks can't carry: **the trust gate** (C1: the `trusted_hash` record is file-writable and therefore forgeable — state the rule that it is never written by opinionate, what the human does, and how `hooks/list` read-back evidences it; the project-scoped composition's unprobed risk named honestly), **first run vs later runs** (C10 unnarrowed first pass; later passes narrowed to the register diff since `audited_up_to`), **the carriers** (AGENTS.md broadcasts to all agents; `SessionStart` main-only + `SubagentStart` child-only; repo-local `.codex/agents/*.toml` pin model+effort; Stop stdout not model-visible — what each goal's reference becomes on this harness, and which goals are `degraded`/`unbound` here per GOALS.md), **what the node must record at the end**, and **what is provisional on this harness today** (from §7 + the register's `manual-only` rows — honest, dated). Acceptance: every block cites ≥1 goal id that exists and ≥1 register slug that resolves (run `scripts/check-goal-citations.sh`'s idiom by hand or extend it — if you add a playbook-citation check, red-first, wired into `check-hooks.sh` + CI); no clause restates a goal or register row (cite, don't fork — K5); no step asserts a fact the registers grade `manual-only`/`inconclusive` as confirmed; `scripts/check-hooks.sh` green.
- **Why** — the playbook is where an agent on this harness learns what can go wrong and how to prove it didn't; without it `INSTALL.md` routes to a path labelled "not yet written" and every consumer re-derives the hazards we already paid for. Shape is per-goal because a verify step written against a reference's mechanics would check a mechanism a project that *derived* never built (rev 8 §0.4's rejected alternative).
- **Verified vs assumed** — *Verified:* codex-cli 0.148.0 facts as rows (each with its own verified-as-of; `cx#07` nesting is inconclusive — never cite it as confirmed). *Note:* no Codex reference implementation exists in `methodology/` — every goal's realisation on Codex is **derive** today (from the CC reference + the Codex rows), and the playbook must say so rather than invent a copy rung. *Assumed:* task 71's `realised:` vocabulary lands as rev 8 §0.3 states — write to the spec, and if 71 has landed by the time you finish, check its final wording.
- **Not / exit** — Do NOT edit `INSTALL.md` (the Claude Code playbook is being written in parallel; the orchestrator updates the three playbook links once both land — report your link line); do NOT edit registers, GOALS.md, probes, records, or `methodology/`; Grok is T-6 (gated). Pathspec commits; kill background processes; Outcome recorded. Exit: acceptance met.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — no INSTALL.md edit; cite never fork; dated honesty on provisional facts
- **Established facts** — 13 goals; Codex: 6 verified / 4 provisional / 3 degraded-or-unbound per GOALS.md (check the live doc); no Codex reference implementation yet; rev 8 §0.4 shape ratified
- **Pending goals / next step** — per-goal blocks → cross-cutting sections → citation check → Outcome

## Outcome

**Delivered:** `playbooks/codex.md` (676 lines), in the ratified rev 8 §0.4 shape, cold-readable by
an agent arriving from `INSTALL.md` §5 with no other context.

**Shape as built:** header (provenance + currency rule + two reading rules) → trust gates & user
steps → the carriers and the evidence channels (with the suite's three honesty rules, stated once
so the per-goal Verify lines can be short) → thirteen per-goal blocks (goal id+slug → hazards as
slugs/probe ids with one consequence clause each → verify by external evidence → reference
implementation + point + grade → realisation rule) → shared-surface register → first run vs later
runs → what the alignment node records → what is provisional/inconclusive today (dated) →
rollback/remove.

**Decisions recorded in the playbook (each with its why):**

1. **Every goal's realisation on Codex is `derive`.** No Codex reference implementation exists in
   `methodology/`, so there is no copy rung to offer and inventing one would be a claim nobody
   measured. The header says this once and each block's realisation rule repeats only what is
   Codex-specific. Corollary stated in "what the node records": every artifact row on this harness
   carries `realised: derived`, so the reconcile re-judges rather than hash-compares — a derived
   artifact reported as drift is a reconcile bug, not a finding.
2. **A Codex cell's grade reads as "the mechanism named is evidenced at 0.148.0", not "a shipped
   reference is graded"** — the honest reading of §0.2 when the `binding` column names a mechanism
   and no artifact backs it.
3. **Reusing harness-free methodology prose inside a derived carrier is not the copy rung.** The
   copy rung copies a *realisation* whose point matches; the text (brief body, def bodies, routed
   docs) is harness-free content a derivation reads. Said explicitly so an installer does not
   record `realised: copied` for a role file whose body came from a CC def.
4. **Trust gate — opinionate never writes a trust record the human did not grant.** Probes 10/13
   make both records file-writable; that makes them *forgeable*, not delegable. The install writes
   files (inert until granted, which is what makes staging reviewable), surfaces both grants, stops,
   and then reads state back through `codex app-server` → `hooks/list` (`trustStatus: trusted` is
   the evidence; belief is not). `--dangerously-bypass-hook-trust` is rejected as an install outcome
   (per-invocation, so a flag the human must remember — the opposite of structural delivery).
   The two-step, content-bound, cannot-be-computed-offline properties are named as updater hazards.
5. **The project-scoped two-gate composition is named as unprobed with its deadlock risk** (run
   notes §3b), with honest outcomes prescribed (stage, report the ordering question,
   `installed-unverified` + note) instead of a guessed sequence.

**Acceptance:** every block cites its goal id (all 13 present, ids checked against `goals/GOALS.md`
headings) and at least one resolving citation plus at least one opinion-register slug. Citations
were resolved by hand with `check-goal-citations.sh`'s own idiom (opinion-slug set, analysis-register
slug set, record-shorthand table + probe-id presence in the record): all resolve; the only
non-resolving backticked tokens are prose placeholders (`cc-import-*`, `codex-*` as families,
`codex-cli` as a binary name, `cx#NN-…` as the citation-form explainer, and the upstream issue
`openai/codex#15250`). `scripts/check-hooks.sh` green. No fact graded `manual-only`/`inconclusive`
is asserted as confirmed — `cx#07` is stated as inconclusive with the lean explicitly not built on,
and the manual-only/docs-only facts (`cx#50`, the AGENTS.md size cap, `per-model-context-windows-manual`,
`cc-verify-skill-bundling-inconclusive`, `cc-commands-model-invocable-manual`,
`cc-worktree-baseref-head-manual`) carry their verdicts inline.

**Not done, deliberately:** no citation check added and `scripts/check-hooks.sh` / the CI workflow
untouched (task 72 owns that). Proposed check, if task 72's lands and wants extending: run the same
resolver over `playbooks/*.md` — (a) every `cx#`/`cc#`/`gk#` raw id resolves through GOALS.md's
record-shorthand table and its probe id appears in the record; (b) every `<harness>-*` backticked
token that matches a register-slug shape resolves to a row; (c) every `### G<n> \`slug\`` heading
matches a goal heading in GOALS.md and all 13 are present; (d) each block contains at least one
resolving citation. The one design note that cost time here: (b) needs an allowlist or a stricter
token shape, or prose globs (`cc-import-*`) and binary names (`codex-cli`) read as broken slugs —
red-first against a fixture playbook containing exactly those.

**Cross-check against task 72's in-flight guard.** `scripts/check-playbook-citations.sh` (task 72's,
uncommitted while this was written) passes on `playbooks/codex.md` — `✓ 2 playbook(s), 26 block(s),
102 assertion(s)` at its md5 `913c0bf1a73bd9e8d708a3cf0b3579fc`. Two genuine fixes came out of
running it: G2's reference cited the `cc-import-*` family as a glob rather than the three rows, and
G7 cited `cc-fanout-notification-bubbling-manual` without naming its `manual-only` verdict in the
block. Both fixed here. **Standing risk for whoever wires that guard in:** an earlier revision of it
required each hazard bullet's first backticked span to be a harness/model-register slug. That rule
cannot hold for Codex (only two `codex-*` slugs exist; `goals/GOALS.md`'s own citation rule makes a
raw probe id legal exactly where no slug does) and will hold even less for Grok. If it returns, the
fix is to teach `slug_known`/`verdict_of` to resolve `<shorthand>#<probe-id>` through GOALS.md's
RECORD-SHORTHANDS table and read the verdict from the record's own `- **verdict:**` line — which is
what `check-goal-citations.sh` already does.

### Round 2 — 2026-08-21 (REWORK addressed)

Review verdict REWORK round 1 (`4163888`/`4dd3359`). Acted:

- **B1 (blocking) — the `realised: derived` absolute is gone.** The node-records section had
  "Every artifact row on this harness carries `realised: derived`", which is wrong for a
  **standalone harness-free file placed byte-for-byte**: it *does* have a reference to hash-compare
  against, and `alignment-node.md`'s checker skips hash comparison entirely for `derived` rows — so
  the absolute would have retired exactly the drift detection rev 8 §0.3(a) exists for. Replaced
  with the per-entry rule (§0.3(a): the tag is written by whichever step produced the file), parting
  on one question — *is there a reference whose bytes this file is supposed to equal?* Carriers
  (hook scripts, role files, `AGENTS.md` content) are `derived`; routed docs from
  `methodology/docs/` and a brief file read by the handler are `copied`; **a Codex manifest is
  normally mixed**. Four other lines re-checked and narrowed to match: header rule 1 ("realised by
  deriving its **carrier**", plus the explicit not-about-every-file clause), the blocks preamble,
  G1's realisation rule (the brief-file case), and G6's (each routed doc placed byte-for-byte is
  `copied` and stays hash-comparable). No other "every"/"all" line about `derived` remains — grep
  over `realised|derive[d]?` × `every|all|always|never` now returns only correctly-scoped lines.
- **N1** — `cx#13`'s content-boundness is now attributed to that probe's **manual-procedure
  prescription** ("re-run after ANY `hooks.json` edit"), explicitly not to its `observed:` line,
  which measured one write and one flip.
- **N2** — the header no longer claims the playbook carries no opinions: it states **one**, names
  it as an opinion (`rule-of-two` / O11, `hook-only-install-hygiene` / M6, architecture §8-C1), and
  the trust section now names the disagreement in one paragraph — run notes §3a reads the same
  measurement as "the C1 asymmetry does not have to become Codex's", this playbook declines that
  conclusion because O11's gate is structural rather than a workaround for a missing capability,
  the measurement is not in dispute, and if §3a's reading is ratified the fix is this section rather
  than the record.
- **N3** — no action; resolved under task 72's guard, which is now wired into `check-hooks.sh`.

Verification after the rework: `scripts/check-playbook-citations.sh` ✓ (2 playbooks, 26 blocks,
122 assertions) and `scripts/check-hooks.sh` green end-to-end, including
`test-check-playbook-citations.sh`. `INSTALL.md` untouched (the orchestrator has since updated it).

**Not verified / assumptions (round 2):** no Codex binary was run in this round either — the B1 fix
is a documentation-consistency change checked against `docs/opinionate/alignment-node.md`'s
`realised:` section and rev 8 §0.3(a), not against a manifest produced by a real Codex install
(none exists yet); and the copied-vs-derived split assumes an installer that places routed docs
byte-for-byte, which the playbook now states as the condition rather than assuming as the practice.

**Not verified / assumptions:** (1) no Codex binary was run — every Codex fact is read from the
committed record and run notes, not re-measured; (2) `INSTALL.md` untouched, so its "none of the
three playbooks is written yet" blockquote is now stale for this row — the orchestrator's edit;
(3) task 71 had landed by the time this was written (`docs/opinionate/alignment-node.md` already
carries `realised: copied|derived` and the retired `blocked-provisional`), so the node section is
written against the landed spec rather than rev 8 §0.3's text — they agree; (4) the assertion that
no Codex reference exists in `methodology/` is from reading the tree (brief, 19 defs, 2 commands,
hooks fragment + 2 scripts, routed docs — all Claude Code-shaped), not from a manifest;
(5) grades are transcribed from `goals/GOALS.md`'s Codex cells, not re-derived from the records.

### Code-reviewer round 1 — 2026-08-21 — **REWORK**

Reviewed from a clean archive checkout of `dbabaf5` (working tree carries task 72's in-flight
files; they were not read as part of this review). Re-derived rather than read from the Outcome.

**Spec axis — what passes.** All 13 blocks present, ids + slugs matching `goals/GOALS.md`'s
headings one-for-one; all 13 Codex grades transcribed correctly (6 `verified` / 4 `degraded` /
3 `unbound`, matching the header line). All 26 register slugs resolve to rows; all 20 `cx#`/`gk#`
raw ids resolve to record sections. Every below-record-grade citation names its verdict in the
block (`cc-commands-model-invocable-manual`, `cc-fanout-notification-bubbling-manual`,
`cc-verify-skill-bundling-inconclusive`, `cc-worktree-baseref-head-manual`, the three
`cc-*-manual` behind G8, `per-model-context-windows-manual`); `cx#07` is carried as
`inconclusive` in G7 and again in the provisional section, with the lean explicitly not built on.
Sampled G1/G2/G5/G7/G9/G11 clause-by-clause against the record's `observed:` lines — each
supported. No Verify line accepts agent self-report; six reject it by name. Reference cells are
subsets of GOALS.md's own evidence cells (no invented rows), and C15 is honoured literally —
"model half: not a factor" where true, "a factor and unrecorded" for G3/G8/G11 with the absence
of Codex model rows named. Dating is faithful: every date in the file is `2026-08-20`, every
stamp `0.148.0` or `2.1.237`; no 2026-08-21 laundered onto a 2026-08-20 fact. Trust-gate section
describes only the user-level `trusted_hash` + `hooks/list` read-back the record measured, and
names the project-scoped composition UNPROBED with the record's own ordering/deadlock question
rather than a guessed sequence. K5 holds: one 10-word clause overlaps GOALS.md across the whole
file. All 25 relative links resolve.

**Standards axis — passes.** `scripts/check-hooks.sh` green at `dbabaf5` (run in a git worktree;
the two failures seen in a bare archive dir are the checker's own "not a git repository" guard).
Surface is exactly `playbooks/codex.md` + this task doc across both commits; `INSTALL.md`
untouched; pathspec commits. `methodology/` verified Claude-Code-shaped throughout (19 defs, no
`.toml`/Codex artifact), so "no Codex reference exists" holds by reading the tree.

**Blocking finding — B1: the blanket `realised: derived` over-reaches its own qualifier, and
disables drift detection on the artifacts most likely to be verbatim copies.**
`playbooks/codex.md:619` states as an absolute: *"Every artifact row on this harness carries
`realised: derived` — there is no Codex reference to compare bytes against."* The header's own
rule 1 (`:44–49`) is carefully narrower and correct: reusing harness-free prose *"inside a derived
carrier"* is not the copy rung. A standalone file is not inside a carrier. G6's realisation says
the routed-doc *"prose travels unchanged"* (`:352`), and G1's names the brief text as harness-free
— so a Codex install plausibly places `methodology/docs/*.md` (14 files) and
`OPINIONATE_MAIN_AGENT.md` into the project **byte-for-byte**. Those files *do* have a reference to
compare bytes against, and `docs/opinionate/alignment-node.md:128–134` is explicit that the checker
*"skips the hash comparison entirely for `derived` rows"*. Tagging them `derived` therefore
silently retires exactly the mechanism rev 8 §0.3(a) exists to provide: upstream movement in a
copied routed doc never surfaces, and a local edit to one is never a finding. Architecture §0.3
puts the tag *"per entry, written by whichever step produced the file"* — a mixed manifest is the
norm, not an exception. Behavioural authority: the explicit spec (§0.3 + the landed node doc)
outranks the playbook's prose, so this is a defect in the playbook. **Fix:** carve the absolute
back to the header's qualifier — the *carriers* (role `.toml`, `AGENTS.md` content, hook scripts)
are `derived`; a harness-free file placed verbatim is `copied` and keeps its hash comparison. One
clause in the node section, plus a matching half-sentence in G6's realisation rule.

**Non-blocking (stated, not silently dropped).**
- **N1 — `cx#13`'s third property is the record's prescription, not its observation.**
  `:84–88` lists content-boundness (*"edit `hooks.json` and `trustStatus` flips to `modified`"*)
  among three properties attributed to `cx#13-hook-trust-persisted-act`. The record's `observed:`
  block records only `untrusted` → `trusted`; the `modified` behaviour lives in that record's
  *manual procedure* line and run-notes §3a(ii), and the record flags what the hash is taken over
  as "not established" — which the playbook's own provisional section then says is enough for
  "read it back, never compute it" **and nothing more**. Not blocking: the guidance errs
  conservative (re-grant more often), and it is the record family's own text. Worth one attribution
  ("run notes §3a(ii)") so the observed/prescribed line stays visible.
- **N2 — the trust rule is an opinion, in a file whose header says it carries none** (`:6`).
  §8-C1's ratified reading is "up to each harness's reserved trust act", and run-notes §3a
  concludes the C1 asymmetry *"does not have to become Codex's — for the user-level surface"*.
  The playbook elevates Codex hook-trust to a reserved act anyway. That call is right, was
  directed by this task's Brief, and travels with its why (O11/M6/M0 + the injection-shape
  argument). But a later reader finds the run notes and the playbook disagreeing with no
  arbitration recorded. One clause naming that it deliberately declines §3a's reading would close
  it; a decision node is the heavier alternative.
- **N3 — citation-form inconsistency.** `:584` cites `cx#10`, `cx#11` bare while every other
  citation uses the full `cx#NN-<name>` form. A resolver keyed on record section headings
  (`### 10-project-config-is-trust-gated`) could fail to resolve the bare form. **Corrected
  post-review:** task 72 landed during this review and its `scripts/check-playbook-citations.sh`
  passes on both playbooks (`2 playbook(s), 26 block(s), 122 assertion(s)`) at `4163888`, so the
  bare form does resolve today. N3 is therefore cosmetic consistency only, not a guard risk.
- **Considered, not blocking:** the block headings read `Codex reference grade: verified` while
  the header says no Codex reference exists — reading rule 1 precedes every block and defuses it,
  and the Outcome records the interpretation deliberately. The three honesty rules
  (`:139–150`) restate `scripts/probes/README.md` rules 1/3/4 — re-aimed at install verification
  and attributed with a link, which is the M2/M3 multiple-homes pattern, not a K5 fork.
- **M1 (length):** 679 lines for 13 goals is earned. Spot-checked for tutorial content and found
  none — the cross-cutting sections carry harness facts and install consequences, not instruction
  in things the pinned model already knows.

**Not verified / assumptions:** (1) no Codex binary was run — every Codex fact was checked against
the committed record and run notes, not re-measured; (2) task 72's `check-playbook-citations.sh`
was **not** run (uncommitted, out of scope) — the 102-assertion cross-check in the Outcome is taken
on the author's report, and citation resolution here was re-derived independently by script against
the registers and records; (3) the rollback/remove section was read for stuck-points and found
self-consistent (it reserves home-config edits symmetrically with the grant rule, and G9 supplies
`blocked-user-step` for the no-human case), but no install was executed; (4) task 71's landed node
spec was read at `dbabaf5`, matching what the Outcome assumed.

### Code-reviewer round 2 — 2026-08-21 — **APPROVED**

Reviewed `c3d8de1` from a clean archive checkout (task 72's review and 71's round 2 are
concurrent; neither was read as part of this review). The three round-1 items are addressed;
each was re-derived rather than taken from the rework note.

**B1 — fixed, and fixed at the right altitude.** The absolute at the node-records section is
replaced by the per-entry rule keyed on the operative question — *is there a reference whose bytes
this file is supposed to equal?* — with carriers (hook scripts, role files, `AGENTS.md` content)
`derived` and standalone harness-free files placed byte-for-byte `copied`, and the consequence of
getting it wrong stated inline (the checker skips hash comparison entirely for `derived` rows).
That matches rev 8 §0.3(a) ("written by whichever step produced the file") and
`docs/opinionate/alignment-node.md`'s `realised:` section, which I re-read. The four collateral
lines were genuinely narrowed: header rule 1 now says "realised by deriving its **carrier**" and
carries the explicit not-about-every-file clause, the blocks preamble says "tagging each file it
writes per entry, not per harness", and G1/G6 name the mixed case at the point of use.

**Re-ran the every/all grep myself** — line-based grep is unreliable here (the file wraps mid-
sentence), so I reflowed and scanned at sentence level for `realis|deriv|copie|copy` × `every|all|
always|never|none|no`. Eleven hits, all correctly scoped: the surviving universals are "No Codex
reference implementation exists" (true — verified against the tree), "every goal below is realised
by deriving its **carrier**", "Every goal has a block" (13, verified), G4's "None to copy on any
harness", G8's "never a gate", and "Every **carrier** on this harness is `derived`" with its three
members enumerated. No blanket claim about files survives.

**The copied/derived rule is stated as a condition, not as assumed practice** — this was the thing
most likely to be over-corrected, and it wasn't. The node section frames it as a question to ask
per file; G1 is explicitly hypothetical ("**if** the handler reads the brief from a file placed
byte-for-byte…"); G6 carries the condition inline ("each routed doc **placed byte-for-byte** from
`methodology/docs/`"). Nothing mandates copying, so §0.4's never-mandated rung is intact and a
project that rewrites a routed doc for Codex still tags it `derived`.

**The §3a disagreement paragraph is fair in substance** — it quotes verbatim, keeps the
"for the user-level surface" qualifier, concedes the reading is fair, isolates the disagreement to
the conclusion rather than the measurement, and routes ratification to the owner while naming
itself (not the record) as the thing that changes. See N4 for the one clause it drops.

**N1 verified accurate.** The record's `observed:` line records one write and one `untrusted` →
`trusted` flip; the `modified`-on-edit behaviour appears only in that probe's manual-procedure
line and run-notes §3a(ii). The playbook now says exactly that, and its quoted fragment
("re-run after ANY `hooks.json` edit") is verbatim.

**N2 verified accurate.** The header claims one opinion and names it. Cross-checked the other two
recorded decisions — the grade reading and the carrier/file split — and both are readings of
ratified spec (§0.2, §0.3(a)) rather than new positions, so "one" holds.

**Standards.** `check-hooks.sh` green at `c3d8de1` (exit 0, git worktree); task 72's
`check-playbook-citations.sh` green (2 playbooks, 26 blocks, 122 assertions). All 26 register
slugs still resolve, all `cx#`/`gk#` ids resolve, the 13 goal ids remain byte-identical to
`goals/GOALS.md`'s headings, every date is still `2026-08-20` and every stamp `0.148.0`/`2.1.237`
(no laundering). Surface is `playbooks/codex.md` + this task doc; `INSTALL.md` untouched;
pathspec commit. 711 lines, +32 over round 1 — all of it the fix and its two attributions.

**Non-blocking, recorded so the trail exists.**
- **N4 — the §3a quote drops the clause that makes §3a consequential.** The run notes read
  "…does **not** have to become Codex's — **for the user-level surface**, *which is the surface the
  brief-delivery hook would use*." The playbook quotes through "for the user-level surface" and
  stops. The omitted clause is what establishes that §3a's exemption covers the single most
  important hook in the install, not a corner case. The paragraph is otherwise fair and does not
  misrepresent §3a, so this is a one-phrase improvement, not a defect: restoring the trailing
  clause makes the disagreement harder rather than easier for the playbook, which is the direction
  this section is already choosing.
- **N5 — "a routed doc from `methodology/docs/`" is a slightly loose exemplar for "harness-free".**
  Checked the actual routed-doc set (d2d + `ui-state-graph-edt` + `operator-seam-and-agent-tools`,
  refcon, gherkin, the ten `marketing-*`): harness-free apart from two mentions of `CLAUDE.md` as
  the knowledge-graph root filename, which on Codex is `AGENTS.md`. So the exemplar is materially
  right. The loose part is that `methodology/docs/` also holds `agent-knowledge-wiki.md` (29 CC-
  specific hits) and `main-agent-delivery.md` (22) — not routed docs, so not files an install
  places, but an installer reading G6's directory-level phrasing literally has only the
  "harness-free" qualifier in the node section to stop it. Cheap hardening if the file is touched
  again; not worth a commit on its own.
- **N6 — G1's brief-file conditional is near-dead in practice.** `OPINIONATE_MAIN_AGENT.md` carries
  5 `<!-- CHUNK -->` markers and 22 CC-specific references, and G1's own realisation rule says the
  chunking does not port — so the honest expectation on Codex is a derived brief and the `copied`
  branch will rarely fire. The rule it states is correct *if* the condition holds, and it is
  written conditionally, so nothing is wrong; noted only because the two sentences sit adjacent.
- **Considered, not blocking:** N3 stands closed — the bare `cx#10`/`cx#11` form at `:584` is
  cosmetic only, resolved by the now-committed guard.

**Not verified / assumptions:** (1) no Codex binary was run and no install was executed — every
Codex fact was checked against the committed record and run notes; (2) round-1's clause-by-clause
sampling (G1/G2/G5/G7/G9/G11 against the record's `observed:` lines) was **not** repeated in full
— the diff touches the header, the trust section and four realisation rules, and the unchanged
blocks were re-checked only at the citation-resolution level; (3) the harness-free judgement in N5
is grep-derived over four token patterns (`.claude/`, `CLAUDE.md`, `CLAUDE_PLUGIN_ROOT`,
"Claude Code"), so a CC-specific passage using none of those would be missed; (4) task 72's guard
was run but not itself reviewed here — task 72's review is concurrent and separate.
