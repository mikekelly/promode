#!/usr/bin/env bash
# Test harness for check-register-integrity.sh. Self-contained: builds fixture repos in temp
# dirs (a register file + the findings/source records it cites), points the check at them via
# REPO_ROOT/HARNESS_REGISTER/MODEL_REGISTER overrides, and asserts the check FAILS on every
# drift mode named in the architecture spec (docs/design/2026-08-20-multiharness-architecture.md
# §2a, §8-C6):
#   - a row's citation points at a findings/source file that does not exist
#   - a row's citation's probe id / source entry does not appear in the cited file (index rot —
#     the record was superseded or the row was typo'd)
#   - a model-register performance-class row cites a source entry absent from
#     docs/model-performance-sources.md (the structural enforcement of the source-selection
#     opinion, §2a)
#   - verified-as-of is empty or malformed
#   - verdict is outside the inherited vocabulary (confirmed/diverged/inconclusive/manual-only/
#     provisional)
# and PASSES on well-formed rows, including the real registers shipped in this repo. Run
# directly; exits non-zero if any expectation is unmet.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
CHECK="$DIR/check-register-integrity.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

# expect_fail <label> <repo-root>  — the check should exit non-zero
expect_fail() {
  local label="$1" root="$2"
  if REPO_ROOT="$root" \
     HARNESS_REGISTER="$root/methodology/docs/harness-register.md" \
     MODEL_REGISTER="$root/methodology/docs/model-register.md" \
     "$CHECK" >/dev/null 2>&1; then
    printf 'FAIL  expected breakage to be flagged: %s\n' "$label"; fail=1
  else
    printf 'ok    flagged: %s\n' "$label"
  fi
}

# expect_pass <label> <repo-root>  — the check should exit zero
expect_pass() {
  local label="$1" root="$2"
  if REPO_ROOT="$root" \
     HARNESS_REGISTER="$root/methodology/docs/harness-register.md" \
     MODEL_REGISTER="$root/methodology/docs/model-register.md" \
     "$CHECK" >/dev/null 2>&1; then
    printf 'ok    passed: %s\n' "$label"
  else
    printf 'FAIL  expected to pass: %s\n' "$label"; fail=1
  fi
}

# make_fixture_repo <case-name> — lays down a minimal valid repo (one good harness row citing a
# real findings file, one good model row citing the same findings file as mechanism, plus a
# minimal model-performance-sources.md with one source entry). Echoes the repo root.
make_fixture_repo() {
  local name="$1"
  local root="$tmproot/$name"
  mkdir -p "$root/methodology/docs" \
           "$root/scripts/probes/claude-code/findings" \
           "$root/docs"

  cat > "$root/scripts/probes/claude-code/findings/2026-01-01-claude-code-9.9.9.md" <<'EOF'
# Harness probe findings — claude-code 9.9.9

### 01-example-probe

- **verdict:** confirmed
- **claim:** an example fact.
EOF

  cat > "$root/docs/model-performance-sources.md" <<'EOF'
# Model performance & cost-performance sources

### Example Org

Publishes an example index.
EOF

  cat > "$root/methodology/docs/harness-register.md" <<'EOF'
# Harness register

<!-- REGISTER-ROWS:START -->
| slug | claim | citation | verified-as-of | verdict |
|---|---|---|---|---|
| cc-example-fact | An example fact holds. | `scripts/probes/claude-code/findings/2026-01-01-claude-code-9.9.9.md#01-example-probe` | claude-code 9.9.9 | confirmed |
<!-- REGISTER-ROWS:END -->
EOF

  cat > "$root/methodology/docs/model-register.md" <<'EOF'
# Model register

<!-- REGISTER-ROWS:START -->
| slug | class | claim | citation | verified-as-of | verdict |
|---|---|---|---|---|---|
| model-example-fact | mechanism | An example mechanism fact holds. | `scripts/probes/claude-code/findings/2026-01-01-claude-code-9.9.9.md#01-example-probe` | example-model-1 | confirmed |
<!-- REGISTER-ROWS:END -->
EOF

  echo "$root"
}

# insert_row_before_end <file> <row-line>  — inserts one markdown table row directly before the
# <!-- REGISTER-ROWS:END --> marker. awk, not sed -i's `i\`, because BSD sed's insert syntax is
# too fragile across macOS/Linux for a line containing pipes and backticks.
insert_row_before_end() {
  local file="$1" row="$2"
  awk -v row="$row" '/<!-- REGISTER-ROWS:END -->/ { print row } { print }' "$file" > "$file.tmp"
  mv "$file.tmp" "$file"
}

# --- valid baseline: both registers well-formed, citations resolve ---
root="$(make_fixture_repo valid)"
expect_pass "well-formed baseline (both registers)" "$root"

# --- citation file does not exist ---
root="$(make_fixture_repo missing-file)"
sed -i.bak 's#2026-01-01-claude-code-9.9.9.md#2026-01-01-claude-code-9.9.9.md-DOES-NOT-EXIST#' \
  "$root/methodology/docs/harness-register.md"
expect_fail "citation file does not exist" "$root"

# --- citation probe id not present in the cited file (index rot) ---
root="$(make_fixture_repo rotted-probe-id)"
sed -i.bak 's#01-example-probe#99-never-existed-probe#' \
  "$root/methodology/docs/harness-register.md"
expect_fail "citation probe id absent from cited file" "$root"

# --- model-register mechanism row: same probe-id-absent check ---
root="$(make_fixture_repo rotted-model-mechanism)"
sed -i.bak 's#01-example-probe#99-never-existed-probe#' \
  "$root/methodology/docs/model-register.md"
expect_fail "model mechanism citation probe id absent from cited file" "$root"

# --- performance-class row citing an org absent from model-performance-sources.md ---
root="$(make_fixture_repo bad-performance-source)"
insert_row_before_end "$root/methodology/docs/model-register.md" \
  '| model-bad-perf | performance | A performance claim. | `docs/model-performance-sources.md#org-that-does-not-exist`, https://example.com/dated-2026-01-01 | model-x | confirmed |'
expect_fail "performance row cites org absent from model-performance-sources.md" "$root"

# --- performance-class row citing a REAL org entry passes ---
root="$(make_fixture_repo good-performance-source)"
insert_row_before_end "$root/methodology/docs/model-register.md" \
  '| model-good-perf | performance | A performance claim. | `docs/model-performance-sources.md#example-org`, https://example.com/dated-2026-01-01 | model-x | confirmed |'
expect_pass "performance row cites a real source entry" "$root"

# --- NOW PERMITTED (task 94, 2026-08-23, F11): an empty verified-as-of ---
# The currency policy — every row carries a stamp saying what it was measured against — stands
# unchanged in the registers' own headers and in the decay-axis discipline. It is not a mechanical
# fact with a silent failure mode, though: a blank stamp is visible in the row to any agent reading
# it, and nothing resolves differently because of it, so the audit judges currency in context
# rather than this script gating the cell's shape. Kept as a live assertion rather than deleted
# (M3) — a silent re-introduction of the stamp rule turns this red.
root="$(make_fixture_repo empty-verified-as-of)"
sed -i.bak 's#| claude-code 9.9.9 | confirmed |#|  | confirmed |#' \
  "$root/methodology/docs/harness-register.md"
expect_pass "empty verified-as-of" "$root"

# --- a pipe inside a field still breaks the row's SHAPE, which is mechanical and still checked ---
# This fixture used to prove the verified-as-of format rule; with that rule retired it proves the
# column-count rule instead — a stray `|` silently shifts every field one column left, so the
# citation, stamp and verdict a reader (and this guard) resolve are not the ones the row states.
root="$(make_fixture_repo pipe-inside-a-field)"
sed -i.bak 's#claude-code 9.9.9#bad|value#' \
  "$root/methodology/docs/harness-register.md"
expect_fail "a stray pipe inside a field (row no longer parses to its documented column count)" "$root"

# --- verdict outside the allowed vocabulary ---
root="$(make_fixture_repo bad-verdict)"
sed -i.bak 's#| confirmed |$#| maybe |#' \
  "$root/methodology/docs/harness-register.md"
expect_fail "verdict outside allowed vocabulary" "$root"

# --- provisional verdict is allowed ---
root="$(make_fixture_repo provisional-ok)"
sed -i.bak 's#| confirmed |$#| provisional |#' \
  "$root/methodology/docs/harness-register.md"
expect_pass "provisional verdict is allowed" "$root"

# --- the real, shipped registers in this repo must be green ---
if REPO_ROOT="$REPO" \
   HARNESS_REGISTER="$REPO/methodology/docs/harness-register.md" \
   MODEL_REGISTER="$REPO/methodology/docs/model-register.md" \
   "$CHECK" >/dev/null 2>&1; then
  printf 'ok    passed: real shipped registers\n'
else
  printf 'FAIL  expected to pass: real shipped registers\n'; fail=1
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ check-register-integrity.sh did not behave as specified"
  exit 1
fi
echo "✓ check-register-integrity.sh behaves correctly on all fixtures"
