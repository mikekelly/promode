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
#
# RETIRED 2026-08-23 — task 94, under F11 `conformance-is-judged` (owner ruling 14, 2026-08-22;
# guard-triage addendum 2026-08-23, "Follow all your recommendations"). One rule is gone, quoted
# here verbatim rather than deleted (M3) because THE RULE ITSELF STANDS — only its enforcer moved:
#   "goal $goal_id has no '**Serves (opinion register):**' line — a goal tracing to no opinion is
#    a new opinion smuggled in (§2)"
# A goal that cites no opinion is still a defect and §2's two-way fix still says so. But "every
# goal must cite at least one slug" is conformance to the traceability opinion, not a mechanical
# fact with a silent failure mode: the missing line is plain to any agent reading the doc, and
# nothing downstream mis-executes because of it. It is now judged by the audit in context
# (`methodology/agents/auditor.md` dimension 3 carries the inverse finding — a check that gates
# opinion conformance is itself a finding). What stays is RESOLUTION: a Serves line that cites a
# slug the register does not carry still fails here, because a renamed slug rots silently.
# Deliberately NOT retired with it, and out of the accepted split's scope: the per-goal
# GOAL-BINDINGS table presence check below. A goal with no binding table does not merely trace to
# nothing — it silently skips the per-harness completeness rule (V5) that runs over that table,
# so its absence makes another check vacuous rather than merely unstated.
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

# register_citations — `<file>#<frag>\t<slug>` for every analysis-register row, so a raw probe
# citation can be tested against the facts a slug already covers (§2's hard rule, second half).
register_citations() {
  local f cite_col
  for f in "$HARNESS_REGISTER" "$MODEL_REGISTER"; do
    [ -f "$f" ] || continue
    # citation is column 3 in the harness register, column 4 in the model register (it carries
    # the extra `class` column) — keyed off the header row rather than the filename.
    awk -F'|' '
      /REGISTER-ROWS:START/ { inrows = 1; next }
      /REGISTER-ROWS:END/   { inrows = 0; next }
      inrows && /^\|/ && NF > 2 {
        slug = $2; gsub(/^[ \t]+|[ \t]+$/, "", slug)
        if (slug == "slug" || slug ~ /^-*$/) next
        col = (NF >= 8) ? 5 : 4      # NF counts the empty fields either side of the row
        cite = $col
        if (match(cite, /`[^`]*`/)) cite = substr(cite, RSTART + 1, RLENGTH - 2); else next
        print cite "\t" slug
      }
    ' "$f"
  done
}

# register_verdicts — `<slug>\t<verdict>` for every analysis-register row, so a `verified`
# binding can be held to §7 rule 2: its load-bearing provenance must be a committed-record
# confirmed/diverged verdict, never a manual-only/inconclusive/provisional one.
register_verdicts() {
  local f
  for f in "$HARNESS_REGISTER" "$MODEL_REGISTER"; do
    [ -f "$f" ] || continue
    awk -F'|' '
      /REGISTER-ROWS:START/ { inrows = 1; next }
      /REGISTER-ROWS:END/   { inrows = 0; next }
      inrows && /^\|/ && NF > 2 {
        slug = $2; gsub(/^[ \t]+|[ \t]+$/, "", slug)
        if (slug == "slug" || slug ~ /^-*$/) next
        col = (NF >= 8) ? 7 : 6
        v = $col; gsub(/^[ \t]+|[ \t]+$/, "", v)
        print slug "\t" v
      }
    ' "$f"
  done
}

verdict_of() {
  printf '%s\n' "$REGISTER_VERDICTS" | awk -F'\t' -v s="$1" '$1 == s { print $2; exit }'
}

# record_verdict <abs-record-path> <probe-id> — the verdict a findings record states for one
# probe, read from that probe's own `### <id>` section. A run-notes file has no such section
# (its rows are `[DEV-RUN]`, below record grade by construction), so this correctly reports
# nothing for it rather than reading the word "confirmed" out of a dev-run table.
record_verdict() {
  awk -v id="$2" '
    $0 ~ ("^### " id "$") { insec = 1; next }
    insec && /^### / { exit }
    insec && /^- \*\*verdict:\*\*/ {
      sub(/^- \*\*verdict:\*\*[[:space:]]*/, "")
      gsub(/[[:space:]]+$/, "")
      print; exit
    }
  ' "$1"
}

covering_slug() {
  printf '%s\n' "$REGISTER_CITATIONS" | awk -F'\t' -v c="$1" '$1 == c { print $2; exit }'
}

set_has() {
  printf '%s\n' "$2" | grep -qxF -- "$1"
}

[ -f "$GOALS_FILE" ] || { echo "FAIL  goals file does not exist — $GOALS_FILE"; exit 1; }
OPINIONS="$(opinion_slugs)"
SHORTHANDS="$(record_shorthands)"
REGISTERS="$(register_slugs)"
REGISTER_CITATIONS="$(register_citations)"
REGISTER_VERDICTS="$(register_verdicts)"

# --- goal slugs are citable IDs -----------------------------------------------------------
# A playbook cites all three layers by slug (goal, opinion, harness/model fact), so a goal slug
# that repeats one from another layer — or another goal — makes a bare citation ambiguous, and
# the ambiguity lands in exactly the artifacts that are hardest to re-verify later. Minted as a
# convention before any playbook cites a goal (O22).
seen_goal_slugs=""
while IFS= read -r line; do
  case "$line" in
    '### G'*) : ;;
    *) continue ;;
  esac
  gslug="$(printf '%s' "$line" | grep -o '`[^`]*`' | head -1 | tr -d '`')"
  gid="$(printf '%s' "$line" | awk '{print $2}')"
  if [ -z "$gslug" ]; then
    echo "FAIL  goal $gid has no backticked slug in its heading — a goal with no citable ID cannot be referenced by a playbook step"
    fail=1
    continue
  fi
  checked=$((checked + 1))
  if set_has "$gslug" "$OPINIONS" || set_has "$gslug" "$REGISTERS"; then
    echo "FAIL  goal $gid's slug '$gslug' collides with a register slug — a bare citation would be ambiguous between the layers; name the objective instead"
    fail=1
  fi
  case "$seen_goal_slugs" in
    *"<$gslug>"*)
      echo "FAIL  goal slug '$gslug' is used by more than one goal — a repeated ID is not an ID"
      fail=1
      ;;
  esac
  seen_goal_slugs="$seen_goal_slugs<$gslug>"
done < "$GOALS_FILE"

# --- the Serves blocks -----------------------------------------------------------------------
# A Serves citation list WRAPS: the doc is hard-wrapped at 100 columns, so a goal serving three
# opinions routinely spills onto continuation lines. Reading only the marker line checks the
# first slug or two and silently ignores the rest — measured on the shipped doc, that was 8 of
# 30 citations unchecked while the guard still reported success (round-1 review). So the block
# is accumulated from the marker line to the next BLANK line, which is where it ends: the
# binding table below it is always separated by one, and its backticked prose must not be read
# as opinion slugs.
in_serves=0
serves_block=""
check_serves_block() {
  [ -n "$serves_block" ] || return 0
  local slug
  while IFS= read -r slug; do
    [ -n "$slug" ] || continue
    checked=$((checked + 1))
    if ! set_has "$slug" "$OPINIONS"; then
      echo "FAIL  Serves block cites '$slug', which is not an opinion-register slug — a goal tracing to no register slug is a new opinion smuggled in (§2)"
      fail=1
    fi
  done < <(backticked "$serves_block")
  serves_block=""
}
while IFS= read -r line; do
  case "$line" in
    '**Serves (opinion register):**'*)
      check_serves_block
      in_serves=1
      serves_block="$line"
      continue
      ;;
  esac
  if [ "$in_serves" -eq 1 ]; then
    if [ -z "$(trim "$line")" ]; then
      in_serves=0
      check_serves_block
    else
      serves_block="$serves_block
$line"
    fi
  fi
done < "$GOALS_FILE"
check_serves_block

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
  load_bearing=0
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
        covering="$(covering_slug "$path#$frag")"
        if [ -n "$covering" ]; then
          echo "FAIL  $rowlabel cites raw id '$cite', but register slug '$covering' already covers that fact — cite the slug, which carries the currency stamp a raw id opts out of (§2)"
          fail=1
        fi
        if [ -n "$path" ] && [ -f "$REPO_ROOT/$path" ]; then
          rv="$(record_verdict "$REPO_ROOT/$path" "$frag")"
          case "$rv" in
            confirmed|diverged) load_bearing=$((load_bearing + 1)) ;;
            *)
              if [ "$grade" = "verified" ]; then
                case "$evidence" in
                  *"\`$cite\` (caveat)"*) : ;;
                  *)
                    echo "FAIL  $rowlabel is graded 'verified' but cites '$cite' (record verdict: ${rv:-none — dev-run or run-notes}) unmarked — a below-record citation in a verified cell must carry a '(caveat)' marker so no playbook provenance line rests on it (§7 rule 2)"
                    fail=1
                    ;;
                esac
              fi
              ;;
          esac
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
        elif [ "$grade" = "verified" ]; then
          # In a `verified` cell every citation reads as provenance unless it says otherwise, so
          # a below-record verdict must be marked `(caveat)` — the marker is what stops a
          # playbook author pulling the wrong citation into a `provenance:` line (§7 rule 2).
          v="$(verdict_of "$cite")"
          case "$v" in
            confirmed|diverged) load_bearing=$((load_bearing + 1)) ;;
            *)
              case "$evidence" in
                *"\`$cite\` (caveat)"*) : ;;
                *)
                  echo "FAIL  $rowlabel is graded 'verified' but cites '$cite' (verdict: $v) unmarked — a below-record citation in a verified cell must carry a '(caveat)' marker so no playbook provenance line rests on it (§7 rule 2)"
                  fail=1
                  ;;
              esac
              ;;
          esac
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
  if [ "$grade" = "verified" ] && [ "$load_bearing" -eq 0 ]; then
    echo "FAIL  $rowlabel is graded 'verified' but carries no load-bearing citation — a verified binding needs at least one committed-record confirmed/diverged verdict behind it (§7 rule 2); caveats alone do not verify anything"
    fail=1
  fi
done < "$GOALS_FILE"

# --- structural completeness ------------------------------------------------------------------
# A goal that lost its binding table says nothing a playbook can install or verify — and, the
# mechanical half, the per-harness completeness rule above (V5: every supported harness gets a
# row, `unbound` being the honest answer) then has nothing to run over and passes vacuously.
# Checked per `### G<n> ` section. The Serves-line half of this check was retired 2026-08-23
# (see the header): a goal citing no opinion is a defect the audit judges, not one a script gates.
goal_id=""
have_bindings=0
report_goal_structure() {
  [ -n "$goal_id" ] || return 0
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
      have_bindings=0
      ;;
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
