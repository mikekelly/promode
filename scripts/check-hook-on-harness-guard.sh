#!/usr/bin/env bash
# Guardrail: every opinionate hook script must FAIL CLOSED off-harness — exit 0 silently when
# the stdin payload is not the Claude Code hook-event shape it was written for.
#
# WHY (rev 7 §6.3 rule 3, standing constraint §8-C3): opinionate's Claude Code delivery
# machinery is a SHARED SURFACE, not a private one. Grok reads a project's
# `.claude/settings.json` hooks and executes them (gk 02), and per-project compat disable is
# impossible — so a Grok session opened in ANY repo carrying an inlined opinionate binding
# will run these scripts, with a payload of its own shape, even in a repo that never targeted
# Grok. Under the retired plugin form the scripts were only ever reachable through Claude
# Code's own plugin loader; inlining them into `.claude/` is what makes this concrete and
# non-optional. A script that emitted the main-agent brief on an unrecognised payload would
# be broadcasting main-agent-only content into whatever harness happened to invoke it — the
# broadcast-safety limit §6.3 keeps as the one hard rule.
#
# The check is behavioural, not textual: it runs every command hook the settings fragment
# registers, on two payloads.
#   - OFF-harness (a payload with no `hook_event_name` at all — the honest stand-in for
#     "some other harness invoked this"): the script must emit NOTHING and exit 0. Exiting
#     non-zero is also a failure: a noisy error on a foreign harness is a broken repo for its
#     user, and the shared-surface rule says degrade to harmless, not to loud.
#   - ON-harness (the real event shape): the script must still do its job.
# The ON-harness leg is this check's NEGATIVE CONTROL. Without it, a check that silently ran
# the wrong path (or no script at all) would report "fails closed" on two empty outputs and
# be measuring nothing — the same blind-pass failure mode the corpus's other guard's-guards
# exist to catch. A Stop hook is legitimately silent on a synthetic no-transcript payload, so
# its on-harness leg asserts a clean exit rather than output.
#
# Requires jq. Exit 1 on violation.
set -uo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# CONSUMER INTERFACE (task 74's findings P-2/P-3; contract + examples in scripts/README.md,
# held by scripts/test-guards-consumer-interface.sh). This guard is one of the six the Claude Code
# playbook names as the crystallised half of a goal's verification — and a consumer receives none
# of them (they are not in scripts/inline-map.sh), so the only way to run one against a project is
# to point it there from upstream. Two variables do that, and they are the same two on every hook
# guard: METHODOLOGY_DIR is the tree the registrations' `.claude/opinionate/...` args resolve
# against (a consumer's is `<project>/.claude/opinionate`), and HOOKS_FILE is the JSON that
# declares them (upstream: the settings fragment; a consumer: its own `.claude/settings.json`).
METHODOLOGY="${METHODOLOGY_DIR:-$REPO/methodology}"
HOOKS="${HOOKS_FILE:-$METHODOLOGY/hooks/settings.hooks.json}"
OFF_STDIN='{"some_other_harness":true,"prompt":"hello"}'
fail=0; checked=0

[ -f "$HOOKS" ] || { echo "no settings.hooks.json — nothing to check ($HOOKS)"; exit 0; }

while IFS=$'\t' read -r event command argsjson; do
  # The fragment's args carry the CONSUMER path (.claude/opinionate/...). Point them at this
  # tree's template location so the check exercises the template — the inlined copy is
  # byte-guarded against it by check-inlined-copies.sh, so checking one checks both.
  args=()
  while IFS= read -r a; do args+=("${a/#.claude\/opinionate/$METHODOLOGY}"); done \
    < <(printf '%s' "$argsjson" | jq -r '.[]?')
  checked=$((checked + 1))
  label="$event ${args[0]##*/}${args[2]:+ chunk ${args[2]}}"

  off="$(printf '%s' "$OFF_STDIN" | "$command" "${args[@]}" 2>/dev/null)"; off_rc=$?
  if [ -n "$off" ]; then
    printf 'FAIL  %-40s off-harness payload produced %s chars (must be silent)\n' "$label" "${#off}"; fail=1
  elif [ "$off_rc" -ne 0 ]; then
    printf 'FAIL  %-40s off-harness payload exited %s (must exit 0 quietly)\n' "$label" "$off_rc"; fail=1
  else
    printf 'ok    %-40s off-harness: silent, exit 0\n' "$label"
  fi

  # --- negative control: the same script on its real event must still work ---
  on_stdin="$(jq -nc --arg e "$event" '{hook_event_name:$e,source:"startup"}')"
  on="$(printf '%s' "$on_stdin" | "$command" "${args[@]}" 2>/dev/null)"; on_rc=$?
  if [ "$on_rc" -ne 0 ]; then
    printf 'FAIL  %-40s on-harness payload exited %s [NEGATIVE CONTROL]\n' "$label" "$on_rc"; fail=1
  elif printf '%s' "$argsjson" | grep -q 'OPINIONATE_MAIN_AGENT.md' && [ -z "$on" ]; then
    printf 'FAIL  %-40s on-harness payload produced nothing [NEGATIVE CONTROL: the\n' "$label"
    printf '      check is not reaching a working script, so its off-harness pass means nothing]\n'; fail=1
  else
    printf 'ok    %-40s on-harness: still works [negative control]\n' "$label"
  fi
done < <(jq -r '
  .hooks | to_entries[] as $e | $e.value[]? as $entry | $entry.hooks[]?
  | select(.type == "command") | [$e.key, .command, ((.args // []) | @json)] | @tsv
' "$HOOKS" | sort -u)

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ a hook script does not fail closed off-harness — inlined into .claude/settings.json"
  echo "  it is reachable from any harness that reads Claude-compat config (§8-C3)."
  exit 1
fi
echo "✓ all ${checked} hook(s) silent off-harness and still working on-harness"
