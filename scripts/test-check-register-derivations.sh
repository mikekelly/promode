#!/usr/bin/env bash
# Test harness for check-register-derivations.sh — the guard's guard. Self-contained: builds
# fixture registers in temp dirs, points the check at them via the OPINION_REGISTER override, and
# asserts it FAILS on every way the derivation hierarchy rots, and PASSES on well-formed input
# including this repo's real methodology/docs/opinion-register.md.
#
# WHY this test exists at all: the derivation guard is pure set-and-order logic over a parsed
# table (ids, positions, `derives-from` tokens). A parser that quietly matched no rows would
# pronounce the register a valid DAG while checking nothing — every membership and ordering test is
# vacuous over an empty set — which is the same failure class the goal-citation and register-
# integrity guards' own tests exist for. The baseline-passes case catches a checker that has started
# failing everything; the real-shipped-register case catches one that has started passing everything.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
CHECK="$DIR/check-register-derivations.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

run_check() {
  OPINION_REGISTER="$1" "$CHECK" >/dev/null 2>&1
}

expect_fail() {
  local label="$1" file="$2"
  if run_check "$file"; then
    printf 'FAIL  expected breakage to be flagged: %s\n' "$label"; fail=1
  else
    printf 'ok    flagged: %s\n' "$label"
  fi
}

expect_pass() {
  local label="$1" file="$2"
  if run_check "$file"; then
    printf 'ok    passed: %s\n' "$label"
  else
    printf 'FAIL  expected to pass: %s\n' "$label"; fail=1
  fi
}

# make_fixture <name> — a minimal valid register: a Foundations table (M0 root + two foundations),
# a second area block whose rows stack on them, a retired row, and a Components table that carries
# no slugs and must be ignored. Returns the path.
make_fixture() {
  local f="$tmproot/$1.md"
  cat > "$f" <<'REG'
# Fixture register

## Foundations

| id | statement | homes | derives-from |
|---|---|---|---|
| M0 `root-goal` | the root | CM | — |
| F1 `first-foundation` | stands on the root | CM | M0 |
| F2 `second-foundation` | refines the first | CM | M0, F1 |

## Area

| id | statement | homes | derives-from |
|---|---|---|---|
| A1 `head-row` | stacks on a foundation | B | F1 |
| A2 `stacked-row` | stacks on the head and a foundation | B | A1, F2 |
| `mk-bare-slug` market-pinned | a slug-only id | SM | A2 |
| ~~A3 `retired-row`~~ | **Superseded** — retired, not silently deleted | — | — |

## Components

| id | why it exists | coordination |
|---|---|---|
| AG-demo | exists because of A1 | dispatched |
REG
  printf '%s' "$f"
}

# --- the baseline -----------------------------------------------------------------------------
expect_pass "well-formed baseline" "$(make_fixture baseline)"

# --- the field itself ---------------------------------------------------------------------------
f="$(make_fixture missing-field)"
sed -i.bak 's/^| A2 `stacked-row` | stacks on the head and a foundation | B | A1, F2 |$/| A2 `stacked-row` | stacks on the head and a foundation | B |/' "$f"
expect_fail "a row with no derives-from field" "$f"

f="$(make_fixture header-column)"
sed -i.bak 's/^| id | statement | homes | derives-from |$/| id | statement | homes |/' "$f"
expect_fail "an opinion table header without the derives-from column" "$f"

# --- resolution -------------------------------------------------------------------------------
f="$(make_fixture unresolved)"
sed -i.bak 's/| A1, F2 |$/| A1, F9 |/' "$f"
expect_fail "a target that is not the id of any row" "$f"

f="$(make_fixture self-ref)"
sed -i.bak 's/| A1, F2 |$/| A2 |/' "$f"
expect_fail "a row deriving from itself" "$f"

f="$(make_fixture retired-target)"
sed -i.bak 's/| A1, F2 |$/| A3 |/' "$f"
expect_fail "a row deriving from a retired row" "$f"

# --- order ------------------------------------------------------------------------------------
f="$(make_fixture forward-ref)"
sed -i.bak 's/^| A1 `head-row` | stacks on a foundation | B | F1 |$/| A1 `head-row` | stacks on a foundation | B | mk-bare-slug |/' "$f"
expect_fail "a non-foundation target that appears later in the file (forward reference)" "$f"

f="$(make_fixture mutual)"
sed -i.bak 's/^| A1 `head-row` | stacks on a foundation | B | F1 |$/| A1 `head-row` | stacks on a foundation | B | A2 |/' "$f"
expect_fail "two rows deriving from each other (a cycle)" "$f"

f="$(make_fixture foundation-from-row)"
sed -i.bak 's/^| F2 `second-foundation` | refines the first | CM | M0, F1 |$/| F2 `second-foundation` | refines the first | CM | M0, A1 |/' "$f"
expect_fail "a foundation deriving from a non-foundation row" "$f"

f="$(make_fixture foundation-from-later-foundation)"
sed -i.bak 's/^| F1 `first-foundation` | stands on the root | CM | M0 |$/| F1 `first-foundation` | stands on the root | CM | M0, F2 |/' "$f"
expect_fail "a foundation deriving from a later foundation" "$f"

f="$(make_fixture foundation-below)"
printf '%s\n' '| F3 `late-foundation` | placed below the area rows | CM | M0 |' >> "$f"
sed -i.bak 's/| A1, F2 |$/| A1, F2, F3 |/' "$f"
expect_fail "a foundation placed after a non-foundation row" "$f"

# --- roots and foundations -----------------------------------------------------------------------
f="$(make_fixture m0-not-first)"
sed -i.bak -e 's/^| M0 `root-goal` | the root | CM | — |$/| F0 `usurper` | not the root | CM | — |/' -e 's/| M0 |$/| F0 |/' -e 's/| M0, F1 |$/| F0, F1 |/' "$f"
expect_fail "a register whose first opinion row is not M0" "$f"

f="$(make_fixture second-root)"
sed -i.bak 's/^| A1 `head-row` | stacks on a foundation | B | F1 |$/| A1 `head-row` | stacks on a foundation | B | — |/' "$f"
expect_fail "a live non-root row whose field is the root dash (a second root)" "$f"

f="$(make_fixture orphan-foundation)"
sed -i.bak 's/| A1, F2 |$/| A1 |/' "$f"
expect_fail "a foundation nothing derives from" "$f"

f="$(make_fixture retired-with-parent)"
sed -i.bak 's/^| ~~A3 `retired-row`~~ | \*\*Superseded\*\* — retired, not silently deleted | — | — |$/| ~~A3 `retired-row`~~ | **Superseded** — retired, not silently deleted | — | A1 |/' "$f"
expect_fail "a retired row carrying a live derivation instead of the dash" "$f"

f="$(make_fixture duplicate-id)"
printf '%s\n' '| A1 `head-row-again` | a second row reusing the id A1 | B | F1 |' >> "$f"
expect_fail "two rows carrying the same id" "$f"

# --- the parser must not be vacuous ------------------------------------------------------------
f="$tmproot/empty.md"; printf '# nothing here\n' > "$f"
expect_fail "a file with no opinion rows at all (a parser that matched nothing)" "$f"

# --- the real register ------------------------------------------------------------------------
expect_pass "real shipped methodology/docs/opinion-register.md" "$REPO/methodology/docs/opinion-register.md"

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ check-register-derivations.sh did not behave as specified"
  exit 1
fi
echo "✓ check-register-derivations.sh behaves correctly on all fixtures"
