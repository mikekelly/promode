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
# different one, equally measured (harness-register row `cc-project-command-namespace-from-path`,
# probe 24): a project command's namespace comes from its DIRECTORY, so
# `.claude/commands/opinionate/audit.md` is exposed as `/opinionate:audit` and a flat
# `.claude/commands/audit.md` would be plain `/audit`. So the allow-list here
# is DERIVED from `methodology/commands/*.md` rather than hardcoded: add a command and its
# name is permitted automatically; retire one and its stale mentions start failing. That
# derivation is the whole reason this check cannot rot into a hardcoded pair.
#
# The match class deliberately includes `<` and `>`: the first thing this guard caught
# beyond plain prose was a TEMPLATE PLACEHOLDER — the auditor def told its report to name a
# `opinionate:<agent>` executor, a generator of prefixed dispatch names that a word-character
# class walks straight past.
#
# NEGATIVE CONTROL, PER SURFACE ENTRY: a grep-based guard's characteristic failure is scanning
# nothing — and the dangerous shape of that failure is PARTIAL. `grep -r` skips a path that
# does not exist and carries on with the rest, so an aggregate "I read N files" stays healthy
# while one whole subtree silently drops out of the scan. This repo has already relocated its
# trees once (T-9a moved the source tree to `methodology/`), so that is a live hazard, not a
# hypothetical: with an aggregate count, moving `.claude/` away would leave the check reporting
# clean forever over the surviving paths. So EVERY entry in SURFACE must exist and contribute
# at least one readable file, and a missing one is named and fails. On top of that the check
# asserts it actually saw allowed `/opinionate:<command>` occurrences — if the corpus stops
# mentioning its own commands, that is a finding too.
#
# `scripts/` is deliberately NOT on the surface: this file and `inline-map.sh` quote the
# forbidden form to explain it, and a check that has to exempt itself from its own rule is one
# exemption away from exempting a real defect. Nothing under `scripts/` is a dispatch surface.
#
# CORPUS_ROOT overrides the scanned tree; it exists for the test harness
# (test-check-no-plugin-prefixed-agent-names.sh), which points this check at fixture trees.
#
# Exit 1 on violation.
set -uo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROOT="${CORPUS_ROOT:-$REPO}"
# CONSUMER INTERFACE (task 74's finding P-2; contract + examples in scripts/README.md, held by
# scripts/test-guards-consumer-interface.sh). CORPUS_ROOT alone was not enough to point this at a
# consumer: the allow-list was read from `$ROOT/methodology/commands/` and the surface list was
# hardcoded to this repo's own trees, so a consumer run ABORTED on "no commands found under
# methodology/commands/" — a guard the playbook names and nobody could run. A consumer's commands
# live at `<project>/.claude/commands/opinionate/` and its surface is its own `.claude` tree plus
# its orientation file, so both are overridable. The per-entry existence assertion below is what
# keeps that from becoming a way to scan nothing: every named surface entry must exist and
# contribute readable files, whoever named it.
COMMANDS_DIR="${COMMANDS_DIR:-$ROOT/methodology/commands}"

# The corpus surface: the methodology templates, their inlined `.claude/` copies, and the
# consumer-facing docs that tell a human or an agent what to dispatch. Deliberately EXCLUDED:
# dated records (`docs/decisions/`, `docs/design/`, `scripts/probes/*/findings/`, `DONE.md`,
# `tasks/`) — history is left as written, and a probe record of the plugin era naming a
# plugin-scoped agent is accurate history, not a defect.
# CORPUS_SURFACE overrides it as a space-separated list of ROOT-relative paths (a consumer's is
# typically ".claude CLAUDE.md" — it has no methodology/, runbooks/ or goals/ tree of its own).
if [ -n "${CORPUS_SURFACE:-}" ]; then
  read -ra SURFACE <<< "$CORPUS_SURFACE"
else
  SURFACE=(methodology README.md CLAUDE.md .claude runbooks goals)
fi

allowed=()
for f in "$COMMANDS_DIR"/*.md; do
  [ -e "$f" ] || continue
  n="${f##*/}"; allowed+=("${n%.md}")
done
if [ "${#allowed[@]}" -eq 0 ]; then
  echo "✗ no commands found under $COMMANDS_DIR — the allow-list would be empty,"
  echo "  which would make every legitimate /opinionate:<command> mention a false failure."
  exit 1
fi
allowed_re="$(IFS='|'; printf '%s' "${allowed[*]}")"

# --- per-entry surface assertion (see NEGATIVE CONTROL above) ---------------------------
scanned=0
for entry in "${SURFACE[@]}"; do
  if [ ! -e "$ROOT/$entry" ]; then
    echo "✗ surface entry '$entry' does not exist under $ROOT — grep would skip it in silence"
    echo "  and this check would report clean over whatever is left. Fix the path or the SURFACE"
    echo "  list; a moved tree must break the guard, not slip past it."
    exit 1
  fi
  n="$(cd "$ROOT" && grep -rIl "" "$entry" 2>/dev/null | wc -l | tr -d ' ')"
  if [ "${n:-0}" -eq 0 ]; then
    echo "✗ surface entry '$entry' contributed 0 readable files — it exists but is empty or"
    echo "  unreadable, so its share of the scan is silently missing."
    exit 1
  fi
  scanned=$((scanned + n))
done

hits="$(cd "$ROOT" && grep -rIn -o -E 'opinionate:[A-Za-z0-9_<>-]+' "${SURFACE[@]}" || true)"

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
