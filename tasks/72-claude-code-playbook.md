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

