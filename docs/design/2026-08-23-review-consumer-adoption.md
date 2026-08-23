# Review — consumer adoption and harness engineering (2026-08-23)

**Lens:** the CTO of a team adopting opinionate on a real project — `~/code/overlay-mono` (its own
`CLAUDE.md`/`AGENTS.md`/`.claude/`, 28 subtree launchpads, 66 skills, a stale promode-for-codex
install) — on Claude Code today and Codex soon. Unprimed draft for the main agent to ratify; one of
five parallel reviews (O14). Author: chief-technology-officer. Evidence is HEAD `3f0ff32` of branch
`claude/promode-inline-claudemd-ba6c58`, the staged reconcile in the overlay-mono worktree (branch
`opinionate/first-reconcile`, read-only), and the harnesses on this machine (`claude` 2.1.240,
`codex-cli` 0.148.0, `grok` 1.0.5). Nothing in overlay-mono or the worktree was modified.

**Verdict in three lines.** On Claude Code the install *mechanism* works and is the best-evidenced
thing in the repo; the *adoption path* does not exist yet — there is no fetchable upstream, the
audit a consumer can type is not the audit that reconciles, and nothing tells a consumer they are
stale. On Codex every goal is "derive it yourself, per project", which is the single largest cost in
the design and is unprobed at its riskiest step. Ruling 14 (F11) makes the consumer's life easier
where it respects their project and harder where it removes the only signals that would tell them
the methodology has moved out from under them.

---

## 1. The tweakables — ordered for reaction, each tagged with its reversibility class

Reversibility classes (A2): **one-way** = unwinding it costs every consumer; **sticky** = cheap to
change upstream, expensive once consumers have habits or pins; **cheap** = a doc/def edit.

### T1 · Two audits, one name — `sticky`

**What exists.** The corpus says "re-running the URL *is* the audit" (README, INSTALL.md §6,
architecture §5). The audit a consumer can actually *type* — `/opinionate:audit` → the `auditor`
def — contains no reference to `INSTALL.md`, `goals/GOALS.md`, the playbooks, the alignment node
or an upstream SHA (`grep -c INSTALL methodology/agents/auditor.md methodology/commands/audit.md
methodology/OPINIONATE_MAIN_AGENT.md` → 0, 0, 0; no def or brief mentions `docs/opinionate/` or
`ALIGNMENT`). Its process is frame → fan out dimension assessors → synthesise → deliver. It reads
the register from the **copied** `.claude/opinionate/docs/opinion-register.md` — the copy pinned at
install time, so an in-repo re-audit judges the project against the register as it stood at the
last reconcile, never against upstream. Both the brief §opinionate-audit and the def *say* the
audit "realises each delivery goal … copy a reference where the point matches"; neither has the
mechanics to acquire an upstream, so the sentence cannot be executed from inside a consumer.

**Consequence for the consumer.** After install, the operation that keeps them aligned is reachable
only by a human locating an upstream checkout and pasting `INSTALL.md` into a session. The typed
command gives a dimension assessment against a frozen register and cannot notice a single upstream
change. Two operations share one name, and the one that is structural (M0: "never a menu the human
must remember") is the one that does not reconcile.

**Recommendation.** Make the in-repo audit *start* from the alignment node: the `auditor` reads
`upstream.url` / `upstream.sha` / `audited_up_to` from the node (found by orienting, INSTALL §3),
resolves the upstream (checkout or URL), diffs register-pinned→current and project-since-audited,
and runs INSTALL §6–§9 as its reconcile half — assessment stays as it is. The command's body gains
one sentence; the def gains one process step and the node/INSTALL pointers. Where no upstream is
reachable, it says so and degrades to assessment-only **and names that degradation in its report**.

**Strongest rejected.** Rename the typed command to `/opinionate:assess` and leave reconcile to the
URL. Honest, but it turns the reconcile into the menu item M0 forbids and makes the consumer's
only structural surface the weaker half. Second rejected: put the upstream fetch in `INSTALL.md`
only and have the command print "paste INSTALL.md" — same defect, one hop further away.

**Cost.** The auditor's context grows by the node + the register diff; the reconcile's token cost
moves from a human-triggered session into the audit. Acceptable: it is the cost of the operation
existing.

### T2 · There is no upstream to adopt from — `one-way` (the URL ends up in every consumer node)

**What exists.** `origin` is `mikekelly/promode`; `main` is at `c653d04` (2026-07-29, the plugin
form, `plugins/` still 47 tracked files). Everything called opinionate lives on
`claude/promode-inline-claudemd-ba6c58`: **430 commits, not pushed** (`git branch -r | grep -c
inline` → 0), zero tags, T-0a blocked. The overlay-mono node records `upstream.url:
https://github.com/mikekelly/opinionate` (does not exist) and `upstream.ref:
claude/promode-inline-claudemd-ba6c58` (exists on one laptop). INSTALL.md §1 now says: record a URL
only where one can be fetched — the first consumer node already violates the rule the first consumer
run wrote.

**Consequence.** A teammate cloning overlay-mono cannot reconcile; a machine loss takes the
methodology with it (overlay-mono's own `CLAUDE.md` carries the branch-backup rule for exactly this
reason — "local-only branches died with a lost laptop once"); and every "pin by SHA" in the design
pins a commit only one clone holds. For a team this is the blocker ahead of every other finding.

**Recommendation.** Push the branch today (a private remote is enough); seed `opinionate` as soon
as the owner can create the repo; cut a first tag (`v4.0.0` or `opinionate-0.1.0`) at the seed
commit so the alignment node's `upstream.tag` is not `none` for the first consumer; rewrite the
overlay-mono node's `upstream.url` to whatever is real at that moment. None of this is design work.

**Strongest rejected.** Keep working on the branch until the corpus "settles". The corpus has moved
429 commits in three days and has no settling signal; the cost of an unpushed branch compounds
daily and a consumer pin against an unpushed SHA is a pin against nothing.

### T3 · Upstream churn makes the reconcile's narrowing useless — `sticky`

**What exists.** Since overlay-mono pinned `0a8a673` (2026-08-21): 231 commits; 22 `methodology/`
files changed; the register diff touches on the order of a hundred rows (harness-neutrality, the
`derives-from` column, ruling 11's provenance moves, F11, the identity retirements). Most of those
are re-wordings, re-homings and provenance edits with **no intended behaviour change**. INSTALL §7
rule 5 narrows a later run to "the rows that changed" — which today is most of the register — and
the consumer has no way to tell a statement whose *opinion* moved from one whose prose was re-homed.
There is no changelog at opinion altitude, no tag, and `DONE.md` is the maintainer's flow record,
not a consumer's.

**Consequence.** The second reconcile of overlay-mono would be as expensive as the first and would
re-judge project content against rows that did not change in meaning. A consumer organisation
reconciling a fleet pays that per repo per upstream tag.

**Recommendation.** Two cheap conventions, convention-before-content (O22): (a) tags, cut per the
existing runbook, as the consumer's unit of change; (b) per tag, a short **opinion changelog** —
rows whose *statement* changed in meaning (with the slug and one line on what a project should
re-judge), listed separately from rows whose provenance/homes/wording moved. INSTALL §7 rule 5
narrows to (b)'s first list, falling back to the raw register diff only where no changelog exists.
Not a gate (F11): a human-written claim a reviewer can challenge.

**Strongest rejected.** A `behaviour-changed:` field on every row, guarded by a script. It is the
deterministic-conformance reflex F11 just retired, and it would be wrong the first time an author
forgot it — exactly the silent class scripts cannot see.

### T4 · The copy rung ships the maintainer's internals into the consumer's tree — `cheap`

**What exists.** `scripts/inline-map.sh` copies every `methodology/docs/*.md`. The staged
overlay-mono diff is 51 files / 3,984 insertions: 19 defs (252 KB), 24 docs (392 KB under
`.claude/opinionate/`) — including the 122 KB opinion register, the harness and model registers,
`main-agent-delivery.md` (a maintainer design note), `managing-promode-retirement.md` (a promode-era
decision with a supersession banner), and ten marketing docs. G2's GOALS.md cell says consumers need
no register beyond the fetch lane; the auditor def reads the copied one. Both are in the corpus.

**Consequence.** A consumer's reviewers diff 4,000 lines of another organisation's prose into their
repo, then diff it again at every reconcile; two of those files are about opinionate's own history
and say nothing a consumer's agent can act on. The register copy is defensible (the auditor reads it
offline; it is the fork surface); the history docs are not.

**Recommendation.** Split the map by *reader*: copy what a def or the brief **directs a read of**
(the routed docs, the register because the auditor reads it) and the carriers; leave maintainer
design notes and retirement records upstream. Resolve G2's "none needed" vs the auditor's read in
one direction — the consumer does carry the register — and say so in G2's cell.

**Strongest rejected.** Copy nothing under `docs/` and have defs read upstream at work-time. A
def-directed read is the one non-voluntary surface the routed docs have (G6); an off-repo read
needs network and a checkout at the pinned SHA, which most sessions will not have.

### T5 · Codex has no reference implementation — `sticky`, and the largest consumer cost

**What exists.** The Codex playbook is candid: "No Codex reference implementation exists in
`methodology/` today … every goal below is realised by deriving its carrier." The consumer derives,
per project and per reconcile: 19 `.codex/agents/*.toml` roles (body → `developer_instructions`,
model ids chosen with **no** Codex rows in the model register, O13's rungs named in Claude terms),
a `SessionStart` hook with `additionalContextLimit: 0`, an `AGENTS.md` chain edit (with the
`AGENTS.override.md` silent-replace hazard and an unprobed size cap), and a rewrite of every
harness-bound sentence in the "harness-free" text — the brief and defs name `CLAUDE.md` (13 and
~100 times), `.claude/` read paths, `SendMessage`, `/compact`, `/model`, the `Agent tool`. G6 has no
command surface (the only Codex surface is the skills listing M5 rejects), G7's fan-out is
`inconclusive`, G10/G12/G13 are `unbound`, and the project-scoped composition of the two trust
gates is **unprobed with a named deadlock risk** (playbook §Trust gates). overlay-mono's committed
`.codex/agents/promode_*.toml` + `.codex/promode/docs/` is evidence this derivation was once
automated (the promode-for-codex sync) and was retired with the plugin.

**Consequence.** "Codex soon" for this team means a multi-day derivation whose correctness nobody
can grade (C14: coverage of derived prose is invisible to grep and to the upstream record), repeated
at each reconcile, with the one step that makes hooks live possibly unable to complete.

**Recommendation.** Do the derivation **once, upstream**, at `codex-cli 0.148.0`, as a reference
implementation the copy rung can use: a `methodology/codex/` tree (role TOMLs generated from the
defs by a committed script, the hook, the `AGENTS.md` line), graded on the `cx` record, with the
model-id mapping for the rungs stated as a model-register row set the owner ratifies. Run T-5a's
two-gate probe **before** any consumer targets Codex. Ruling 4 is preserved: a reference is offered,
never mandated; a consumer at another point still derives.

**Strongest rejected.** Keep Codex derive-only and let the first consumer's derivation become the
reference (C13's path). It makes a consumer pay the upstream's cost and then forbids their evidence
from laundering upward, so the second consumer pays it again. Second rejected: generate Codex
carriers on the fly inside the audit from the CC defs. That is a transformation script running
unreviewed inside a judgement operation, at the point where the prose must be *rewritten*, not
transcribed — and it would be the old promode sync by another name.

**Cost.** A second maintained realisation: every RB sync of a shared principle touches one more
home per def, and the checksum families gain a generated sibling. That is the real price of
"supports Codex" and it is cheaper than every consumer paying it.

### T6 · What ruling 14 / F11 does to a consumer — keep it, name three exceptions — `cheap`

Where judgement-only makes the consumer's life **easier**: the reconcile treats project content as
knowledge, not as files to fence (the overlay-mono diff has zero deletions, a pure append to
`CLAUDE.md`, and a seven-row "already satisfies" table so the next run does not re-litigate);
derived artifacts are never failed for being derived; a project's valid YAML is no longer failed by
an upstream lint (task 77's P-4 fix); the four mixed guards lose their opinion halves (task 94) so a
consumer is never told their taste is wrong by a script.

Where it makes it **harder**, measured on the staged install:

- **Staleness is invisible to every tool.** `check-alignment-node.sh` at HEAD, pointed at the
  overlay-mono node, prints `✓ alignment node verified (87 claims)` while the copied brief, 14 of
  19 defs and the register differ from upstream (`OPINIONATE_MAIN_AGENT.md` upstream `bfc8a75e…`
  vs copy `0c75f9be…`). The checker compares disk to the consumer's own manifest; nothing compares a
  copy to the reference at *current* upstream. C8 accepted this "by design" with a banner and a log
  line as mitigations — a banner nobody reads and a log nobody diffs.
- **Harness currency is invisible too.** Every `cc-*` row is stamped 2.1.237; this machine runs
  2.1.240. The playbook's currency rule decays every `verified` claim on day one of the first
  consumer, and nothing surfaces the mismatch except a reader comparing two version strings.
- **Opinion coverage of derived prose (Codex) is unverifiable by construction** (C14) — the only
  keeper is a reviewer reading 19 derived role files against the homes column.

**Recommendation.** Keep F11. Name three mechanical facts with silent failure modes that the
consumer's own crystallised checks may watch, because F11 licenses exactly these: (a) *behind
upstream* — a copied artifact differs from the reference at the upstream checkout the check is
run from (report as `stale`, never fail; the node already has the token); (b) *harness version
drift* — `harness.<h>.version_last_verified` ≠ the running binary; (c) *the gate fired* — a
registered hook emitted its sentinel in a live session, which is the one fact the whole install
hinges on and which task 74 could not observe. None of them grades an opinion.

**Strongest rejected.** Reading F11 as "no consumer-side checks at all". That abolishes M6's
crystallised install checks, which the F11 node explicitly keeps, and leaves the silent class with
no observer — the failure ruling 4 named as the one thing an agent cannot see about itself.

### T7 · Re-probe cadence — `cheap`

The probe suite is the best asset in the repo for a consumer: re-runnable, sentinel-based,
`inconclusive`-honest, ~$0.02 a probe. It is also stamped at one version that is already behind.
**Recommendation:** re-run the CC suite on every harness minor the team installs, as evidence
gathering (F8), and let the register rows move; budget the human half of
`runbooks/re-probe-the-harness.md` as a recurring chore, not an event. **Rejected:** waiting for a
divergence to be noticed — the class is silent.

---

## 2. The adoption journey, walked at HEAD

Legend: **works** = observed or mechanically sound at HEAD · **unbuilt** = designed, no artifact ·
**unverified** = artifact exists, no external evidence · **blocked** = needs an act nobody here can
perform.

| stage | Claude Code | Codex |
|---|---|---|
| **Reach the upstream** | **blocked** — no public repo, branch unpushed; local checkout of a feature branch is the only path (INSTALL §1 form (b)) | same |
| **Pin a SHA** | works (INSTALL §2's four rules, after task 77); the pin is meaningful only on this laptop (T2) | same |
| **Detect mode / find the node** | works (orient from the project's root, `knowledge/` case handled) | same |
| **Q1/Q2** | works attended; unattended = inference with a `note:` (task 74's I-3 closed) | same |
| **Trust gate surfaced first** | works (INSTALL preamble, playbook §Trust) | works on paper; the project-scoped two-gate composition is **unprobed**, deadlock named |
| **Realise G1 brief** | works by copy: 6 chunks, 4 matchers, merge preserves project keys (`test-inline-methodology-merge.sh`); **unverified** in overlay-mono until trust | **unbuilt** (derive a handler; middle-elision hazard) |
| **Realise G3/G5 roster** | works by copy (19 defs, bare names, no colon); **unverified** live | **unbuilt** (19 TOMLs, model ids unrecorded) |
| **Realise G4 root** | works — append + pointer table; 28 launchpads honoured | derive an `AGENTS.md` line; override-suppression + size cap hazards |
| **Realise G6 commands** | works by copy (`/opinionate:audit`, `/opinionate:handoff`); `$ARGUMENTS` expansion on the project form is a **named gap** | **no surface** (skills = the rejected listing) |
| **G7 audit fan-out** | works on CC (foreground batch); the def cannot reconcile (T1) | **degraded**: main-session batch, nesting `inconclusive` |
| **G8 occupancy** | **unverified** (Stop tail `manual-only`) | degraded (stdout not model-visible) |
| **G9 hygiene/trust** | trust reserved correctly; **idempotence unmeasured** on any form; `enabledPlugins` residue removed | verified reference; composition unprobed |
| **G10/G12/G13** | G10 verified; G12/G13 **unverified** (`manual-only`/`inconclusive`) | **unbound ×3** |
| **Crystallise checks** | works — overlay-mono derived `tools/check-opinionate-alignment.sh`; upstream guards runnable via `scripts/README.md` overrides (task 77) | consumer writes its own from the playbook's "what you must build" |
| **Alignment node** | works — 13 goal rows, 49 artifacts, `realised:` tags, `blocked-user-step` honest; `met-no-artifact` token exists | same schema; mixed copied/derived manifest |
| **Verify lane** | **blocked** on the human's trust act; after it, probe 21's shape is re-runnable against the project | after two grants: rollout sentinels; a recorder hook |
| **Next upstream change** | nothing notifies the consumer (C8); the checker stays green while 231 commits land (T6) | same |
| **Re-audit** | typed command: assessment against the frozen copy (T1); reconcile: re-paste INSTALL from a checkout; narrowing: most of the register (T3) | no typed surface at all |

**Other harness-engineering facts a consumer CTO should know, found in passing.** Grok reads
`.claude/settings.json` hooks and much of `.claude/` in any repo (§8-C3): the hook scripts fail
closed off-harness, which is correct and tested. The `CLAUDE_CODE_SUBAGENT_MODEL` env var
collapses the whole roster onto one tier silently (`cc-env-override-outranks-frontmatter`) — the
playbook names it, the auditor's settings check does not look for it. overlay-mono's 66 skills
overlap ~12 marketing routed docs; the reconcile correctly flagged and did not remove them (M5 vs
"not ours is not a conflict") — the owner's call is still open.

---

## 3. The multi-harness architecture against what exists

| architecture claim (ratified 2026-08-20, rev 8) | state at HEAD |
|---|---|
| "distribution collapses to a URL" | no URL; local checkout only (T2) |
| "re-running the URL is the audit" | the URL path reconciles; the typed audit does not (T1) |
| goals layer + per-harness playbooks | GOALS.md (13 goals, cited, guarded) + CC and Codex playbooks exist and are cold-read tested by task 74; Grok playbook absent, user-gated |
| "capabilities are ground truth, probe findings are the constraint cache" | the strongest part of the repo: 38 `cc-*` rows, 2 `codex-*`, 2 `grok-*`; Codex/Grok facts mostly cited by raw probe id (TODO-mint queue) |
| alignment node in the knowledge graph, two status axes, `realised:` tag | built, guarded, exercised once; detects consumer edits, not upstream movement (T6) |
| reference implementations copied where the point matches | CC: 46 files, byte-for-byte, stamped; Codex: none (T5) |
| consumers pin by SHA, tag is the label | no tags; pin is to an unpushed branch (T2) |
| C8 "reconcile is pull, not push; a repo whose owner never re-runs it keeps stale methodology forever" | accurate, and already true of the first consumer after 48 hours |
| C11 dogfood: this repo is its own first consumer | true and load-bearing — `check-inlined-copies.sh` is the one place "copy ≠ reference" is ever checked, and it checks this repo only |
| C14 derived-prose coverage is judgement | accepted; on Codex it is the *entire* install (T5) |

The architecture is coherent and honest about its gaps; the gaps are concentrated in exactly the
steps a consumer performs (reach, re-audit, notice staleness) rather than the steps the maintainer
performs (probe, author, guard). That is the pattern to break.

---

## 4. Costs, stated without softening

- **Footprint:** ~650 KB / 4,000 lines of prose into the consumer's tree, reviewed as a diff at
  install and again at every reconcile; 19 bare-named agents appear in the consumer's roster beside
  their own (overlay-mono's `argent-environment-inspector` survived by luck of no collision).
- **Tokens:** the first reconcile reads the whole project by design (C10); every session pays
  ~50 KB of brief across six hook chunks; the auditor fans out one assessor per dimension at the
  deep tier. For an organisation, multiply by repos.
- **Attention:** the human performs the trust act per harness per machine, reviews the staged diff,
  answers Q1, and — today — finds and re-pastes INSTALL.md from a checkout whenever they suspect
  drift, which nothing tells them to suspect.
- **Codex:** a derivation of 19 roles + hook + orientation with no reference and no grade, repeated
  per reconcile, behind an unprobed gate pair.
- **Fragility upstream:** one unpushed branch, zero tags, 429 commits in three days, a register
  that changed most of its rows in two. A consumer who pinned on the 21st is already two rulings,
  one foundation and one guard triage behind, and cannot tell which of those matters to them.
- **What the consumer gets for it** (so the cost is not read as a recommendation against): the
  brief does reach only the main agent (measured, probe 21), the roster does load from the repo
  alone (probe 22), the opinions are in one editable register instead of N `CLAUDE.md`s, and the
  reconcile it ran against a real project deleted nothing and superseded with pointers. Those are
  the claims the README makes and they are the ones that held.

---

## 5. Delegation-ready tasks (dependencies and rungs)

| id | task | rung | depends | deliverable · NOT · exit |
|---|---|---|---|---|
| A1 | Push the branch; seed `opinionate` when the owner creates it; cut the first tag; fix the overlay-mono node's `upstream.url/ref/tag` in a note (not in the owner's worktree) | environment-manager, **owner-gated** (publishing) | — | remote branch + tag · NOT renames · exit: `git branch -r` shows it; `upstream.tag` ≠ `none` is possible |
| A2 | Unify the audits: `auditor` reads the alignment node, resolves upstream, runs INSTALL §6–§9 as its reconcile half; `commands/audit.md` + brief §opinionate-audit gain the pointer; degrade-and-say-so when no upstream is reachable | senior-engineer (def/brief edit is judgement-heavy) + code-reviewer | A1 for the URL form; none for the checkout form | edited def/command/brief, re-inlined, `check-hooks.sh` green · NOT INSTALL.md restructure · exit: a fresh session in this repo types `/opinionate:audit` and the auditor reports pinned vs current SHA |
| A3 | Opinion changelog convention: `CHANGELOG-opinions.md` per tag (statement-changed rows vs provenance/homes moves); INSTALL §7 rule 5 narrows to it first; `cut-a-release.md` step added | high-level-worker + code-reviewer | A1 | convention doc + first entry covering `0a8a673..HEAD` · NOT a guard · exit: the overlay-mono re-reconcile can cite it |
| A4 | Inline-map split by reader; G2's cell corrected to "consumer carries the register for the auditor's read"; `managing-promode-retirement.md` and `main-agent-delivery.md` leave the consumer set | mid-level-engineer (TDD on `test-inline-methodology-merge.sh`) + code-reviewer | — | map + tests + GOALS.md cell · NOT doc rewrites · exit: a fresh inline of this repo drops exactly those files; manifest regenerated |
| A5 | Consumer-side staleness and currency as reportable facts: `check-alignment-node.sh` gains a `--compare-upstream METHODOLOGY_DIR` report line (`stale` per copied artifact, never a failure) and a version-vs-binary line; the playbook's "What the alignment node must record" names both | mid-level-engineer (TDD) + code-reviewer | — | script + test red-first on a stale fixture · NOT any opinion check (F11) · exit: pointed at the overlay-mono worktree from HEAD it reports 21 stale artifacts (measured today, banner lines excluded) and 2.1.237 ≠ 2.1.240 |
| A6 | T-5a: the Codex two-gate composition probe (project-scoped `hooks.json` behind project trust; ordering/deadlock as the question) + G10 asynchrony probe | senior-engineer, **owner-gated** (spends OpenAI money) | — | findings rows, register slugs minted by ratification · exit: G9's composition caveat and G10's `unbound` either move or are confirmed |
| A7 | Codex reference implementation: `methodology/codex/` — generator script from defs → role TOMLs (rewriting the harness-bound sentences, not transcribing), hook handler, `AGENTS.md` line; model-id rungs proposed as model-register rows for ratification; graded on the `cx` record; Codex playbook blocks gain a `Reference` that is a Codex one | senior-engineer + code-reviewer; CTO ratifies the rung mapping | A6 | tree + generator + RB homes updated · NOT consumer install · exit: this repo's own node gains a `codex` target with `realised: copied` rows and an externally verified G1 |
| A8 | Re-probe CC at 2.1.240 (`runbooks/re-probe-the-harness.md`), rows move or are confirmed | fast-worker (runs the suite) then high-level-worker (register rows) | — | record + row updates · exit: no `cc-*` row claims a version it was not run on |
| A9 | Verifier pass: a fresh unprimed `verifier` replays the *typed* audit in this repo and in the overlay-mono worktree (read-only) after A2/A5 | verifier | A2, A5 | PASS/FAIL + evidence · NOT fixes |

Parallel: A1, A4, A5, A6, A8 are independent. A2 → A9. A6 → A7. A3 after A1's tag. Checkpoint: CR
after A2 (the seam every consumer uses), VER at A9.

---

## 6. Not verified / assumptions

- No live Claude Code session was opened against the overlay-mono worktree (the trust gate is the
  owner's); every "works by copy" above is a static claim plus task 74's and the verifier's dry
  runs — the same ceiling task 74 reported.
- No Codex session was driven; the Codex findings are the playbook's and the record's, read, not
  re-measured; "deadlock" is the playbook's own named risk, not something I reproduced.
- The "~100 rows changed" figure is a diff over the register's table rows between `0a8a673` and
  HEAD (252 distinct first-column values touched, which over-counts preamble lines); the order of
  magnitude is what matters and I did not hand-classify which changed in meaning — that is A3's
  first entry.
- `check-alignment-node.sh` was run from HEAD while task 94 has `check-goal-citations.sh` dirty in
  `scripts/`; the node checker itself was clean at the time of the run.
- I assumed `claude` 2.1.240 on this machine is the version the consumer would run; the register's
  2.1.237 stamps are read from the rows, not re-probed.
- I assumed the owner's intent for Codex is "this team targets it", per the brief; if Codex is only
  ever the peer engineer (README's optional section), T5/A6/A7 fall in priority, not in substance.
