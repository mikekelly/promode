#!/usr/bin/env bash
# Test harness for check-hook-agent-gating.sh — the guard's guard for the brief's belt-and-braces
# isolation layer (task 78 item 11; task 77's carried gap).
#
# WHY THIS EXISTS. That guard asserts the one property whose failure is invisible from inside a
# session: the main-agent brief reaching a SUBAGENT. "Delegate everything, never do the work
# yourself" landing in the agents that exist to do the work does not error, does not warn, and does
# not show up in any output — it just quietly makes the roster worse. Isolation on 2.1.237 is
# structural (SessionStart never fires for a subagent's own session, probe 04), so this guard is
# watching a filter the current version never exercises — which is exactly why it needs a test of
# its own: a check nothing routinely trips is a check that can rot for a whole version without
# anyone noticing, and the day the undocumented behaviour changes is the day it has to work.
#
# It asserts both directions and the scope rule, because each of the three has its own way of
# silently becoming vacuous:
#   - the SUBAGENT direction (a payload carrying agent_id must produce nothing);
#   - the MAIN direction (a payload without it must produce the brief) — without this half, a hook
#     that emitted nothing at all would read as perfectly isolated;
#   - the SCOPE rule (only brief-delivery hooks are judged, so the Stop context-monitor's
#     legitimate silence on a synthetic payload is not a failure) — and its inverse, that a
#     registrations file with no brief-delivery hook at all must FAIL rather than print
#     "✓ all 0 hook(s)", which is a green line for a project where the brief is never delivered.
#
# Self-contained: builds fixture hook scripts and registrations files, and points the guard at them
# through its documented consumer interface (METHODOLOGY_DIR / HOOKS_FILE — see scripts/README.md).
# Ends by asserting the SHIPPED fragment is green.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECK="$DIR/check-hook-agent-gating.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT
OUT="$tmproot/out"

# --- fixture hooks: each one a different way of getting the gate right or wrong ---------------
mkdir -p "$tmproot/m/hooks"
cat > "$tmproot/m/hooks/gated.sh" <<'SH'
#!/usr/bin/env bash
# The correct shape: silent when stdin carries agent_id, the brief otherwise.
stdin="$(cat)"
printf '%s' "$stdin" | grep -q '"agent_id"' && exit 0
printf 'BRIEF BODY for chunk %s\n' "${2:-1}"
SH
cat > "$tmproot/m/hooks/ungated.sh" <<'SH'
#!/usr/bin/env bash
# Answers everyone — the leak this guard exists to catch.
cat >/dev/null
printf 'BRIEF BODY for chunk %s\n' "${2:-1}"
SH
cat > "$tmproot/m/hooks/silent.sh" <<'SH'
#!/usr/bin/env bash
# Answers nobody. Perfectly "isolated", and the brief is never delivered.
cat >/dev/null
exit 0
SH
chmod +x "$tmproot/m/hooks"/*.sh

# hooks_file <name> <spec>...  — each spec is `<script>:<brief|plain>`, one command hook per spec.
# `brief` puts OPINIONATE_MAIN_AGENT.md in the args, which is how the guard recognises a
# brief-delivery hook; `plain` is any other registered hook (the Stop context-monitor's shape).
# The consumer-facing `.claude/opinionate/...` prefix is used deliberately, so the fixture
# exercises the same arg rewriting a real run does rather than side-stepping it.
hooks_file() {
  local name="$1"; shift
  local f="$tmproot/hooks-$name.json" entries="" spec script kind args
  for spec in "$@"; do
    script="${spec%%:*}"; kind="${spec##*:}"
    if [ "$kind" = "brief" ]; then
      args="[\".claude/opinionate/hooks/$script\", \".claude/opinionate/OPINIONATE_MAIN_AGENT.md\", \"1\"]"
    else
      args="[\".claude/opinionate/hooks/$script\"]"
    fi
    [ -n "$entries" ] && entries="$entries,"
    entries="$entries{\"type\":\"command\",\"command\":\"bash\",\"args\":$args}"
  done
  cat > "$f" <<JSON
{"hooks":{"SessionStart":[{"matcher":"startup","hooks":[$entries]}]}}
JSON
  echo "$f"
}

run_guard() { METHODOLOGY_DIR="$tmproot/m" HOOKS_FILE="$1" "$CHECK" >"$OUT" 2>&1; }

expect_pass() {  # <label> <hooks-file>
  local label="$1"
  if run_guard "$2"; then printf 'ok    passed: %s\n' "$label"
  else printf 'FAIL  expected to pass: %s\n' "$label"; sed 's/^/        | /' "$OUT"; fail=1; fi
}
expect_fail() {  # <label> <hooks-file> <expected-diagnostic-substring>
  local label="$1" want="$3"
  if run_guard "$2"; then
    printf 'FAIL  expected breakage to be flagged: %s\n' "$label"; sed 's/^/        | /' "$OUT"; fail=1
  elif ! grep -qF -- "$want" "$OUT"; then
    printf 'FAIL  flagged, but not for the stated reason (no "%s"): %s\n' "$want" "$label"
    sed 's/^/        | /' "$OUT"; fail=1
  else
    printf 'ok    flagged: %s\n' "$label"
  fi
}

# --- the baseline, and a checker that fails everything would die here --------------------------
expect_pass "a correctly gated brief-delivery hook" "$(hooks_file ok gated.sh:brief)"

# --- the subagent direction ---------------------------------------------------------------------
expect_fail "a brief hook that answers a payload carrying agent_id" \
  "$(hooks_file leak ungated.sh:brief)" "brief leaked to subagent"

# --- the main direction: without it, silence would read as perfect isolation ---------------------
expect_fail "a brief hook that emits nothing for the main agent either" \
  "$(hooks_file mute silent.sh:brief)" "brief not delivered"

# --- the scope rule, both ways --------------------------------------------------------------------
# A non-brief hook (the Stop context-monitor's shape) is legitimately silent on a synthetic
# payload; failing it would make the guard unkeepable. But a file with ONLY such hooks must FAIL:
# "✓ all 0 hook(s)" is a green line for a project where nothing delivers the brief at all, and it
# is indistinguishable from a real one.
expect_pass "a silent NON-brief hook beside a correctly gated brief hook" \
  "$(hooks_file scoped gated.sh:brief silent.sh:plain)"
expect_fail "a registrations file declaring no brief-delivery hook at all" \
  "$(hooks_file nobrief silent.sh:plain)" "no brief-delivery"

# --- the shipped fragment ---------------------------------------------------------------------
# Defaults, no overrides: the real hook, the real registrations, the real brief.
if "$CHECK" >"$OUT" 2>&1; then
  printf 'ok    the shipped hook withholds the brief from subagents and delivers it to the main agent\n'
else
  printf 'FAIL  the shipped settings fragment does not pass its own guard\n'; sed 's/^/        | /' "$OUT"; fail=1
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ check-hook-agent-gating.sh does not assert what it claims to assert"
  exit 1
fi
echo "✓ check-hook-agent-gating.sh catches a leak, catches an undelivered brief, scopes itself to"
echo "  brief-delivery hooks, and refuses to pass vacuously"
