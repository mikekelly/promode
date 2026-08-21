#!/usr/bin/env bash
# Guardrail: every claim in this repo's alignment node is true right now.
#
# WHY: the alignment node (docs/opinionate/ALIGNMENT.md, spec in docs/opinionate/alignment-node.md,
# design §3 of docs/design/2026-08-20-multiharness-architecture.md) is the ONLY place a later
# reconcile learns two things it cannot re-derive: which upstream SHA this project was last
# aligned against, and what the install actually wrote. Both claims rot silently —
#   - a manifest hash goes stale the moment an inlined artifact is edited, and a stale manifest
#     reports "no drift" for exactly the file that drifted, which is the failure M6's
#     drift-is-a-finding rule exists to prevent;
#   - a goal's binding grade copied out of goals/GOALS.md and then left behind while GOALS.md
#     moved is worse than no grade: it reads as current provenance and is not (§3's two-axis
#     rule — `binding` is upstream knowledge, cited, never restated differently);
#   - an `audited_up_to` anchor that is not an ancestor of HEAD makes C10's narrowing compute a
#     diff over history that never happened, and the reconcile then judges the wrong rows.
# Prose discipline alone is what failed every time this repo turned a rule into a check.
#
# The node's fence is deliberately FLAT (see the spec): dotted scalar keys, and the two
# collections as column-0 sequences of one-line flow mappings. That is what makes a strict parser
# 60 lines of awk-free bash with no yq dependency, while still being real YAML a consumer on
# another toolchain can parse properly.
#
# MODES:
#   (default)          check; exit 1 on any violation
#   --write-manifest   regenerate the `artifacts:` block in place from scripts/inline-map.sh and
#                      the files on disk, then exit. Run it after ./scripts/inline-methodology.sh
#                      — re-inlining changes the copies, and the manifest is a claim about them.
#
# Overrides REPO_ROOT / GOALS_FILE / NODE_FILE / METHODOLOGY_DIR / CLAUDE_DIR exist for the test
# harness (scripts/test-check-alignment-node.sh); defaults are the real tree.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="${REPO_ROOT:-$(cd "$DIR/.." && pwd)}"
GOALS_FILE="${GOALS_FILE:-$REPO_ROOT/goals/GOALS.md}"
NODE_FILE="${NODE_FILE:-$REPO_ROOT/docs/opinionate/ALIGNMENT.md}"
INSTALL_FILE="${INSTALL_FILE:-$REPO_ROOT/INSTALL.md}"
METHODOLOGY_DIR="${METHODOLOGY_DIR:-$REPO_ROOT/methodology}"
CLAUDE_DIR="${CLAUDE_DIR:-$REPO_ROOT/.claude}"
. "$DIR/inline-map.sh"

# An unrecognised first argument FAILS. It must not fall through to check mode: `--write-manfiest`
# printing "✓ alignment node verified" while writing nothing is the same silent-typo hazard the
# fence's closed key vocabulary exists to close, one layer up.
MODE="${1:-check}"
case "$MODE" in
  check|--write-manifest) : ;;
  *) echo "FAIL  unrecognised argument '$MODE' — usage: $(basename "$0") [--write-manifest]"; exit 2 ;;
esac

# §3's two vocabularies. `binding` is not listed here: it is never authored in the node, only
# copied from goals/GOALS.md, and this guard compares it there.
# `blocked-provisional` is RETIRED (rev 8 §0.3(b), task 71): nothing blocks on a reference's
# grade any more — a provisional reference is copied-or-derived and then externally verified like
# any other — so the token is no longer legal here; its cases are covered by
# `installed-unverified` plus the mandatory `note:`.
# `met-no-artifact` (task 77, closing task 74's finding I-7) is the word for a goal REALISED here
# with nothing installed to carry it — the playbook's own instruction for a consumer's G2 ("record
# the goal as met by the audit's fetch lane, with a `note:`"). Without it the first real consumer
# had to write `installed-unverified`, which says a carrier is in place and unexercised when
# nothing is in place and nothing is pending: the two-axis rule (§3) reduced to a shrug. It takes
# the same mandatory `note:` as `blocked-user-step`, for the same reason — a goal claimed met with
# no artifact to point at and no sentence naming what meets it is an unfalsifiable claim.
# NOT-APPLICABLE is deliberately NOT a second new token: a goal whose mechanism this project does
# not use is `absent` plus a note saying why nothing needs to install it — already expressible,
# and honest (nothing here realises it), where `met-no-artifact` would claim a realisation.
INSTALL_VOCAB="absent installed-unverified verified blocked-user-step met-no-artifact drifted stale"
# The two ways a manifest entry can have been produced (rev 8 §0.3(a)): `copied` from a matching
# reference (compared against it — reference moved -> re-copy, or the project edited it -> a
# finding) or `derived` from the goal/hazards/register when no reference matches this project's
# point (no upstream bytes exist to compare against — C13 — so it is re-judged against the
# register delta by the reconcile, never re-copied). Untagged, every derived file would read as
# `drifted` on the next reconcile and get clobbered by a copy.
REALISED_VOCAB="copied derived"
# The binding grades, for the entry runbook's summary leg only — the node itself never authors a
# binding grade, it copies one from goals/GOALS.md and this guard compares it there.
GRADE_VOCAB="verified provisional degraded unbound"
SCALAR_KEYS="schema upstream.url upstream.runbook upstream.ref upstream.tag upstream.sha upstream.reconciled_at audited_up_to targets"
REQUIRED_KEYS="schema upstream.url upstream.ref upstream.sha upstream.reconciled_at audited_up_to targets"

fail=0
checked=0
flag() { printf 'FAIL  %s\n' "$1"; fail=1; }
pass() { checked=$((checked + 1)); }

sha256_of() {
  if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d' ' -f1
  else sha256sum "$1" | cut -d' ' -f1; fi
}

vocab_has() { local n="$1" h="$2" w; for w in $h; do [ "$w" = "$n" ] && return 0; done; return 1; }

trim() { local v="$1"; v="${v#"${v%%[![:space:]]*}"}"; printf '%s' "${v%"${v##*[![:space:]]}"}"; }

# --- the fence ---------------------------------------------------------------------------------
# Extracted fence-awarely: exactly one opening ```yaml opinionate-alignment, closed by the next
# fence line. An unterminated fence is its own failure — silently reading to EOF would swallow the
# prose and log below it and then "parse" them.
extract_fence() {
  awk '
    /^```yaml opinionate-alignment[[:space:]]*$/ { opens++; infence = 1; next }
    infence && /^```[[:space:]]*$/ { infence = 0; closed++; next }
    infence { print }
    END { if (opens != 1 || closed != 1) exit 3 }
  ' "$NODE_FILE"
}

# --- goals/GOALS.md: the citable ids, their slugs, and their per-harness binding grades ---------
goal_slugs() {
  grep -E '^### G[0-9]+ `' "$GOALS_FILE" \
    | sed -E 's/^### (G[0-9]+) `([^`]+)`.*/\1\t\2/'
}
goal_grades() {
  awk -F'|' '
    /^### G[0-9]+ `/ { split($0, a, " "); gid = a[2]; next }
    /GOAL-BINDINGS:START/ { inrows = 1; next }
    /GOAL-BINDINGS:END/   { inrows = 0; next }
    inrows && /^\|/ && NF > 2 {
      h = $2; g = $3
      gsub(/^[ \t]+|[ \t]+$/, "", h); gsub(/^[ \t]+|[ \t]+$/, "", g)
      if (h == "harness" || h ~ /^-*$/) next
      gsub(/ /, "-", h)
      print gid "\t" tolower(h) "\t" g
    }
  ' "$GOALS_FILE"
}

[ -f "$NODE_FILE" ] || { echo "FAIL  no alignment node at $NODE_FILE — a project with an install and no node has no reconcile anchors at all (§3)"; exit 1; }
[ -f "$GOALS_FILE" ] || { echo "FAIL  no goals doc at $GOALS_FILE — every binding grade in the node is cited from it"; exit 1; }

FENCE="$(extract_fence)" || {
  echo "FAIL  $NODE_FILE has no single, closed \`\`\`yaml opinionate-alignment fence — the fence IS"
  echo "      the deterministic surface; prose around it is not machine state (§3)"
  exit 1
}
[ -n "$FENCE" ] || { echo "FAIL  the opinionate-alignment fence is empty"; exit 1; }

GOAL_SLUGS="$(goal_slugs)"
GOAL_GRADES="$(goal_grades)"
[ -n "$GOAL_SLUGS" ] || { echo "FAIL  parsed no goals out of $GOALS_FILE — the checker would be comparing against an empty set"; exit 1; }

# Target keys are DERIVED from GOALS.md's own harness rows, never hardcoded here: a harness added
# there must not need an edit in a guard to become a legal target.
TARGET_VOCAB="$(printf '%s\n' "$GOAL_GRADES" | cut -f2 | sort -u | tr '\n' ' ')"

# --- parse the fence -----------------------------------------------------------------------------
declare -a GOAL_ROWS=() ART_ROWS=()
SEEN_KEYS=""
section=""
while IFS= read -r line; do
  [ -n "${line//[[:space:]]/}" ] || continue
  case "$line" in
    'goals:') section=goals; SEEN_KEYS="$SEEN_KEYS goals"; continue ;;
    'artifacts:') section=artifacts; SEEN_KEYS="$SEEN_KEYS artifacts"; continue ;;
    '- '*)
      case "$section" in
        goals) GOAL_ROWS+=("$line") ;;
        artifacts) ART_ROWS+=("$line") ;;
        *) flag "fence carries a list entry before any \`goals:\` or \`artifacts:\` header: $line" ;;
      esac
      continue
      ;;
  esac
  if [[ ! "$line" =~ ^([A-Za-z0-9._-]+):[[:space:]](.+)$ ]]; then
    flag "fence line is neither a \`key: value\` scalar nor a \`- {...}\` entry: $line"
    continue
  fi
  key="${BASH_REMATCH[1]}"; val="${BASH_REMATCH[2]}"
  section=""
  if vocab_has "$key" "$SCALAR_KEYS"; then
    :
  elif [[ "$key" =~ ^harness\.([a-z0-9-]+)\.version_last_verified$ ]]; then
    :
  else
    flag "fence carries an unknown key '$key' — the vocabulary is closed precisely so a typo'd key is a build failure rather than state that quietly stopped being recorded"
    continue
  fi
  case "$SEEN_KEYS" in *" $key "*|*" $key") flag "fence declares '$key' more than once" ;; esac
  SEEN_KEYS="$SEEN_KEYS $key"
  eval "VAL_${key//[.-]/_}=\"\$val\""
  pass
done <<< "$FENCE"

for k in $REQUIRED_KEYS; do
  case " $SEEN_KEYS " in
    *" $k "*) : ;;
    *) flag "fence omits required key '$k'" ;;
  esac
done

# --- the two commit anchors ----------------------------------------------------------------------
for k in upstream.sha audited_up_to; do
  v="$(eval "printf '%s' \"\${VAL_${k//[.-]/_}:-}\"")"
  [ -n "$v" ] || continue
  pass
  [[ "$v" =~ ^[0-9a-f]{40}$ ]] || flag "$k is '$v', not a full 40-hex commit id — an abbreviation is not a pin (it can become ambiguous as history grows)"
done

ANCHOR="${VAL_audited_up_to:-}"
if [ -n "$ANCHOR" ] && [[ "$ANCHOR" =~ ^[0-9a-f]{40}$ ]]; then
  pass
  if ! git -C "$REPO_ROOT" rev-parse --git-dir >/dev/null 2>&1; then
    flag "$REPO_ROOT is not a git repository, so audited_up_to cannot be checked — the anchor is unverifiable here"
  elif ! git -C "$REPO_ROOT" cat-file -e "${ANCHOR}^{commit}" 2>/dev/null; then
    flag "audited_up_to ($ANCHOR) is not a commit this repository contains. On a shallow clone, deepen the checkout (fetch-depth: 0) — this check is NOT skipped when the object is missing, because a skip would make it vacuous in exactly the unattended environment it guards"
  elif ! git -C "$REPO_ROOT" merge-base --is-ancestor "$ANCHOR" HEAD 2>/dev/null; then
    flag "audited_up_to ($ANCHOR) is not an ancestor of HEAD — the project-side narrowing (C10) would diff history that never happened"
  fi
fi

# --- targets --------------------------------------------------------------------------------------
TARGETS=""
raw="${VAL_targets:-}"
if [ -n "$raw" ]; then
  if [[ ! "$raw" =~ ^\[.*\]$ ]]; then
    flag "targets is '$raw' — it must be a one-line flow sequence, e.g. [claude-code, codex]"
  else
    inner="${raw#[}"; inner="${inner%]}"
    IFS=',' read -ra tlist <<< "$inner"
    for t in "${tlist[@]}"; do
      t="${t//[[:space:]]/}"
      [ -n "$t" ] || continue
      pass
      if ! vocab_has "$t" "$TARGET_VOCAB"; then
        flag "targets names '$t', which is not a harness goals/GOALS.md binds any goal on (known: $TARGET_VOCAB)"
      else
        TARGETS="$TARGETS $t"
        case " $SEEN_KEYS " in
          *" harness.$t.version_last_verified "*) : ;;
          *) flag "target '$t' declares no harness.$t.version_last_verified — a 'verified' install status means verified ON a recorded harness version; without it the status is undated provenance" ;;
        esac
      fi
    done
  fi
fi

# --- goal rows ---------------------------------------------------------------------------------
seen_pairs=""
# bash 3.2 (macOS's /bin/bash) treats an empty array under `set -u` as an unbound variable, so
# `"${ARR[@]}"` ABORTS the guard on a node with no goal rows or no artifacts — which is not a
# hypothetical shape: a consumer whose goals are all `met-no-artifact` writes an empty
# `artifacts:` block, and the guard died with a bash diagnostic instead of naming the mapped
# paths its manifest was missing. The `${ARR[@]+…}` form expands to nothing when the array is
# empty, so the completeness checks below still run and still fail — which is the point.
for row in ${GOAL_ROWS[@]+"${GOAL_ROWS[@]}"}; do
  # The note is a DOUBLE-QUOTED scalar, and the quoting is load-bearing, not style: inside a YAML
  # flow mapping a bare `,` is an entry separator, so an unquoted note containing one parses as a
  # truncated note plus a spurious null key — the bash reader and a YAML consumer would then
  # disagree about recorded state, and the closed-key property would silently not hold on the YAML
  # side. Quoting fixes that for every flow-mapping metacharacter at once (`,` `:` `{` `}`), where
  # banning one character would only fix the instance someone happened to find. The backslash is
  # excluded for the same reason one layer down: `note: "use the \q flag"` satisfies a naive
  # quoted-scalar match but is an invalid escape to a real YAML parser, so the guard and the
  # parser would disagree again — this time on whether the document parses at all.
  if [[ ! "$row" =~ ^-\ \{harness:\ ([a-z0-9-]+),\ goal:\ (G[0-9]+),\ slug:\ ([a-z0-9-]+),\ binding:\ ([a-z-]+),\ install:\ ([a-z-]+)(,\ note:\ \"[^\"{}\\]*\")?\}$ ]]; then
    case "$row" in
      *', note: '*)
        case "$row" in
          *', note: "'*) : ;;
          *) flag "goals entry carries an UNQUOTED note — a note must be a double-quoted scalar (\`note: \"...\"\`), because an unquoted comma inside a YAML flow mapping splits the entry and invents a null key, so this guard and a YAML parser would read different state: $row"
             continue ;;
        esac
        ;;
    esac
    flag "goals entry does not match the specified shape \`- {harness: h, goal: Gn, slug: s, binding: b, install: i[, note: \"...\"]}\`: $row"
    continue
  fi
  h="${BASH_REMATCH[1]}"; gid="${BASH_REMATCH[2]}"; slug="${BASH_REMATCH[3]}"
  binding="${BASH_REMATCH[4]}"; install="${BASH_REMATCH[5]}"; note="${BASH_REMATCH[6]}"
  pass

  # A blocked state names a gap, and a gap with no name is the silence V5 forbids: "blocked" on
  # its own tells the next reconcile nothing about what would unblock it.
  case "$install" in
    blocked-user-step)
      [ -n "$note" ] || flag "$gid/$h records install '$install' with no note — a blocked state must name what blocks it, or the next reconcile inherits an unexplained stop"
      ;;
    met-no-artifact)
      [ -n "$note" ] || flag "$gid/$h records install '$install' with no note — a goal claimed met with no artifact to point at must name what meets it, or the claim is unfalsifiable and the next reconcile inherits it"
      ;;
  esac

  case " $TARGETS " in
    *" $h "*) : ;;
    *) flag "goals entry names target '$h', which is not in targets: — a status for a harness this project does not target is state nothing maintains" ;;
  esac

  want_slug="$(printf '%s\n' "$GOAL_SLUGS" | awk -F'\t' -v g="$gid" '$1 == g { print $2; exit }')"
  if [ -z "$want_slug" ]; then
    flag "goals entry cites '$gid', which goals/GOALS.md does not carry (renumbered, or invented)"
    continue
  fi
  [ "$slug" = "$want_slug" ] || flag "goals entry gives $gid the slug '$slug'; goals/GOALS.md heads it '$want_slug' — citing both is what makes a rename on either side a build failure instead of a silent mis-citation"

  want_grade="$(printf '%s\n' "$GOAL_GRADES" | awk -F'\t' -v g="$gid" -v h="$h" '$1 == g && $2 == h { print $3; exit }')"
  if [ -z "$want_grade" ]; then
    flag "goals/GOALS.md has no binding row for $gid on '$h', so the node's binding grade cites nothing"
  elif [ "$binding" != "$want_grade" ]; then
    flag "$gid/$h records binding '$binding'; goals/GOALS.md states '$want_grade' — the binding axis is upstream knowledge, cited and never restated differently (§3)"
  fi

  vocab_has "$install" "$INSTALL_VOCAB" || \
    flag "$gid/$h records install state '$install', which is not one of: $INSTALL_VOCAB"

  case " $seen_pairs " in
    *" $h/$gid "*) flag "goals carries two entries for $gid on '$h'" ;;
  esac
  seen_pairs="$seen_pairs $h/$gid"
done

# Completeness: every declared target × every goal. An omitted row reads as "not applicable" where
# the honest answer is a state word — the same V5 rule check-goal-citations.sh applies to an
# omitted harness row in a binding table.
for t in $TARGETS; do
  while IFS=$'\t' read -r gid _; do
    [ -n "$gid" ] || continue
    case " $seen_pairs " in
      *" $t/$gid "*) : ;;
      *) flag "target '$t' has no goals entry for $gid — an omitted goal reads as not-applicable; record its real state (e.g. install: absent)" ;;
    esac
  done <<< "$GOAL_SLUGS"
done

# --- the artifact manifest ------------------------------------------------------------------------
# Derived, never hand-typed: the map (scripts/inline-map.sh) is the single place that decides what
# an install writes, so the manifest is checked to BE that set — missing entries and extra entries
# are both findings (a retired artifact left recorded is M6's stale-artifact rule).
CLAUDE_REL="${CLAUDE_DIR#$REPO_ROOT/}"

mapped_paths() {
  while IFS=$'\t' read -r src dst; do
    [ -n "${src:-}" ] || continue
    printf '%s/%s\n' "$CLAUDE_REL" "$dst"
  done < <(inline_map "$METHODOLOGY_DIR") | sort
}

write_manifest() {
  local tmp blockfile existing_derived
  # No anchor, no write. The awk below inserts AFTER an `artifacts:` line; without one it would
  # copy the file through unchanged and this function would print success over a no-op, leaving
  # whatever stale rows were there.
  if ! grep -qx 'artifacts:' "$NODE_FILE"; then
    echo "FAIL  $NODE_FILE has no \`artifacts:\` line to write the manifest under — nothing was written"
    exit 1
  fi
  # The block goes through a FILE, not `awk -v`: a -v assignment carrying newlines is a syntax
  # error on BSD awk and silently truncated the node the first time this ran.
  # Every path this map names is one this repo COPIES from a reference (§0.5 — this repo is the
  # probed point); `--write-manifest` therefore always emits `realised: copied`. A project that
  # derives writes those rows by hand (or its own tooling), never through this map — and this
  # writer must never DOWNGRADE one of those hand-written rows. It only knows how to copy, so any
  # `realised: derived` row already in the file is carried through byte-for-byte (path, hash, and
  # tag all untouched, hash never recomputed against a non-existent upstream): silently re-tagging
  # it `copied`, or dropping it because it sits outside the map, would re-arm the exact false
  # positive the tag exists to prevent, one step later than the untagged case does (§0.3(a)).
  existing_derived="$(grep -E '^- \{path: [^,{}]+, sha256: [0-9a-f]{64}, realised: derived\}$' "$NODE_FILE" || true)"
  blockfile="$(mktemp)"
  while IFS= read -r p; do
    printf -- '- {path: %s, sha256: %s, realised: copied}\n' "$p" "$(sha256_of "$REPO_ROOT/$p")"
  done < <(mapped_paths) > "$blockfile"
  [ -n "$existing_derived" ] && printf '%s\n' "$existing_derived" >> "$blockfile"
  tmp="$(mktemp)"
  awk -v bf="$blockfile" '
    /^artifacts:$/ { print; while ((getline l < bf) > 0) print l; close(bf); inart = 1; next }
    inart && /^- \{path: / { next }
    inart { inart = 0 }
    { print }
  ' "$NODE_FILE" > "$tmp"
  mv "$tmp" "$NODE_FILE"
  rm -f "$blockfile"
  echo "✓ rewrote the artifacts: manifest in $NODE_FILE from the inlining map + the files on disk"
}

if [ "$MODE" = "--write-manifest" ]; then
  write_manifest
  exit 0
fi

declare -a NODE_PATHS=()
# bash 3.2 (macOS's shipped /bin/bash) has no associative arrays, so derived-path membership is
# tracked the same way the rest of this script tracks membership sets (seen_pairs, TARGETS): a
# newline-delimited string, tested with grep -qxF.
DERIVED_PATHS=""
for row in ${ART_ROWS[@]+"${ART_ROWS[@]}"}; do
  if [[ ! "$row" =~ ^-\ \{path:\ ([^,{}]+),\ sha256:\ ([^,{}]+),\ realised:\ ([^,{}]+)\}$ ]]; then
    case "$row" in
      *', realised: '*) : ;;
      *) flag "artifacts entry carries no realised: copied|derived tag — every entry must say how it was realised (§0.3), or a derived artifact reads as drifted on the next reconcile and gets clobbered by a re-copy: $row"
         continue ;;
    esac
    flag "artifacts entry does not match the specified shape \`- {path: p, sha256: h, realised: copied|derived}\`: $row"
    continue
  fi
  p="${BASH_REMATCH[1]}"; h="${BASH_REMATCH[2]}"; realised="${BASH_REMATCH[3]}"
  pass
  # ONE PATH, ONE ROW (task 78 item 5; task 71's reviewer, NB1). The manifest is the install's
  # record of what it wrote, and that record is a map from path to hash — two rows for one path is
  # two answers with nothing to say which the reconcile should believe. Every check below is
  # per-row, so a duplicate pair was simply checked twice and reported twice-ok. The pairing that
  # makes it more than untidiness is `copied` + `derived` at the same path: a derived row is exempt
  # from hash comparison by design (C13 — no upstream bytes exist to compare against), so the pair
  # buys the file an exemption from exactly the drift detection its `copied` row exists to provide,
  # and it does so silently. Flagged on the row shape rather than on the tag combination, because
  # "which of these two hashes is the truth" has no good answer in any combination.
  case " ${NODE_PATHS[*]+${NODE_PATHS[*]}} " in
    *" $p "*) flag "the manifest records more than one artifacts entry for $p — the manifest is a map from path to hash, and two rows for one file leave the reconcile no way to say which hash is the claim (a copied/derived pair also exempts the file from drift detection, C13)" ;;
  esac
  NODE_PATHS+=("$p")
  [ "$realised" = "derived" ] && DERIVED_PATHS="$DERIVED_PATHS
$p"
  if [[ ! "$h" =~ ^[0-9a-f]{64}$ ]]; then
    flag "artifacts entry for $p carries '$h', which is not a sha256"
    continue
  fi
  if ! vocab_has "$realised" "$REALISED_VOCAB"; then
    flag "artifacts entry for $p records realised '$realised', which is not one of: $REALISED_VOCAB"
    continue
  fi
  if [ ! -f "$REPO_ROOT/$p" ]; then
    flag "manifest records $p, which is not on disk — the install's own record of what it wrote is wrong"
    continue
  fi
  if [ "$realised" = "derived" ]; then
    # No upstream bytes exist for a derived artifact (C13): there is nothing to compare its hash
    # against. The reconcile re-judges it against the register delta instead of re-copying it, so
    # this guard never reads a derived entry's on-disk drift as a finding — that is precisely the
    # false positive §0.3(a) exists to prevent.
    continue
  fi
  actual="$(sha256_of "$REPO_ROOT/$p")"
  [ "$actual" = "$h" ] || \
    flag "$p has drifted from its manifest hash (manifest ${h:0:12}…, on disk ${actual:0:12}…) — re-run ./scripts/inline-methodology.sh if the template moved, then $0 --write-manifest"
done

MAPPED="$(mapped_paths)"
NODE_SORTED="$(printf '%s\n' "${NODE_PATHS[@]:-}" | grep -v '^$' | sort)"
while IFS= read -r p; do
  [ -n "$p" ] || continue
  printf '%s\n' "$NODE_SORTED" | grep -qxF -- "$p" || \
    flag "the inlining map writes $p, but the manifest does not record it — an unrecorded artifact is invisible to drift detection"
done <<< "$MAPPED"
while IFS= read -r p; do
  [ -n "$p" ] || continue
  printf '%s\n' "$MAPPED" | grep -qxF -- "$p" && continue
  # A `derived` row necessarily sits at a path scripts/inline-map.sh does not name — it has no
  # reference to have been copied from (C13), so "not in the map" is what a correct derived row
  # looks like, never a retired-artifact finding. Only a `copied` row absent from the map is stale
  # (M6): a claim to have copied something the install no longer copies.
  if printf '%s\n' "$DERIVED_PATHS" | grep -qxF -- "$p"; then
    pass
    continue
  fi
  flag "the manifest records $p, which the inlining map does not write — a retired artifact left recorded (M6)"
done <<< "$NODE_SORTED"

# --- INSTALL.md's per-harness grade summary --------------------------------------------------
# Not the node, but the same class of claim in the file the node's spec pairs with: a dated count
# of what goals/GOALS.md grades per harness. It is here because it ROTTED IN UNDER TWO HOURS —
# task 68 re-graded three Claude Code cells the same morning INSTALL.md shipped, and the summary
# read 6/7 against a doc that said 9/4. A derived number a human must remember to re-derive is a
# number that lies; deriving it in CI is cheaper than the correction was.
#
# ROUND-2 REVIEW: the first version of this leg FALSE-CLOSED three ways, and all three were the
# same defect — a row that failed to match a target hit a silent `continue`, so the leg checked
# whatever it happened to recognise and reported success over what it did not. Renaming a label
# ("Codex CLI" -> "Codex CLI tool"), deleting a row outright, and pointing INSTALL_FILE at a
# missing path each passed while the claim count silently dropped. So the leg is now bounded by
# markers and asserts COVERAGE, not recognition: the file must exist, the block must exist, every
# row in it must resolve to a harness, and every harness goals/GOALS.md binds must be matched
# exactly once. Anything unrecognised is a failure, never a skip — the fix for "I did not
# understand this row" is to say so, not to move on.
SUMMARY_START='<!-- HARNESS-SUMMARY:START -->'
SUMMARY_END='<!-- HARNESS-SUMMARY:END -->'

if [ ! -f "$INSTALL_FILE" ]; then
  flag "no entry runbook at $INSTALL_FILE — its per-harness grade summary is a checked claim, and a missing file silently removes the whole check"
elif ! grep -qF -- "$SUMMARY_START" "$INSTALL_FILE" || ! grep -qF -- "$SUMMARY_END" "$INSTALL_FILE"; then
  flag "$INSTALL_FILE carries no $SUMMARY_START … $SUMMARY_END block — the summary must be delimited so the checker reads the whole of it and knows when it has"
else
  seen_summary_rows=""
  in_summary=0
  while IFS= read -r line; do
    case "$line" in
      *"$SUMMARY_START"*) in_summary=1; continue ;;
      *"$SUMMARY_END"*)   in_summary=0; continue ;;
    esac
    [ "$in_summary" -eq 1 ] || continue
    case "$line" in '|'*) : ;; *) continue ;; esac
    case "$line" in *'| target |'*|*'|---'*) continue ;; esac
    # A markdown alignment separator (`|:---|`, `|---:|`, `|:---:|`) is legitimate table syntax but
    # is NOT the one form this checker recognises, and it reaches the label branch looking like a
    # harness row named ':---'. Reject it saying what it is, not what it was mistaken for: a
    # diagnostic that names the wrong thing sends the reader hunting for a harness they never wrote.
    if [[ "$line" =~ ^\|[[:space:]:|-]+\|[[:space:]]*$ ]] && [[ "$line" == *-* ]]; then
      flag "$INSTALL_FILE's summary block has a table separator row this checker does not recognise: '$line'. It reads the plain \`|---|---|---|\` form only; an alignment-colon separator must be rewritten to it so the block stays machine-read"
      continue
    fi

    hlabel="$(trim "$(printf '%s' "$line" | cut -d'|' -f2)")"
    key="$(printf '%s' "$hlabel" | tr '[:upper:] ' '[:lower:]-')"
    # The runbook names products ("Codex CLI"), goals/GOALS.md names harnesses ("Codex"). Try the
    # label as written, then without a trailing `-cli`. An unmatched row is a FAILURE: inside this
    # block every row is a harness claim by construction.
    vocab_has "$key" "$TARGET_VOCAB" || key="${key%-cli}"
    if ! vocab_has "$key" "$TARGET_VOCAB"; then
      flag "$INSTALL_FILE's summary has a row labelled '$hlabel', which matches no harness goals/GOALS.md binds (known: $TARGET_VOCAB) — a renamed label must break the build, not quietly unhook the row from its check"
      continue
    fi
    case " $seen_summary_rows " in
      *" $key "*) flag "$INSTALL_FILE's summary has more than one row for '$key'" ;;
    esac
    seen_summary_rows="$seen_summary_rows $key"

    cell="$(printf '%s' "$line" | cut -d'|' -f4)"
    # `N \`grade\`` pairs only: "of 13 goals:" carries no backticked grade and is ignored.
    claimed="$(printf '%s\n' "$cell" | grep -oE '[0-9]+ `[a-z]+`' | tr -d '`')"
    if [ -z "$claimed" ]; then
      flag "$INSTALL_FILE's summary row for '$hlabel' states no '<n> \`grade\`' counts at all — an empty claim is not a passing one"
      continue
    fi
    claimed_total=0
    while read -r n g; do
      [ -n "${g:-}" ] || continue
      checked=$((checked + 1))
      claimed_total=$((claimed_total + n))
      if ! vocab_has "$g" "$GRADE_VOCAB"; then
        flag "$INSTALL_FILE's summary for $hlabel counts '$g', which is not a binding grade ($GRADE_VOCAB)"
        continue
      fi
      actual="$(printf '%s\n' "$GOAL_GRADES" | awk -F'\t' -v h="$key" -v g="$g" '$2 == h && $3 == g' | wc -l | tr -d ' ')"
      [ "$n" = "$actual" ] || \
        flag "$INSTALL_FILE claims $n '$g' goal(s) for $hlabel; goals/GOALS.md has $actual — a dated summary nobody re-derives is a summary that lies"
    done <<< "$claimed"
    goal_total="$(printf '%s\n' "$GOAL_GRADES" | awk -F'\t' -v h="$key" '$2 == h' | wc -l | tr -d ' ')"
    [ "$claimed_total" = "$goal_total" ] || \
      flag "$INSTALL_FILE's summary for $hlabel accounts for $claimed_total goal(s); goals/GOALS.md binds $goal_total — a grade omitted from the summary reads as zero"
  done < "$INSTALL_FILE"

  # Coverage, the half whose absence let a deleted row pass: recognising the rows that are present
  # says nothing about the ones that are not.
  for t in $TARGET_VOCAB; do
    case " $seen_summary_rows " in
      *" $t "*) : ;;
      *) flag "$INSTALL_FILE's summary has no row for '$t', which goals/GOALS.md binds — a target the entry runbook never mentions reads as one it does not support" ;;
    esac
  done
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ the alignment node (or the entry runbook's grade summary) makes claims that are not true"
  exit 1
fi
echo "✓ alignment node verified ($checked claim(s) checked: ${#GOAL_ROWS[@]} goal row(s), ${#ART_ROWS[@]} artifact(s))"
