#!/usr/bin/env bash
# Test harness for check-goal-citations.sh — the guard's guard. Self-contained: builds fixture
# repos in temp dirs (three registers + a probe record + a one-goal GOALS.md), points the check
# at them via REPO_ROOT/GOALS_FILE/*_REGISTER overrides, and asserts it FAILS on every way the
# goals layer's citations rot, and PASSES on well-formed input including this repo's real
# goals/GOALS.md.
#
# WHY this test exists at all: a silently-broken citation resolver reports every goal traceable
# while checking nothing — empty slug sets make every membership test vacuous — which is the
# same failure class the register integrity checker's own test guards against (§8-C6 of
# docs/design/2026-08-20-multiharness-architecture.md). The baseline-passes case is not
# decoration: it is what catches a checker that has started failing everything, and the
# real-shipped-doc case is what catches one that has started passing everything.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
CHECK="$DIR/check-goal-citations.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

run_check() {
  local root="$1"
  REPO_ROOT="$root" \
  GOALS_FILE="$root/goals/GOALS.md" \
  OPINION_REGISTER="$root/methodology/docs/opinion-register.md" \
  HARNESS_REGISTER="$root/methodology/docs/harness-register.md" \
  MODEL_REGISTER="$root/methodology/docs/model-register.md" \
  "$CHECK" >/dev/null 2>&1
}

expect_fail() {
  local label="$1" root="$2"
  if run_check "$root"; then
    printf 'FAIL  expected breakage to be flagged: %s\n' "$label"; fail=1
  else
    printf 'ok    flagged: %s\n' "$label"
  fi
}

expect_pass() {
  local label="$1" root="$2"
  if run_check "$root"; then
    printf 'ok    passed: %s\n' "$label"
  else
    printf 'FAIL  expected to pass: %s\n' "$label"; fail=1
  fi
}

# make_fixture_repo <case-name> — a minimal valid repo: three registers, one probe record, and a
# one-goal GOALS.md whose Serves line and every binding cell resolve.
make_fixture_repo() {
  local name="$1"
  local root="$tmproot/$name"
  mkdir -p "$root/methodology/docs" "$root/scripts/probes/demo/findings" "$root/goals"

  cat > "$root/scripts/probes/demo/findings/rec.md" <<'REC'
# Demo findings
### 01-example-probe
- **verdict:** confirmed
REC

  cat > "$root/methodology/docs/opinion-register.md" <<'OPR'
# Opinion register
| id | statement | homes |
|---|---|---|
| M2 `principles-live-in-multiple-homes` | statement | B |
| ~~T21 `design-lookbook-analogue`~~ | retired | — |
| `mk-example-marketing-row` market-pinned | statement | SM |
OPR

  cat > "$root/methodology/docs/harness-register.md" <<'HR'
# Harness register
<!-- REGISTER-ROWS:START -->
| slug | claim | citation | verified-as-of | verdict |
|---|---|---|---|---|
| cc-example-fact | An example fact holds. | `scripts/probes/demo/findings/rec.md#01-example-probe` | claude-code 9.9.9 | confirmed |
<!-- REGISTER-ROWS:END -->
HR

  cat > "$root/methodology/docs/model-register.md" <<'MR'
# Model register
<!-- REGISTER-ROWS:START -->
| slug | class | claim | citation | verified-as-of | verdict |
|---|---|---|---|---|---|
| model-example-fact | mechanism | A model fact. | `scripts/probes/demo/findings/rec.md#01-example-probe` | model-x | confirmed |
<!-- REGISTER-ROWS:END -->
MR

  cat > "$root/goals/GOALS.md" <<'GOALS'
# Goals

<!-- RECORD-SHORTHANDS:START -->
| key | record |
|---|---|
| demo | `scripts/probes/demo/findings/rec.md` |
<!-- RECORD-SHORTHANDS:END -->

### G1 `example-goal` — an example objective

**Why:** because.

**Serves (opinion register):** `principles-live-in-multiple-homes` (M2)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | verified | a mechanism with `inline code` in the prose | `cc-example-fact`, `model-example-fact` |
| Codex | provisional | another mechanism | `demo#01-example-probe` (TODO-mint) |
| Grok | unbound | no mechanism identified | — |
<!-- GOAL-BINDINGS:END -->
GOALS

  echo "$root"
}

# --- 1. an unknown opinion slug on a Serves line is a smuggled-in opinion ---
root="$(make_fixture_repo unknown-opinion-slug)"
sed -i.bak 's/`principles-live-in-multiple-homes`/`no-such-opinion`/' "$root/goals/GOALS.md"
expect_fail "Serves line cites an opinion slug the register does not carry" "$root"

# --- 2. the well-formed baseline passes (a checker that fails everything catches nothing) ---
root="$(make_fixture_repo valid-baseline)"
expect_pass "well-formed baseline" "$root"

# --- 3. a binding cell citing a register slug that does not exist (renamed row, typo) ---
root="$(make_fixture_repo unknown-register-slug)"
sed -i.bak 's/`cc-example-fact`/`cc-renamed-away`/' "$root/goals/GOALS.md"
expect_fail "binding evidence cites a slug absent from both analysis registers" "$root"

# --- 4. a raw probe id the record no longer carries (superseded record, or a typo) ---
root="$(make_fixture_repo rotted-probe-id)"
sed -i.bak 's/demo#01-example-probe/demo#99-never-existed/' "$root/goals/GOALS.md"
expect_fail "binding cites a probe id absent from the cited record" "$root"

# --- 5. a shorthand key with no entry in the RECORD-SHORTHANDS table ---
root="$(make_fixture_repo unknown-shorthand)"
sed -i.bak 's/demo#01-example-probe/nosuch#01-example-probe/' "$root/goals/GOALS.md"
expect_fail "binding cites an unmapped record shorthand" "$root"

# --- 6. a raw probe citation with no TODO-mint note silently opts out of currency-checking ---
root="$(make_fixture_repo missing-todo-mint)"
sed -i.bak 's/ (TODO-mint)//' "$root/goals/GOALS.md"
expect_fail "raw probe citation carries no TODO-mint note" "$root"

# --- 7. a grade outside the architecture's own vocabulary (§3/§7) ---
root="$(make_fixture_repo bad-grade)"
sed -i.bak 's/| Codex | provisional |/| Codex | probably-fine |/' "$root/goals/GOALS.md"
expect_fail "binding grade outside verified/provisional/degraded/unbound" "$root"

# --- 8. a goal that lost its Serves line traces to no opinion at all ---
root="$(make_fixture_repo missing-serves)"
sed -i.bak '/^\*\*Serves (opinion register):\*\*/d' "$root/goals/GOALS.md"
expect_fail "goal section carries no Serves line" "$root"

# --- 9. a binding table that does not cover all three supported harnesses ---
root="$(make_fixture_repo missing-harness-row)"
sed -i.bak '/^| Grok |/d' "$root/goals/GOALS.md"
expect_fail "binding table omits a supported harness" "$root"

# --- 10. a graded binding with no evidence at all (only `unbound` may cite nothing) ---
root="$(make_fixture_repo evidence-free-claim)"
sed -i.bak 's/| `cc-example-fact`, `model-example-fact` |/| none |/' "$root/goals/GOALS.md"
expect_fail "verified binding cites no evidence" "$root"

# --- 11. the real, shipped goals doc in this repo must be green ---
if REPO_ROOT="$REPO" GOALS_FILE="$REPO/goals/GOALS.md" \
   OPINION_REGISTER="$REPO/methodology/docs/opinion-register.md" \
   HARNESS_REGISTER="$REPO/methodology/docs/harness-register.md" \
   MODEL_REGISTER="$REPO/methodology/docs/model-register.md" \
   "$CHECK" >/dev/null 2>&1; then
  printf 'ok    passed: real shipped goals/GOALS.md\n'
else
  printf 'FAIL  expected to pass: real shipped goals/GOALS.md\n'; fail=1
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ check-goal-citations.sh did not behave as specified"
  exit 1
fi
echo "✓ check-goal-citations.sh behaves correctly on all fixtures"
