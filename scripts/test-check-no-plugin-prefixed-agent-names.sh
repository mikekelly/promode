#!/usr/bin/env bash
# Test harness for check-no-plugin-prefixed-agent-names.sh — the guard's guard.
#
# WHY THIS EXISTS: that guard is one grep, and a grep-based check fails SILENTLY UPWARD. Every
# way it can break — a surface path that moved, a match class that stopped matching, an
# allow-list that swallowed everything — produces the same output as a clean corpus: "✓". Run
# only against the live tree (which is clean by construction once the sweep landed), it can
# never distinguish "nothing to find" from "not looking". Task 66's round-1 review found
# exactly that: the guard counted files across the whole surface at once, so deleting `.claude/`
# with a prefixed name planted inside it still reported clean. This harness feeds the checker
# corpora it MUST reject and corpora it MUST accept, so a regression in its logic fails CI
# instead of passing quietly.
#
# Self-contained: builds fixture trees in temp dirs and points the check at them with
# CORPUS_ROOT. Ends by asserting the REAL repo is green.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
CHECK="$DIR/check-no-plugin-prefixed-agent-names.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

# make_case <name> — a minimal but STRUCTURALLY REAL corpus: every SURFACE entry present and
# non-empty, the two commands on disk to derive the allow-list from, and one legitimate
# `/opinionate:audit` mention so the guard's own positive control is satisfied. A case then
# differs from clean only in the one way it is named for.
make_case() {
  local c="$tmproot/$1"
  mkdir -p "$c/methodology/commands" "$c/methodology/agents" "$c/.claude/agents" "$c/runbooks" "$c/goals"
  printf 'name: audit\n'    > "$c/methodology/commands/audit.md"
  printf 'name: handoff\n'  > "$c/methodology/commands/handoff.md"
  printf 'name: senior-engineer\n' > "$c/methodology/agents/senior-engineer.md"
  printf 'Dispatch `senior-engineer`. The command is `/opinionate:audit`.\n' \
      > "$c/methodology/OPINIONATE_MAIN_AGENT.md"
  printf 'inlined copy: dispatch `code-reviewer`.\n' > "$c/.claude/agents/auditor.md"
  printf '# readme\n' > "$c/README.md"
  printf '# claude\n' > "$c/CLAUDE.md"
  printf '# runbook\n' > "$c/runbooks/add-a-subagent.md"
  printf '# goals\n'   > "$c/goals/GOALS.md"
  printf '%s' "$c"
}

run_check() { CORPUS_ROOT="$tmproot/$1" "$CHECK" >"$tmproot/$1.out" 2>&1; }

expect_fail() {  # <label> <case> [message-substring the failure must name]
  local label="$1" case="$2" needle="${3:-}"
  if run_check "$case"; then
    printf 'FAIL  expected rejection: %s\n' "$label"; fail=1; return
  fi
  if [ -n "$needle" ] && ! grep -qF -- "$needle" "$tmproot/$case.out"; then
    printf 'FAIL  rejected but did not name %s: %s\n' "$needle" "$label"; fail=1; return
  fi
  printf 'ok    rejected: %s\n' "$label"
}
expect_pass() {
  local label="$1" case="$2"
  if run_check "$case"; then printf 'ok    accepted: %s\n' "$label"
  else printf 'FAIL  expected acceptance: %s\n' "$label"; cat "$tmproot/$case.out"; fail=1; fi
}

# --- the corpus the guard must ACCEPT ---------------------------------------------------
make_case clean >/dev/null
expect_pass "a swept corpus that still cites its own commands" clean

# Prose ABOUT the rule is not a violation of it: the runbook says "no \`opinionate:\` prefix",
# and a guard that flagged its own documentation would train people to disable it.
c="$(make_case prose)"
printf 'Add the row with the bare def name — no `opinionate:` prefix.\n' >> "$c/runbooks/add-a-subagent.md"
expect_pass "prose naming the forbidden prefix with no agent name after it" prose

# --- the corpora the guard must REJECT --------------------------------------------------
c="$(make_case prefixed)"
printf 'Escalate to `opinionate:senior-engineer` for the hard cases.\n' >> "$c/methodology/OPINIONATE_MAIN_AGENT.md"
expect_fail "a prefixed dispatch name in the brief" prefixed "opinionate:senior-engineer"

# The match class carries `<` and `>` for a reason: the first real defect found past prose was
# a TEMPLATE PLACEHOLDER that generates prefixed names rather than being one.
c="$(make_case placeholder)"
printf 'suggested executor (`opinionate:<agent>`)\n' >> "$c/.claude/agents/auditor.md"
expect_fail "a placeholder that generates prefixed names" placeholder "opinionate:<agent>"

# An inlined copy is a dispatch surface too — a defect that reached only `.claude/` (an edit
# made there directly, against the never-edit-.claude rule) must still fail.
c="$(make_case inlined_only)"
printf 'hand off to `opinionate:verifier`.\n' >> "$c/.claude/agents/auditor.md"
expect_fail "a prefixed name present only in the inlined copy" inlined_only "opinionate:verifier"

# ROUND-1 REGRESSION (the reason this harness exists): a surface entry that has MOVED. grep
# skips a missing path in silence and scans the rest, so an aggregate file count stays healthy
# while a whole subtree — here the one holding the defect — drops out of the scan.
c="$(make_case moved_tree)"
printf 'dispatch `opinionate:auditor`.\n' >> "$c/.claude/agents/auditor.md"
mv "$c/.claude" "$c/.claude-moved"
expect_fail "a surface entry that no longer exists (hiding a planted defect)" moved_tree ".claude"

# Same failure mode, subtler: the path exists but contributes nothing to the scan.
c="$(make_case empty_entry)"
rm -f "$c/goals/GOALS.md"
expect_fail "a surface entry present but empty" empty_entry "goals"

# The allow-list is DERIVED, so its source vanishing must fail loudly rather than silently
# turning every legitimate command mention into a violation.
c="$(make_case no_commands)"
rm -f "$c"/methodology/commands/*.md
expect_fail "no commands on disk to derive the allow-list from" no_commands "allow-list"

# The guard's own positive control: a corpus that mentions none of its commands proves the
# check is reading nothing useful, whatever its verdict would have been.
c="$(make_case no_command_mentions)"
printf 'Dispatch `senior-engineer`.\n' > "$c/methodology/OPINIONATE_MAIN_AGENT.md"
expect_fail "a corpus citing none of its own commands" no_command_mentions "NEGATIVE CONTROL"

# --- and the real thing -----------------------------------------------------------------
if "$CHECK" >/dev/null 2>&1; then printf 'ok    the live repo passes\n'
else printf 'FAIL  the live repo does not pass its own guard\n'; fail=1; fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ check-no-plugin-prefixed-agent-names.sh does not behave correctly on all fixtures"
  exit 1
fi
echo "✓ check-no-plugin-prefixed-agent-names.sh rejects every prefixed form, survives a moved"
echo "  surface entry, and passes the aligned tree"
