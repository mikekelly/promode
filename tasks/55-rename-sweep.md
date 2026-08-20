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

(filled by the agent on completion)
