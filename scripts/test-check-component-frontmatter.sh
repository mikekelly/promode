#!/usr/bin/env bash
# Test harness for check-component-frontmatter.sh. Self-contained: builds deliberately-broken
# agent/command fixtures in a temp dir, points the check at them (via AGENTS_DIR /
# COMMANDS_DIR overrides), and asserts the check FAILS on each kind of breakage —
# then asserts it passes on valid fixtures and on the real tree. Crucially it also asserts the
# check does NOT fail when commands/ is absent. Run directly; exits non-zero if any expectation
# is unmet.
#
# T-9a (rev 7, §6.4): the skills leg RETIRED from check-component-frontmatter.sh (M5 — opinionate
# ships no skills, and no `methodology/skills/` dir has existed since the skills-elimination
# migration) — its fixtures/cases retired here alongside it (kept as a record in git history,
# not silently deleted).
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
CHECK="$DIR/check-component-frontmatter.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

# A minimal valid agents dir every case reuses (the check requires >=1 agent def).
VALID_AGENTS="$tmproot/_valid_agents"
mkdir -p "$VALID_AGENTS"
printf '%s' $'---\nname: good-agent\ndescription: A perfectly valid agent.\nmodel: sonnet\n---\n\nBody.\n' > "$VALID_AGENTS/good-agent.md"

# run_check <agents-dir> <commands-dir>
# Empty string for commands-dir means "point at a nonexistent path" (absence case).
run_check() {
  local agents="$1" commands="$2"
  AGENTS_DIR="${agents:-$tmproot/_absent}" \
  COMMANDS_DIR="${commands:-$tmproot/_absent}" \
  "$CHECK" >/dev/null 2>&1
}

expect_fail() { # <label> <agents-dir> <commands-dir>
  local label="$1"
  if run_check "$2" "$3"; then
    printf 'FAIL  expected breakage to be flagged: %s\n' "$label"; fail=1
  else
    printf 'ok    flagged: %s\n' "$label"
  fi
}

expect_pass() { # <label> <agents-dir> <commands-dir>
  local label="$1"
  if run_check "$2" "$3"; then
    printf 'ok    passed: %s\n' "$label"
  else
    printf 'FAIL  expected to pass: %s\n' "$label"; fail=1
  fi
}

# make_agents <case> <filename-sans-md> <body>  — echoes the agents dir
make_agents() {
  local case="$1" fname="$2" body="$3"
  local d="$tmproot/agents-$case"
  mkdir -p "$d"
  printf '%s' "$body" > "$d/$fname.md"
  echo "$d"
}

# make_commands <case> <filename-sans-md> <body>  — echoes the commands dir
make_commands() {
  local case="$1" fname="$2" body="$3"
  local d="$tmproot/commands-$case"
  mkdir -p "$d"
  printf '%s' "$body" > "$d/$fname.md"
  echo "$d"
}

# ---------- agents ----------

# valid baseline: agents only, commands/ ABSENT (post-migration shape,
# and the regression this harness exists to pin: absence must not fail the check).
expect_pass "valid agent; commands/ absent" "$VALID_AGENTS" ""

d=$(make_agents nofm bad-agent $'# Just a heading\n\nNo frontmatter here.\n')
expect_fail "agent: no frontmatter block" "$d" ""

d=$(make_agents notline1 bad-agent $'\n---\nname: bad-agent\ndescription: x\n---\n')
expect_fail "agent: opening delimiter not on line 1" "$d" ""

d=$(make_agents noclose bad-agent $'---\nname: bad-agent\ndescription: x\n\nbody with no closing fence\n')
expect_fail "agent: missing closing delimiter" "$d" ""

d=$(make_agents badyaml bad-agent $'---\nname: bad-agent\n  description: : : not: valid\n\tbad tab indent\n---\n')
expect_fail "agent: malformed YAML" "$d" ""

d=$(make_agents emptydesc bad-agent $'---\nname: bad-agent\ndescription: ""\n---\n')
expect_fail "agent: empty description" "$d" ""

d=$(make_agents nodesc bad-agent $'---\nname: bad-agent\n---\n')
expect_fail "agent: missing description" "$d" ""

d=$(make_agents emptyname bad-agent $'---\nname: ""\ndescription: something\n---\n')
expect_fail "agent: empty name" "$d" ""

d=$(make_agents noname bad-agent $'---\ndescription: something\n---\n')
expect_fail "agent: missing name" "$d" ""

d=$(make_agents mismatch the-file-name $'---\nname: a-different-name\ndescription: something\n---\n')
expect_fail "agent: name != filename" "$d" ""

d=$(make_agents emptymodel bad-agent $'---\nname: bad-agent\ndescription: something\nmodel:\n---\n')
expect_fail "agent: model key present but empty" "$d" ""

d=$(make_agents nomodel ok-agent $'---\nname: ok-agent\ndescription: model is optional, only checked when pinned.\n---\n')
expect_pass "agent: no model key (model is optional)" "$d" ""

# zero agent defs is always a breakage (the corpus ships agents; an empty glob means
# a wrong path or a botched migration)
d="$tmproot/agents-empty"; mkdir -p "$d"
expect_fail "agent: no agent defs found" "$d" ""

# ---------- YAML block/folded scalars (task 74 finding P-4) ----------
# `description: >` is a standard YAML folded block scalar, and Claude Code's own agent defs in
# the wild use it. The first version of this guard read ANY indented line as "malformed YAML
# (unexpected indentation)", so it FAILED a valid project def and told the reader their agents
# "will silently fail to route" — a false verdict an agent would act on by "fixing" a working
# file (task 74, finding P-4, reproduced by the verifier against
# `.claude/agents/argent-environment-inspector.md` in the overlay-mono worktree).
d=$(make_agents folded folded-agent $'---\nname: folded-agent\ndescription: >\n  Use this agent when the environment needs inspecting.\n  It spans two folded lines.\nmodel: sonnet\n---\n\nBody.\n')
expect_pass "agent: folded block scalar (description: >)" "$d" ""

d=$(make_agents literal literal-agent $'---\nname: literal-agent\ndescription: |\n  Line one.\n  Line two.\n---\n\nBody.\n')
expect_pass "agent: literal block scalar (description: |)" "$d" ""

d=$(make_agents chomped chomped-agent $'---\nname: chomped-agent\ndescription: >-\n  A chomped folded scalar.\n---\n\nBody.\n')
expect_pass "agent: chomping indicator (description: >-)" "$d" ""

d=$(make_commands folded folded-command $'---\ndescription: >\n  A command whose description folds over\n  two lines.\n---\n\nDo the flow.\n')
expect_pass "command: folded block scalar (description: >)" "$VALID_AGENTS" "$d"

# The keys AFTER a block scalar must still be read — a parser that swallowed the rest of the
# block would silently stop checking `name`, and every mismatch below one would pass.
d=$(make_agents afterblock the-file-name $'---\ndescription: >\n  Folded.\nname: a-different-name\n---\n')
expect_fail "agent: name != filename, declared AFTER a block scalar" "$d" ""

# An EMPTY block scalar is an empty description, not a pass: `description: >` with no indented
# body is the same missing-description defect one syntax later.
d=$(make_agents emptyblock bad-agent $'---\nname: bad-agent\ndescription: >\n---\n')
expect_fail "agent: block scalar with no content (empty description)" "$d" ""

# NEGATIVE CONTROL on the block-scalar branch: indentation that is NOT under a block scalar is
# still malformed flat YAML (a nested mapping), and a tab is still a tab.
d=$(make_agents nestedmap bad-agent $'---\nname: bad-agent\ndescription: x\ntools:\n  - Read\n---\n')
expect_fail "agent: indented line that is not a block scalar body (nested mapping)" "$d" ""

d=$(make_agents blocktab bad-agent $'---\nname: bad-agent\ndescription: >\n\tTab-indented block body.\n---\n')
expect_fail "agent: tab-indented block scalar body" "$d" ""

# ---------- commands ----------

d=$(make_commands valid good-command $'---\ndescription: A perfectly valid command.\n---\n\nDo the flow.\n')
expect_pass "command: valid (description only, no name key)" "$VALID_AGENTS" "$d"

d=$(make_commands named good-command $'---\nname: good-command\ndescription: Valid, with matching name.\n---\n\nBody.\n')
expect_pass "command: valid with matching name key" "$VALID_AGENTS" "$d"

d=$(make_commands nofm bad-command $'Just a body, no frontmatter.\n')
expect_fail "command: no frontmatter block" "$VALID_AGENTS" "$d"

d=$(make_commands noclose bad-command $'---\ndescription: x\n\nno closing fence\n')
expect_fail "command: missing closing delimiter" "$VALID_AGENTS" "$d"

d=$(make_commands badyaml bad-command $'---\ndescription: x\n\tbad tab\n---\n')
expect_fail "command: malformed YAML" "$VALID_AGENTS" "$d"

d=$(make_commands emptydesc bad-command $'---\ndescription: ""\n---\n')
expect_fail "command: empty description" "$VALID_AGENTS" "$d"

d=$(make_commands nodesc bad-command $'---\nargument-hint: "[topic]"\n---\n')
expect_fail "command: missing description" "$VALID_AGENTS" "$d"

d=$(make_commands mismatch the-file-name $'---\nname: a-different-name\ndescription: something\n---\n')
expect_fail "command: name key != filename" "$VALID_AGENTS" "$d"

# commands dir exists but holds no .md files → wrong path / botched migration
d="$tmproot/commands-empty"; mkdir -p "$d"
expect_fail "command: dir present but empty" "$VALID_AGENTS" "$d"

# ---------- real tree ----------
# Defaults must pass on this repo's actual agents+commands tree.
if "$CHECK" >/dev/null 2>&1; then
  printf 'ok    passed: real tree with default dirs\n'
else
  printf 'FAIL  expected to pass: real tree with default dirs\n'; fail=1
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ check-component-frontmatter.sh did not behave as specified"
  exit 1
fi
echo "✓ check-component-frontmatter.sh behaves correctly on all fixtures"
