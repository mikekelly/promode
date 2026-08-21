# Task 71 — T-3b: alignment-node `realised: copied|derived` + retire `install: blocked-provisional`

## Brief
- **Orient** — rev 8 §0 tweakable 3 + §3 (`docs/design/2026-08-20-multiharness-architecture.md`), the decision node `docs/decisions/2026-08-21-reference-implementations-not-compiled-defaults.md` (C13: derived realisations have no upstream record), the node spec `docs/opinionate/alignment-node.md`, this repo's instance `docs/opinionate/ALIGNMENT.md`, `scripts/check-alignment-node.sh` + `test-check-alignment-node.sh` (task 67, reviewer-approved form), `scripts/inline-map.sh`.
- **Specify** — TDD: (1) every `artifacts:` manifest entry carries `realised: copied|derived`; `copied` entries are hash-compared as today; `derived` entries are **never** hash-compared against upstream (no upstream bytes exist) — the guard records them and the reconcile re-judges them against the register delta; red fixtures for a missing tag, an unknown value, and a `derived` entry that would otherwise read as drifted. (2) `install: blocked-provisional` removed from the install-state vocabulary (nothing blocks on a reference's grade under ruling 4); the guard rejects it; this repo's G13 row re-stated to the state that is true (the author decides from the row's facts and says why). (3) Spec + instance + `--write-manifest` updated (the writer emits `realised: copied` for everything `inline-map.sh` maps — this repo copies by construction). Acceptance: guard + test green, `check-hooks.sh` green, spec says why each field exists (M3).
- **Why** — without the tag every derived artifact reads as `drifted` on the next reconcile and gets clobbered by a copy — the exact failure the ruling's "never mandated" exists to prevent.
- **Verified vs assumed** — *Verified:* rev 8 ratified 2026-08-21 (task 69). *Assumed:* no consumer node exists yet, so the vocabulary change has no migration — state it in the spec anyway (P16).
- **Not / exit** — after task 67 is closed (shared files); pathspec commits; no `.claude/` edits; kill background processes before reporting; Outcome recorded.

## State (Active-State Index)
- **Unresolved errors** — none
- **Open constraints** — after 67 closes
- **Established facts** — see rev 8 §0.3
- **Pending goals / next step** — blocked on 67

## Outcome

**Done.** Two commits:

1. `5fcca92` — `realised: copied|derived` tag + `blocked-provisional` retirement.
   - `scripts/check-alignment-node.sh`: every `artifacts:` row now requires `realised:
     copied|derived`; a missing tag and an out-of-vocabulary value both fail the build; `derived`
     rows skip the hash-vs-manifest comparison entirely (never read as drift — no upstream bytes
     to compare against, C13), `copied` rows keep the existing hash-drift check. `INSTALL_VOCAB`
     drops `blocked-provisional`; the note-required case narrows to `blocked-user-step` only.
     `--write-manifest` emits `realised: copied` for every path `inline-map.sh` maps (this repo
     copies by construction).
   - `scripts/test-check-alignment-node.sh`: baseline fixture's two artifact rows gained `realised:
     copied` (required everywhere now); added fixtures for (a) an artifact entry with no `realised:`
     tag, (b) one with an out-of-vocabulary value, (c) a `derived` entry whose on-disk bytes were
     deliberately mutated to disagree with the manifest hash — asserted to **pass**, the fixture the
     whole tag exists for; and (d) `install: blocked-provisional` — asserted **rejected** as a
     retired token. Confirmed red for the right reason before implementing (old 2-field regex
     rejected the 3-field shape with a generic mismatch message); green after.
   - `docs/opinionate/alignment-node.md`: spec gained the `realised:` field in the fence example, a
     new subsection explaining why the field exists and what it does (copied vs. derived drift
     rules, why untagged-derived reads as false-positive drift, why `--write-manifest` always emits
     `copied`, why the rejected log-only alternative fails), the vocabulary table lost
     `blocked-provisional`, and a note recording its retirement + the P16 no-migration-needed fact
     (no consumer node has ever carried the token).
   - `docs/opinionate/ALIGNMENT.md`: manifest regenerated (`--write-manifest`, 46 entries, all
     `realised: copied`). **G13** (`outside-in-verification-surface`) re-stated from
     `blocked-provisional` to `installed-unverified` — the verifier def's route to the harness's
     built-in `/verify` skill is installed in this tree and simply unexercised, exactly the same
     shape as G8/G10/G11/G12's rows; it was never a carrier-form question the provisional binding
     blocked, that coupling is what ruling 4 removes. Honesty note 3 and the `installed-unverified`
     summary paragraph rewritten to state the landed retirement rather than defer it; a new log
     entry records the change (not a new measurement — no carrier was exercised as part of it).
   - `INSTALL.md` and `goals/GOALS.md`: both forward pointers ("retiring the token is task 71's")
     rewritten to state the retirement as landed.

2. `5a8df3b` — relabelled `inline-methodology.sh`'s unstamped placeholder banner across all 46
   `methodology/` source files, `(methodology/ template — …)` → `(methodology/ reference
   implementation — …)`, per rev 8 §1's relabelling and the §6.6 inventory row deferred to this
   task. **Verified, not assumed, against the architecture doc's prediction**: that row expected
   this edit to "rewrite 46 banner lines + the manifest". Ran `./scripts/inline-methodology.sh`
   afterward — 0 files re-stamped (46 already current) — and `--write-manifest` — no diff. This is
   correct, not a miss: the placeholder text lives entirely inside the line
   `INLINE_BANNER_RE` matches, which the writer's unchanged-body "kept" check excludes from
   comparison before deciding whether to re-stamp, and the stamping `sub()` drops that trailing
   parenthetical for every already-stamped copy regardless of wording — confirmed no `.claude/`
   copy has ever carried the phrase. The fix is real (what a human reads in an un-inlined
   `methodology/` file, and what a fresh, never-before-stamped consumer install would show) but
   was never live in a stamped `.claude/` banner, so nothing downstream needed to move.

**Verification:** `./scripts/check-alignment-node.sh` and `./scripts/test-check-alignment-node.sh`
green (82 claims / 46 artifacts checked; all fixtures pass including the three new realised-tag
cases and the retired-token case). `./scripts/check-hooks.sh` green before both commits (it runs
`test-check-alignment-node.sh` as part of the invariant suite). No background processes were
started this session, so none needed killing. Commits are pathspec-scoped (no `git add -A`); no
`.claude/` file was hand-edited (the one `.claude/`-affecting step, `inline-methodology.sh`, ran
normally and wrote nothing, as recorded above).

**Not verified / assumptions:** I did not independently re-verify rev 8's ratification date or the
G9/G12 carrier facts already recorded in `ALIGNMENT.md` — took them as given per the doc's own
citations. The claim that "no consumer node has ever carried `blocked-provisional`" (P16, spec) is
asserted on the same basis the task brief gave it (no consumer exists yet), not independently
re-derived. I discovered mid-task that this worktree is shared with other concurrent sessions
(commits from tasks 70/72/73 landed interleaved with mine); my two commits were unaffected and the
guard stayed green throughout, but flagging it since the task brief's "task 70 is running read-only
in this tree" framing undersold that other write activity was happening concurrently.
