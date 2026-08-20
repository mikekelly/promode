# Task 51 — Grok Build probe suite

## Brief

- **Orient** — Follows the probe-suite convention minted by task 49. Evidence base: [docs/research/2026-08-20-harness-surfaces-survey.md](../docs/research/2026-08-20-harness-surfaces-survey.md) §2 — docs-derived, unverified on a binary, and read from `main` while the installed binary re-versioned from 0.2.106 to **grok 1.0.5**: doc/binary skew is expected and every mismatch is a finding, not an annoyance. Useful native tooling: `grok inspect` (lists loaded instruction files + token counts). Headless: verify the non-interactive invocation (`--agents <JSON>` is documented for inline defs) as a first step.
- **Specify** — A `scripts/probes/grok/` suite + dated findings record answering, at minimum: (1) do orientation files (AGENTS.md/CLAUDE.md/project rules) reach a spawned subagent session? (2) can a **primary-session agent definition** (`.grok/agents/*.md`, or `GROK_AGENT`) carry the orchestration system prompt — the candidate binding for main-agent-only brief delivery, given `SessionStart` stdout is documented-ignored; confirm the stdout-ignored fact while at it; (3) the `.grok/agents/*.md` frontmatter schema in practice (docs have no dedicated page — establish the working field set empirically); (4) **Claude-compat bleed**: in a scratch project shaped like a Claude Code promode install (`CLAUDE.md`, `.claude/rules/`, `.claude/agents/`, `.claude/skills/`), exactly which pieces does Grok pick up (use `grok inspect`), incl. whether `~/.claude/hooks.json` compat actually fires; (5) model/effort resolution across spawn override → role → persona → parent, and whether personas' `<system-reminder>` injection works as documented; (6) `web_fetch` URL-entry: can a pasted GitHub raw URL be fetched and followed under default config; (7) project-hook trust-gating non-interactively (`--trust` / `trusted_folders.toml`). Success: findings record with per-probe verdicts + raw evidence, stamped grok version.
- **Why** — Grok inverts Claude Code/Codex on the injection question (isolation free, injection absent), so its playbook binding is genuinely different — probe 2 decides it. Probe 4 matters beyond the playbook: Grok's compat mode reads Claude-shaped files, so any repo carrying a Claude Code promode install is *already* partially loaded by Grok — the cross-harness-bleed constraint must be measured, not guessed.
- **Verified vs assumed** — Verified: survey §2 accurately quotes the `main`-branch docs (2026-08-19). Assumed until this task: that grok 1.0.5 matches those docs at all (major version jump since); that headless mode supports subagent spawning; that the auth tier permits the needed features.
- **Not / exit** — Do NOT run grok against this repo's real checkout until probe 4 establishes what it slurps — scratch dirs first, always; do NOT write the playbook; global `~/.grok` config untouched except additive `promode-probe-*`-namespaced files, removed after (residue recorded); minimal runs — real tokens on the user's xAI account. Escalate on auth/entitlement blocks. Exit: suite + findings record committed, Outcome recorded below.

## State (Active-State Index)

- **Unresolved errors** — the xAI account hits a free-tier usage limit after roughly a full suite pass and was still refusing 40+ min later, so the committed record carries nine account-refused rows and two probes (12, 13) have never completed. Probes report a refusal as `inconclusive` naming the account; the circuit breaker (added after that pass) now spares the rest of the run. **The re-run is user-gated** — it spends real money: `scripts/probes/grok/run.sh`, or `PROBES_FILTER='1[23]-*'` for the two never-passed probes.
- **Open constraints** — the suite must keep the shared `scripts/probes/lib/` untouched; every probe stays inside a scratch `GROK_HOME` **and** a scratch `HOME` (Grok scans `~/.claude`/`~/.cursor` by default, so the user's real Claude Code hooks load otherwise); `~/.grok` is read for `auth.json` only and never written.
- **Established facts** — grok 1.0.5 (`5115b46bc909`) `[RECORD]`; the per-session persisted context (`prompt_context.json` / `system_prompt.txt` / `chat_history.jsonl`, child sessions included) is the suite's primary evidence channel `[RECORD]`; a **primary-session agent definition is a main-agent-only carrier** `[DEV-RUN]` while **orientation files broadcast to every subagent** `[DEV-RUN]`; agent-definition frontmatter parses camelCase and validates nothing `[DEV-RUN]`. The Outcome's binding rule governs these tags: nothing downstream binds on `[DEV-RUN]`/`[NO PASS]` until the re-run lands them in the record.
- **Pending goals / next step** — suite done; **the user-gated re-run (`scripts/probes/grok/run.sh` after the account allowance resets) must land probes 04/05 in the record before the playbook (a separate task) binds on them**; the playbook should also carry the `AGENT.md`-in-repo-root hazard from the Outcome.

## Outcome

**Delivered** — `scripts/probes/grok/` on the task-49 convention (shared `lib/` untouched; everything Grok-specific in `grok/lib/grok.sh`): `run.sh`, 13 driven probes, 3 `manual-only` entries, `test-grok-lib.sh` (offline guard's guard, wired into `scripts/check-hooks.sh`), a dated findings record `findings/2026-08-20-grok-1.0.5.md`, and its `-run-notes.md` companion carrying everything the runner cannot render (provenance, cost, residue, dev-run evidence, the shape-of-the-probes rationale). Stamped binary: **grok 1.0.5 (5115b46bc909)**, docs baseline = survey §2 (read at 0.2.106-era `main`).

**READ THE COMMITTED RECORD AS INCOMPLETE — the disclosure lives in `findings/2026-08-20-grok-1.0.5-run-notes.md`.** Three gaps, none of which the generated record can signal for itself: it carries **15 rows for 16 probes** (`13-claude-import-not-followed` was written after that pass, and the `Totals` line counts only the fifteen present); the pass is timestamped 14:07–14:09 and therefore **predates probe 13, both abort-guard commits, and probe 10's second-scaffold fix**; and **nine of its rows are `inconclusive — refused by the ACCOUNT`**, because the xAI free tier ran out partway through. That last part is the suite behaving correctly — an account refusal is never laundered into a harness fact — and the record was deliberately NOT hand-assembled from the individual dev runs, because a findings file must contain exactly what one pass observed. The dev-run evidence is preserved in the run notes instead, tagged as provisional.

**The evidence channel that made this suite possible** (and the constraint it imposes on anyone extending it): Grok persists *every* session — each subagent's own child session included — under `$GROK_HOME/sessions/<encoded-cwd>/<id>/` with `system_prompt.txt` (rendered prompt), `prompt_context.json` (the STRUCTURED inputs it was built from: `audience` primary|subagent, `prompt_body` = the agent definition's system prompt, `agents_md_files[]` = each orientation file with full content, `persona_summaries`) and `chat_history.jsonl`. That answers context questions **per field**, which is what separates "the child was given X" from "the parent told the child X". Model testimony is used only where nothing else can answer, and labelled.

**Answers to the brief's seven questions.** Each is tagged with **the evidence that exists today**, because most of it is not in the committed record: **[RECORD]** = a verdict in `findings/2026-08-20-grok-1.0.5.md`; **[DEV-RUN]** = a controlled single-probe run against grok 1.0.5 on 2026-08-20, rendered through the same runner, with its evidence summarised in `findings/2026-08-20-grok-1.0.5-run-notes.md` — provisional until a pass lands it in the record; **[NO PASS]** = the probe has never completed. Nothing downstream — the install playbook, an O13/O45-level register conclusion — may bind on a **[DEV-RUN]** or **[NO PASS]** line until the user-gated re-run turns it into **[RECORD]**.

1. **[DEV-RUN]** **Orientation files reach subagents — YES** (probe 03, dev-run confirmed). The child's own `prompt_context.agents_md_files` carries the sentinel; the primary's copy is the control and the recorded spawn prompt is the contamination check. Orientation files are a **broadcast surface**: nothing main-agent-only can live in one.
2. **[DEV-RUN]** **A primary-session agent definition IS a main-agent-only carrier — YES** (probe 04, dev-run confirmed). The definition body is the primary's `prompt_body` and appears nowhere in the child (system prompt, structured context, chat history), while the orientation sentinel reaches the child as positive control. **This is the intended playbook binding — and it must be re-run into the record before the playbook binds on it.** Paired with probe 05 (**[DEV-RUN]** confirmed: `SessionStart` stdout is dropped in *both* plain and `hookSpecificOutput.additionalContext` forms, with the hook demonstrably invoked) and probe 06 (**[DEV-RUN]** confirmed: `SessionStart` never fires for a child, while `SubagentStop` fires *with the child's own sessionId* — the reachability control), the agent definition is not one option among several, it is the only one.
3. **[DEV-RUN]** **Frontmatter schema — the parsed spelling is camelCase, and the vendor's own is a no-op** (probe 07, dev-run diverged). `agentsMd: false` emptied that child's orientation files, `agentsMd: true` kept them (the discriminator: the value is read, the definition did not simply fail to parse), and `agents_md: false` — the spelling in Grok's **bundled** agent definitions — changed nothing. Unknown fields and invalid enum values load with **no warning**: a mis-spelled key fails silently, so any promode agent contract here must be pinned behaviourally.
4. **[RECORD]** **Claude-compat bleed — real, and narrower than recorded** (probe 02, diverged; free, so the account limit never touched it). Picked up by default: project `CLAUDE.md`, `.claude/CLAUDE.md`, `.claude/rules/`, `.claude/agents/` (listed by `grok inspect` under Agents, i.e. discovered as subagent types — that they are spawnable was not itself measured), `.claude/skills/`, `.claude/commands/` (both listed under Skills), user `~/.claude/CLAUDE.md`, `~/.claude/rules/`, `~/.claude/agents/`, `~/.claude/skills/`, **`~/.claude/settings.json` hooks**, and **project `.claude/settings.json` hooks** (measured with the project trusted, so this is compat and not the trust gate). The ONLY Claude-shaped surface in the fixture that is not picked up is **`~/.claude/hooks.json`** — the one the survey named. **[NO PASS]** probe 13 would extend this to `@`-imports (a shared root `CLAUDE.md` whose imported half Grok may never fetch, so the file reads as complete while its most important part is absent); read-only `grok inspect` on this checkout is suggestive — one project-instruction file, no entry for the import target — but the probe has never run, so nothing here is established.
5. **[DEV-RUN]** **Model/effort resolution — effort inherits and cannot be pinned per definition** (probe 08, dev-run diverged): primary at `low` → un-pinned child `low` (control), and *neither* spelling of an effort key in the definition changed it. A Grok roster therefore **appears unable to pre-bake effort rungs** the way O13/O45 does on Claude Code — a register-level conclusion, so it needs the re-run before it is stated as one. The **model** half is `manual-only` (probe 50): this account is entitled to a single model, so an override cannot be distinguished from a default. **Personas** are `manual-only` (probe 51): two fixtures (project `.grok/personas`+`.grok/roles` files, and `[subagents.personas.*]`/`[subagents.roles.*]` in config) produced no spawnable role type, no child, and an empty `persona_summaries` — equally consistent with "unwired on this build" and "wrong attachment path", so no verdict was honest.
6. **[DEV-RUN]** **`web_fetch` URL entry — works under default config** (probe 10, dev-run confirmed), judged against an independent oracle (the probe curls the same URL) **plus** the recorded `web_fetch` tool call, so "fetched" is distinguishable from "recited from training data".
7. **[DEV-RUN]** **Project-hook trust gating — holds** (probe 09, dev-run confirmed): the same hook fired only after the grant, never before; `--trust` is accepted by the binary (though absent from `--help`), and a `trusted_folders.toml` entry keyed on the **canonical** path is the file-based route.

**Also observed, same evidence rules:** **[DEV-RUN]** orientation files have **no size cap** — a 21 KB file rendered whole with head and tail sentinels intact (probe 11), contradicting the bundled README's "10,000 characters". **[NO PASS]** subagent nesting looks capped at one, enforced by *withholding the spawn tool from the child* rather than by a runtime depth error — the parent's rendered system prompt names `spawn_subagent` and the child's does not — but that was seen in a scratch recon run, not a probe pass (probe 12 has never completed). If it holds, an auditor-style fan-out from **inside** a subagent cannot be ported to Grok.

**Doc/binary mismatches (all free — argument parsing, `grok inspect`, or the bundled docs, so none depend on the account):** spawn tool is `spawn_subagent`, not the bundled README's `task`; `grok --agent-profile` does not exist (it is `--agent <NAME|path>`; `--agent-profile` belongs to `grok agent`); the bundled README lists four orientation filenames but `CLAUDE.local.md` also loads; its 10k cap and its "web_fetch disabled by default" are both wrong on this binary; `--trust` works but is undocumented in `--help`; an unrecognised hook event name is dropped silently.

**Install hazard worth carrying into the playbook:** an agent definition parked in a repo root under a name on the orientation list (`AGENT.md`, `AGENTS.md`, `Claude.md` — matched case-insensitively) is *also* loaded as a project instruction, frontmatter and all, and therefore broadcast to every subagent. This was caught by the per-field evidence channel after a first draft of probe 04 misread it as "the primary system prompt reaches subagents".

**Escalation — account entitlement:** a full suite pass drove the xAI account into `You've reached your free Grok Build usage limit for now` (free Grok Build tier), and it was still refusing 40+ minutes later. Probes classify that as `inconclusive` naming the **account**, never as a harness fact. The circuit breaker that spares the remaining probes and the runner's retries landed AFTER that pass — the committed record is **not** a breaker-protected run: each probe from `04` on made its own refused call, and there is no `account-blocked.txt` in its runs directory. The re-run is a **user-gated** step (it spends real money): `scripts/probes/grok/run.sh`, or `PROBES_FILTER='1[23]-*' scripts/probes/grok/run.sh` for the two probes that have never had a pass.

**Guard** — `scripts/probes/grok/test-grok-lib.sh` (offline, no API calls) pins the lib rules whose regression would turn absence probes into false confirmations: the session-context readers name the FIELD a sentinel came through, `grok_in_session` searches all three recorded artifacts, hook payloads are recorded whole and per-tag with the record dir in argv, an account refusal is detected on both streams and an ordinary failure is not mistaken for one, the circuit breaker stops the CLI being invoked after a refusal, a credential abort inside `$( … )` stays `inconclusive` instead of falling through to a verdict, the breaker's marker is WRITTEN on a real refusal (both stream shapes) and never on a healthy run, `run.sh` clears a stale marker at suite start, and `grok_scrub_auth` removes staged credentials without touching evidence. Writing it surfaced four real bugs, all fixed: the subshell-abort fall-through (now `grok_abort` + `grok_abort_check`, called in all 13 driven probes, the codex suite's pattern) `grok_trust` silently writing nothing when the scratch home did not exist yet (untrusted hooks, empty hook log, read as a harness fact); probe 10's SECOND scaffold sitting below the only guard (caught by the per-file placement check adopted from the Codex lane, which is red-capable against the real shape); and the breaker's marker outliving its run in the date-stamped runs directory — a same-day re-run would have reported "refused by the ACCOUNT" for every probe **without invoking anything**, a fabricated observation of exactly the class this suite exists to prevent. `run.sh` now clears it at suite start and deletes every staged `auth.json` copy when the run ends.

## Review — 2026-08-20, code-reviewer: **REWORK**

Suite *code* is strong (see the "sound" list below). The blockers are all in the committed
**record** and in this Outcome's prose, and none of them need tokens to fix.

**Blockers**

1. **The committed record is stale against the suite as committed.** It has 15 rows for 16
   probes: `13-claude-import-not-followed` is absent entirely, and the `Totals` line (2·1·9·3)
   counts the 15 that are there, so nothing signals the omission. The runs dir
   (`$TMPDIR/grok-probe-runs-2026-08-20/`) has no `13-*` entry and is timestamped 14:07–14:09,
   i.e. the pass predates probe 13, both abort-guard commits, and probe 10's second-scaffold
   fix. There is no provenance disclosure anywhere — the codex lane's
   `…-run-notes.md` companion is the established home for exactly this and the Grok suite has none.
2. **The Outcome asserts, unqualified, findings that no committed evidence carries.** Answers
   2, 3, 5, 6, 7 and the "Also established" paragraph state probe 04/05/06/07/08/09/10/11/12/13
   verdicts as fact; the record shows all of them `inconclusive — refused by the ACCOUNT`. The
   doc even says "probes 12 and 13 have never had a full pass at all" two paragraphs above
   claiming probe 12's withheld-tool mechanism as established. Downstream this record binds the
   install playbook (probe 04) and an O13/O45-level register conclusion (probe 08) — those must
   not bind on dev-run memory. Either re-run when the allowance resets, or mark every such claim
   as a provisional dev-run observation with its evidence recorded in run notes.
3. **Outcome contradicts the record on the compat enumeration.** The Outcome says project
   `.claude/settings.json` hooks are NOT picked up; the record says `PICKED UP  project
   .claude/settings.json hooks`, and its raw dump shows `session_start  echo P_SETTINGS_HOOK
   [project, vendor=claude, enabled]`. The record wins; fix the prose (it is a cross-harness
   bleed item the playbook will lean on).
4. **Circuit breaker — inert in the recorded pass, untested where it matters, and stale-prone.**
   (a) No `account-blocked.txt` exists in that runs dir and probe 07 carries its own distinct
   rate-limit stderr, so every probe 04–12 made its own refused CLI call in that pass; run.sh's
   and the Outcome's framing should say plainly that the committed record is *not* a
   breaker-protected pass. (b) `test-grok-lib.sh` plants the marker by hand and only proves the
   short-circuit; the marker **write** path (`grok_run` → `grok_blocked` → `grok_block_reason >
   marker`) is never exercised, which is the half that did not happen live. A fake binary that
   prints the refusal text closes it. (c) The marker is keyed to the date-stamped runs dir and
   nothing clears it at suite start, so a same-day re-run after the allowance resets emits
   "the run was refused by the ACCOUNT" for every probe **without invoking anything** — a
   fabricated observation, the precise lie-class this suite exists to prevent. Clear the marker
   at the start of `run.sh` (its scope is one suite run), or stamp it and expire it.

**Should fix**

- Probe 07's camelCase `diverged` branch states "Unknown fields and an invalid enum value both
  load without a warning" without gating on `bogus_loaded` (the `confirmed` branch does gate).
  That is the branch the Outcome's claim 3 came from, so the record can carry a false sentence.
- The blocked branch's fixed wording "nothing was observed" is wrong for probes 09 and 11,
  whose evidence blocks show a *complete* measurement taken before the refusal (09: untrusted
  0 payloads vs granted 1; 11: 20959 bytes on disk = 20959 rendered, head+tail sentinels
  present). Keep the conservative `inconclusive`, but say "the verdict branch could not
  complete — what the run did record is in the evidence block".
- Residue: a copy of the real `~/.grok/auth.json` persists under every probe's scratch home in
  the runs dir after a run (0600, but it outlives the run). run.sh's residue paragraph
  enumerates everything else; it should name this and say to delete the runs dir.

**Sound, checked and not blocking** — per-field evidence channel really does read the child's
own session (`audience` filter; children keyed by `SubagentStop.sessionId`, never spawn order),
with contamination (recorded `spawn_subagent` input), positive (orientation sentinel) and
reachability (`SubagentStop` with the child's own sessionId) controls; probe 05's hook is its
own invocation control and tries both output shapes; probe 07 carries a real value-is-read
discriminator and probe 08 tries both spellings with a `low`-inheritance control, so the
camelCase and effort claims are discriminating *by design* — only their evidence is missing;
probe 02 measures 13 compat items one filter each, not generalised; isolation is real (every
CLI call, including the two inline ones in probes 08/09, redirects both `GROK_HOME` and `HOME`;
credential staged 0600 and never written back); `test-grok-lib.sh` is a genuine spec with
hand-authored fixtures and negative controls, at or above the codex high-water mark; the
abort-marker pattern is adopted in all 13 driven probes and its *placement* is now a per-file
check; `check-hooks.sh` wiring is present. Inference labelling (OBSERVED/INFERRED) is used
correctly throughout the probes.

**Considered, not blocking:** probe 02 reads discovery via `grok inspect` rather than firing for
the Claude hook rows — acceptable since inspect reports `enabled` and the record's observed line
says "picks up", but the Outcome's gloss ("→ spawnable subagent types", "→ skills") goes a step
past what was measured. Probe 08's untested `high` validity and the unmeasured model half are
both scoped in the probe's own text.

## Review pass 2 — 2026-08-20, code-reviewer, on `a446209`: **REWORK** (two narrow items)

Blockers 1, 3 and 4 and all three should-fixes are **closed**, verified by reading:

- **B1 closed.** `findings/2026-08-20-grok-1.0.5-run-notes.md` discloses all three gaps
  (15-rows-for-16, the pass predating probe 13 / both abort-guard commits / probe 10's second
  scaffold, nine account-refused rows), transcribes the dev-run evidence with the *control* that
  made each observation mean something, and states plainly why the record was not hand-assembled.
  It also volunteers two things I had not asked for and that only help: probe 11's dev-run
  21,439 bytes vs 20,959 characters (em dash — filler now ASCII so a re-run's numbers match), and
  why probe 02 grants trust, so a later reader cannot re-derive the wrong compat polarity from
  an older dev run. Record still un-hand-assembled: confirmed, its rows are untouched.
- **B3 closed.** Polarity now matches the record, with the `.claude/agents` "discovered, not
  measured as spawnable" softening. One cosmetic artifact: the sentence reads "… `~/.claude/
  settings.json` hooks**. **and project `.claude/settings.json` hooks**" — a stray sentence-start
  "and" in a load-bearing enumeration.
- **B4 closed.** `run.sh` clears the marker at suite start (correctly placed after
  `mkdir -p "$runs"`); the write path is tested on both refusal shapes with a fake refusing
  binary, plus the healthy-run-leaves-none negative; the stale-marker test drives `run.sh` for
  real through manual-only probes and a version-only fake binary, so it exercises the clear line
  itself rather than a copy of it, and it writes its record to a temp path (the committed record
  is not at risk). run.sh and the Outcome both state the committed record is not
  breaker-protected.
- **Should-fixes closed.** Probe 07's unknown-fields sentence is now branch-gated both ways; the
  blocked-branch wording points at the evidence block as partial measurement (applied to all
  driven probes, not just 09/11); `grok_scrub_auth` is called at the end of `run.sh` and tested
  to remove credentials while leaving evidence.

**Still open**

1. **Blocker 2 is closed in the Outcome but not in the Active-State Index.** "Established
   facts" still states, untagged, that a primary-session agent definition *is* a main-agent-only
   carrier, that orientation files broadcast, and that frontmatter parses camelCase — all
   `[DEV-RUN]`; and "Pending goals" still says the playbook "binds on probe 04 + probe 05" with
   no gate. That is the index a resuming session reads first (O46), and it contradicts the
   binding rule the Outcome now carries. Tag them, and make the pending-goals line say the
   playbook binds *after* the user-gated re-run lands 04/05 in the record.
2. **The two residuals are disclosed only in the commit message.** That this rework pass added
   no live evidence (all fixes offline-tested, the account still refusing), and that the
   breaker's clear-at-start × live-refusal-mid-run path has never run *together* — both belong
   in "Not verified / assumptions" and the run notes' breaker section, not in narration a
   later reader will not see. The residual itself is acceptable: the two halves are
   independently tested and share only a file path, and closing it costs real money.

Nothing else outstanding; with those two edits this is APPROVED.

**Not verified / assumptions:** every fact is single-version (grok 1.0.5) and single-run except where a probe carries its own controls — no distribution was taken (README rule 7) because nothing observed here was stochastic across the runs made. Probes run `--permission-mode bypassPermissions`, so nothing here measures the interactive approval a real user would see. The camelCase finding is measured on **two** keys (`agentsMd`, and an effort key that took effect in neither spelling); "the whole struct is camelCase" remains an inference, labelled as such in the record. **The rework pass (`a446209`) added no live evidence** — the account was still refusing, so every fix in it is offline-tested only. **The circuit breaker's clear-at-start and a live mid-run refusal have never run together in one pass** — the two halves are independently tested and share only a file path; closing that residual costs a paid run and waits for the re-run.
