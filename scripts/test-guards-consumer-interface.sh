#!/usr/bin/env bash
# Test harness for THE CONSUMER-FACING INTERFACE of the guards a consumer is told to run
# (scripts/README.md → "Running these guards against a consumer project").
#
# WHY THIS EXISTS (task 74's findings P-2 and P-3, from the first real-consumer reconcile). The
# playbook's per-goal blocks name six guards as the crystallised half of "how to verify by
# external evidence" — but none of them is in `scripts/inline-map.sh`, so a copying consumer never
# receives them, and most of them hardcoded this repo's own paths, so they could not be pointed at
# a consumer from upstream either. The one that could (`check-alignment-node.sh`) had its whole
# override interface undocumented: the first consumer's agent found it by reading the script.
# A guard the playbook names and nobody can run is worse than no guard: the step reads as covered.
#
# So the interface is now a contract, and this harness is what holds it to one. It builds a
# SYNTHETIC CONSUMER — a copy of this repo's own inlined `.claude/` tree, which is exactly the
# shape a consumer that copied ends up with — and, for each guard:
#   - runs it against that consumer through the documented variables and asserts it PASSES;
#   - then breaks the consumer and asserts it FAILS.
# The second half is the load-bearing one. Without it every "pass" is consistent with a guard that
# ignored the variables entirely and checked upstream's own tree instead — which is precisely the
# state this task found them in, and it is invisible from a green line.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

# make_consumer <case> — a project whose install was realised BY COPYING: an inlined
# `.claude/opinionate/` tree, defs in `.claude/agents/`, commands in `.claude/commands/opinionate/`,
# and hook registrations merged into its own `.claude/settings.json`. Echoes the project root.
make_consumer() {
  local c="$1" root="$tmproot/$1"
  mkdir -p "$root"
  cp -R "$REPO/.claude" "$root/.claude"
  printf '# The project\n\nIts own orientation file.\n' > "$root/CLAUDE.md"
  echo "$root"
}

# The documented interface, in one place, so this harness and scripts/README.md cannot drift into
# describing different variables. Each helper runs ONE guard against a consumer root.
run_hook_guard() {  # <guard> <consumer-root>
  METHODOLOGY_DIR="$2/.claude/opinionate" HOOKS_FILE="$2/.claude/settings.json" \
    "$DIR/$1" >"$tmproot/out" 2>&1
}
run_frontmatter_guard() {  # <consumer-root>
  AGENTS_DIR="$1/.claude/agents" COMMANDS_DIR="$1/.claude/commands/opinionate" \
    "$DIR/check-component-frontmatter.sh" >"$tmproot/out" 2>&1
}
run_prefix_guard() {  # <consumer-root>
  CORPUS_ROOT="$1" CORPUS_SURFACE=".claude CLAUDE.md" \
  COMMANDS_DIR="$1/.claude/commands/opinionate" \
    "$DIR/check-no-plugin-prefixed-agent-names.sh" >"$tmproot/out" 2>&1
}

expect_pass() {  # <label> <command...>
  local label="$1"; shift
  if "$@"; then printf 'ok    passed against the consumer: %s\n' "$label"
  else printf 'FAIL  expected to pass against the consumer: %s\n' "$label"; sed 's/^/        | /' "$tmproot/out"; fail=1; fi
}
expect_fail() {  # <label> <expected-diagnostic-substring> <command...>
  local label="$1" want="$2"; shift 2
  if "$@"; then
    printf 'FAIL  the guard passed a BROKEN consumer — it is not reading the consumer at all: %s\n' "$label"; fail=1
  elif ! grep -qF -- "$want" "$tmproot/out"; then
    printf 'FAIL  failed, but not for the stated reason (no "%s"): %s\n' "$want" "$label"
    sed 's/^/        | /' "$tmproot/out"; fail=1
  else
    printf 'ok    flagged in the consumer: %s\n' "$label"
  fi
}

# --- check-hook-output-limits.sh ---------------------------------------------------------------
root="$(make_consumer limits-ok)"
expect_pass "check-hook-output-limits.sh" run_hook_guard check-hook-output-limits.sh "$root"

# Break it where a consumer's install really breaks: the brief the registrations point at is gone,
# so every chunk delivers nothing. Empty brief output is the failure this guard exists for.
root="$(make_consumer limits-broken)"
rm "$root/.claude/opinionate/OPINIONATE_MAIN_AGENT.md"
expect_fail "a consumer whose brief file is missing" "empty brief output" \
  run_hook_guard check-hook-output-limits.sh "$root"

# --- check-hook-chunk-registration.sh ----------------------------------------------------------
root="$(make_consumer chunks-ok)"
expect_pass "check-hook-chunk-registration.sh" run_hook_guard check-hook-chunk-registration.sh "$root"

root="$(make_consumer chunks-broken)"
jq 'del(.hooks.SessionStart[0].hooks[-1])' "$root/.claude/settings.json" > "$root/.claude/s.tmp"
mv "$root/.claude/s.tmp" "$root/.claude/settings.json"
expect_fail "a consumer missing the last chunk's registration" "FAIL" \
  run_hook_guard check-hook-chunk-registration.sh "$root"

# --- check-hook-chunk-boundaries.sh ------------------------------------------------------------
root="$(make_consumer boundaries-ok)"
expect_pass "check-hook-chunk-boundaries.sh" run_hook_guard check-hook-chunk-boundaries.sh "$root"

# Break it where a consumer's install really breaks: the brief the guard measures is gone. This
# guard's only input is the brief — a missing one must FAIL, never the vacuous "nothing to
# check" pass an earlier revision returned (round-2 REWORK, code-reviewer, task 89).
root="$(make_consumer boundaries-broken)"
rm "$root/.claude/opinionate/OPINIONATE_MAIN_AGENT.md"
expect_fail "a consumer whose brief file is missing" "this guard's only input is missing" \
  run_hook_guard check-hook-chunk-boundaries.sh "$root"

# --- check-hook-agent-gating.sh ----------------------------------------------------------------
root="$(make_consumer gating-ok)"
expect_pass "check-hook-agent-gating.sh" run_hook_guard check-hook-agent-gating.sh "$root"

root="$(make_consumer gating-broken)"
cat > "$root/.claude/opinionate/hooks/opinionate-main-context.sh" <<'SH'
#!/usr/bin/env bash
# opinionate-source: v0 (fixture, 2026-08-21)
echo '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"LEAKED"}}'
SH
chmod +x "$root/.claude/opinionate/hooks/opinionate-main-context.sh"
expect_fail "a consumer whose brief hook answers a subagent payload" "brief leaked to subagent" \
  run_hook_guard check-hook-agent-gating.sh "$root"

# --- check-hook-on-harness-guard.sh ------------------------------------------------------------
root="$(make_consumer harness-ok)"
expect_pass "check-hook-on-harness-guard.sh" run_hook_guard check-hook-on-harness-guard.sh "$root"

root="$(make_consumer harness-broken)"
cat > "$root/.claude/opinionate/hooks/opinionate-main-context.sh" <<'SH'
#!/usr/bin/env bash
# opinionate-source: v0 (fixture, 2026-08-21)
echo '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"anything"}}'
SH
chmod +x "$root/.claude/opinionate/hooks/opinionate-main-context.sh"
expect_fail "a consumer whose hook answers an off-harness payload" "off-harness payload produced" \
  run_hook_guard check-hook-on-harness-guard.sh "$root"

# --- check-component-frontmatter.sh ------------------------------------------------------------
root="$(make_consumer fm-ok)"
expect_pass "check-component-frontmatter.sh" run_frontmatter_guard "$root"

root="$(make_consumer fm-broken)"
printf -- '---\nname: broken-def\n  description: nested where it may not be\n---\n' \
  > "$root/.claude/agents/broken-def.md"
expect_fail "a consumer def with malformed frontmatter" "malformed YAML" run_frontmatter_guard "$root"

# A consumer's OWN def using a YAML folded scalar must NOT fail — task 74's finding P-4 reached
# the consumer through exactly this invocation, and told its owner a working file was broken.
root="$(make_consumer fm-folded)"
printf -- '---\nname: argent-environment-inspector\ndescription: >\n  Inspects the environment.\n  Folded over two lines.\n---\n\nBody.\n' \
  > "$root/.claude/agents/argent-environment-inspector.md"
expect_pass "a consumer's own def using a folded block scalar (P-4)" run_frontmatter_guard "$root"

# --- check-no-plugin-prefixed-agent-names.sh ---------------------------------------------------
root="$(make_consumer prefix-ok)"
expect_pass "check-no-plugin-prefixed-agent-names.sh" run_prefix_guard "$root"

root="$(make_consumer prefix-broken)"
printf 'Dispatch opinionate:senior-engineer for this.\n' >> "$root/CLAUDE.md"
expect_fail "a consumer carrying a plugin-prefixed dispatch name" "opinionate:senior-engineer" \
  run_prefix_guard "$root"

# --- check-alignment-node.sh -------------------------------------------------------------------
# Already parameterised before this task (it is how task 74 verified anything at all) — asserted
# here so the documented set is covered end to end rather than "all but the one that worked", and
# because the round trip is the real contract: `--write-manifest` writes the consumer's manifest
# from the map plus the files on ITS disk, and check mode then has to pass against it.
root="$(make_consumer node)"
git -C "$root" init -q 2>/dev/null
git -C "$root" add -A >/dev/null 2>&1
git -C "$root" -c user.email=t@t -c user.name=t commit -qm init >/dev/null 2>&1
node_dir="$root/docs/opinionate"; mkdir -p "$node_dir"
{
  printf '# Alignment\n\n```yaml opinionate-alignment\n'
  printf 'schema: 1\nupstream.url: https://example.invalid/opinionate\nupstream.ref: main\n'
  printf 'upstream.sha: 0123456789012345678901234567890123456789\n'
  printf 'upstream.reconciled_at: 2026-08-21\naudited_up_to: %s\n' "$(git -C "$root" rev-parse HEAD)"
  printf 'targets: [claude-code]\nharness.claude-code.version_last_verified: 2.1.237\ngoals:\n'
  awk -F'`' '/^### G[0-9]+ `/ { split($0, a, " "); print a[2] "\t" $2 }' "$REPO/goals/GOALS.md" \
    | while IFS=$'\t' read -r gid slug; do
        grade="$(awk -F'|' -v g="$gid" '
          $0 ~ ("^### " g " ") { inb = 1 }
          inb && /^\| Claude Code \|/ { gsub(/^[ \t]+|[ \t]+$/, "", $3); print $3; exit }
        ' "$REPO/goals/GOALS.md")"
        printf -- '- {harness: claude-code, goal: %s, slug: %s, binding: %s, install: installed-unverified}\n' \
          "$gid" "$slug" "$grade"
      done
  printf 'artifacts:\n```\n'
} > "$node_dir/ALIGNMENT.md"

run_node_guard() {  # $@ = extra args (e.g. --write-manifest)
  REPO_ROOT="$root" NODE_FILE="$node_dir/ALIGNMENT.md" CLAUDE_DIR="$root/.claude" \
  GOALS_FILE="$REPO/goals/GOALS.md" INSTALL_FILE="$REPO/INSTALL.md" \
  METHODOLOGY_DIR="$REPO/methodology" \
    "$DIR/check-alignment-node.sh" "$@" >"$tmproot/out" 2>&1
}

# An EMPTY manifest must be reported, not crashed on: a node whose goals are all `met-no-artifact`
# has one by construction, and bash 3.2 aborts on an empty array under `set -u`.
expect_fail "a consumer manifest missing every mapped artifact" "the manifest does not record it" run_node_guard

expect_pass "check-alignment-node.sh --write-manifest against a consumer" run_node_guard --write-manifest
expect_pass "check-alignment-node.sh re-check after its own write" run_node_guard
if ! grep -q '^- {path: .claude/agents/auditor.md, sha256: [0-9a-f]\{64\}, realised: copied}$' "$node_dir/ALIGNMENT.md"; then
  printf 'FAIL  --write-manifest wrote no consumer artifact rows\n'; fail=1
else
  printf 'ok    wrote the consumer manifest from the consumer files on disk\n'
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ the guards do not honour the consumer interface documented in scripts/README.md"
  exit 1
fi
echo "✓ every guard the playbook names can be pointed at a consumer, and reads the consumer"
