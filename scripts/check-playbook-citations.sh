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
#   - (RETIRED 2026-08-23, see below) a block citing no harness- or model-register fact at all;
#   - a block citing a fact the register grades `manual-only` / `inconclusive` / `provisional`
#     without ever saying so reads as measured, which is exactly the laundering the per-fact
#     currency discipline exists to prevent — and the playbook is the surface where somebody
#     acts on it.
# A missing block is the fourth: an omitted goal reads as "not applicable" where the honest
# answer is a named gap (V5), which is why completeness is checked and not just resolution.
#
# RETIRED 2026-08-23 — task 94, under F11 `conformance-is-judged` (owner ruling 14, 2026-08-22;
# guard-triage addendum 2026-08-23, "Follow all your recommendations"). One rule is gone, quoted
# verbatim rather than deleted (M3) because THE RULE ITSELF STANDS — only its enforcer moved:
#   "$rel's $gid block cites no register slug and no resolving record id — a block resting on no
#    recorded fact is an assertion with no provenance (§7)"
# A block resting on no measurement is still a defect. But "every block must cite" is conformance
# to the traceability opinion, not a mechanical fact with a silent failure mode: an uncited block
# reads as uncited to any agent reading it, and nothing downstream mis-executes because of it.
# The audit judges it in context (`methodology/agents/auditor.md` dimension 3's inverse finding).
# Kept, because each rots silently: every RESOLUTION rule (a renamed/mistyped slug, a family glob,
# a probe id the record no longer carries, a block heading naming a cut or renumbered goal) and
# the measured-vs-`manual-only` disclosure rule, where an undisclosed below-record fact reads as
# measured at the surface someone acts on.
# NAMED CONSEQUENCE, not overlooked: the retired rule was also what made three CLASSIFICATION
# decisions observable — a GitHub-style `#`-ref, a backticked shell invocation and an opinion-
# register slug each count as prose rather than provenance, and until now a block resting on one
# of them alone failed. Their fixtures survive in the test asserting the other half (none of the
# three is mis-flagged as a broken citation); that a block rests on no measurement is now read,
# not counted.
# Deliberately NOT retired with it, and out of the accepted split's scope: the per-goal block
# completeness rule (every goal in GOALS.md gets a block in every playbook, V5). A missing block
# does not merely go uncited — every per-block rule above then has nothing to run over for that
# goal, so its absence makes the rest of this guard vacuous rather than merely unstated.
#
# WHAT IT DELIBERATELY DOES NOT CHECK: the block's internal shape. The ratified block answers
# five questions (goal / known hazards / how to verify by external evidence / reference
# implementation(s) / realisation rule — architecture §0.4), but each playbook is written by a
# different task against a different harness and they legitimately word those labels
# differently. Pinning one wording would make this guard a style enforcer that fails on prose,
# and the thing actually worth mechanising is the citation integrity above. The five-part shape
# stays a review matter.
#
# THE NAMESPACE SET IS DERIVED, NOT LISTED (task 78 item 3; task 72's reviewer). Round 1 pattern-
# matched `cc-`/`cx-`/`gk-` only and declined to widen, on the grounds that `codex-`/`grok-`/`per-`
# are also ordinary hyphenated English and a guard that fails on writing gets switched off. Two
# things made that trade wrong: both real `codex-*` rows ARE cited (playbooks/codex.md), and so are
# `grok-`, `haiku-`, `sonnet-` and `per-model-…` rows — so the un-covered namespaces were not a
# hypothetical corner, they were most of the register that is not Claude Code. The set is now the
# first hyphen-token of every slug the two registers actually carry, plus `cx-`/`gk-` reserved for
# the record namespaces that have no rows yet. That inverts the maintenance cost: adding a harness
# needs no edit here, and the English-collision worry is answered by measurement rather than by
# assumption — every backticked `codex-`/`grok-`/`haiku-`/`sonnet-`/`per-` span in the shipped
# playbooks today is a real row (checked), and one that is not is a citation nobody can resolve,
# which is the thing this guard exists to say out loud.
#
# WHITESPACE INSIDE A CITATION IS NORMALISED FIRST, BUT ONLY WHERE IT COULD BE A WRAP. This corpus
# hard-wraps at 100 columns and a long slug can land across the wrap INSIDE its own backticks
# (playbooks/codex.md:101-102 carries a span in exactly that shape). The unit folder joins
# continuation lines with a space, so such a citation arrived as
# `cc-import-silent- drop-missing-target` — matching no row and no namespace pattern, and falling
# through to "ordinary inline code". A broken one then stopped being caught and a below-record one
# stopped needing its disclosure, both because of where a line happened to end. Markdown renders
# that break as a space; the guard removes it before matching.
#
# THE DIRECTION IS THE DISCRIMINATOR (round 2 — the first version of this normalisation was a
# defect, and it is worth saying how). Stripping ALL whitespace made
# `` `codex --version` `` collapse into `codex--version`: slug-shaped in a derived namespace,
# resolving to no row, FAIL. Neither change on its own did that — normalisation manufactured the
# shape and the widened namespace set recognised it — and a playbook is full of shell invocations,
# so the pair would have failed the Grok playbook on its first day. That is precisely the outcome
# task 72 declined the widening to avoid: a guard that fails on writing gets switched off.
#   - a WRAP breaks AFTER a hyphen — `demo-solid- fact` — because that is where a long slug can
#     legally be split;
#   - a FLAG is a hyphen AFTER whitespace — `--version`, `-v`, `--trust --print`.
# So a span containing whitespace-then-hyphen is never a wrapped slug, and is left exactly as
# written (spaces and all), which means it matches nothing and reads as the prose it is. Keeping
# normalisation for everything else is what preserves the round-1 property: a MISTYPED slug split
# across the wrap is still caught.
#
# THE THIRD REGISTER. A playbook legitimately cites OPINION-register slugs by name, and one of them
# — `per-area-mirror` (T25) — begins with a token the model register mints as a namespace, via
# `per-model-context-windows-manual`. Resolving against the opinion register too is the explicit
# decision (the alternative, excluding the `per-` namespace, would have bought the same silence for
# a mistyped `per-model-…` row). A span that resolves there is a name that exists, cited correctly:
# it is treated as prose and is not read as a hazard citation (until 2026-08-23 it also did not
# count toward the retired cites>0 rule, for the same reason: an opinion is not a measurement).
#
# ACCEPTED RESIDUAL, decided rather than overlooked: a span with NO whitespace whose first token is
# a namespace and which resolves to nothing still FAILS even when it is plainly prose — `codex-cli`
# is the live example (it survives today only because the version number beside it carries dots).
# By shape it is indistinguishable from a renamed row, which is the whole thing this branch exists
# to catch, and the author's fix is one keystroke: drop the backticks, or write "Codex CLI". Widening
# the exemption to short spans would retire typo detection for short slugs, so it is not done.
# Pinned by a fixture in the test, so the next reader knows it was a call.
#
# A SECOND, NARROWER RESIDUAL, mirror-image of the one above: a slug split BEFORE its hyphen by
# the 100-column hard wrap (`demo-solid -fact` — the same shape as a flag) reads as prose and used
# to pass with NO signal at all, even for a real citation, as long as the block carried other real
# citations beside it (the codex-cli residual above at least fails loudly; this one said nothing).
# CLOSED for the case that matters most — a VALID slug broken this way now resolves, by trying the
# collapsed form against the known row set before falling back to the flag-preserving heuristic
# (see `normalise_span`'s own comment for the mechanism and why it cannot reopen the
# `codex --version` false positive). NOT closed for a MISTYPED citation wrapped the same way:
# closing that would mean giving up the space-then-hyphen guard entirely, which is the exact
# regression the shell-invocation negative control below exists to prevent — so a typo that lands
# on a before-hyphen wrap still passes silently, unlike every other typo class this file catches.
# Pinned by two fixtures in the test: one now resolves, one still doesn't.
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
OPINION_REGISTER="${OPINION_REGISTER:-$REPO_ROOT/methodology/docs/opinion-register.md}"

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

# below_record_is_marked <scrubbed-unit-text> <verdict> <unit> <span> — is this citation disclosed
# as below record, at the point it is cited? Two accepted forms, and no third: the verdict word
# itself somewhere in the unit's non-citation prose, or goals/GOALS.md's ratified `(caveat)` marker
# in the exact adjacent shape that doc's own guard requires. A playbook inheriting that marker is
# citing the convention (K5); inheriting it in a looser shape is minting a rival one.
#
# WHAT THE SCOPE IS, AND WHY IT IS NOT THE BLOCK. The text searched is the enclosing markdown UNIT
# — one bullet, or one paragraph — with the text of every resolved citation REMOVED. Three holes
# in the round-1 block-wide search close on exactly those two properties:
#   - removing the citations' own text is what stops a citation marking itself. Round 1 searched
#     the whole block for the verdict word, and `cc-verify-skill-bundling-inconclusive` carries
#     "inconclusive" *inside its own slug*, so the row that holds G13's entire grade could be
#     cited with every hedge stripped out and the guard stayed green;
#   - removing OTHER citations' text too stops one below-record slug supplying the marker word for
#     a different one that has no disclosure of its own;
#   - unit scope, not block scope, is what stops a single `(caveat)` in a reference paragraph
#     licensing four unmarked `manual-only` citations in the hazards bullets above it. GOALS.md's
#     rule is adjacency, and this is adjacency at the granularity markdown actually has.
# Within one unit the marker is accepted before or after the citation, and one marker legitimately
# covers a comma-list of citations that share a verdict — that is a single act of disclosure in a
# single sentence, which is the thing the rule is asking for.
below_record_is_marked() {
  local scrubbed="$1" verdict="$2" unit="$3" span="$4"
  # The verdict word itself, anywhere in the unit's non-citation prose — the natural disclosure,
  # in whatever wording and formatting the author chose ("(manual-only)", "is **`inconclusive`**").
  case "$scrubbed" in *"$verdict"*) return 0 ;; esac
  # Or goals/GOALS.md's ratified marker, in the exact adjacent form its own guard requires:
  # `` `<cite>` (caveat) ``. Inheriting the convention means inheriting its shape too — the bare
  # word "caveat" loose in a sentence was the round-1 loosening, and it let "with
  # `cc-fanout-notification-bubbling-manual` as its caveat" pass while never naming the verdict a
  # reader has to act on.
  case "$unit" in *"\`$span\` (caveat)"*) return 0 ;; esac
  return 1
}

# units <block> — the block re-emitted one UNIT per line: a bullet (with its wrapped continuation
# lines folded in) or a paragraph. Folding is what keeps the 100-column hard wrap this corpus uses
# from splitting a citation away from its own marker, which a line-scoped rule would misread as an
# undisclosed fact.
units() {
  printf '%s\n' "$1" | awk '
    function flush() { if (u != "") print u; u = "" }
    /^[ \t]*$/                { flush(); next }
    /^[ \t]*[-*] /            { flush(); u = $0; next }
    { u = (u == "" ? $0 : u " " $0) }
    END { flush() }
  '
}

slug_known() {
  printf '%s\n' "$REGISTER_ROWS" | awk -F'\t' -v s="$1" '$1 == s { found = 1 } END { exit !found }'
}

# The namespace prefixes a slug-shaped span is judged against: every first hyphen-token the two
# registers actually use, plus the two record namespaces that have no rows yet (`cx-`, `gk-`) so a
# planted `cx-…` is still caught. Emitted as an alternation for one grep -E.
namespace_pattern() {
  printf '%s\n' "$REGISTER_ROWS" | cut -f1 | sed -E 's/-.*//' | grep -E '^[a-z0-9]+$' \
    | cat - <(printf 'cx\ngk\n') | sort -u | paste -sd'|' -
}

# The OPINION register's slugs — the names a playbook cites when it says which opinion a step
# serves. Read from the id column only (the first `|` field), never the whole file, so this stays a
# list of slugs rather than every backticked token in a 700-line document. A missing file is not
# fatal: without it a colliding opinion slug simply flags, which is the loud direction to fail in.
opinion_slugs() {
  [ -f "$OPINION_REGISTER" ] || return 0
  awk -F'|' '/^\|/ && NF > 2 { print $2 }' "$OPINION_REGISTER" \
    | grep -o '`[^`]*`' | tr -d '`' \
    | grep -E '^[a-z0-9]+(-[a-z0-9]+)+$' | sort -u
}

opinion_slug_known() {
  printf '%s\n' "$OPINION_SLUGS" | grep -qxF -- "$1"
}

# A citation with internal whitespace is one the 100-column wrap split; markdown renders that break
# as a space and the slug never contained one. Strip it before every match — resolution, namespace
# shape, glob shape and record-id split all read the normalised form, or the wrap decides which
# rule applies.
#
# EXCEPT where the whitespace cannot have come from a wrap: a wrap breaks AFTER a hyphen, a flag is
# a hyphen AFTER whitespace (see the header). A span carrying whitespace-then-hyphen is a shell
# invocation, not a split slug, and is returned untouched — spaces and all — so it matches nothing
# and reads as prose.
#
# THAT ASSUMPTION HAS A NAMED, PARTLY-CLOSED GAP: nothing guarantees a wrap always lands AFTER a
# hyphen. One landing one character earlier produces the identical shape as a flag —
# `demo-solid -fact`, indistinguishable by shape from `--version` — so the space-then-hyphen guard
# above was, until now, also swallowing a genuinely wrapped, still-valid citation as an unresolved
# miss: on a block that carried other real citations beside it, the (since-retired) cites>0 rule
# passed on the others and the broken one was never flagged, silently. CLOSED for the case that matters most —
# resolve the fully-collapsed (whitespace-stripped) form against the KNOWN ROW SET first, and only
# fall back to the flag-preserving heuristic when that resolution fails. A real row is unambiguous:
# recognising one can never reopen the `codex --version` false positive above, because an ordinary
# flag never happens to collapse onto a real slug. NOT closed for a MISTYPED citation wrapped the
# same way (`demo-solid -fakt` collapses to `demo-solid-fakt`, which resolves to no row, so this
# fallback never fires for it, and it still carries the internal space so it never reaches the
# namespace-shaped-but-unresolved branch either) — closing that corner would mean dropping the
# space-then-hyphen guard entirely, which is exactly the regression this file's own negative
# control exists to prevent. Accepted, pinned by fixtures in
# scripts/test-check-playbook-citations.sh (one closed, one still open).
normalise_span() {
  case "$1" in
    *[[:space:]]-*)
      local collapsed
      collapsed="$(printf '%s' "$1" | tr -d '[:space:]')"
      if slug_known "$collapsed"; then
        printf '%s' "$collapsed"
        return 0
      fi
      printf '%s' "$1"
      return 0
      ;;
  esac
  printf '%s' "$1" | tr -d '[:space:]'
}

[ -f "$GOALS_FILE" ] || { echo "FAIL  goals file does not exist — $GOALS_FILE"; exit 1; }
GOAL_PAIRS="$(goal_pairs)"
SHORTHANDS="$(record_shorthands)"
REGISTER_ROWS="$(register_rows)"

# A guard whose input sets are empty passes everything while checking nothing — the failure a
# reader cannot distinguish from a real green. Refuse to run rather than report one.
[ -n "$GOAL_PAIRS" ] || { echo "FAIL  no goals parsed from $GOALS_FILE — every block would resolve vacuously"; exit 1; }
[ -n "$REGISTER_ROWS" ] || { echo "FAIL  no register rows parsed — every citation would resolve vacuously"; exit 1; }
NS="$(namespace_pattern)"
OPINION_SLUGS="$(opinion_slugs)"
[ -n "$NS" ] || { echo "FAIL  derived no register namespaces — every slug-shaped span would read as prose"; exit 1; }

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

    # Walked unit by unit, and within a unit span by span, because both the resolution rule and
    # the marker rule are per-CITATION. Splitting a unit on the backtick gives alternating outside
    # / inside fields, so every odd field is a candidate citation — no regex over the prose.
    while IFS= read -r unit; do
      [ -n "$unit" ] || continue
      IFS='`' read -ra parts <<< "$unit"

      # Pass 1: classify every span in this unit, and build the marker-search text — the unit with
      # each resolved citation's own text removed (see below_record_is_marked for why).
      cited_spans=(); cited_verdicts=(); scrubbed=""
      i=0
      while [ "$i" -lt "${#parts[@]}" ]; do
        span="${parts[$i]}"
        if [ $((i % 2)) -eq 0 ]; then
          scrubbed="$scrubbed $span"
          i=$((i + 1)); continue
        fi
        i=$((i + 1))
        [ -n "$span" ] || continue
        # The wrap-normalised form is what every rule below reads (see the header): a citation
        # split across the 100-column wrap is the same citation.
        nspan="$(normalise_span "$span")"
        [ -n "$nspan" ] || { scrubbed="$scrubbed $span"; continue; }
        if slug_known "$nspan"; then
          cited_spans+=("$nspan"); cited_verdicts+=("$(verdict_of "$nspan")")
        elif printf '%s' "$nspan" | grep -qE "^($NS)-[a-z0-9-]*\*\$"; then
          # A FAMILY GLOB offered as provenance — `cc-import-*`. It names no row, so it inherits no
          # currency stamp and no verdict, while reading exactly like a citation; the rows it gestures
          # at may have been renamed, split or flipped and the glob still "resolves" to the eye.
          # Cite the rows.
          checked=$((checked + 1))
          flag "$rel's $gid block cites \`$nspan\`, a family glob rather than a row — a glob carries no verdict and no currency stamp; name the rows it stands for"
        elif printf '%s' "$nspan" | grep -qE "^($NS)-[a-z0-9-]+\$"; then
          # A span in a register NAMESPACE that resolves to no row. Round 1 skipped these
          # silently, so a block failed only when EVERY citation broke — a planted
          # `cx-agent-nesting-unavailable` (no `cx-` row exists at all) sat in a block beside two
          # good slugs and the guard stayed green. A slug-shaped span is a claim of provenance by
          # its shape, exactly as a resolvable record shorthand is, and an unresolvable one is the
          # worst kind of citation: it reads as checked. The namespaces are derived from the rows
          # themselves (see the header), so a mistyped `codex-`/`grok-`/model-register slug lands
          # here too rather than passing as prose.
          if opinion_slug_known "$nspan"; then
            # An OPINION-register slug (see the header's THIRD REGISTER note). A name that exists,
            # cited correctly — prose, not a broken hazard citation. (It was also deliberately
            # not counted toward the cites>0 rule retired 2026-08-23: an opinion is not a
            # measurement.)
            scrubbed="$scrubbed $span"
            continue
          fi
          checked=$((checked + 1))
          flag "$rel's $gid block cites \`$nspan\`, which is slug-shaped in a register namespace but resolves to no row — a renamed, mistyped or invented slug reads as provenance and is not"
        elif [ "${nspan#*#}" != "$nspan" ]; then
          # A raw record citation. Resolve it the way the goals layer resolves one: the record must
          # exist and must literally contain the probe id.
          key="${nspan%%#*}"; frag="${nspan#*#}"
          path="$(lookup_shorthand "$key")"
          # An unknown key is not a broken citation, it is prose that happens to contain a `#` — a
          # GitHub issue reference, a URL fragment, an anchor. Only a key the shorthand map knows
          # is a claim of provenance; the discriminator has to be the map rather than the
          # punctuation, or the guard starts failing on ordinary writing.
          if [ -n "$path" ]; then
            checked=$((checked + 1))
            if [ ! -f "$REPO_ROOT/$path" ]; then
              flag "$rel's $gid block cites '$nspan' — the record $path does not exist"
            elif ! grep -qF -- "$frag" "$REPO_ROOT/$path"; then
              flag "$rel's $gid block cites probe id '$frag', which does not appear in $path (record superseded, or the citation typo'd)"
            else
              rv="$(record_verdict "$REPO_ROOT/$path" "$frag")"
              # A run-notes id has no verdict section: below record by construction.
              cited_spans+=("$nspan"); cited_verdicts+=("${rv:-dev-run}")
            fi
          else
            scrubbed="$scrubbed $span"
          fi
        else
          # Ordinary inline code — a path, a key, a flag, or a marker word someone chose to set in
          # code font. It stays in the marker-search text precisely so that formatting a marker as
          # `manual-only` still counts as disclosure.
          scrubbed="$scrubbed $span"
        fi
      done

      # Pass 2: every below-record citation in this unit must be disclosed as such, in this unit.
      j=0
      while [ "$j" -lt "${#cited_spans[@]}" ]; do
        span="${cited_spans[$j]}"; v="${cited_verdicts[$j]}"; j=$((j + 1))
        case "$v" in
          confirmed|diverged) continue ;;
        esac
        # The point of action is where a reader decides whether to act on a fact; a verdict
        # recorded only on a register row two hops away is a verdict nobody reads there
        # (§7 rule 2's honesty, aimed at the surface that actually executes).
        checked=$((checked + 1))
        below_record_is_marked "$scrubbed" "$v" "$unit" "$span" || \
          flag "$rel's $gid block cites \`$span\`, whose evidence is graded '$v', with no '$v' or 'caveat' marker in the bullet or paragraph that cites it — an unmarked below-record fact reads as a measured one"
      done
    done < <(units "$block")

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
