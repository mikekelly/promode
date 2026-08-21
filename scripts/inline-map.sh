#!/usr/bin/env bash
# The inlining map: which `methodology/` reference implementation lands where in a `.claude/`
# tree when a project realises a goal BY COPYING (owner ruling 4 — a project that derives
# instead has no entry here; this map describes the copy rung, not the definition of an install)
# tree. Sourced by BOTH the writer (`inline-methodology.sh`) and the guard
# (`check-inlined-copies.sh`) so the two can never disagree about *what* should be inlined —
# they disagree only about *whether the bytes match*, which is the question the guard exists
# to answer (§8-C11).
#
# Provenance: the destinations are not invented here — they are the paths the templates
# already name after T-9a (rev 7 §6.3/§6.4): the agent defs' def-directed reads point at
# `.claude/opinionate/docs/...`, `agent-analyzer.md` runs
# `.claude/opinionate/scripts/inspect-agent.sh`, and `hooks/settings.hooks.json` registers
# `.claude/opinionate/hooks/opinionate-main-context.sh`. This file only makes that mapping
# executable in one place.
#
# TWO DELIBERATE EXCLUSIONS, each with its why:
#   - `hooks/settings.hooks.json` — a FRAGMENT of the consumer's `.claude/settings.json`,
#     merged into it, never copied beside it. A copy sitting in the tree would be dead JSON
#     the harness never reads, and a second place for hook registrations to rot.
#   - `scripts/test-fixtures/` — upstream test DATA for this repo's own guards
#     (`check-inspect-agent.sh`), not consumer machinery. Inlining it would ship a consumer
#     a fixture for a test they do not have.
#
# COMMAND NAMESPACING (harness-pinned, Claude Code 2.1.237): commands land under
# `.claude/commands/opinionate/` rather than flat, because a project command's namespace comes
# from its directory — `.claude/commands/opinionate/audit.md` is exposed as `/opinionate:audit`,
# preserving the name the corpus cites, where a flat `.claude/commands/audit.md` would be plain
# `/audit`. Probed, with a flat command as the discriminator: harness-register row
# `cc-project-command-namespace-from-path` (probe 24, confirmed 2026-08-21).
#
# AGENT DEFS GET NO SUCH PREFIX, and it is not a choice: a project def whose `name:` carries a
# colon is not exposed in the roster under any name, and dispatching it finds no such agent —
# silently, with no load-time diagnostic. Probed against a bare-named control in the same
# directory: harness-register row `cc-project-agent-name-colon-not-exposed` (probe 23,
# confirmed 2026-08-21). Read that row as "not exposed", which is what was measured — the
# probe does not distinguish a loader that parses and refuses from one that never looks.

# inline_map <methodology-dir>
#   Emits one `<abs-src>\t<claude-relative-dst>` line per file that must be inlined.
inline_map() {
  local m="$1" f
  shopt -s nullglob
  [ -f "$m/OPINIONATE_MAIN_AGENT.md" ] && \
    printf '%s\t%s\n' "$m/OPINIONATE_MAIN_AGENT.md" "opinionate/OPINIONATE_MAIN_AGENT.md"
  for f in "$m"/hooks/*.sh;   do printf '%s\topinionate/hooks/%s\n'   "$f" "${f##*/}"; done
  for f in "$m"/docs/*.md;    do printf '%s\topinionate/docs/%s\n'    "$f" "${f##*/}"; done
  for f in "$m"/scripts/*.sh; do printf '%s\topinionate/scripts/%s\n' "$f" "${f##*/}"; done
  for f in "$m"/agents/*.md;  do printf '%s\tagents/%s\n'             "$f" "${f##*/}"; done
  for f in "$m"/commands/*.md;do printf '%s\tcommands/opinionate/%s\n' "$f" "${f##*/}"; done
}

# The directories under `.claude/` that the map OWNS in full: anything in them that the map
# does not name is an orphan (a retired template's copy left behind), which the guard flags.
# `.claude/` itself is NOT owned — settings.json, README.md and a consumer's own agents live
# there too.
INLINE_OWNED_DIRS=(opinionate agents commands/opinionate)

# The one-line provenance stamp every inlined file carries (C8). Matching is by SHAPE, not by
# position: the line is an HTML comment in markdown, a `#` comment in shell, and sits after
# the YAML frontmatter in an agent def (line 1 must stay `---`), so no single position rule
# would work. The pattern is ANCHORED — an optional comment marker, then the token
# immediately — precisely so that PROSE ABOUT the banner (a header comment explaining it) and
# CODE that reads it (the delivery hook greps the brief's own stamp) are not mistaken for
# banners themselves. Without the anchor the hook script would count four "banners" and the
# guard would reject the very file it is guarding.
INLINE_BANNER_RE='^[[:space:]]*(#|<!--)?[[:space:]]*opinionate-source:'
# What the UNINLINED templates carry. A copy still showing this has been placed without being
# stamped — provenance-free, and invisible to the age check C8 exists for.
INLINE_PLACEHOLDER='unstamped'
