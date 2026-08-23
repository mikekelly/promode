#!/usr/bin/env bash
# Guardrail: asserts every row in the harness register and the model register (§2a of
# docs/design/2026-08-20-multiharness-architecture.md) RESOLVES against the record it cites —
# because a citation into a superseded, renamed or typo'd record rots with no signal at all
# (§8-C6): the row goes on reading as evidence-backed while the evidence it names is gone, and
# prose discipline alone is what failed every time this repo turned a rule into a check.
#
# For every row this checks:
#   - the row parses to the documented column count (slug|claim|citation|verified-as-of|verdict
#     for the harness register; slug|class|claim|citation|verified-as-of|verdict for the model
#     register) — a stray `|` inside a field corrupts the shape and fails the row
#   - the citation's file exists under REPO_ROOT
#   - the citation's fragment resolves inside that file:
#       * for docs/model-performance-sources.md, the fragment must match one of that file's
#         markdown headings (GFM-style slugified) — this is what makes a performance row citing
#         an org absent from the sources node an integrity FAILURE (§2a: "a row citing an org
#         absent from the sources node is an integrity-checker failure")
#       * for every other cited file (a findings/run-notes record), the fragment (a probe id)
#         must appear literally in the file — "the named record exists and contains the probe
#         id" (§2a), not full anchor-slug resolution, because run-notes provisional rows table
#         their probes without individual headings
#   - verdict is one of the record's own vocabulary: confirmed / diverged / inconclusive /
#     manual-only / provisional (§2a, §7) — a word outside it is a verdict nothing downstream can
#     read, and `check-goal-citations.sh` / `check-playbook-citations.sh` both resolve their
#     load-bearing-vs-caveat decisions off this cell
#   - the model register's class column is one of: mechanism / performance / docs-read /
#     calibration (C7a) — the class selects which resolution branch above applies
#
# RETIRED 2026-08-23 — task 94, under F11 `conformance-is-judged` (owner ruling 14, 2026-08-22;
# guard-triage addendum 2026-08-23, "Follow all your recommendations"). One rule is gone, quoted
# verbatim rather than deleted (M3) because THE POLICY ITSELF STANDS — only its enforcer moved:
#   "verified-as-of is present and well-formed (non-empty, no stray `|`)"
# Every row still carries a currency stamp, and the decay-axis discipline in both registers'
# headers still says what it means. But a stamp's presence is conformance to the currency policy,
# not a mechanical fact with a silent failure mode: a blank or stale cell is visible in the row to
# any agent reading it, nothing resolves differently because of it, and the thing that actually
# decays — whether the stamp is still TRUE of the current harness or model — was never checkable
# here anyway. Currency is judged by the audit and the re-probe flow in context
# (`methodology/agents/auditor.md` dimension 3's inverse finding;
# `runbooks/re-probe-the-harness.md`). A stray `|` is still caught, by the column-count rule
# above: it shifts every field one column left, so the citation and verdict this guard resolves
# stop being the ones the row states.
# On "index-integral" (the framing this header opened with until today): the phrase described a
# rule this script has never carried — nothing here walks the findings records to require a row
# per record. The direction it does check, and keeps, is row → record.
#
# REPO_ROOT / HARNESS_REGISTER / MODEL_REGISTER exist for the test harness
# (test-check-register-integrity.sh); default to this repo's real registers. Exit 1 on any
# violation.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="${REPO_ROOT:-$(cd "$DIR/.." && pwd)}"
HARNESS_REGISTER="${HARNESS_REGISTER:-$REPO_ROOT/methodology/docs/harness-register.md}"
MODEL_REGISTER="${MODEL_REGISTER:-$REPO_ROOT/methodology/docs/model-register.md}"

VERDICT_VOCAB="confirmed diverged inconclusive manual-only provisional"
CLASS_VOCAB="mechanism performance docs-read calibration"

fail=0
checked=0

trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

# slugify <text> — GFM-ish: lowercase, strip a leading heading marker, non-alnum runs -> '-',
# trim leading/trailing '-'.
slugify() {
  printf '%s' "$1" \
    | tr '[:upper:]' '[:lower:]' \
    | sed -E 's/^#+[[:space:]]*//' \
    | sed -E 's/[^a-z0-9]+/-/g' \
    | sed -E 's/^-+//; s/-+$//'
}

vocab_has() {
  local needle="$1" hay="$2" w
  for w in $hay; do [ "$w" = "$needle" ] && return 0; done
  return 1
}

# extract_backtick <field> — first backtick-delimited span in a table cell, or empty.
extract_backtick() {
  printf '%s' "$1" | sed -n 's/.*`\([^`]*\)`.*/\1/p'
}

# resolve_citation <citation-cell> <row-label> — validates the `<file>#<fragment>` pointer this
# row's evidence lives at.
resolve_citation() {
  local raw="$1" label="$2"
  local cite; cite="$(extract_backtick "$raw")"
  if [ -z "$cite" ]; then
    echo "FAIL  $label: citation has no backtick-quoted \`<file>#<fragment>\` pointer"
    return 1
  fi
  case "$cite" in
    *'#'*) : ;;
    *)
      echo "FAIL  $label: citation '$cite' has no '#<fragment>'"
      return 1
      ;;
  esac
  local file="${cite%%#*}" frag="${cite#*#}"
  local abspath="$REPO_ROOT/$file"
  if [ ! -f "$abspath" ]; then
    echo "FAIL  $label: citation file does not exist — $file"
    return 1
  fi
  if [ "$file" = "docs/model-performance-sources.md" ]; then
    local fragslug; fragslug="$(slugify "$frag")"
    local found=0 heading hslug
    while IFS= read -r heading; do
      hslug="$(slugify "$heading")"
      if [ "$hslug" = "$fragslug" ]; then found=1; break; fi
    done < <(grep -E '^#{1,6}[[:space:]]' "$abspath")
    if [ "$found" -ne 1 ]; then
      echo "FAIL  $label: source entry '$frag' not found in $file (a performance row citing an org absent from the sources node is index drift)"
      return 1
    fi
  else
    if ! grep -qF -- "$frag" "$abspath"; then
      echo "FAIL  $label: probe id '$frag' not found in $file (record superseded, or the row typo'd)"
      return 1
    fi
  fi
  return 0
}

# process_register <file> <field-count> <register-label> — shared row loop. field-count is the
# documented column count (5 for the harness register, 6 for the model register — see the
# header). Rows are the lines between the REGISTER-ROWS markers that carry a backtick citation
# (the header and the `---` separator carry none, so this is enough to skip them without a
# fragile line-position assumption).
process_register() {
  local file="$1" fieldcount="$2" label="$3"
  if [ ! -f "$file" ]; then
    echo "FAIL  $label: register file does not exist — $file"
    fail=1
    return
  fi
  local in_table=0 line
  while IFS= read -r line; do
    case "$line" in
      *'<!-- REGISTER-ROWS:START -->'*) in_table=1; continue ;;
      *'<!-- REGISTER-ROWS:END -->'*) in_table=0; continue ;;
    esac
    [ "$in_table" -eq 1 ] || continue
    case "$line" in
      *'`'*) : ;;
      *) continue ;;
    esac

    IFS='|' read -ra cells <<< "$line"
    # a well-formed row of N documented columns splits (with the leading pipe) into N+1 array
    # elements — cells[0] is the empty string before the leading pipe, cells[1..N] are the
    # fields; bash's `read -ra` drops the trailing empty field after the closing pipe.
    local want=$((fieldcount + 1))
    if [ "${#cells[@]}" -ne "$want" ]; then
      echo "FAIL  $label: row does not parse to $fieldcount columns (found $((${#cells[@]} - 1))) — a stray '|' inside a field, or a malformed row: $line"
      fail=1
      checked=$((checked + 1))
      continue
    fi

    local slug; slug="$(trim "${cells[1]}")"
    local rowlabel="$label $slug"
    checked=$((checked + 1))

    local citation_idx verdict_idx class_idx=""
    if [ "$fieldcount" -eq 5 ]; then
      citation_idx=3; verdict_idx=5
    else
      class_idx=2; citation_idx=4; verdict_idx=6
    fi

    if [ -n "$class_idx" ]; then
      local class; class="$(trim "${cells[$class_idx]}")"
      if ! vocab_has "$class" "$CLASS_VOCAB"; then
        echo "FAIL  $rowlabel: class '$class' not in {$CLASS_VOCAB}"
        fail=1
      fi
    fi

    if ! resolve_citation "${cells[$citation_idx]}" "$rowlabel"; then
      fail=1
    fi

    local verdict; verdict="$(trim "${cells[$verdict_idx]}")"
    if ! vocab_has "$verdict" "$VERDICT_VOCAB"; then
      echo "FAIL  $rowlabel: verdict '$verdict' not in {$VERDICT_VOCAB}"
      fail=1
    fi
  done < "$file"
}

process_register "$HARNESS_REGISTER" 5 "harness-register"
process_register "$MODEL_REGISTER" 6 "model-register"

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ register-integrity check failed ($checked row(s) checked)"
  exit 1
fi
echo "✓ all $checked register row(s) resolve to the record they cite"
