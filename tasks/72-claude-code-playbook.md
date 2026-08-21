# Task 72 — T-4b: the Claude Code playbook (`playbooks/claude-code.md`)

## Brief
- **Orient** — architecture rev 8 `docs/design/2026-08-20-multiharness-architecture.md`: §0.4 (ratified playbook shape — one block per goal: goal → known hazards → how to verify by external evidence → reference implementation(s) + grade → realisation rule), §0.1 (what "the harness/model point matches" means), §0.3 (`realised: copied|derived` — task 71 is landing the node schema now), §4 (template, as amended), §6.3 (CC steps + conduct rule C9/C10), §7 (provisional facts), §8 C1 (trust gate), C10, C13–C15; `INSTALL.md` (the entry runbook that routes here — §5/§6 and the conduct rules); `goals/GOALS.md` (13 goals, CC cells with grades + citations — the grade is the *reference's*); `methodology/docs/harness-register.md` (every `cc-*` row = a hazard or a verification fact; probes cited by id) + `model-register.md`; `scripts/probes/claude-code/` (the probe suite = the reference verification; findings records dated); the reference implementations themselves: `methodology/OPINIONATE_MAIN_AGENT.md`, `methodology/agents/*.md`, `methodology/commands/`, `methodology/hooks/` (`settings.hooks.json`, both scripts), `methodology/docs/`; `scripts/inline-methodology.sh` + `inline-map.sh` (this repo's copy-rung tooling — a reference, not a mandate); `docs/opinionate/alignment-node.md`; owner rulings 1–4 on `KANBAN_BOARD.md`; the trust decision context: task 57's record (`scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237-plugin-enablement.md` — trust gates registration; **never forge the trust dialog's record**) and `runbooks/verify-hook-delivery.md`.
- **Specify** — `playbooks/claude-code.md`, cold-readable by an agent arriving from `INSTALL.md` with no other context. For **each of the 13 goals**: the goal (cite its id + slug, one line — never restate GOALS.md's text), the CC hazards (cite register rows by slug; state the hazard's consequence in one clause each), how to verify the realisation by external evidence (name the probe id(s) and what the harness-recorded signal is; where no probe exists, say what an agent must build — sentinel, subprocess, recorded stream — and that self-report is not evidence), the reference implementation(s) in `methodology/` with their grade from GOALS.md and the register rows that define the point they were probed at (the model half explicitly "not a factor" where that is true — C15), and the realisation rule (copy where the point matches — cheapest rung, never mandated; derive otherwise; what the alignment node records — `realised: copied|derived`). Then the cross-cutting sections the per-goal blocks can't carry: **the trust gate** (C1: what the dialog is, why the install must stop there, what evidence shows it passed — never forge its record), **first run vs later runs** (C10 unnarrowed first pass; later passes narrowed to the register diff since `audited_up_to`), **settings merge** (what the hook fragment declares vs what the project owns — per-event, `enabledPlugins` residue), **what the node must record at the end**, and **what is provisional on this harness today** (from §7 + the register's `manual-only` rows — honest, dated). Acceptance: every block cites ≥1 goal id that exists and ≥1 register slug that resolves (run `scripts/check-goal-citations.sh`'s idiom by hand or extend it — if you add a playbook-citation check, red-first, wired into `check-hooks.sh` + CI); no clause restates a goal or register row (cite, don't fork — K5); no step asserts a fact the registers grade `manual-only`/`inconclusive` as confirmed; `scripts/check-hooks.sh` green.
- **Why** — the playbook is where an agent on this harness learns what can go wrong and how to prove it didn't; without it `INSTALL.md` routes to a path labelled "not yet written" and every consumer re-derives the hazards we already paid for. Shape is per-goal because a verify step written against a reference's mechanics would check a mechanism a project that *derived* never built (rev 8 §0.4's rejected alternative).
- **Verified vs assumed** — *Verified:* CC 2.1.237 facts as rows (each carries its own verified-as-of — do not launder dates); the project-resident form probed 2026-08-21 (probes 21–24). *Assumed:* task 71's `realised:` vocabulary lands as rev 8 §0.3 states — write to the spec, and if 71 has landed by the time you finish, check its final wording.
- **Not / exit** — Do NOT edit `INSTALL.md` (the Codex playbook is being written in parallel; the orchestrator updates the three playbook links once both land — report your link line); do NOT edit registers, GOALS.md, probes, records, or `methodology/`; Grok is T-6 (gated). Pathspec commits; kill background processes; Outcome recorded. Exit: acceptance met.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — no INSTALL.md edit; cite never fork; dated honesty on provisional facts
- **Established facts** — 13 goals; CC: 9 verified / 4 provisional (reference grades); rev 8 §0.4 shape ratified
- **Pending goals / next step** — per-goal blocks → cross-cutting sections → citation check → Outcome

## Outcome

**Landed 2026-08-21.** `playbooks/claude-code.md` in the ratified rev 8 §0.4 shape: header
(provenance + currency + the C15 model-half caveat), a how-to-read-a-block key, three cross-cutting
mechanics sections placed *before* the blocks because the blocks depend on them (trust gate; first
run vs later runs; settings merge), then `## The goals` with one `### G<n> \`slug\`` block per goal
for all thirteen, then shared-surface register → what the node records → what is provisional today
(dated) → rollback/remove.

Decisions taken, as constraints for whoever touches this next:

- **Block headings are `### G<n> \`slug\`` under a `## The goals` parent**, matching `goals/GOALS.md`
  and the Codex playbook. The guard accepts `##` or `###`, so grouping stays a document-structure
  choice, not a traceability property.
- **The citation guard checks citation integrity, not block shape.** The five-part block is a
  review matter: the two playbooks that exist word their labels differently (`**Known hazards.**`
  vs `**Hazards**`, `**Realisation rule.**` vs `**Realise — derive.**`), and pinning one wording
  would have made the guard a style enforcer that fails on prose. What is mechanised: goal id +
  slug resolve against GOALS.md and agree with each other; every goal has exactly one block
  (completeness — `unbound` is a state, silence is not, V5); every block cites at least one
  resolving fact; a fact graded below record is named as such *in the block that uses it*.
- **A raw record id counts as a citation, a GitHub-style ref does not.** A harness whose facts are
  not minted as register rows yet has only raw ids to cite, which GOALS.md already permits — so
  raw ids resolve through GOALS.md's own RECORD-SHORTHANDS map. The discriminator for "is this a
  citation" is *the shorthand key being in that map*, never the presence of a `#`, or the guard
  fails on ordinary prose (`openai/codex#15250` in the Codex playbook was the live case).
- **`(caveat)` is accepted as the below-record marker** alongside the verdict word itself: that is
  GOALS.md's own ratified marker for exactly this, and a playbook inheriting it is citing the
  convention rather than minting a rival one (K5).
- **Hazard consequence clauses never restate the register claim** — the claim is the row's; the
  clause is what it costs the installer. Three bullets were reworded during the pass because they
  had attached the *trust* fact to `cc-project-resident-binding-delivers`, which does not carry it;
  trust's only citation is probe 19 in the retired plugin-enablement record, and that is said where
  it belongs (the trust-gate section and G9).


### Code-reviewer round 1

**2026-08-21 — REWORK.** Reviewed `83f3c8f` from a clean archive checkout. The **playbook content is
approved**: everything re-derived came back faithful. The **guard is not**: three assertions inside
its own stated remit (citation integrity, below-record honesty) cannot fail on realistic content,
and the two reds the commit message credits it with are not reproducible against the shipped
version.

**Spec axis — the document: PASS.**

- Six goal blocks re-derived against `goals/GOALS.md` (G1, G3, G5, G8, G9, G13). Every stated grade
  is the GOALS.md CC cell's; every "point defined by" row set is a subset of that cell's evidence,
  with the remainder carried in hazards or the model-half line rather than dropped. G5 correctly
  defers `cc-frontmatter-model-and-effort-live` to G3 instead of forking it (K5). Reference
  implementations name the right files. The realisation rule is copy-where-the-point-matches,
  never mandated, in all thirteen.
- Trust gate claims only what probe `19-settings-declared-plugin-enablement` recorded — two
  untrusted sessions registering nothing, the first trusted one registering; the listed-a-session-
  before-it-ran gap carried with the record's *own* "this ordering has differed between runs, treat
  it as a hazard, not a pinned fact" hedge. It states plainly that this is plugin-form evidence and
  that no `cc-project-*` row replaces it. The never-forge rule is stated as architectural (O11).
- Settings-merge section matches `check-inlined-copies.sh`: per-event replace (not whole-file),
  `enabledPlugins` residue removed under M6, merged settings excluded from the manifest. The
  fragment declares exactly `SessionStart` + `Stop`, as claimed.
- Provisional-facts tables are **exactly complete**: the 1 + 13 rows are every `manual-only` /
  `inconclusive` row in both registers, no omissions and no invented rows. Every stamp is the
  register's own `verified-as-of` verbatim (comma-for-space only); the version-only, date-only and
  model-id-only rows are reproduced as such rather than padded. **No date laundered forward.** The
  four no-row gaps are accurate.
- M1: opinion + hazard, no tutorial. 712 lines is proportionate to 13 five-part blocks; an agent
  arriving from `INSTALL.md` is not left stuck.
- `check-hooks.sh` green at `83f3c8f`, 28 checks (an apparent `check-alignment-node.sh` failure was
  my archive dir having no `.git`; it passes in a real worktree). Pathspec clean — six files, all
  expected, nothing foreign from task 71 or 73. `INSTALL.md` untouched.

**Standards axis — the guard: three integrity holes (blocking).**

1. **An unresolvable register-namespace slug is silently ignored, not flagged.** I put
   `cx-agent-nesting-unavailable` into the CC playbook's G7 hazards — the harness register has zero
   `cx-` rows — and the guard stayed green. Non-resolving backticked spans are skipped, so a block
   fails only when *every* citation breaks. The guard applies exactly the opposite reasoning to raw
   record ids ("a citation that looks like provenance and is not — the worst kind, because it reads
   as checked"); slugs deserve the same. Fix: a span matching `^(cc|cx|gk)-[a-z0-9-]+$` that does
   not resolve is a broken citation, not prose. That namespace is the register's, so false
   positives are near-zero — and it is the *same* discriminator-by-map logic already used for
   record shorthands.
2. **The below-record marker check is self-satisfying for `inconclusive`.**
   `below_record_is_marked` matches the verdict word anywhere in the block; the corpus's only
   inconclusive row is `cc-verify-skill-bundling-inconclusive`, **whose slug contains the word**. I
   stripped every honest marker and hedge from G13 and the guard stayed green — the two surviving
   matches were the slug itself. That assertion can never fail, on the single row carrying G13's
   entire grade. Fix: match the marker in parentheses (`(manual-only)` / `(inconclusive)` /
   `(caveat)`), or strip slug occurrences from the block before matching.
3. **`caveat` is matched block-wide, so one marker licenses every other below-record citation in
   the block.** G8 cites four `manual-only` rows; marking one would pass all four. GOALS.md's rule,
   which the Outcome says this inherits, is *adjacency* (`` `$cite` (caveat) ``, and only in
   `verified` cells). Accepting `(caveat)` as the marker word is right (K5) and the stated reason
   for widening scope is right — a slug is legitimately cited in the hazards bullet, the verify
   paragraph and the reference line — but the implementation widened further than the reason needs.
   Fix: require the marker within the same bullet/paragraph as *some* occurrence of that slug.
   That is still not shape enforcement; it does not pin any label wording.

**Why this is REWORK and not a note.** The reds are the corroboration, not the theory. Reverting
`dbabaf5`'s two hunks individually against the shipped guard leaves it **green both times**: G2's
`cc-import-*` family glob passes via hole 1 (the block has other resolving citations), G7's
unmarked row passes via hole 3 ("as its caveat"). So the defects `dbabaf5` fixed were caught by an
*in-flight, stricter* guard; the content was fixed and the guard was then loosened past them. The
13 negative controls are all synthetic and cover none of these three classes. A check that cannot
fail is worse than an absent one, because `check-hooks.sh` counts it green. All three fixes are
small; each needs its own negative control, red first.

**Considered, not blocking (R5):**

- **G9's `cc-commands-model-invocable-manual` bullet.** The consequence clause ("inventory-style
  verification is exactly what the enablement probe caught being wrong") is probe 19's observation,
  not this row's claim ("plugin commands stay model-visible and model-invocable"). Loose
  attribution of the kind the Outcome says three other bullets were reworded to avoid. It names its
  actual source in the clause, and the row *is* the corpus's canonical "visibility is unsettled"
  fact, so it reads honestly — worth tightening on the next pass, not a defect to hold the task on.
- **The guard does not check a block's stated grade against GOALS.md's cell.** That is genuinely
  the other guard's job (`check-goal-citations.sh`), and I verified all six sampled grades by hand.
- **An empty `playbooks/` passes** with an explicit message. Deliberate and documented — which
  playbooks must exist is `INSTALL.md`'s claim. Worth revisiting only once `INSTALL.md`'s links
  land, since nothing then fails if a linked target disappears.
- **Block-shape is unchecked by design.** Agreed, and the pairwise call is right: the two playbooks
  word their labels differently, and pinning one would make the guard a style enforcer.

**Not verified / assumptions.** I did not run the probe suite (costs real money) — probe verdicts
were read from the committed records, not re-measured. I judged by reading and did not run the test
suite beyond `check-hooks.sh`, `check-playbook-citations.sh` and its test (R2). Seven goal blocks
(G2, G4, G6, G7, G10, G11, G12) were read but not line-by-line re-derived against GOALS.md cells;
the six sampled were clean, so I did not widen. `playbooks/codex.md` is task 73's review — I used it
only as the guard's second input.

### Round 2 — 2026-08-21, REWORK scoped to the guard (playbook content approved at `930fc89`)

Three holes closed in `scripts/check-playbook-citations.sh`, each with its own red-first control.
The round-1 reds were real but were produced by an in-flight stricter revision that the shipped
guard was then loosened past — the reviewer's hunk-revert test is what exposed that, and it is the
standing lesson: **re-run the red against the guard you actually shipped, not the one you had when
you saw it.**

1. **Namespace slugs now resolve or fail.** A span matching `^(cc|cx|gk)-[a-z0-9-]+$` that names no
   register row is a broken citation, full stop — the same reasoning already applied to record ids.
   Round 1 skipped these, so a block failed only when *every* citation broke.
2. **A family glob is not a citation.** `cc-import-*` names no row, so it carries no verdict and no
   currency stamp while reading exactly like provenance.
3. **The below-record marker is unit-scoped and citation-scrubbed.** Two changes, both load-bearing:
   the search text is the enclosing bullet or paragraph (not the block), so one marker cannot
   license citations elsewhere; and the text of every resolved citation is removed from it, so a row
   whose verdict word sits inside its own slug — `cc-verify-skill-bundling-inconclusive`, which
   carries G13's whole grade — can no longer mark itself.
4. **`caveat` is accepted only in GOALS.md's ratified adjacent shape** `` `cite` (caveat) ``.
   Inheriting a convention means inheriting its shape; the bare word loose in a sentence was the
   round-1 loosening.

**Scope calls worth knowing.** Strict same-line adjacency was tried first and rejected: it
false-positived on the corpus's 100-column hard wrap, on markers set in code font, and on a
comma-list of citations sharing one disclosure. Unit scope with wrapped-line folding is adjacency
at the granularity markdown actually has. A documented residual stays: only the `cc-`/`cx-`/`gk-`
namespaces are shape-guarded, because `codex-`/`grok-`/`per-` are also ordinary hyphenated English
here and a guard that fails on prose gets switched off.

**Two real defects the tightened guard found in `claude-code.md`, both fixed:** G8 cited
`per-model-context-windows-manual` and G13 cited `cc-verify-skill-bundling-inconclusive` in their
Reference paragraphs with no verdict marker there — G13 being exactly the self-satisfaction hole.
`playbooks/codex.md` needed no change and stays green.


### Code-reviewer round 2

**2026-08-21 — APPROVED.** Reviewed `815e5ff` from a clean archive checkout. All three round-1
holes are closed, and I confirmed it by re-running my own round-1 attacks against the shipped
guard rather than reading the claim.

**Round-1 findings, re-tested against `815e5ff`:**

| round-1 attack | round 1 | round 2 |
|---|---|---|
| planted `cx-agent-nesting-unavailable` in CC's G7 | green | **flagged** — slug-shaped, resolves to no row |
| G5 heading slug renamed | flagged | flagged |
| invented `### G14` block | flagged | flagged |
| G13 stripped of every hedge (self-marking `inconclusive` slug) | green | **flagged** |
| `dbabaf5` hunk A reverted (bare "as its caveat") | green | **flagged** |
| `dbabaf5` hunk B reverted (`cc-import-*` family glob) | green | **flagged** |

Both historical reds now reproduce against the guard as shipped, which was my central objection —
the red-first claim is now evidenced by the artifact rather than by an in-flight revision of it.
Added attack: stripping three of G8's four `manual-only` markers and leaving one flagged **all
three** individually, so one disclosure no longer licenses the rest.

**The unit-scope call: sound, and I tried to defeat it.**

- *Marker moved into the next bullet* → flagged. Scope holds at the unit boundary.
- *Marker set in code font* (`` (`manual-only`) ``) → passes. Correct: a non-citation code span
  stays in the search text by design, and a marker in code font is still disclosure at the point
  of action.
- Strict same-line adjacency was the alternative, and rejecting it is right. GOALS.md can demand
  adjacency because an evidence cell is one line; a playbook hard-wraps at 100 columns and cites
  the same slug in a hazards bullet, a verify paragraph and a reference line. Unit scope with
  wrapped-line folding is adjacency at the granularity markdown actually has, and the citation-
  scrubbing is what carries the integrity half — a slug can no longer supply its own verdict word,
  nor another citation's. That is the property that matters, and it is the one that was missing.

**The two playbook fixes are correct and claim nothing extra.** G8's `per-model-context-windows-manual`
(manual-only) and G13's `cc-verify-skill-bundling-inconclusive` (inconclusive) each append the
register row's own verdict word and nothing else. Both were genuine round-1 defects — Reference
paragraphs citing a below-record row with no marker in that paragraph — invisible under block scope
and caught by unit scope. Real red-first evidence on real content.

`check-hooks.sh` green at `815e5ff`, 28 checks. Pathspec exactly four files; `INSTALL.md`,
`playbooks/codex.md`, `methodology/`, `goals/` and the probe records all untouched. `codex.md`
green unchanged, as claimed. 22 controls + non-vacuity, with a control for each of the five new
classes.

**Considered, not blocking (R5) — two residuals, both follow-up material:**

1. **A citation hard-wrapped inside its backticks silently vanishes.** Wrapping
   `` `cc-compact-boundary-entry-manual` `` across the line break makes the folded span
   `cc-compact-boundary-entry- manual`, which resolves to no row, matches no namespace pattern
   (the space defeats the anchor), and falls through to prose: no flag, and its below-record
   disclosure requirement disappears with it. The assertion count drops 122 → 121, which is a real
   signal but not one anybody watches. **This is reachable, not theoretical** — `codex.md` lines
   101–102 already wrap a backticked span across the break (a descriptive placeholder, harmless in
   itself, but it proves the corpus does this). The mirror case — a *marker* separated from its
   citation by the wrap — was solved and has its own control; this one was not considered. Cheap
   fix: normalise internal whitespace before the namespace match, so a wrapped slug either resolves
   or flags. Not blocking: it needs an unusual formatting act around a slug specifically, no
   current citation in either playbook is affected, and blocking a second round on a residual
   narrower than the ones just closed would be disproportionate (T18).
2. **The namespace residual is real but its stated justification is not borne out.** The header
   excludes `codex-`/`grok-`/`per-` as "also ordinary hyphenated English in this corpus" — across
   both playbooks there are **zero** non-row backticked spans of those shapes: all three
   `codex-`/`grok-` spans are real rows, and the single `per-` span is a real row. The pattern is
   `^…$`-anchored on a whole inline-code span, so running prose cannot match it. Three real rows
   cited in `codex.md` are unguarded against a typo today. Not blocking here — `claude-code.md`
   cites none of them, and `codex.md` is closed and green — but worth widening before the Grok
   playbook (T-6) mints those citations at scale.

Also noted, no action: the guard is not fence-aware; neither playbook contains a fenced block
today, so this is latent rather than live.

**Not verified / assumptions.** Probe suite not re-run (costs real money) — verdicts read from the
committed records. Judged by reading plus targeted mutation, not by running the wider suite beyond
`check-hooks.sh`, `check-playbook-citations.sh` and its test (R2). Round-2 content review was
scoped to the two changed lines and the six goal blocks re-derived in round 1; the other seven
blocks are unchanged since `930fc89` and were not re-derived. `playbooks/codex.md` was used only as
the guard's second input — its own review closed at `0a8a673`.
