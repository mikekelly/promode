#!/usr/bin/env bash
# Guardrail: every per-goal block in every `playbooks/*.md` cites what it claims to cite.
#
# WHY: a playbook is the last link of the traceability spine (register opinion → delivery goal →
# playbook block → verify step → alignment-node status, §2 of
# docs/design/2026-08-20-multiharness-architecture.md), and it is the only link a *consumer* ever
# reads. Its ends rot silently, in three directions:
#   - a block heading naming a goal id or slug that goals/GOALS.md no longer carries points a
#     consumer at an objective that has been renumbered, renamed or cut — and the block still
#     reads as authoritative;
#   - a block citing no harness- or model-register fact at all is describing a mechanism nobody
#     measured — §2's "smuggled-in claim" defect, one layer further down than GOALS.md;
#   - a block citing a fact the register grades `manual-only` / `inconclusive` / `provisional`
#     without ever saying so reads as measured, which is exactly the laundering the per-fact
#     currency discipline exists to prevent — and the playbook is the surface where somebody
#     acts on it.
# A missing block is the fourth: an omitted goal reads as "not applicable" where the honest
# answer is a named gap (V5), which is why completeness is checked and not just resolution.
#
# WHAT IT DELIBERATELY DOES NOT CHECK: the block's internal shape. The ratified block answers
# five questions (goal / known hazards / how to verify by external evidence / reference
# implementation(s) / realisation rule — architecture §0.4), but each playbook is written by a
# different task against a different harness and they legitimately word those labels
# differently. Pinning one wording would make this guard a style enforcer that fails on prose,
# and the thing actually worth mechanising is the citation integrity above. The five-part shape
# stays a review matter.
#
# Generic over `playbooks/*.md` by construction: a per-harness checker would be three checkers
# rotting at three rates. The goal set is read from goals/GOALS.md and the slug set from the two
# analysis registers — nothing is hardcoded here, so a renumbered goal or a renamed row fails
# the build instead of drifting.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="${REPO_ROOT:-$(cd "$DIR/.." && pwd)}"
PLAYBOOKS_DIR="${PLAYBOOKS_DIR:-$REPO_ROOT/playbooks}"
GOALS_FILE="${GOALS_FILE:-$REPO_ROOT/goals/GOALS.md}"
HARNESS_REGISTER="${HARNESS_REGISTER:-$REPO_ROOT/methodology/docs/harness-register.md}"
MODEL_REGISTER="${MODEL_REGISTER:-$REPO_ROOT/methodology/docs/model-register.md}"

fail=0
checked=0
blocks_seen=0

flag() { echo "FAIL  $1"; fail=1; }

backticked() { printf '%s\n' "$1" | grep -o '`[^`]*`' | tr -d '`'; }

# --- the goal set ------------------------------------------------------------------------------
# `### G<n> \`<slug>\` — …` in GOALS.md, emitted as `<id>\t<slug>`. Read, never hardcoded: the
# guard has to fail when a goal is renumbered, which it cannot do if it carries its own copy.
goal_pairs() {
  grep -E '^### G[0-9]+ `' "$GOALS_FILE" | awk '{
    id = $2
    if (match($0, /`[^`]*`/)) { slug = substr($0, RSTART + 1, RLENGTH - 2); print id "\t" slug }
  }'
}

# --- the register slug set ---------------------------------------------------------------------
register_rows() {
  local f
  for f in "$HARNESS_REGISTER" "$MODEL_REGISTER"; do
    [ -f "$f" ] || continue
    awk -F'|' '
      /REGISTER-ROWS:START/ { inrows = 1; next }
      /REGISTER-ROWS:END/   { inrows = 0; next }
      inrows && /^\|/ && NF > 2 {
        slug = $2; gsub(/^[ \t]+|[ \t]+$/, "", slug)
        if (slug == "slug" || slug ~ /^-*$/) next
        # The verdict is the last populated column: 7 where the model register\x27s extra `class`
        # column widens the row, 6 otherwise. Keyed off row width, as check-goal-citations.sh is.
        col = (NF >= 8) ? 7 : 6
        v = $col; gsub(/^[ \t]+|[ \t]+$/, "", v)
        print slug "\t" v
      }
    ' "$f"
  done
}

verdict_of() {
  printf '%s\n' "$REGISTER_ROWS" | awk -F'\t' -v s="$1" '$1 == s { print $2; exit }'
}

# --- raw record citations ----------------------------------------------------------------------
# A playbook for a harness whose facts have not been minted as register rows yet has nothing but
# raw record ids to cite (`cx#07-…`), which is legal in goals/GOALS.md under the same rule and for
# the same reason. So a raw id counts as a citation here — but it must RESOLVE, exactly as the
# goals layer resolves it: the shorthand is looked up in GOALS.md's own self-describing map, and
# the probe id must literally appear in the record. Reusing that map rather than a second copy is
# what keeps a moved record one edit in one place.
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

# record_verdict <abs-record-path> <probe-id> — the verdict a findings record states for one probe,
# read from that probe's own section. A run-notes file has no such section (its rows are
# `[DEV-RUN]`, below record grade by construction), so this correctly reports nothing for it
# rather than reading the word "confirmed" out of a dev-run table.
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

# below_record_is_marked <block> <citation> <verdict> — is the block honest about a citation the
# evidence grades below record? Either the verdict word itself appears in the block, or the
# corpus's existing marker for exactly this does: goals/GOALS.md marks such a citation `(caveat)`,
# and a playbook inheriting that word is citing the convention, not minting a rival one (K5). The
# check is block-scoped rather than line-scoped because the honest signal legitimately lands in
# the hazards bullet, the reference line, or the verify paragraph depending on which of those the
# fact bears on.
below_record_is_marked() {
  case "$1" in
    *"$3"*|*caveat*) return 0 ;;
    *) return 1 ;;
  esac
}

slug_known() {
  printf '%s\n' "$REGISTER_ROWS" | awk -F'\t' -v s="$1" '$1 == s { found = 1 } END { exit !found }'
}

[ -f "$GOALS_FILE" ] || { echo "FAIL  goals file does not exist — $GOALS_FILE"; exit 1; }
GOAL_PAIRS="$(goal_pairs)"
SHORTHANDS="$(record_shorthands)"
REGISTER_ROWS="$(register_rows)"

# A guard whose input sets are empty passes everything while checking nothing — the failure a
# reader cannot distinguish from a real green. Refuse to run rather than report one.
[ -n "$GOAL_PAIRS" ] || { echo "FAIL  no goals parsed from $GOALS_FILE — every block would resolve vacuously"; exit 1; }
[ -n "$REGISTER_ROWS" ] || { echo "FAIL  no register rows parsed — every citation would resolve vacuously"; exit 1; }

slug_for_goal() {
  printf '%s\n' "$GOAL_PAIRS" | awk -F'\t' -v id="$1" '$1 == id { print $2; exit }'
}

shopt -s nullglob
playbooks=("$PLAYBOOKS_DIR"/*.md)
shopt -u nullglob

if [ "${#playbooks[@]}" -eq 0 ]; then
  # Not a failure: *which* playbooks should exist is INSTALL.md's claim, and it carries its own
  # honest note about the ones that do not. This guard's remit is the ones that do.
  echo "✓ check-playbook-citations: no playbooks/*.md yet — nothing to check"
  exit 0
fi

for pb in "${playbooks[@]}"; do
  rel="${pb#$REPO_ROOT/}"

  # --- block inventory ---------------------------------------------------------------------
  # A per-goal block is a level-2 or level-3 heading opening `G<n> \`slug\``. Both levels are
  # accepted because a playbook may or may not group its blocks under a parent section, and that
  # is a document-structure choice, not a traceability property.
  seen_ids=""
  while IFS= read -r line; do
    case "$line" in '## G'*|'### G'*) : ;; *) continue ;; esac
    gid="$(printf '%s' "$line" | awk '{print $2}')"
    case "$gid" in G[0-9]*) : ;; *) continue ;; esac
    blocks_seen=$((blocks_seen + 1))
    gslug="$(printf '%s' "$line" | grep -o '`[^`]*`' | head -1 | tr -d '`')"
    want="$(slug_for_goal "$gid")"
    checked=$((checked + 1))
    if [ -z "$want" ]; then
      flag "$rel has a block for '$gid', which is not a goal in ${GOALS_FILE#$REPO_ROOT/} — a block naming a cut or renumbered goal still reads as authoritative"
    elif [ -z "$gslug" ]; then
      flag "$rel's $gid block heading carries no backticked slug — id and slug are cited together so a renumber on one side or a rename on the other fails loudly"
    elif [ "$gslug" != "$want" ]; then
      flag "$rel's $gid block cites slug '$gslug' but ${GOALS_FILE#$REPO_ROOT/} heads $gid with '$want' — one of the two moved"
    fi
    case "$seen_ids" in
      *"<$gid>"*) flag "$rel has more than one block for $gid — two blocks for one goal means two answers to 'how is this realised here', and nothing says which wins" ;;
    esac
    seen_ids="$seen_ids<$gid>"
  done < "$pb"

  # Completeness: `unbound` is a legal state for a block; silence is not (V5).
  while IFS=$'\t' read -r gid gslug; do
    [ -n "$gid" ] || continue
    checked=$((checked + 1))
    case "$seen_ids" in
      *"<$gid>"*) : ;;
      *) flag "$rel has no block for $gid \`$gslug\` — every goal gets a block, including one this harness cannot realise (V5)" ;;
    esac
  done <<< "$GOAL_PAIRS"

  # --- per-block citations ---------------------------------------------------------------------
  # Block boundary is defined once, in awk: the next level-2-or-3 heading ends it.
  while IFS= read -r gid; do
    [ -n "$gid" ] || continue
    block="$(awk -v id="$gid" '
      $0 ~ ("^###? " id " ") { inblk = 1; print; next }
      inblk && /^###? / { exit }
      inblk { print }
    ' "$pb")"
    [ -n "$block" ] || continue

    cites=0
    while IFS= read -r span; do
      [ -n "$span" ] || continue
      v=""
      if slug_known "$span"; then
        cites=$((cites + 1))
        v="$(verdict_of "$span")"
      elif [ "${span#*#}" != "$span" ]; then
        # A raw record citation. Resolve it the way the goals layer resolves one: the record must
        # exist and must literally contain the probe id. An unresolvable one is a citation that
        # looks like provenance and is not — the worst kind, because it reads as checked.
        key="${span%%#*}"; frag="${span#*#}"
        path="$(lookup_shorthand "$key")"
        # An unknown key is not a broken citation, it is prose that happens to contain a `#` — a
        # GitHub issue reference, a URL fragment, an anchor. Only a key the shorthand map knows is
        # a claim of provenance, and only those are held to one; the discriminator has to be the
        # map rather than the punctuation, or the guard starts failing on ordinary writing.
        [ -n "$path" ] || continue
        checked=$((checked + 1))
        if [ ! -f "$REPO_ROOT/$path" ]; then
          flag "$rel's $gid block cites '$span' — the record $path does not exist"
          continue
        elif ! grep -qF -- "$frag" "$REPO_ROOT/$path"; then
          flag "$rel's $gid block cites probe id '$frag', which does not appear in $path (record superseded, or the citation typo'd)"
          continue
        fi
        cites=$((cites + 1))
        v="$(record_verdict "$REPO_ROOT/$path" "$frag")"
        [ -n "$v" ] || v="dev-run"   # a run-notes id has no verdict section: below record by construction
      else
        continue
      fi
      case "$v" in
        confirmed|diverged) : ;;
        *)
          # A below-record fact must be named as such *in the block that uses it*: the block is
          # where a reader decides whether to act, and a verdict recorded only on a register row
          # two hops away is a verdict nobody reads at the point of action (§7 rule 2's honesty,
          # aimed at the surface that actually executes).
          checked=$((checked + 1))
          below_record_is_marked "$block" "$span" "$v" || \
            flag "$rel's $gid block cites \`$span\`, whose evidence is graded '$v', with neither that word nor a 'caveat' marker anywhere in the block — an unmarked below-record fact reads as a measured one"
          ;;
      esac
    done < <(backticked "$block")
    checked=$((checked + 1))
    [ "$cites" -gt 0 ] || flag "$rel's $gid block cites no register slug and no resolving record id — a block resting on no recorded fact is an assertion with no provenance (§7)"
  done <<< "$(printf '%s\n' "$seen_ids" | tr '<' '\n' | tr -d '>' | grep -E '^G[0-9]+$')"
done

if [ "$blocks_seen" -eq 0 ]; then
  echo "FAIL  ${#playbooks[@]} playbook(s) found but not one per-goal block — a playbook with no blocks is a stub the guard would otherwise pass silently"
  exit 1
fi

if [ "$fail" -ne 0 ]; then
  echo "✗ playbook citations do not resolve"
  exit 1
fi
echo "✓ check-playbook-citations: ${#playbooks[@]} playbook(s), $blocks_seen block(s), $checked assertion(s)"
