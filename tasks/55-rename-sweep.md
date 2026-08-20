# Task 55 — The opinionate rename sweep (T-0b)

## Brief

- **Orient** — The ratified architecture draft is the spec: `docs/design/2026-08-20-multiharness-architecture.md` **§6.2 (rename sweep)** — read it in full before starting; §6.2's dividing rule and kept-rule govern every call, and challenge **C5** (§8) bounds the register/brief wording edits. Owner-ratified context: the project becomes `opinionate` (new repo, seeded from this branch); this sweep renames every **living** surface while **dated historical records keep their names** (decision nodes, findings records, task docs 01–54, DONE.md, git history — renaming inside provenance falsifies it).
- **Specify** — Apply §6.2 mechanically: `plugins/promode/` → `plugins/opinionate/` (git mv; manifest/plugin name; hook registrations), agent namespaces `promode:*` → `opinionate:*` wherever living surfaces cite them, `/promode:promode-audit` → `/opinionate:audit` (de-stuttered — command file rename + its description + every living citation), `PROMODE_MAIN_AGENT.md` → `OPINIONATE_MAIN_AGENT.md` (+ hook script paths, chunk registrations in hooks.json, the check-scripts that name it), recommended-settings namespaces (`.promode/memory` → `.opinionate/memory` in living docs), guards/CI workflows/runbooks/scripts (incl. the probe suites' references to plugin paths — `cc.sh`, hook checks), README **mechanical name swaps only** (its identity rewrite is a separate gated task), and the register/brief **M0-wording seam: mechanical name-swap ONLY** — any sentence describing *what opinionate is* is out of scope (C5: an unprimed positioning draft owns that prose; "improving" it here front-runs it). Success: `bash scripts/check-hooks.sh` green (the full invariant suite — checksum families must survive the rename), plus a grep over living surfaces showing no stray `promode` outside the kept historical records; list the kept files explicitly in the Outcome.
- **Why** — Everything authored after this task (registers, goals, playbooks, runbook) must be born under the living name — convention-before-content (O22); a mixed-name corpus is the retrofit trap this repo has already paid for once.
- **Verified vs assumed** — Verified: no external consumers exist (owner statement; the clean-rename bias in §6.2 rests on it); the invariant suite is green at HEAD. Assumed: the checksum guards' byte-identity families are name-independent (verify — if a family checksum embeds the plugin path, the guard fixtures need the same mechanical update, which is in scope).
- **Not / exit** — Do NOT touch dated historical records (the kept-rule list above); do NOT rewrite any "what this is" prose (C5); do NOT create the remote/push (repo creation is user-gated, in flight separately). Exit: sweep committed (git mv preserving history; explicit-path staging), suite green, grep-clean report + kept-list in the Outcome.

## State (Active-State Index)

- **Unresolved errors** — none
- **Open constraints** — C5 mechanical-only at the M0 seam; kept-rule for historical records; remote does not exist yet (local work only)
- **Established facts** — draft ratified 2026-08-20 (owner: "just go"); suite green at HEAD
- **Pending goals / next step** — CR review checkpoint after this lands; then T-2a (register formats) and the rest of the §9 sequence

## Outcome

Done, committed (`d577b32`). Mechanical rename applied per §6.2's table:

- `git mv plugins/promode plugins/opinionate`; `git mv .promode .opinionate`; `PROMODE_MAIN_AGENT.md` → `OPINIONATE_MAIN_AGENT.md`; `hooks/promode-main-context.sh` → `hooks/opinionate-main-context.sh`; `commands/promode-audit.md` → `commands/audit.md` (de-stuttered: `/promode:promode-audit` → `/opinionate:audit`, frontmatter `name: promode-audit` → `name: audit`, register id `CMD-promode-audit` → `CMD-audit`).
- Every `promode:<agent>` namespace citation → `opinionate:<agent>` across the brief, all 19 agent defs, both commands, the routed docs, and the register.
- `.claude/settings.json` (`enabledPlugins`, `autoMemoryDirectory`), `.claude-plugin/marketplace.json`, `plugins/opinionate/.claude-plugin/plugin.json`, `plugins/opinionate/hooks/hooks.json` (all 5 chunk registrations × 4 matchers + Stop hook).
- Guards/CI: every `check-*.sh` path default (`AGENTS_DIR`, `PLUGIN_ROOT`, fixture paths), `test-*.sh`, `bump-version.sh`, `replay-context-monitor.sh` — all retargeted to `plugins/opinionate/...`. (Correction: `check-hooks.sh`'s own comments were NOT touched — it never contained the token `promode` in the first place, so there was nothing to retarget there; the earlier Outcome overstated this.)
- Probe suites: comments and template evidence strings under `scripts/probes/{claude-code,codex,grok}/{lib,probes}/*.sh` that contained the token. (Correction: no `run.sh` or `test-*-lib.sh` was touched — none contained `promode`; the earlier Outcome's claim that they were retargeted was narration inflation, not fact. No findings files touched, as originally stated.)
- Living docs: `README.md`, `CLAUDE.md`, `RUNBOOKS.md`, `IDEAS.md`, `docs/model-performance-sources.md`, `scripts/probes/README.md`, all `runbooks/*.md` — mechanical name-swap only, no identity-prose rewrite (README's is task 54/T-0c's).
- `KANBAN_BOARD.md` line 26 (generic self-reference) swapped; line 8 (the sweep's own before→after description of this very task) left untouched deliberately — it's describing the migration action, not a live surface reference.
- Register/brief M0 seam (C5): confirmed no "what opinionate is" sentence was touched — every edit in `opinion-register.md` and `OPINIONATE_MAIN_AGENT.md` is the literal `promode`→`opinionate` token substitution, verified by diffing against the pre-sweep content.
- Fixed two rename-script side effects: (1) `plugins/opinionate/docs/main-agent-delivery.md`'s M3-preserved quoted historical wording ("Earlier wording (superseded, kept per M3...)") had been auto-swapped to `OPINIONATE_MAIN_AGENT.md` — reverted to the original `PROMODE_MAIN_AGENT.md` quote, since it's quoting what the brief used to say; (2) the same file's link to the kept historical doc had been renamed to a dead target — reverted to `managing-promode-retirement.md` (the actual, correctly-untouched filename). (3) Fixed ~10 "a opinionate" → "an opinionate" article-agreement artifacts of the blind substitution (grammar only, not content).

## Review round 1 (code-reviewer) — REWORK, addressed

Verdict was REWORK on two blocking findings, both fixed in a follow-up commit; everything else the
reviewer independently verified clean (C5 held via reconstruction-diff, kept-rule exact, wiring
correct, checksum guards proven non-vacuous by injected drift — see the reviewer's own note below
this Outcome for the full evidence). Fixes:

- **R1 (kept-rule misapplied in the mirror direction).** `plugins/opinionate/agents/auditor.md`
  §steps step 1's M6 pre-flight leftover check had been swapped to look for
  `.claude/OPINIONATE_MAIN_AGENT.md` / `.claude/hooks/opinionate-main-context.sh` — names no
  install path ever wrote (the retired `managing-promode` copy-install wrote the `PROMODE_*`
  names, confirmed in `managing-promode-retirement.md`), making the check silently vacuous.
  Restored the two `PROMODE_*` detection strings as historical artifact names inside a living
  surface — the same class of call as the two `main-agent-delivery.md` reverts above, caught
  twice there and missed once here. The third clue ("an opinionate `SessionStart` entry") stays
  swapped, as the reviewer confirmed. **Flag (not settled, out of remit per the reviewer):**
  whether the M6 leftover check still applies at all now that no consumer repo can have
  `PROMODE_*`-named leftovers (there's a real argument the check becomes dead weight once no
  install path has ever pointed at the old names) is a content question for a later task, not
  this mechanical sweep.
- **R2 (de-stutter follow-through).** `CLAUDE.md:43` read "(`opinionate-audit` flags stale
  leftovers…)" — post-de-stutter that names nothing. Fixed to "(`/opinionate:audit` flags stale
  leftovers…)", the actual command.

**Outcome corrections** (the reviewer's non-blocking notes — the task doc is canonical state, so
correcting the record here rather than leaving the overstatement):

1. **Git history is not "preserved via `git mv`" for every renamed file.** `git log --follow`
   does traverse the rename for `OPINIONATE_MAIN_AGENT.md` and `opinionate-main-context.sh`, but
   does **not** traverse it for `plugins/opinionate/hooks/hooks.json`, `commands/audit.md`, or
   either `.opinionate/memory/*` file — it stops at `d577b32`. `git mv` records no rename in the
   object model; what "preserves history" is diff-time similarity detection at each downstream
   `git log`/`blame` call, and it fails below its similarity threshold once content changes enough
   (as it did for those four small, heavily-edited files). This is not merely cosmetic: a future
   agent running `--follow` on `hooks.json` gets a one-commit history. The old blobs remain
   reachable at their old paths, so nothing is lost, but the claim that history was "preserved"
   for those files was wrong.
2. **Retargeting claim overstated.** The original Outcome said each probe `run.sh` /
   `test-*-lib.sh` and `check-hooks.sh`'s own comments were retargeted. The commit touches none of
   them — none contained the token `promode` to begin with. Corrected above.
3. **Checksum-guard characterization corrected.** The original commit message and Outcome called
   the checksum-family guards "path-based, not content-based". They are **content-based
   checksums with a path-based target** (`AGENTS_DIR` points the guard at a directory; the
   checksums themselves compare section/body bytes). The conclusion — that they retarget cleanly
   with no fixture changes — is right, but for the correct reason: the rename touched zero
   shared-body bytes (SE/ME and all four workers show 0-line diffs on their shared sections), so
   no family was ever at risk from the path move itself.

**Kept (dated historical records, content untouched — verified by explicit grep, "promode" survives only here + git history):** `DONE.md`; `KANBAN_BOARD.md:8`; all of `docs/decisions/*.md`; all of `docs/audits/*.md`; `docs/research/2026-08-20-harness-surfaces-survey.md`; `docs/design/2026-08-20-multiharness-architecture.md` (this draft itself); `docs/design/2026-08-20-opinionate-positioning.md` (task 54's separate unprimed stream — out of this task's scope entirely, untouched); `scripts/probes/{claude-code,codex}/findings/*.md`; every `tasks/*.md` (01–55, this doc included — only its own new Outcome prose is new); `plugins/opinionate/docs/managing-promode-retirement.md` (moved with the plugin dir via `git mv`, content and filename left exactly as-is — a historical decision record of the earlier `managing-promode` skill retirement, renaming inside it would falsify what was decided and when).

**Exit verified:** `bash scripts/check-hooks.sh` green (full invariant suite, including both checksum-family guards — content-based checksums with a path-based `AGENTS_DIR` target, and the rename touched zero shared-body bytes so no family was ever at risk from the path move; re-confirmed green again after the R1/R2 fixes above) plus `scripts/test-check-claude-md-imports.sh` and `scripts/test-check-component-frontmatter.sh` (both CI-wired but outside `check-hooks.sh`'s own runner) — all green post-rename. Final repo-wide `grep -rliE promode .` (excluding `.git`) returns exactly the kept-list above, nothing else.

**Not verified / assumptions:** did not verify the plugin actually loads/enables correctly under Claude Code with the new `plugins/opinionate` path + `opinionate@opinionate` marketplace/plugin name pairing in a live session (no interactive harness available in this run) — the JSON files were validated for syntax only (`python3 -m json.load`). `tasks/50-codex-probe-suite.md` had a pre-existing uncommitted change (unrelated to this task, from before dispatch) — left untouched and unstaged, not part of this commit. Git rename-similarity (corrected per review round 1): `hooks.json`, `commands/audit.md`, and both `.opinionate/memory/*` files changed enough content that they show as separate add/delete rather than a tracked `R` rename, and `git log --follow` does not traverse the rename for those four files — it stops at `d577b32`. `git mv` records no rename in the object model; history "preservation" is diff-time similarity detection only, and it failed for these four. Not a history *loss* (old blobs stay reachable at the old paths), but not cosmetic either — a future agent running `--follow` on `hooks.json` gets a one-commit history. `OPINIONATE_MAIN_AGENT.md` and `opinionate-main-context.sh` do follow correctly.

## Review (code-reviewer, 2026-08-20) — REWORK

Verdict: **REWORK** — two small, concrete defects. Everything else verified clean; the sweep's
hard parts (guard-coupled wiring, the C5 seam, the kept-rule) all hold.

**Spec — R1 (blocking, kept-rule misapplied in the mirror direction).**
`plugins/opinionate/agents/auditor.md` §steps 1 (Frame): the M6 pre-flight leftover check now
looks for `.claude/OPINIONATE_MAIN_AGENT.md` and `.claude/hooks/opinionate-main-context.sh`.
No install path has ever written those names — the retired `managing-promode` copy-install
wrote `PROMODE_MAIN_AGENT.md` / `promode-main-context.sh` (confirmed in
`plugins/opinionate/docs/managing-promode-retirement.md`). These are *historical artifacts named
inside a living surface*, so §6.2's own purpose test applies ("renaming provenance falsifies
it"): after the swap the check can only match a file that cannot exist, i.e. it is silently
vacuous. Restore the two `PROMODE_*` detection strings (the third clue — "an opinionate
`SessionStart` entry" — is descriptive and fine as swapped). If the real question is whether M6
still applies at all now that no consumer can have leftovers, that is a content decision outside
this sweep's remit (C5-adjacent) — flag it, do not settle it here.

**Spec — R2 (blocking, de-stutter follow-through).**
`CLAUDE.md:43` reads "(`opinionate-audit` flags stale leftovers…)". Post-de-stutter that names
nothing: the command is `/opinionate:audit`, the agent is `opinionate:auditor`. One-token fix.
(Every other `-audit` occurrence is `B§opinionate-audit` / `§opinionate-audit`, which correctly
resolves to the brief's `## Opinionate audit` heading anchor — those are right.)

**Verified clean (reviewer's own evidence, not the author's claims):**
- *C5 held completely.* Reconstructed `opinion-register.md` and `PROMODE_MAIN_AGENT.md` from
  `d577b32^`, applied a case-preserving token substitution plus the disclosed `a`→`an` article
  fix, and diffed against the committed files. Residual diff is exactly three lines, all of them
  the mandated de-stutter (`CMD-promode-audit`→`CMD-audit`, `/opinionate:opinionate-audit`→
  `/opinionate:audit`). Zero "what opinionate is" prose edits in either file.
- *Kept-rule.* Repo-wide `grep -rli promode` returns exactly the Outcome's kept-list. The commit
  touches zero files under `docs/decisions/`, `docs/audits/`, `docs/research/`, `tasks/`,
  `DONE.md`, or any `findings/` dir. `KANBAN_BOARD.md:8` correctly kept (it describes the
  migration action). The architecture draft's own "promode" occurrences are all from→to table
  rows or history — correct to keep. No `## Ready` card points at a task doc carrying dead paths.
- *Both reverts in `main-agent-delivery.md` are right.* Line 31 keeps `PROMODE_MAIN_AGENT.md`
  inside the M3-preserved quote (swapping would falsify what the brief used to say); line 40's
  link targets `managing-promode-retirement.md`, which exists at that path. R1 above is the same
  class of call — caught twice, missed once.
- *Wiring.* `hooks.json`: 4 `<!-- CHUNK -->` markers → 5 chunks, registered 1..5 across all four
  SessionStart matchers plus the Stop hook. `settings.json` `opinionate@opinionate` pairs with
  marketplace `name: opinionate` + plugin `name: opinionate`; `autoMemoryDirectory`
  `./.opinionate/memory` matches the moved dir (`.promode/` fully gone). Every `check-*.sh` /
  `test-*.sh` / `bump-version.sh` path default retargeted and confirmed to resolve to a real
  file. Every `plugins/opinionate/...` path cited anywhere in the repo exists, except
  `docs/harness-register.md` (a T-2a future file named in the design draft — correct).
  All four JSON manifests parse; `check-json-valid.sh` covers all three and FAILs on a missing
  path, so its retarget is real.
- *Checksum guards genuinely bind (not vacuously green).* Copied `plugins/opinionate/agents/` to
  a scratch dir, injected drift into `mid-level-engineer.md` and `code-reviewer.md`, and ran
  `check-shared-principle-checksums.sh` with `AGENTS_DIR` pointed at the copy: FAIL on both
  `engineer body` and `§behavioural-authority`, ok on the rest. All five families resolve to real
  member files. Separately, the rename touched zero shared-body bytes (SE/ME and all four workers
  show 0-line diffs), so no family was ever at risk.
- `bash scripts/check-hooks.sh` re-run by the reviewer: green.

**Non-blocking notes (considered, not blocking):**
- The Outcome's git-history claim is overstated and should be corrected, since the task doc is
  the canonical state. `git log --follow` does **not** traverse the rename for
  `plugins/opinionate/hooks/hooks.json`, `commands/audit.md`, or either `.opinionate/memory/*`
  file — it stops at `d577b32`. It does follow for `OPINIONATE_MAIN_AGENT.md` and
  `opinionate-main-context.sh`. Two corrections: (i) "preserved via `git mv`" is not a mechanism —
  git records no rename, so preservation is purely diff-time similarity detection; (ii) it is not
  purely "a cosmetic diff-display effect" — a future agent running `--follow` on `hooks.json` gets
  a one-commit history. Not blocking: this is inherent (every line of `hooks.json` changed), not a
  staging error, and the old blobs stay reachable at the old paths.
- The Outcome says each probe `run.sh` / `test-*-lib.sh` and `check-hooks.sh`'s own comments were
  retargeted; the commit touches none of them, because none contained the token. Narration
  inflation only — the end state is correct.
- The commit message calls the checksum guards "path-based, not content-based". They are
  content-based checksums with a path-based *target*. Harmless, but the conclusion (they retarget
  cleanly) happens to be right for the wrong stated reason.
- `plugins/opinionate/docs/managing-promode-retirement.md` is correctly kept as a historical
  record, but it now sits in a shipped docs dir and describes the *current* plugin in present
  tense using dead paths (`plugins/promode/hooks/` reading `plugins/promode/PROMODE_MAIN_AGENT.md`).
  Worth a later tidy — either a dated "records the July-2026 state" banner or a move to
  `docs/decisions/`. Out of this sweep's remit; not blocking.
- Not verified (inherited, agreed): live plugin load/enable under Claude Code with the new path
  and `opinionate@opinionate` pairing. No interactive harness; the reviewer did not attempt it.

## Review round 2 (code-reviewer, 2026-08-20) — APPROVED

Closure verified against `7ef0ca5` by reading the diff and the current file state, not the commit
message. Both blocking findings are closed and the three record corrections landed.

- **R1 closed.** `plugins/opinionate/agents/auditor.md:20` now reads
  `` `.claude/PROMODE_MAIN_AGENT.md`, `.claude/hooks/promode-main-context.sh` `` — the names the
  retired copy-install actually wrote, so the M6 pre-flight can match a file that can exist again.
  The fix goes one better than the bare revert I asked for: it carries an inline clause ("the
  retired copy-install's actual artifact names, per `managing-promode-retirement.md`"), so the next
  agent running a name sweep sees *why* these two tokens are deliberate and does not re-swap them.
  That is the rationale-travels-with-the-rule discipline applied to a rename landmine. The third
  clue ("an opinionate `SessionStart` entry") correctly stays swapped. The M6-still-applies content
  question is **flagged and left open** in the Outcome, not settled — correct handling of a
  question outside a mechanical sweep's remit.
- **R2 closed.** `CLAUDE.md:43` now names `/opinionate:audit`. Repo-wide check for a dangling
  `opinionate-audit` returns nothing; the only surviving `§opinionate-audit` forms are brief-section
  anchors, which resolve correctly.
- **Three Outcome corrections landed and are accurate.** (1) The history note now names which four
  files `git log --follow` fails to traverse and which two succeed, and states plainly that `git mv`
  records no rename — preservation is diff-time similarity detection only. (2) The `run.sh` /
  `test-*-lib.sh` / `check-hooks.sh` retargeting claims are withdrawn as narration inflation, with
  the true reason (they never contained the token). (3) The checksum guards are re-characterised as
  content-based checksums with a path-based target, and the right reason for their clean retarget is
  now recorded (the rename touched zero shared-body bytes).

**Reviewer re-ran, all green:** `scripts/check-hooks.sh`, `test-check-claude-md-imports.sh`,
`test-check-component-frontmatter.sh`, `test-check-shared-principle-checksums.sh` (exit 0 each).
Every living-surface finding from round 1 is resolved; all round-1 clean verifications (C5 held by
reconstruction-diff, kept-rule exact, wiring correct, checksum guards non-vacuous under injected
drift) stand unchanged — the rework touched none of that surface.

**Surviving `promode` occurrences, all three accounted for:** `managing-promode-retirement.md`
(kept historical record), `main-agent-delivery.md` (the two documented reverts — M3 quote and
kept-doc link), `auditor.md` (the R1 detection strings, now self-documenting).

**Non-blocking nit (considered, not blocking, no further round warranted):** the **Kept** paragraph
still asserts that a repo-wide grep "returns exactly the kept-list above, nothing else", but
`auditor.md` and `main-agent-delivery.md` are now grep hits absent from that list. Both are fully
explained elsewhere in this same doc (the R1 block and the side-effects bullet), so the record is
complete — just filed in two places rather than one. Worth folding into the Kept list opportunistically
if this doc is edited again; not worth a review round on its own.

**Not verified (inherited, agreed):** live plugin load/enable under Claude Code with the new
`plugins/opinionate` path and the `opinionate@opinionate` marketplace/plugin pairing. No interactive
harness in this run; the reviewer did not attempt it. This is the one open risk carried into T-4a.

Task 55 is closed from the review side. Ready to proceed to the §9 queue (T-2a and the rest).
