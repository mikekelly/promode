# Runbook: Add a new subagent

What this is: the complete checklist of files to touch when adding a phase-specific subagent to
opinionate. A subagent is listed in **three** places besides its own definition; miss one and it is
either unjustified, undiscoverable, or undelegated.

## Why these places

**Start from the opinion, not the file.** A subagent is itself an opinion — the claim that this
need is real and earns a dedicated component — so it needs an `AG-` row in the
[opinion register](../methodology/docs/opinion-register.md) §Components saying why it exists
and how it coordinates, exactly as every clause in a def must serve a register item (root
`CLAUDE.md`). Without the row the component is dead weight a fork can't evaluate when it modifies
the opinions and re-applies them (M0). Add the row first: it is the thing being decided; the files
are how the decision is carried.

A subagent is then real only when (a) its definition exists, (b) the **main agent's brief** routes work
to it, and (c) the human-facing `README.md` table describes it. The brief is the load-bearing one —
it reaches the main agent via the binding's delivery (the SessionStart hook under Claude Code), and
the main agent delegates from it. The
`README.md` table is a descriptive mirror. (There is no agent table in `CLAUDE.md` — the brief's
§delegation-map is the canonical routing, as `CLAUDE.md` itself states.)

## Checklist (touch all of these)

1. **Opinion register — an `AG-` row** — `methodology/docs/opinion-register.md` §Components →
   Agents. Two columns: *why it exists* (the need it claims is real, citing the register items it
   serves) and *coordination* (who dispatches it, what it returns, where it escalates). Cite, never
   duplicate — the brief's §delegation-map stays canonical for routing, the def for mechanics. Do
   this **first**: if you cannot write the why-column without restating the def, the component
   probably has not earned its existence, and that is the cheapest moment to find out.

2. **Create the definition** — `methodology/agents/<name>.md`.
   - YAML frontmatter: `name`, `description`, `model` (e.g. `sonnet` for routine work; `inherit` for hard/judgement-heavy work — never name the top-tier model, it goes stale), and `effort`
     (`low|medium|high|xhigh|max` or an integer; omit for Haiku models, which have no effort control).
   - **`effort` MUST be pinned here, in the frontmatter — it is the *only* lever that works.** The
     Agent/Task dispatch tool has no per-call `effort` parameter; one passed on a dispatch is silently
     discarded, not rejected, so a dispatcher gets no signal it didn't apply. This is exactly why the
     roster is a set of named defs each pre-baking a model+effort pair rather than one generic def
     dispatched with per-call effort — see [`docs/decisions/2026-07-effort-dispatch-constraint.md`](../docs/decisions/2026-07-effort-dispatch-constraint.md)
     and [`docs/decisions/2026-07-agent-roster-restructure.md`](../docs/decisions/2026-07-agent-roster-restructure.md).
   - **Does the new def join a checksummed byte-identical family?** If it is another engineer or worker
     rung (shares the engineer/worker body), or carries the shared §reporting /
     §behavioural-authority / §test-driven-development block, add it to the relevant family list
     in `scripts/check-shared-principle-checksums.sh` and make its block byte-identical — the sync
     mechanics are in [`sync-a-shared-principle.md`](sync-a-shared-principle.md). A new rung that
     silently diverges is drift the check exists to catch.
   - A new def is a new **reference implementation** — the realisation a project copies where its
     harness/model point matches and derives from where it does not (owner ruling 4, 2026-08-21).
   - Body carries the agent's own methodology (it gets nothing from `CLAUDE.md`'s methodology — see
     the existing agents for the section shape: §reporting, §your-role, principles, etc.).
   - Match an existing sibling in `methodology/agents/` for structure.

3. **Brief — §delegation-map** — `methodology/OPINIONATE_MAIN_AGENT.md`.
   - Add a routing line under §delegation-map. This is the load-bearing one — it is how the main
     agent learns to delegate to the agent. Without it the agent is defined but never dispatched.
     (The brief carries no agent *table*; routing is the map. The descriptive mirrors live in
     `CLAUDE.md` — the agents bullet list — and `README.md`'s table, below.)
   - If you change the brief, re-run `./scripts/check-hooks.sh` (the added text must keep each chunk
     under the 10k cap; add/move a `<!-- CHUNK -->` marker if a chunk goes red, and register the new
     chunk count in `settings.hooks.json`). See [verify-hook-delivery.md](verify-hook-delivery.md).

4. **`README.md` agent table** — the human-facing doc.
   - Add a row to the `| Agent | Job |` table, plain register, bare def name — no `opinionate:` prefix anywhere, in the table or in any dispatch reference (a project def whose `name:` carries a colon is not exposed in the roster at all, silently — probe 23, 2.1.237; see the brief's §delegation-map note).

## Verify

- `./scripts/check-hooks.sh` is green (if you edited the brief/hooks).
- `./scripts/check-shared-principle-checksums.sh` is green (if the new def joined a byte-identical family).
- The brief's §delegation-map actually routes work to the new agent (not just a table mention).
- The register's §Components → Agents carries the new `AG-` row, and its why-column names a real
  need rather than paraphrasing the def.

## See also

- Existing agents: `methodology/agents/`
- Hub: [`RUNBOOKS.md`](../RUNBOOKS.md)
