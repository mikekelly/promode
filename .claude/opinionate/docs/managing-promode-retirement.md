<!-- opinionate-source: untagged (3901d69-dirty, 2026-08-21) — upstream https://github.com/mikekelly/promode ; repo-relative paths cited here are upstream's, not this project's -->
# Decision: retire `managing-promode`, fold its residue into `promode-audit`

> **SUPERSESSION NOTE (2026-08-20, T-9a, owner ruling 3 / rev 7 §6.4 — M3, text below kept
> unchanged as history).** This doc's "nothing to copy into `.claude/`" premise (§Why, below)
> no longer holds: the ratified architecture (`docs/design/2026-08-20-multiharness-architecture.md`
> §6.3–§6.4) replaces the plugin-shipped, nothing-copied delivery this doc describes with a
> project-resident install — the CC playbook copies the methodology text (brief, hook scripts,
> agent defs, commands, routed docs) into a consumer's own `.claude/` files, made safe by
> reconciling against the pinned upstream SHA on re-run instead of by never copying at all. T-9a
> additionally retired all plugin packaging (no `plugin.json`, no marketplace manifest, no
> `${CLAUDE_PLUGIN_ROOT}`) — the `plugins/promode/`-via-`${CLAUDE_PLUGIN_ROOT}` mechanism §Why
> names below is itself now historical, superseded first by the plugins/opinionate rename
> (task 55) and then by the `methodology/` relayout this note announces. The historical record
> of *why* `managing-promode` was retired stands unchanged below; read "no per-project install /
> no per-project update" as true of the plugin era this doc documents, not of the current design.
> **Rev 8 (2026-08-21, owner ruling 4) amends the note above, not the doc:** the install does not *copy the
> methodology text* by necessity — it **realises each delivery goal** in the project, copying opinionate's
> reference implementation where the project's harness/model point matches the rows it cites (the cheapest
> rung, never mandated) and deriving one where it doesn't, verified either way by external evidence. See
> `docs/decisions/2026-08-21-reference-implementations-not-compiled-defaults.md`.

Status: decided (commits `36145c3`, `148d01f`). The `managing-promode` skill no longer exists in the tree; this doc is the only place it is named, as history.

## What was retired

The `managing-promode` skill and its three workflows — **install**, **update**, **audit** — plus its `standard/` copy-template (the `PROMODE_MAIN_AGENT.md` brief and a template hook that were copied into each project's `.claude/`).

## Why

The plugin now **ships its own `SessionStart` delivery** of the main-agent brief (`plugins/promode/hooks/` reading `plugins/promode/PROMODE_MAIN_AGENT.md` via `${CLAUDE_PLUGIN_ROOT}`). That removed the entire premise of `managing-promode`:

- **No per-project install.** Enabling the plugin delivers the brief; there is nothing to copy into `.claude/`. The `install` workflow became dead.
- **No per-project update.** A plugin update delivers the new brief automatically, so files never drift out of date in a project. The `update` workflow became dead.
- **Audit had no install to check.** With nothing copied in, `managing-promode`'s `audit` workflow lost its subject; the broader methodology-alignment audit it gestured at is what `promode-audit` does.

## What absorbed it

- **`promode-audit`** absorbed the only residual setup concern as a **pre-flight check**: flag stale per-project install *leftovers* from the old copy-install (`.claude/PROMODE_MAIN_AGENT.md`, a copied hook, a `settings.json` `SessionStart` entry) that would now **double-inject** alongside the plugin-shipped hook.
- The brief moved to a clean plugin home: `skills/managing-promode/standard/PROMODE_MAIN_AGENT.md` → `plugins/promode/PROMODE_MAIN_AGENT.md` (hook, `hooks.json`, and self-relative fallback updated to match).
- The reference docs `agent-knowledge-wiki.md` and `main-agent-delivery.md` relocated into `promode-audit/references/` (and later into `plugins/promode/docs/`, when the plugin's skills were themselves retired in July 2026 — including `promode-audit`, whose audit now runs as the `auditor` agent — dispatched by that bare name, since a project-resident def's `name:` may not carry a colon and a colon-named def is not exposed in the roster at all, harness-register row `cc-project-agent-name-colon-not-exposed`; the `promode:` prefix here was a plugin-form residue, corrected 2026-08-21).

See `main-agent-delivery.md` for *why* the brief is hook-delivered (and never lives in `CLAUDE.md`) — the architectural shift that made this retirement possible.
