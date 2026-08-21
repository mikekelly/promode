#!/usr/bin/env bash
# Guardrail: every citation in goals/GOALS.md resolves.
#
# WHY: the goals layer is the middle of the traceability spine (register opinion → delivery goal
# → playbook install step → verify step → alignment status, §2 of
# docs/design/2026-08-20-multiharness-architecture.md). Both of its ends are citations, and both
# rot silently:
#   - a goal whose "Serves" line names an opinion slug the register does not carry is a NEW
#     OPINION smuggled in through the goals layer — the exact defect §2's two-way fix exists to
#     catch, and unreadable as a defect by eye once the register is 90+ rows;
#   - a binding cell citing a register slug that has been renamed, or a probe id that a re-probe
#     superseded, silently opts that binding out of currency-checking (§2's hard citation rule:
#     cite slugs, because the slug carries the currency stamp).
# Prose discipline alone is what failed every time this repo turned a rule into a check.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="${REPO_ROOT:-$(cd "$DIR/.." && pwd)}"
GOALS_FILE="${GOALS_FILE:-$REPO_ROOT/goals/GOALS.md}"
OPINION_REGISTER="${OPINION_REGISTER:-$REPO_ROOT/methodology/docs/opinion-register.md}"
HARNESS_REGISTER="${HARNESS_REGISTER:-$REPO_ROOT/methodology/docs/harness-register.md}"
MODEL_REGISTER="${MODEL_REGISTER:-$REPO_ROOT/methodology/docs/model-register.md}"

GRADE_VOCAB="verified provisional degraded unbound"
HARNESS_VOCAB="Claude_Code Codex Grok"

fail=0
checked=0

trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

# backticked <text> — every backtick-delimited span in the text, one per line.
backticked() {
  printf '%s\n' "$1" | grep -o '`[^`]*`' | tr -d '`'
}

# --- slug sets -------------------------------------------------------------------------------
# Opinion-register slugs: the first backticked span of each table row's first cell. That covers
# `| M0 \`owner-preferences-root\` |`, bare `| \`mk-...\` market-pinned |`, and struck-through
# retired rows alike — and deliberately ignores the Components tables' AG-/CMD-/DOC- ids, which
# are components, not opinions.
opinion_slugs() {
  awk -F'|' '/^\|/ && NF > 2 { print $2 }' "$OPINION_REGISTER" \
    | grep -o '`[^`]*`' | tr -d '`' | sort -u
}

# Analysis-register slugs: column 1 of the rows between the REGISTER-ROWS markers.
register_slugs() {
  local f
  for f in "$HARNESS_REGISTER" "$MODEL_REGISTER"; do
    [ -f "$f" ] || continue
    awk -F'|' '
      /REGISTER-ROWS:START/ { inrows = 1; next }
      /REGISTER-ROWS:END/   { inrows = 0; next }
      inrows && /^\|/ && NF > 2 { gsub(/^[ \t]+|[ \t]+$/, "", $2); print $2 }
    ' "$f"
  done | grep -v '^slug$' | grep -v '^-*$' | sort -u
}

# Record shorthands: the `| key | `path` |` table between the RECORD-SHORTHANDS markers in
# GOALS.md itself. Parsed, never hardcoded here — the doc stays self-describing, and a record
# that moves is one edit in one place.
record_shorthands() {
  awk -F'|' '
    /RECORD-SHORTHANDS:START/ { inmap = 1; next }
    /RECORD-SHORTHANDS:END/   { inmap = 0; next }
    inmap && /^\|/ && NF > 2 {
      key = $2; val = $3
      gsub(/^[ \t]+|[ \t]+$/, "", key)
      if (match(val, /`[^`]*`/)) val = substr(val, RSTART + 1, RLENGTH - 2); else val = ""
      if (key != "key" && key !~ /^-*$/ && val != "") print key "\t" val
    }
  ' "$GOALS_FILE"
}

lookup_shorthand() {
  printf '%s\n' "$SHORTHANDS" | awk -F'\t' -v k="$1" '$1 == k { print $2; exit }'
}

# vocab_has <needle> <space-separated-vocab>
vocab_has() {
  local needle="$1" hay="$2" w
  for w in $hay; do [ "$w" = "$needle" ] && return 0; done
  return 1
}

set_has() {
  printf '%s\n' "$2" | grep -qxF -- "$1"
}

[ -f "$GOALS_FILE" ] || { echo "FAIL  goals file does not exist — $GOALS_FILE"; exit 1; }
OPINIONS="$(opinion_slugs)"
SHORTHANDS="$(record_shorthands)"
REGISTERS="$(register_slugs)"

# --- the Serves lines ------------------------------------------------------------------------
while IFS= read -r line; do
  case "$line" in
    '**Serves (opinion register):**'*) : ;;
    *) continue ;;
  esac
  while IFS= read -r slug; do
    [ -n "$slug" ] || continue
    checked=$((checked + 1))
    if ! set_has "$slug" "$OPINIONS"; then
      echo "FAIL  Serves line cites '$slug', which is not an opinion-register slug — a goal tracing to no register slug is a new opinion smuggled in (§2)"
      fail=1
    fi
  done < <(backticked "$line")
done < "$GOALS_FILE"

# --- the binding tables ----------------------------------------------------------------------
# Rows between the GOAL-BINDINGS markers are | harness | grade | binding | evidence |. Only the
# evidence column is parsed for citations: the binding column is prose and legitimately carries
# backticked code (`model: inherit`, `.claude/settings.json`), which is why the format keeps
# citations in a column of their own.
in_bindings=0
seen_harnesses=""
while IFS= read -r line; do
  case "$line" in
    *'<!-- GOAL-BINDINGS:START -->'*) in_bindings=1; seen_harnesses=""; continue ;;
    *'<!-- GOAL-BINDINGS:END -->'*)
      in_bindings=0
      # An omitted harness row is silence where a named gap belongs (V5): `unbound` is the
      # honest answer for an unbound harness, and a missing row reads as "not applicable".
      for h in $HARNESS_VOCAB; do
        want="$(printf '%s' "$h" | tr '_' ' ')"
        case "$seen_harnesses" in
          *"<$want>"*) : ;;
          *) echo "FAIL  a GOAL-BINDINGS table has no row for '$want' — an omitted harness is silence where a named gap belongs (V5); use grade 'unbound'"; fail=1 ;;
        esac
      done
      continue
      ;;
  esac
  [ "$in_bindings" -eq 1 ] || continue
  case "$line" in
    '|'*) : ;;
    *) continue ;;
  esac
  case "$line" in
    *'| harness |'*|*'|---|'*) continue ;;
  esac

  IFS='|' read -ra cells <<< "$line"
  if [ "${#cells[@]}" -ne 5 ]; then
    echo "FAIL  binding row does not parse to 4 columns (found $((${#cells[@]} - 1))) — a stray '|' inside a cell: $line"
    fail=1
    continue
  fi
  rowlabel="$(trim "${cells[1]}")"
  seen_harnesses="$seen_harnesses<$rowlabel>"
  grade="$(trim "${cells[2]}")"
  evidence="${cells[4]}"

  # Grades are §3/§7's vocabulary, inherited not invented: a cell inventing its own confidence
  # word ("mostly", "probably fine") is exactly the honesty leak the grade ladder exists to
  # close, and it would read as authoritative to a playbook author.
  if ! vocab_has "$grade" "$GRADE_VOCAB"; then
    echo "FAIL  $rowlabel binding grade '$grade' is not one of: $(printf '%s ' $GRADE_VOCAB)"
    fail=1
  fi

  cites_in_row=0
  while IFS= read -r cite; do
    [ -n "$cite" ] || continue
    checked=$((checked + 1))
    cites_in_row=$((cites_in_row + 1))
    case "$cite" in
      *'#'*)
        # A raw record citation — legal only where no slug covers the fact yet, and then only
        # with a TODO-mint note, because the second-consumer rule is what turns a twice-cited
        # fact into a slug (§2). Resolve it the way the register integrity checker resolves a
        # row: the record must exist and must literally contain the probe id.
        key="${cite%%#*}"; frag="${cite#*#}"
        path="$(lookup_shorthand "$key")"
        if [ -z "$path" ]; then
          echo "FAIL  $rowlabel binding cites '$cite', whose record shorthand '$key' is not in the RECORD-SHORTHANDS table"
          fail=1
        elif [ ! -f "$REPO_ROOT/$path" ]; then
          echo "FAIL  $rowlabel binding cites '$cite' — the record $path does not exist"
          fail=1
        elif ! grep -qF -- "$frag" "$REPO_ROOT/$path"; then
          echo "FAIL  $rowlabel binding cites probe id '$frag', which does not appear in $path (record superseded, or the citation typo'd)"
          fail=1
        fi
        case "$evidence" in
          *TODO-mint*) : ;;
          *)
            echo "FAIL  $rowlabel binding cites raw probe id '$cite' with no TODO-mint note — a raw citation opts out of currency-checking, so it must be flagged for minting (§2)"
            fail=1
            ;;
        esac
        ;;
      *)
        if ! set_has "$cite" "$REGISTERS"; then
          echo "FAIL  $rowlabel binding cites '$cite', which is not a harness- or model-register slug (renamed row, or a typo) — cite slugs, never raw ids where a slug exists (§2)"
          fail=1
        fi
        ;;
    esac
  done < <(backticked "$evidence")

  # Only `unbound` may cite nothing — that grade IS the claim that no mechanism was found.
  # Any other grade with an empty evidence cell is an assertion with no provenance, which is
  # what §7's authoring rule forbids a playbook step from resting on.
  if [ "$cites_in_row" -eq 0 ] && [ "$grade" != "unbound" ]; then
    echo "FAIL  $rowlabel binding is graded '$grade' but cites no evidence — only 'unbound' may cite nothing (§7)"
    fail=1
  fi
done < "$GOALS_FILE"

# --- structural completeness ------------------------------------------------------------------
# A goal that lost its Serves line or its binding table is not a lighter goal, it is an
# untraceable one: nothing downstream can tell whether it serves an opinion or which harness it
# binds on. Checked per `### G<n> ` section.
goal_id=""
have_serves=0
have_bindings=0
report_goal_structure() {
  [ -n "$goal_id" ] || return 0
  if [ "$have_serves" -ne 1 ]; then
    echo "FAIL  goal $goal_id has no '**Serves (opinion register):**' line — a goal tracing to no opinion is a new opinion smuggled in (§2)"
    fail=1
  fi
  if [ "$have_bindings" -ne 1 ]; then
    echo "FAIL  goal $goal_id has no GOAL-BINDINGS table — a goal with no per-harness binding says nothing a playbook can install or verify (§2)"
    fail=1
  fi
}
while IFS= read -r line; do
  case "$line" in
    '### G'*)
      report_goal_structure
      goal_id="$(printf '%s' "$line" | awk '{print $2}')"
      have_serves=0; have_bindings=0
      ;;
    '**Serves (opinion register):**'*) have_serves=1 ;;
    *'<!-- GOAL-BINDINGS:START -->'*) have_bindings=1 ;;
  esac
done < "$GOALS_FILE"
report_goal_structure

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ goal-citation check failed ($checked citation(s) checked)"
  exit 1
fi
echo "✓ all $checked goal citation(s) resolve"
