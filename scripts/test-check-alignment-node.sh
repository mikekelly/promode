#!/usr/bin/env bash
# Test harness for check-alignment-node.sh — the guard's guard. Self-contained: builds fixture
# repos in temp dirs (a real `git init` repo, a mini goals doc, a mini methodology/.claude pair
# and an alignment node), points the check at them via REPO_ROOT/GOALS_FILE/NODE_FILE/
# METHODOLOGY_DIR/CLAUDE_DIR overrides, and asserts it FAILS on every way an alignment node's
# claims can be wrong, and PASSES on well-formed input including this repo's own real node.
#
# WHY this test exists at all: the alignment node is the ONLY place a later reconcile learns what
# it may narrow (C10) and what the install actually wrote (M6). A guard whose fence extractor or
# manifest comparison quietly matched nothing would report every claim sound while checking
# none — the same vacuous-pass failure class that `test-check-goal-citations.sh` and
# `test-check-inlined-copies.sh` exist to catch one layer up and one layer down the spine. The
# baseline-passes case is what catches a checker that has started failing everything; the
# real-shipped-node case is what catches one that has started passing everything.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
CHECK="$DIR/check-alignment-node.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

sha256_of() { shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }

# The check's output is captured, not discarded: every expect_fail names the DIAGNOSTIC it
# expects, so a fixture that fails for an unrelated reason (a typo in the fixture, a second
# violation the edit introduced by accident) is caught instead of counting as evidence. A red
# test that is red for the wrong reason proves nothing about the behaviour under test.
LAST_OUT="$tmproot/last-output.txt"
run_check() {
  local root="$1"
  REPO_ROOT="$root" \
  GOALS_FILE="$root/goals/GOALS.md" \
  NODE_FILE="$root/docs/opinionate/ALIGNMENT.md" \
  INSTALL_FILE="$root/INSTALL.md" \
  METHODOLOGY_DIR="$root/methodology" \
  CLAUDE_DIR="$root/.claude" \
  "$CHECK" > "$LAST_OUT" 2>&1
}

# expect_fail <label> <root> <expected-diagnostic-substring>
expect_fail() {
  local label="$1" root="$2" want="$3"
  if run_check "$root"; then
    printf 'FAIL  expected breakage to be flagged: %s\n' "$label"; fail=1
  elif ! grep -qF -- "$want" "$LAST_OUT"; then
    printf 'FAIL  flagged, but not for the stated reason (no "%s" in the output): %s\n' "$want" "$label"
    sed 's/^/        | /' "$LAST_OUT"
    fail=1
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

# make_fixture_repo <case-name> — a minimal valid consumer: a real git repo with two commits (so
# there is a genuine ancestor to anchor on), a two-goal GOALS.md, two inlined artifacts, and a
# node whose every claim resolves.
make_fixture_repo() {
  local name="$1"
  local root="$tmproot/$name"
  mkdir -p "$root/goals" "$root/docs/opinionate" \
           "$root/methodology/agents" "$root/.claude/agents" "$root/.claude/opinionate"

  cat > "$root/goals/GOALS.md" <<'GOALS'
# Goals

### G1 `example-objective` — an example objective

**Serves (opinion register):** `principles-live-in-multiple-homes` (M2)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | verified | a mechanism | `cc-example-fact` |
| Codex | provisional | another | `cx#01-x` (TODO-mint) |
| Grok | unbound | none | — |
<!-- GOAL-BINDINGS:END -->

### G2 `second-objective` — a second example objective

**Serves (opinion register):** `principles-live-in-multiple-homes` (M2)

<!-- GOAL-BINDINGS:START -->
| harness | grade | binding | evidence |
|---|---|---|---|
| Claude Code | degraded | a weaker mechanism | `cc-example-fact` |
| Codex | unbound | none | — |
| Grok | unbound | none | — |
<!-- GOAL-BINDINGS:END -->
GOALS

  # The entry runbook's per-harness grade summary is checked against the same GOALS.md, because it
  # is the same class of claim and it demonstrably rots (see the guard's own note).
  cat > "$root/INSTALL.md" <<'INST'
# Install

| target | playbook | goal bindings today |
|---|---|---|
| Claude Code | `playbooks/claude-code.md` | of 2 goals: 1 `verified`, 1 `degraded` |
| Codex CLI | `playbooks/codex.md` | 1 `provisional`, 1 `unbound` |
| Grok CLI | `playbooks/grok.md` | 2 `unbound` |
INST

  printf '# brief\nopinionate-source: v0 (deadbee, 2026-08-21)\nbody\n' \
    > "$root/methodology/OPINIONATE_MAIN_AGENT.md"
  printf '# brief\nopinionate-source: v0 (deadbee, 2026-08-21)\nbody\n' \
    > "$root/.claude/opinionate/OPINIONATE_MAIN_AGENT.md"
  printf -- '---\nname: alpha\n---\nbody\n' > "$root/methodology/agents/alpha.md"
  printf -- '---\nname: alpha\n---\nbody\n' > "$root/.claude/agents/alpha.md"

  local h_brief h_alpha
  h_brief="$(sha256_of "$root/.claude/opinionate/OPINIONATE_MAIN_AGENT.md")"
  h_alpha="$(sha256_of "$root/.claude/agents/alpha.md")"

  git -C "$root" init -q 2>/dev/null
  git -C "$root" config user.email fixture@example.com
  git -C "$root" config user.name Fixture
  git -C "$root" add -A >/dev/null 2>&1
  git -C "$root" commit -qm "fixture base" >/dev/null 2>&1
  local base_sha
  base_sha="$(git -C "$root" rev-parse HEAD)"

  cat > "$root/docs/opinionate/ALIGNMENT.md" <<NODE
# Opinionate alignment

Prose head. See the spec.

## State (machine section)

\`\`\`yaml opinionate-alignment
schema: 1
upstream.url: https://example.invalid/opinionate
upstream.runbook: https://example.invalid/opinionate/INSTALL.md
upstream.ref: main
upstream.tag: none
upstream.sha: 0123456789012345678901234567890123456789
upstream.reconciled_at: 2026-08-21
audited_up_to: $base_sha
targets: [claude-code]
harness.claude-code.version_last_verified: 9.9.9
goals:
- {harness: claude-code, goal: G1, slug: example-objective, binding: verified, install: verified}
- {harness: claude-code, goal: G2, slug: second-objective, binding: degraded, install: absent}
artifacts:
- {path: .claude/agents/alpha.md, sha256: $h_alpha}
- {path: .claude/opinionate/OPINIONATE_MAIN_AGENT.md, sha256: $h_brief}
\`\`\`

## Log

- 2026-08-21 — fixture entry.
NODE

  # A second commit, so `audited_up_to` is a genuine ancestor of HEAD rather than HEAD itself —
  # a check that only ever sees `sha == HEAD` never exercises the ancestry question at all.
  git -C "$root" add -A >/dev/null 2>&1
  git -C "$root" commit -qm "fixture node" >/dev/null 2>&1

  echo "$root"
}

# --- 1. the well-formed baseline passes (a checker that fails everything catches nothing) ---
root="$(make_fixture_repo valid-baseline)"
expect_pass "well-formed baseline" "$root"

# --- 2. no fence at all: the node is prose making unverifiable claims ---
root="$(make_fixture_repo no-fence)"
python3 - "$root/docs/opinionate/ALIGNMENT.md" <<'PY'
import sys, re
p = sys.argv[1]; s = open(p).read()
open(p, "w").write(re.sub(r"```yaml opinionate-alignment.*?```", "(state removed)", s, flags=re.S))
PY
expect_fail "node carries no opinionate-alignment fence" "$root" "no single, closed"

# --- 3. an unterminated fence (the classic markdown edit that swallows the rest of the file) ---
root="$(make_fixture_repo unterminated-fence)"
python3 - "$root/docs/opinionate/ALIGNMENT.md" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read()
open(p, "w").write(s.replace("```\n\n## Log", "\n## Log"))
PY
expect_fail "fence is never closed" "$root" "no single, closed"

# --- 4. a line inside the fence that is neither a scalar nor a list entry ---
root="$(make_fixture_repo malformed-line)"
sed -i.bak 's/^upstream.ref: main$/this is not a key-value line/' "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "fence carries an unparseable line" "$root" "entry: this is not a key-value line"

# --- 5. an unknown key: a typo'd key silently ignored is how state quietly stops being recorded ---
root="$(make_fixture_repo unknown-key)"
sed -i.bak 's/^upstream.sha:/upstream.shaa:/' "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "fence carries a key outside the closed vocabulary" "$root" "unknown key 'upstream.shaa'"

# --- 6. a required key missing entirely ---
root="$(make_fixture_repo missing-required-key)"
sed -i.bak '/^upstream.url:/d' "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "fence omits a required key" "$root" "omits required key 'upstream.url'"

# --- 7. a goal id that GOALS.md does not carry (renumbered or invented) ---
root="$(make_fixture_repo unknown-goal-id)"
sed -i.bak 's/goal: G2, slug: second-objective/goal: G7, slug: second-objective/' \
  "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "node cites a goal id absent from GOALS.md" "$root" "cites 'G7', which goals/GOALS.md does not carry"

# --- 8. a goal slug that disagrees with the id's heading in GOALS.md ---
root="$(make_fixture_repo goal-slug-mismatch)"
sed -i.bak 's/slug: second-objective/slug: renamed-objective/' "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "node's goal slug disagrees with the GOALS.md heading for that id" "$root" "goals/GOALS.md heads it 'second-objective'"

# --- 9. a binding grade restated differently from GOALS.md — the whole point of citing it ---
root="$(make_fixture_repo binding-grade-mismatch)"
sed -i.bak 's/goal: G1, slug: example-objective, binding: verified/goal: G1, slug: example-objective, binding: degraded/' \
  "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "node restates a binding grade GOALS.md does not give" "$root" "records binding 'degraded'; goals/GOALS.md states 'verified'"

# --- 10. an install state outside the architecture's closed vocabulary ---
root="$(make_fixture_repo bad-install-state)"
sed -i.bak 's/install: absent/install: probably-fine/' "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "install state outside the §3 vocabulary" "$root" "install state 'probably-fine'"

# --- 11. a target with no row for one of the goals: omission reads as not-applicable (V5) ---
root="$(make_fixture_repo missing-goal-row)"
sed -i.bak '/goal: G2, slug: second-objective/d' "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "a declared target has no row for one of the goals" "$root" "has no goals entry for G2"

# --- 12. a goal row for a target that was never declared in `targets:` ---
root="$(make_fixture_repo undeclared-target)"
sed -i.bak 's/{harness: claude-code, goal: G2/{harness: codex, goal: G2/' \
  "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "a goal row names a target absent from targets:" "$root" "names target 'codex', which is not in targets:"

# --- 13. a manifest hash that no longer matches the file on disk (the drift case) ---
root="$(make_fixture_repo manifest-hash-drift)"
printf -- '---\nname: alpha\n---\nEDITED IN PLACE\n' > "$root/.claude/agents/alpha.md"
expect_fail "a manifest entry's hash disagrees with the file on disk" "$root" "has drifted from its manifest hash"

# --- 14. an artifact the inlining map names, absent from the manifest ---
root="$(make_fixture_repo manifest-missing-entry)"
sed -i.bak '/path: .claude\/agents\/alpha.md/d' "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "a mapped artifact is missing from the manifest" "$root" "but the manifest does not record it"

# --- 15. a manifest entry the map does not name (a retired artifact left recorded) ---
root="$(make_fixture_repo manifest-extra-entry)"
h="$(sha256_of "$root/.claude/agents/alpha.md")"
python3 - "$root/docs/opinionate/ALIGNMENT.md" "$h" <<'PY'
import sys
p, h = sys.argv[1], sys.argv[2]; s = open(p).read()
s = s.replace("artifacts:\n", "artifacts:\n- {path: .claude/agents/retired.md, sha256: %s}\n" % h)
open(p, "w").write(s)
PY
expect_fail "manifest carries an entry the inlining map does not name" "$root" "which the inlining map does not write"

# --- 16. a manifest entry whose file does not exist at all ---
root="$(make_fixture_repo manifest-file-gone)"
rm -f "$root/.claude/agents/alpha.md"
expect_fail "a manifest entry names a file that is not on disk" "$root" "which is not on disk"

# --- 17. audited_up_to is a real commit, but not an ancestor of HEAD (a rebased/forked anchor) ---
# An anchor off the current history makes C10's "diff the project since audited_up_to" narrowing
# silently wrong: the diff it computes is not the work that happened.
root="$(make_fixture_repo anchor-not-ancestor)"
git -C "$root" checkout -q -b sidebranch "$(git -C "$root" rev-parse HEAD~1)"
echo side > "$root/side.txt"
git -C "$root" add -A >/dev/null 2>&1
git -C "$root" commit -qm "side" >/dev/null 2>&1
side_sha="$(git -C "$root" rev-parse HEAD)"
git -C "$root" checkout -q -
sed -i.bak "s/^audited_up_to: .*/audited_up_to: $side_sha/" "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "audited_up_to is not an ancestor of HEAD" "$root" "is not an ancestor of HEAD"

# --- 18. audited_up_to names an object the repo does not have ---
# Includes the shallow-clone case: the honest answer is a named failure, never a silent skip —
# a skip would make this check vacuous in exactly the environment (CI) where it runs unattended.
root="$(make_fixture_repo anchor-unknown-object)"
sed -i.bak 's/^audited_up_to: .*/audited_up_to: 1111111111111111111111111111111111111111/' \
  "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "audited_up_to names a commit this repo does not contain" "$root" "not a commit this repository contains"

# --- 19. a sha field that is not a full 40-hex commit id (an abbreviation is not a pin) ---
root="$(make_fixture_repo abbreviated-sha)"
sed -i.bak 's/^upstream.sha: .*/upstream.sha: 0123456/' "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "upstream.sha is abbreviated rather than a full 40-hex id" "$root" "not a full 40-hex commit id"

# --- 20. a manifest sha256 that is not 64 hex ---
root="$(make_fixture_repo malformed-hash)"
sed -i.bak 's/sha256: [0-9a-f]\{64\}/sha256: notahash/' "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "a manifest entry's sha256 is malformed" "$root" "which is not a sha256"

# --- 21. the node file missing entirely is a failure, not a pass-by-absence ---
root="$(make_fixture_repo node-absent)"
rm -f "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "the alignment node does not exist" "$root" "no alignment node at"

# --- 22. a blocked install state with no note is an unexplained stop (V5) ---
root="$(make_fixture_repo blocked-without-note)"
sed -i.bak 's/install: absent}/install: blocked-user-step}/' "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "a blocked-* install state carries no note" "$root" "with no note"

# --- 23. ...and the same row with a QUOTED note containing a comma passes ---
# The comma is the point. Round 1 shipped both live notes unquoted-with-comma, and this fixture's
# note had no comma — which is exactly why 23 green cases missed that a real YAML parser reads the
# note truncated plus a spurious null key while the bash reader reads it whole.
root="$(make_fixture_repo blocked-with-note)"
sed -i.bak 's/install: absent}/install: blocked-user-step, note: "the trust dialog is the human act, and is machine-scoped"}/' \
  "$root/docs/opinionate/ALIGNMENT.md"
expect_pass "a blocked-* install state with a quoted note containing a comma" "$root"

# --- 23a. an UNQUOTED note is refused, comma or not ---
# Refusing the shape rather than the character: an unquoted note is one edit away from carrying a
# flow-mapping metacharacter, and the failure it produces is silent divergence between readers.
root="$(make_fixture_repo unquoted-note)"
sed -i.bak 's/install: absent}/install: blocked-user-step, note: the trust dialog is the human act}/' \
  "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "an unquoted note value" "$root" "UNQUOTED note"

# --- 23b. the exact round-1 defect: an unquoted note carrying a comma ---
root="$(make_fixture_repo unquoted-note-with-comma)"
sed -i.bak 's/install: absent}/install: blocked-user-step, note: the trust dialog is the human act, and is machine-scoped}/' \
  "$root/docs/opinionate/ALIGNMENT.md"
expect_fail "an unquoted note carrying a comma (the round-1 defect)" "$root" "UNQUOTED note"

# --- 23c. no flow-mapping line in the shipped node may carry a bare comma outside a quoted note ---
# A property check over the real file rather than a fixture: it is what would have caught round 1
# without anyone thinking to write a fixture for it. PyYAML is not installed in this repo's
# toolchain and this test does not add the dependency, so the property is asserted structurally —
# every comma in a goals entry must be either one of the four separators or inside the quoted note.
bad_commas="$(awk '
  /^goals:/ { ing = 1; next }
  /^artifacts:/ { ing = 0 }
  ing && /^- \{/ {
    line = $0
    sub(/, note: "[^"]*"/, "", line)          # drop the quoted note wholesale
    n = gsub(/,/, ",", line)
    if (n != 4) print NR ": " $0
  }
' "$REPO/docs/opinionate/ALIGNMENT.md")"
if [ -n "$bad_commas" ]; then
  printf 'FAIL  the shipped node has a goals entry whose commas are not exactly the four separators plus a quoted note:\n%s\n' "$bad_commas"
  fail=1
else
  printf 'ok    every goals entry in the shipped node keeps its commas inside the flow-mapping grammar\n'
fi

# --- 23d. an unrecognised argument must FAIL, never fall through to check mode ---
root="$(make_fixture_repo unknown-argument)"
if REPO_ROOT="$root" GOALS_FILE="$root/goals/GOALS.md" NODE_FILE="$root/docs/opinionate/ALIGNMENT.md" \
   METHODOLOGY_DIR="$root/methodology" CLAUDE_DIR="$root/.claude" \
   "$CHECK" --write-manfiest >/dev/null 2>&1; then
  printf 'FAIL  a misspelled argument fell through to check mode and reported success\n'; fail=1
else
  printf 'ok    flagged: a misspelled argument does not fall through to check mode\n'
fi

# --- 23e. --write-manifest with no `artifacts:` anchor must FAIL, not claim success ---
root="$(make_fixture_repo write-manifest-no-anchor)"
sed -i.bak '/^artifacts:$/d' "$root/docs/opinionate/ALIGNMENT.md"
sed -i.bak '/^- {path: /d' "$root/docs/opinionate/ALIGNMENT.md"
if REPO_ROOT="$root" GOALS_FILE="$root/goals/GOALS.md" NODE_FILE="$root/docs/opinionate/ALIGNMENT.md" \
   METHODOLOGY_DIR="$root/methodology" CLAUDE_DIR="$root/.claude" \
   "$CHECK" --write-manifest >/dev/null 2>&1; then
  printf 'FAIL  --write-manifest reported success on a node with no artifacts: anchor\n'; fail=1
else
  printf 'ok    flagged: --write-manifest refuses a node with no artifacts: anchor\n'
fi

# --- 23f. ...and --write-manifest on a well-formed node actually rewrites it to green ---
# The other half: a mode that only ever refuses is as useless as one that only ever claims success.
root="$(make_fixture_repo write-manifest-round-trip)"
printf -- '---\nname: alpha\n---\nEDITED, so the recorded hash is now stale\n' > "$root/.claude/agents/alpha.md"
expect_fail "manifest stale before --write-manifest" "$root" "has drifted from its manifest hash"
REPO_ROOT="$root" GOALS_FILE="$root/goals/GOALS.md" NODE_FILE="$root/docs/opinionate/ALIGNMENT.md" \
  METHODOLOGY_DIR="$root/methodology" CLAUDE_DIR="$root/.claude" \
  "$CHECK" --write-manifest >/dev/null 2>&1
expect_pass "--write-manifest brings a stale manifest back to green" "$root"

# --- 23g. INSTALL.md's grade summary must match GOALS.md (it rotted in under two hours once) ---
root="$(make_fixture_repo install-summary-wrong-count)"
sed -i.bak 's/of 2 goals: 1 `verified`, 1 `degraded`/of 2 goals: 2 `verified`, 1 `degraded`/' "$root/INSTALL.md"
expect_fail "the entry runbook's grade count disagrees with GOALS.md" "$root" "goal(s) for Claude Code"

# --- 23h. ...and a grade omitted from the summary reads as zero, so the totals must add up ---
root="$(make_fixture_repo install-summary-missing-grade)"
sed -i.bak 's/| 1 `provisional`, 1 `unbound` |/| 1 `provisional` |/' "$root/INSTALL.md"
expect_fail "the entry runbook's summary omits a grade" "$root" "accounts for 1 goal(s)"

# --- 24. the real, shipped node in this repo must be green ---
if "$CHECK" >/dev/null 2>&1; then
  printf 'ok    passed: real shipped docs/opinionate/ALIGNMENT.md\n'
else
  printf 'FAIL  expected to pass: real shipped docs/opinionate/ALIGNMENT.md\n'; fail=1
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ check-alignment-node.sh did not behave as specified"
  exit 1
fi
echo "✓ check-alignment-node.sh behaves correctly on all fixtures"
