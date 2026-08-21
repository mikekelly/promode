# Task 64 — This repo becomes its own first consumer (T-9b cutover)

## Brief

- **Orient** — Spec: architecture draft rev 7 (`docs/design/2026-08-20-multiharness-architecture.md` §6.3 the six CC install steps, §6.4 templates + guard-fate table + C11/C12, §9 T-9b; commit `8d0c4a3`). Precondition: task 63 (relayout to `methodology/`, packaging removed) landed + APPROVED — the template source is `methodology/` and the settings fragment is `methodology/hooks/settings.hooks.json`. Evidence base for the project-resident CC form: probes 04 (subagent SessionStart never fires → isolation structural), 19/20 (`scripts/probes/claude-code/findings/2026-08-20-claude-code-2.1.237-plugin-enablement.md` — trust gates registration; verify on firing, never listing; effects next-session), task 49's guide research (project `.claude/agents/` ≡ plugin agents, docs-derived — **C12: the project form is less probed than the plugin form it replaces**).
- **Specify** — Make this repo consume its own methodology by **real copy, never symlink**: (1) inline per §6.3 — `.claude/agents/` ← `methodology/agents/*.md`, `.claude/commands/` ← `methodology/commands/`, `.claude/opinionate/` ← the brief + hook scripts (+ routed docs as §6.3 places them), `.claude/settings.json` ← merge the settings fragment (6-chunk SessionStart matchers + Stop context-monitor; project-scoped; paths native), each inlined file stamped with the C8 `source: <tag> (<sha>, <date>)` banner; remove the old `enabledPlugins`/marketplace entries (the plugin form is retired); (2) the on-harness guard in every inlined hook script (§6.3 — Grok executes project `.claude/settings.json` hooks); (3) **the new CI check**: `.claude/` byte-matches `methodology/` templates modulo the banner (C11's mitigation) — TDD, red fixture, wired into `check-hooks.sh` + CI; (4) extend the CC probe suite for the project form — a live-render probe (successor to retired probe 20) proving in a fresh session: brief delivered in all 6 chunks under cap, 19 defs visible, exactly the registered hooks firing, isolation intact (subagent sees no brief) — harness-recorded evidence, dated record; (5) retarget `runbooks/verify-hook-delivery.md` to the project form; (6) the alignment node for this repo (`docs/opinionate/ALIGNMENT.md` per §3 — the first real one; its manifest = the inlined files; `repo_head_at_audit`, `upstream.sha` = this checkout's HEAD) **only if** §3's format is settled enough to instantiate — else flag and leave for T-3. Success: suite green incl. the new byte-match check; the live-render probe record `confirmed`; the project's `CLAUDE.md` untouched except per the conduct rule (nothing conflicts here — it IS the upstream).
- **Why** — The framework must eat the meal it serves: a consumer path nobody runs is unverified by construction (C12), and this cutover is also T-7's standing acceptance test. Trust is the one human act: this checkout is already trusted, which is why the cutover can verify live here.
- **Verified vs assumed** — Verified: probe facts above; relayout landed (63). Assumed: project-level `.claude/commands/` and repo-relative def-directed doc reads behave like the plugin form (**unprobed — C12**; the live-render probe must cover def-directed reads, or record them `provisional`).
- **Not / exit** — NOT the playbook text (T-4b teaches what this proves); NOT other repos; no symlinks; no forging of trust records anywhere. Exit: committed with **explicit pathspecs**, suites green, probe record committed, Outcome with C12 status per binding. CR review follows; T-4b gates on this.

## State (Active-State Index)

- **Unresolved errors** — none · **Open constraints** — pathspec commits; the corpus still writes `opinionate:<agent>` dispatch names that the project form does not expose (see Outcome, finding 1) — a decision the main agent owns, not settled here
- **Established facts** — rev 7 spec; 6-chunk brief; probe 19/20 evidence; **and now** the project-resident binding is measured, not assumed (`scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md`)
- **Pending goals / next step** — CR review; then T-4b (the CC playbook, which this cutover was the precondition for). The alignment node is deliberately NOT written here — see Outcome, item 6.

## Outcome

**Landed 2026-08-21.** Commits `b65fa1f` (cutover + guards), `aa65925` (probes + findings record), `096f34b` (accuracy sweep + runbook retarget), plus the README/task-doc close. Suite green throughout: `./scripts/check-hooks.sh` now runs 20 checks.

### What was built

1. **The install itself, by real copy.** `.claude/agents/` (19 defs), `.claude/commands/opinionate/` (2), `.claude/opinionate/{OPINIONATE_MAIN_AGENT.md,hooks/,docs/,scripts/}` (25) — 46 files, real copies of the `methodology/` templates, never symlinks. `.claude/settings.json` carries the merged 6-chunk × 4-matcher SessionStart registration plus the Stop context-monitor, and the retired plugin form's `enabledPlugins` entry is gone.
2. **The C8 banner, made structural.** Every template carries exactly one `opinionate-source:` line — placeholder upstream, `<tag> (<short sha>, <date>)` in the copy. The delivery hook now **reads** its model-visible banner out of the brief file's own stamp rather than computing one: an inliner that copied a stale brief cannot be masked by a freshly-computed banner. The banner pattern is anchored (optional comment marker, then the token) precisely so prose *about* the banner and the code that *reads* it are not counted as banners.
3. **`scripts/inline-methodology.sh` + `scripts/inline-map.sh`.** Desired-state, idempotent: copy, stamp, remove orphans, merge the settings fragment. A copy whose body already matches its template is left alone, banner included — re-stamping unchanged files made every commit produce a 46-file diff of nothing but SHAs, and claimed a refresh from a revision the file never saw.
4. **The new CI check (`check-inlined-copies.sh` + red-first `test-check-inlined-copies.sh`).** `.claude/` byte-matches `methodology/` modulo the banner, with no missing copies, no orphans, no symlinks, no copy left unstamped. This is rev 7's this-repo-is-aligned check and C11's whole mitigation.
5. **The on-harness guard (`check-hook-on-harness-guard.sh`), red-first on both scripts.** Inlining the machinery into `.claude/settings.json` makes §8-C3 concrete — Grok executes those hooks with no per-project opt-out — so both scripts now fail closed on a foreign payload. RED evidence: the brief hook emitted 10,212 chars of main-agent-only brief on a non-CC payload; the Stop hook emitted a 92% advisory. The check's second leg is a negative control, or a check reaching no script at all would report "fails closed" while measuring nothing.
6. **Live evidence, not simulation** — probes `21-project-resident-inline-delivery` (successor to retired probe 20) and `22-project-agent-def-directed-read`, both **confirmed**, record `scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md`, indexed by three new harness-register rows. All 6 chunks delivered (longest 9,758 chars), all 19 defs dispatchable, exactly the 7 registered hooks and no others (isolation control), and a repo-relative def-directed doc read resolving. Trust: a scratch-only record for the probe's own scratch project — nothing was written for this repo or the user's config.
7. **`runbooks/verify-hook-delivery.md` retargeted** to two explicit tiers (scripted / live-render), with the re-inline-then-verify two-step and the verify-on-firing-never-on-listing rule.

### C12 status per leg (the honest ledger this task owed)

| leg | grade | basis |
|---|---|---|
| brief delivery from a project-scoped SessionStart hook | **verified** | probe 21, confirmed |
| `.claude/agents/` defs load and dispatch | **verified** | probe 21, confirmed (all 19 by name) |
| def-directed repo-relative `.claude/opinionate/docs/…` reads | **verified** | probe 22, confirmed |
| subagent isolation of the brief | **verified**, structurally | probe 04 (SessionStart never fires for a subagent's own session) + probe 21's hook count — exactly the registered hooks fired, none extra |
| `.claude/commands/opinionate/<n>.md` → `/opinionate:<n>` | **provisional — observed, not probed** | the session inventory listed `opinionate:audit` and `opinionate:handoff`, but no probe *fails* if that stops being true. A command probe is the obvious next extension. |

### Findings raised, deliberately NOT fixed here

1. **The corpus's `opinionate:<agent>` dispatch names no longer match what a session exposes.** A project-resident def is exposed under its bare `name:`, flat beside the harness's built-ins; the harness reserves `:` for plugin-scoped identifiers and rejects a def whose name contains one, so the prefix cannot be restored — it was a plugin-namespace artifact and the plugin is retired. The corpus still writes `opinionate:<agent>` in **~74 places** across the brief's §delegation-map, `auditor.md`, `agent-analyzer.md`, `constraint-reinforcer.md`, three routed docs, `commands/audit.md`, README and `CLAUDE.md`. Commands are unaffected (the directory keeps their prefix). Left for a separate change because it is a corpus-wide naming convention decision (O22 — minted at plan time, not smuggled into an execution task), it touches the brief's chunk sizes and the checksum families, and folding it in would give the reviewer two questions on one surface (O23).
2. **`.claude/README.md`, `CLAUDE.md`, `auditor.md`, README and two guard comments** all asserted the cutover had not happened. Corrected here (that is a defect, not a stale nicety), but the README's *positioning* prose was left alone — only its factual install-state claims were touched.

### Item 6 of the brief: the alignment node — NOT instantiated, flagged for T-3

§3's fence keys `installs.<harness>.goals` on goal ids (`G1-main-brief-delivery`, …) that do not exist yet: they are **T-2's** output, in flight right now as the sibling task 65. Instantiating the node here would mint a competing id set before the convention exists — the exact convention-after-content retrofit O22 forbids, and the second time this design has had to sequence around it. §3 is also still marked *(tweakable)*, and its template/spec **plus the fence-extraction guard** are T-3's own named deliverable, gated on T-2. Writing the fence now without that guard would produce exactly what §3 warns against: a hand-authored machine section with no parser keeping it honest.

**What T-3 inherits, already done:** the artifact manifest is mechanically derivable — `scripts/inline-map.sh` names every artifact and `scripts/check-inlined-copies.sh` already performs the source↔copy drift comparison the manifest exists for, so the node's `artifacts:` block is a rendering step, not a new mechanism. `upstream.sha` for this repo is whatever `git rev-parse HEAD` reads at reconcile time, and the per-file banners already record which SHA each copy came from.

### Code-reviewer round 1 — 2026-08-21 — **REWORK**

Reviewed `b65fa1f`, `aa65925`, `096f34b`, `78eebc8` from a clean archive checkout of `78eebc8`
(`f532006`/task 65 excluded — disjoint paths). Two must-fix items, both cheap; the cutover
itself is sound and the strongest-evidenced change on this board so far.

**Verified independently** (not taken from the Outcome): `.claude/` holds 46 real files, zero
symlinks; the map's two exclusions (`settings.hooks.json`, `scripts/test-fixtures/`) each have a
stated why and 48−2 = 46 reconciles exactly. `.claude/settings.json` is a correct merge —
`worktree.baseRef`, `autoMemoryEnabled`, `autoMemoryDirectory` preserved, `enabledPlugins` gone,
`.hooks` byte-equal to the fragment. `scripts/inline-methodology.sh` is genuinely idempotent: a
fresh clone at `78eebc8` re-runs to *46 already current, 0 written* and leaves `git status` empty.
`./scripts/check-hooks.sh` green (21 checks). All six chunks under the cap (largest 9,798 chars
via the template, ~202 chars of headroom); 5 markers → 6 chunks → 6 registrations × 4 matchers.
`check-hook-agent-gating.sh` is *not* made vacuous by the new SessionStart guard — both its
payloads carry `hook_event_name`, so the `agent_id` gate is still the discriminator under test.
Per-commit pathspec hygiene clean; no dated record or decision node rewritten (`retired/README.md`
was appended-to as a supersession, which is the kept-rule's own shape).

#### Must fix

1. **A claim outruns its evidence, inside a probe findings record** (P1, R3; the register's own
   "laundering one onto the fresh date is the exact decay this axis exists to catch"). The C12
   note in
   `scripts/probes/claude-code/findings/2026-08-21-claude-code-2.1.237-project-resident-binding.md`
   states as fact: *"none can be added: the harness reserves `:` for plugin-scoped identifiers and
   rejects a def whose `name:` contains one."* Neither probe tested a def whose `name:` contains a
   colon — probe 21's evidence block records only that the exposed names *are* bare. The claim
   exists in exactly six places, all authored by this task, and `scripts/inline-map.sh:28` cites
   "this task's findings record" as its source: a circular citation whose root is an unprobed
   assertion. It is load-bearing — it is the stated reason the prefix "cannot be restored", which
   is the whole justification for the ~74-place sweep now filed as task 66. Fix either way: mark
   the sentence as unprobed inference (and de-tone `inline-map.sh`'s comment), or add a five-line
   probe (scratch def named `x:y`, observe whether it loads). Note the register **rows** are
   clean — they claim only what was observed, so `confirmed` is right on all three.
   Same class, same file family: `scripts/inline-map.sh:23` labels the command-namespacing fact
   *"(harness-pinned, Claude Code 2.1.237, verified 2026-08-21)"* while this task's own C12 table
   and the findings record grade that same fact **provisional — observed, not probed**. Two homes
   of one fact disagreeing on its grade, with the script carrying the stronger one.

2. **The settings merge — step 4 of the inliner, the step that actually wires delivery — is
   untested and unguarded** (P2, T12, C11). `test-check-inlined-copies.sh` writes `{"hooks":{}}`
   fixtures and never exercises the merge: nothing asserts it preserves the repo's own non-hook
   keys, nothing asserts it drops `enabledPlugins`, and nothing compares the merged
   `.claude/settings.json` back to the fragment. `check-inlined-copies.sh` covers only the 46
   mapped copies; `check-json-valid.sh` validates only the template fragment; the four hook checks
   all read `methodology/hooks/settings.hooks.json`, never the merged file. So a hand-edit that
   drops chunk 6 or repoints a hook path is invisible to CI *while `check-inlined-copies.sh`
   prints "✓ all 46 inlined file(s) match"* — the highest-consequence drift surface in the install
   (a dropped chunk is silent methodology loss) is the one C11's mitigation does not reach. The
   current state is correct — I checked it by hand — but nothing keeps it correct. Cheap fix:
   assert `.claude/settings.json | .hooks == fragment.hooks` inside `check-inlined-copies.sh`,
   plus fixture cases for key-preservation and `enabledPlugins` removal.

#### Findings, not blocking

3. **The symlink branch of `check-inlined-copies.sh` is untested.** I confirmed live that it fires
   (symlinked a routed doc → `FAIL … is a SYMLINK — the inlined tree must be real copies`), but
   `test-check-inlined-copies.sh` contains zero symlink cases while closing with
   *"✓ check-inlined-copies.sh catches every drift mode"*. Copy-not-symlink is this design's
   central rejected alternative; it is the one gap in an otherwise genuinely spec-shaped test
   (the strip-too-wide negative control in particular is the right instinct).
4. **Every committed banner reads `<parent-sha>-dirty`** (43 × `62d3e64-dirty`, 3 ×
   `aa65925-dirty`), not three as the Outcome implies. The `-dirty` marker is honest — but
   structurally so: the dev loop requires inlining *before* committing, so a self-inlining repo can
   never emit a clean stamp, and the SHA recorded is always the parent commit, whose `methodology/`
   provably differs. A constant signal carries no information, so C8's staleness reading is inert
   here — harmless, because the byte-match guard makes staleness impossible in this repo anyway,
   but it means the banner's one live role (telling a session which revision is running) names a
   revision that does not contain the brief it is stamped on. Worth a line in `.claude/README.md`.
5. **`check-hook-output-limits.sh` measures the template, not the copy**, and its comment's
   justification — *"the copy is held byte-identical to it … so checking one checks both"* — is
   precisely false for the one line the guard licenses to differ, which flows into chunk 1's output
   twice. Conservative in practice (placeholder 74 chars vs. stamp ~36), so it errs safe; the
   comment should say that rather than claim identity.
6. **The off-harness discriminator is a synthetic stand-in.** `check-hook-on-harness-guard.sh`
   uses "a payload with no `hook_event_name` at all" and its own header calls that "the honest
   stand-in". No probe records Grok's actual hook payload shape; if Grok emits a Claude-compatible
   payload carrying `hook_event_name`, the guard fails open exactly where §8-C3 says it matters.
   **Considered, not blocking** — the implementation matches §6.3 rule 3 as written ("fail closed on
   a non-CC payload shape"), the residual is the spec's own, and the check discloses it. But root
   `CLAUDE.md`'s flat "Both hook scripts fail closed off-harness (Grok executes `.claude/settings.json`
   hooks too …)" reads as measured; a Grok payload-shape probe would settle it.
7. **Two sweep misses now shipped to consumers:** `docs/opinion-register.md:345` still describes
   routed docs as "def-directed conditional reads from `methodology/docs/`", and
   `docs/agent-knowledge-wiki.md:79` still says "Agent defs (`methodology/agents/*.md`)" — paths
   that exist only in this upstream repo. Prose, not read paths, so low harm; the brief's four
   citations were correctly caught.

#### Considered and dismissed (stated, not silent)

- The three new register rows carry a version with **no date** where older rows carry both. Matches
  the register's own row-shape spec (*"the harness binary version the citation was measured
  against, e.g. `claude-code 2.1.237`"*); only the older manual-only rows carry dates. Not a finding.
- `[ -x "$src" ] && chmod +x "$out"` under `set -euo pipefail` — verified bash does not exit on the
  left-hand failure. Not a bug.
- `constraint-reinforcer.md`'s `docs/main-agent-delivery.md` links sit inside a fenced example block
  illustrating a `CLAUDE.md` entry, not a def-directed read. Not stale.
- Inlining `opinion-register.md` to consumers does **not** contradict `CLAUDE.md`'s "consumers never
  receive the register ambient": `auditor.md:103` routes a just-in-time read of
  `.claude/opinionate/docs/opinion-register.md`, so it is a def-directed surface, not ambient.
  `harness-register.md` is routed by nothing, but shipping it is broad-brush, not wrong.
- Task 66 (naming sweep) and the deferred alignment node — out of scope, and the deferral reasoning
  (O22: convention before content) is correct; neither broke anything here.

**Not verified:** the suite was not re-run against the live worktree (two other agents are editing
it) — green is from a clean clone at `78eebc8`. Probes 21/22 were read, not re-run (real API spend);
their recorded evidence supports both `confirmed` verdicts, but note probe 21's own evidence line
says `.claude dirty vs HEAD`, so the probed artifact is not byte-identical to the committed one.
Grok's real hook payload shape is unmeasured, here and everywhere in the repo.

---

## Outcome — round 2 (2026-08-21)

REWORK round 1 (`c35d8c1`) addressed. Both must-fixes done, all four also-dos done, suite green.

### Must fix 1 — the claim that outran its evidence: **probed, and it held**

`23-project-agent-name-with-colon` — verdict **confirmed**. Verbatim:

> OBSERVED: with both defs in the same directory, the harness exposed the bare-named control
> (probe23-bare-SENT_0JLK8BPFUY) and did NOT expose the colon-named def under any name — the
> colon in a project def's `name:` makes it undispatchable, so a plugin-style prefix cannot be
> restored on a project-resident roster

Two defs, same directory, same shape, same `model: haiku` pin, differing only in the colon. The
bare control appeared in `init.agents`; the colon-named def appeared under **no** name — not
renamed, not truncated — and the dispatch aimed at the name as written returned `NO_SUCH_AGENT`.
The bare control is what makes the null result mean something: had neither loaded, the probe
reports `inconclusive` rather than blaming the colon.

**One nuance the evidence forced into the wording everywhere.** `stderr` carried no complaint
about the name. What is measured is that the def is **not exposed, silently** — whether the
loader parses and refuses it or never considers it is *not* distinguished. So every corrected
site now says "not exposed", not "rejects". The reviewer's contingency ("if the colon is in fact
accepted, say so plainly") does not arise: it is not accepted. **The bare-names ruling is not
vindicated by this probe, only unblocked** — the probe says a prefixed name cannot work, not that
bare names are the right design; that still rests on the non-harness grounds (plugin artifact,
plugin retired) and remains the maintainer's call.

The circularity is broken: `scripts/inline-map.sh` now cites harness-register row
`cc-project-agent-name-colon-not-exposed`, which cites the probe, which measured it.

**Second claim, same class, also probed rather than downgraded.** The reviewer offered "make it
provisional, or probe it too". `24-project-command-namespacing` — verdict **confirmed**:

> OBSERVED: the nested fixture was exposed as 'probens:nested24' and the flat one as plain
> 'flat24' with no prefix — a project command's namespace comes from its directory

The flat command is the discriminator (a harness that namespaced *every* project command would
read identically without it). Inventory field is `slash_commands`. `inline-map.sh`'s grade is now
earned rather than asserted, and the claim has a red-capable probe behind it instead of a
sighting made while asking a different question.

**Corrected sites (six named + two found):** `scripts/inline-map.sh` (both claims),
`methodology/OPINIONATE_MAIN_AGENT.md` §delegation-map (and its inlined copy),
`scripts/check-no-plugin-prefixed-agent-names.sh` (header rationale **and** its failure message —
the message is what a future agent actually reads), the findings record's C12 note,
`probes/21-…` (header + inline comment), `retired/README.md`. Two harness-register rows added.
`tasks/66-…` is a dispatch brief I did not author and is left untouched; probe 23's own header
quotes the wrong claim deliberately — that is its subject.

### Must fix 2 — the settings merge: tested, and now guarded

- **`scripts/test-inline-methodology-merge.sh`** (new, wired into `check-hooks.sh` + CI) drives
  the **real** inliner through new `METHODOLOGY_DIR`/`CLAUDE_DIR` overrides against a consumer
  fixture that already has a life of its own — its own `permissions`, its own `PreToolUse` hook,
  a *stale* `SessionStart` entry, and a retired `enabledPlugins`. Asserts: fragment events land
  verbatim, the stale entry is replaced not appended, both chunks survive, the consumer's own
  hook event and non-hook keys survive, `enabledPlugins` is dropped, and re-running is
  byte-identical (desired-state — a merge that accumulated would grow the file every reconcile).
  **Honest framing:** this is characterization of previously-untested behaviour, not a red-first
  fix — all twelve properties already held. The red-equivalent is the built-in negative control:
  the same assertions re-run against a deliberately broken merge, which must fail three ways, or
  the test is measuring nothing.
- **`check-inlined-copies.sh` extended** to compare `.claude/settings.json`'s hooks back to the
  fragment — **per event, not whole-file**, because a consumer's settings file is its own and
  whole-file equality would be unkeepable in any real repo. Plus: settings must exist, parse
  (the harness *silently ignores* a settings file that fails validation), and carry no
  `enabledPlugins`. Six red-first fixtures in `test-check-inlined-copies.sh` — dropped chunk,
  dropped event, edited arg, missing file, leftover plugin entry — and a negative control that a
  project's **own** keys and **own** hook events are left alone. The reviewer's exact scenario (a
  hand-edit dropping chunk 6 while the guard prints "all 46 match") now fails.

### Also-dos

- **Symlink fixture** added (the branch existed, untested; a symlink passes a byte comparison
  while defeating the dogfood — §8-C11 rejected it explicitly).
- **The false "checking one checks both"** in `check-hook-output-limits.sh` replaced with what is
  actually true, *including the residual it does not close*: the copy's chunk-1 header carries
  the stamped banner, so its delivered length differs from the template's by the placeholder/stamp
  difference. Probe 21 is what measures the copy's real chunk sizes against the cap.
- **The two sweep misses** fixed (`opinion-register.md` routed-docs heading →
  `.claude/opinionate/docs/`; `agent-knowledge-wiki.md` → `.claude/agents/*.md` with the upstream
  path in parens), then re-inlined. `main-agent-delivery.md:47`'s plugin-ships-the-hook paragraph
  was left alone — the board assigns it to T-8.
- **`.claude/README.md`** now states that `-dirty` is structurally constant here (copies are
  generated from the working tree, so they always predate the commit containing them) and that
  C8 staleness reads from the sha, never the suffix.
- **The off-harness discriminator is unchanged** and its disclosure stands. No Grok payload shape
  was invented.

### Code-reviewer round 2 — 2026-08-21 — **APPROVED**

Reviewed `4199b7e`, `15c1ce6`, `f56f316` from a clean archive checkout of `f56f316` (task 67's
`INSTALL.md` and task 66's in-flight rework excluded). Both round-1 must-fixes are genuinely
closed and all four also-dos landed; one of them (the `check-hook-output-limits.sh` comment) is
better than what I asked for — it now names the residual it does *not* close instead of just
dropping the false claim.

**Must-fix 1 — closed.** Probe 23 is properly controlled: two defs, same directory, same shape,
same pin, colon the only difference; the bare control appears in `init.agents`, the colon-named
def under no name, no renamed form, `NO_SUCH_AGENT` on dispatch, and stderr carrying only an
unrelated stdin-timing warning. The `observed:` lines on both probes are worded exactly to what
was measured. All six claim sites now say "not exposed" — I re-grepped the repo: the only
surviving "rejects" instances are the record quoting the superseded claim, the record's own
reading instruction, probe 23's header quoting its subject, and task 66's brief (see note 4).
Circularity broken: `inline-map.sh` → register rows → record → probe. Probe 24's discriminator is
sufficient — the flat fixture separates "namespace from directory" from "everything namespaced",
and the nested-bare case falls to `diverged`. The "unblocks, does not vindicate" caveat is the
right call and I would have raised its absence.

**Must-fix 2 — closed, and the framing is honest.** Verified: `15c1ce6` does not touch the merge
logic (only the `METHODOLOGY_DIR`/`CLAUDE_DIR` defaults), so no red was available on it — my
round-1 finding was *untested*, not *broken*, and characterization is the correct response.
The negative control is a real red-equivalent for the assertions that need one: the vacuous-pass
risk lives in the `jq -e` boolean tests, and the control covers all three of their classes (hook
equality, key removal, key survival), while every `chk`-based assertion is inherently red-capable
because a wrong jq path yields `null`, which string-compares as a mismatch rather than a pass.
The guard extension **is** red-first and I checked it rather than taking the word for it: running
the new `test-check-inlined-copies.sh` against the round-1 guard fails on all five settings
fixtures (dropped chunk, dropped event, edited arg, missing file, plugin leftover) and passes
against the new one. The symlink fixture is characterization of a pre-existing branch, which the
commit says plainly.

**Also verified:** suite green from a clean clone (23 checks); the production inliner path is
unchanged — with the env vars unset a re-run is still a true no-op (46 already current, empty
`git status`); a reordered matcher and a chunk dropped inside a present event are both caught
(tested live); per-commit pathspec hygiene clean, with no task-66/67 file swept in.

#### Notes, none blocking

1. **The rendered `claim:` strings still outrun their evidence, where the `observed:` lines do
   not.** Probe 23's claim reads *"Claude Code **rejects** … (':' being reserved for plugin-scoped
   identifiers)"* under `verdict: confirmed`; neither "rejects" nor the reservation rationale is
   distinguishable from this probe. Probe 24's says *"is **invoked** as"* where the measurement is
   "is exposed in the `slash_commands` inventory as". **Not blocking**: CLAIM-is-the-a-priori-
   hypothesis is the suite's established convention, the record's own round-2 preamble instructs
   the reader how to read "rejects", and every *consuming* site — both register rows,
   `inline-map.sh`, the brief, the guard's failure message — is worded to the measured limit. Fix
   is one line each: tighten the CLAIM strings in the probe scripts so the *next* run renders them
   right. Do not hand-edit the generated record.
2. **The per-event settings comparison is blind to an *extra* hook event.** It iterates the
   fragment's keys, so an event in `.claude/settings.json` that the fragment does not declare is
   never examined — I confirmed a rogue `SubagentStart` registration pointing at the brief hook
   passes the guard. **Not blocking**, two reasons: consumer-owned events are deliberately out of
   scope (the guard says so, and whole-file equality would be unkeepable in a real repo), and the
   round-1 fail-closed discriminator neutralises the worst case — I confirmed the brief hook emits
   **0 chars** on a `SubagentStart` payload. Worth considering for *this* repo only, where the file
   is generated: an orphan-*event* check mirroring the orphan-*file* check the guard already runs.
3. **Chunk 1 headroom is down to 107 chars** (template 9,893; the delivered copy 9,853, since the
   stamp is shorter than the placeholder) against the 10,000 cap, from 9,798 at round 1 — every
   accuracy correction this task made lands in chunk 1. Not silent (CI fails on it), but the next
   couple of §delegation-map edits will trip it, and M4's answer is a new chunk boundary, never
   demoting a principle to a pointer.
4. **Cross-task collision risk.** `4199b7e` edits `scripts/check-no-plugin-prefixed-agent-names.sh`
   — task 66's artifact — while 66 is in rework on that same file. Legitimate (the wording it
   corrects is 64's own claim), but worth the main agent's attention on merge. Relatedly,
   `tasks/66-bare-agent-names-sweep.md:4` still orients task 66 on the superseded *"reserves `:`
   … rejects"* wording; the Outcome names it as deliberately untouched, correctly, so it needs to
   land in 66's own round rather than being lost between the two.

#### Considered and dismissed

- **The new env overrides changing the production path** — they do not: unset, `M`/`C` resolve to
  the same paths as before, and I confirmed the no-op re-run. `METHODOLOGY_DIR`/`CLAUDE_DIR` were
  already `check-inlined-copies.sh`'s override names, so a stray export is not a new exposure, and
  it would redirect writer and guard consistently rather than producing a false green.
- **The merge test covering 3 of ~12 assertions in its negative control** — class-representative
  rather than exhaustive, and the classes chosen are exactly the ones that can pass vacuously.
- **Task 66's ~145-occurrence sweep** — out of scope here; probe 23 unblocks it, and the Outcome
  is right that it does not vindicate it.

**Not verified:** the suite was run from a clean clone at `f56f316`, not the live worktree (task
67's untracked files and task 66's rework are in it). Probes 21–24 were read, not re-run — real
spend — so their recorded evidence is taken as recorded; it does support both round-2 `observed:`
lines. Probe 23 does not distinguish a loader that parses and refuses from one that never looks,
and the record says so. Grok's actual hook payload shape remains unmeasured, here and repo-wide.
I did not re-check task 66's sweep or task 67's files.
