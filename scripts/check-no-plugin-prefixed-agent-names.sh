#!/usr/bin/env bash
# Guardrail: no dispatch reference in the corpus may name an opinionate agent with an
# `opinionate:` prefix. Agent defs are dispatched by their BARE `name:` — `senior-engineer`,
# not `opinionate:senior-engineer`.
#
# WHY (harness-pinned, Claude Code 2.1.237, probed 2026-08-21 — harness-register row
# `cc-project-agent-name-colon-not-exposed`, probe 23): a project agent definition whose
# `name:` contains a colon is NOT EXPOSED in the session roster under any name, and a dispatch
# aimed at it finds no such agent — silently, with no load-time diagnostic. Measured against a
# bare-named control in the same directory; read the fact as "not exposed", which is what the
# probe saw, rather than as an account of what the loader does internally. So the prefix cannot
# be restored on a project roster even deliberately. The prefix was a plugin-namespace
# artifact, and the plugin form
# is retired (T-9a) — installs are project-resident inlined files, whose defs are exposed flat
# under their bare name. A stale prefixed dispatch name is therefore not a cosmetic blemish
# but a SILENT ROUTING FAILURE: the main agent asks for `opinionate:code-reviewer`, the
# harness cannot resolve it, and the work either falls back to a generic agent carrying none
# of the methodology or gets done in the main context — precisely the leak the pre-baked
# roster exists to prevent (register O13 tier-recommendation-is-structural, M0).
#
# COMMANDS ARE THE EXCEPTION, and they are not an exception to the harness rule — they obey a
# different one. A project command's invocation name comes from its PATH:
# `.claude/commands/opinionate/audit.md` is typed `/opinionate:audit`. So the allow-list here
# is DERIVED from `methodology/commands/*.md` rather than hardcoded: add a command and its
# name is permitted automatically; retire one and its stale mentions start failing. That
# derivation is the whole reason this check cannot rot into a hardcoded pair.
#
# The match class deliberately includes `<` and `>`: the first thing this guard caught
# beyond plain prose was a TEMPLATE PLACEHOLDER — the auditor def told its report to name a
# `opinionate:<agent>` executor, a generator of prefixed dispatch names that a word-character
# class walks straight past.
#
# NEGATIVE CONTROL: a grep-based guard's characteristic failure is scanning nothing — a bad
# path list or a regex that matches no bytes reports "clean" forever. So the check asserts it
# actually read files AND that it actually saw allowed `/opinionate:<command>` occurrences in
# them. If the corpus stops mentioning its own commands, that is a finding too.
#
# Exit 1 on violation.
set -uo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SELF="scripts/${BASH_SOURCE[0]##*/}"   # this file quotes the forbidden form; it cannot scan itself

# The corpus surface: the methodology templates, their inlined `.claude/` copies, and the
# consumer-facing docs that tell a human or an agent what to dispatch. Deliberately EXCLUDED:
# dated records (`docs/decisions/`, `docs/design/`, `scripts/probes/*/findings/`, `DONE.md`,
# `tasks/`) — history is left as written, and a probe record of the plugin era naming a
# plugin-scoped agent is accurate history, not a defect.
SURFACE=(methodology README.md CLAUDE.md .claude runbooks goals)

allowed=()
for f in "$REPO"/methodology/commands/*.md; do
  [ -e "$f" ] || continue
  n="${f##*/}"; allowed+=("${n%.md}")
done
if [ "${#allowed[@]}" -eq 0 ]; then
  echo "✗ no commands found under methodology/commands/ — the allow-list would be empty,"
  echo "  which would make every legitimate /opinionate:<command> mention a false failure."
  exit 1
fi
allowed_re="$(IFS='|'; printf '%s' "${allowed[*]}")"

hits="$(cd "$REPO" && grep -rIn -o -E 'opinionate:[A-Za-z0-9_<>-]+' "${SURFACE[@]}" 2>/dev/null \
        | grep -v "^${SELF}:" || true)"
scanned="$(cd "$REPO" && grep -rIl '' "${SURFACE[@]}" 2>/dev/null | wc -l | tr -d ' ')"

if [ "${scanned:-0}" -eq 0 ]; then
  echo "✗ scanned 0 files — the surface paths are wrong, so a clean result means nothing."
  exit 1
fi

bad="$(printf '%s\n' "$hits" | grep -v -E ":opinionate:(${allowed_re})$" | grep . || true)"
ok_count="$(printf '%s\n' "$hits" | grep -c -E ":opinionate:(${allowed_re})$" || true)"

if [ "${ok_count:-0}" -eq 0 ]; then
  echo "✗ the corpus mentions none of its own commands (/opinionate:{${allowed_re}}) —"
  echo "  this check is reading nothing useful, so its verdict is not evidence [NEGATIVE CONTROL]."
  exit 1
fi

if [ -n "$bad" ]; then
  echo "$bad" | sed 's/^/FAIL  /'
  echo
  echo "✗ plugin-prefixed agent name(s) on the corpus surface. A project def whose name:"
  echo "  contains a colon is not exposed in the roster at all (probe 23, 2.1.237), so these"
  echo "  dispatches cannot resolve — drop the prefix and use the bare def name."
  echo "  (Only /opinionate:{${allowed_re}} keep theirs: a command's name comes from its path,"
  echo "  .claude/commands/opinionate/<name>.md.)"
  exit 1
fi

echo "✓ no plugin-prefixed agent names across ${scanned} files; ${ok_count} allowed command"
echo "  mention(s) seen (/opinionate:{${allowed_re}}) [negative control]"
