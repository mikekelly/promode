#!/usr/bin/env bash
# Test harness for grok/lib/grok.sh — the per-harness half of the guard's guard.
#
# WHY THIS FILE EXISTS. `scripts/probes/test-probe-lib.sh` covers the harness-agnostic libs,
# leaving everything that knows what a `grok` flag, a hook payload or a persisted session
# directory means uncovered — and across the sibling suites that is precisely where the bugs
# that produced WRONG numbers in a committed findings record lived.
#
# Every assertion below exists because getting it wrong would make a probe LIE rather than
# fail, and the Grok suite has four hazards of its own:
#
#   * THE PERSISTED SESSION CONTEXT IS THE EVIDENCE CHANNEL. Grok writes every session —
#     each child's included — with `prompt_context.json`, `system_prompt.txt` and
#     `chat_history.jsonl`, and the suite's central findings (the brief reaches the primary
#     only; orientation files reach every child) are read from those files rather than from
#     the model. A reader that silently returned nothing would turn "absent from the child"
#     into a false `confirmed` in the probe whose entire job is that absence.
#   * THE FIELD NAME IS THE FINDING, NOT JUST THE HIT. `prompt_body` means the agent
#     definition's system prompt and `agents_md_files` means an orientation file; a reader
#     that reported presence without the field would let "the definition leaked to the child"
#     and "the definition was also loaded as a project instruction" read identically. That
#     confusion actually happened while building the suite, and the field name caught it.
#   * AN ABSENCE SEARCH MUST COVER ALL THREE ARTIFACTS. `grok_in_session` narrowed to the
#     system prompt alone would miss a sentinel delivered through inherited history and
#     report a clean isolation that is not there.
#   * AN ACCOUNT REFUSAL MUST NOT READ AS A HARNESS FACT. The same usage-limit refusal
#     arrives as stderr text in one shape and as a stdout JSON error object in another; a
#     detector watching one stream classifies the other as "the harness said nothing".
#
# Everything runs offline: no CLI, no API calls, no money.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$DIR/.." && pwd)"
LIB="$ROOT/lib/probe.sh"
GK="$DIR/lib/grok.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

ok()  { printf 'ok    %s\n' "$1"; }
bad() { printf 'FAIL  %s\n' "$1"; fail=1; }
expect_eq() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1 (expected '$2', got '$3')"; fi; }

# Exported, not prefixed: an assignment in front of `.` does not reliably survive the source
# in non-POSIX bash, and the helpers under test read both.
export PROBE_ID=grtest PROBE_WORKDIR="$tmproot/w"
# shellcheck source=lib/probe.sh
. "$LIB"
# shellcheck source=grok/lib/grok.sh
. "$GK"

# ---------------------------------------------------------------- hook recording
#
# The record directory travels in ARGV, not in the environment: a hook that inherits nothing
# writes nowhere, and "wrote nowhere" is indistinguishable from "never fired" — the confusion
# every absence probe in this suite depends on not having.

proj="$tmproot/proj"; mkdir -p "$proj" "$proj.home"   # .home is what grok_project would have made
grok_hook_recorder "$proj"
rec="$proj/record-hook.sh"
[ -x "$rec" ] && ok "recorder: writes an executable recorder script" || bad "recorder: no executable recorder"

# The recorder must be SILENT on stdout: PreToolUse and Stop/SubagentStop stdout is consumed
# by this harness, so a chatty recorder would perturb the very sessions other probes measure.
out="$(printf '{"hookEventName":"pre_tool_use"}' | "$rec" "$proj/hook-events.d" PreToolUse)"
expect_eq "recorder: emits nothing on stdout" "" "$out"

cmd="$(jq -r '.hooks.PreToolUse[0].hooks[0].command' <<<"$(grok_recorder_hooks "$proj" PreToolUse >/dev/null; cat "$proj/.grok/hooks/probe.json")")"
case "$cmd" in
  *"$proj/hook-events.d"*) ok "recorder_hooks: bakes the absolute record dir into argv" ;;
  *) bad "recorder_hooks: record dir is not in the command line ('$cmd')" ;;
esac
case "$cmd" in
  *'$'*) bad "recorder_hooks: contains an unexpanded variable, so the hook would write nowhere" ;;
  *) ok "recorder_hooks: no unexpanded variables" ;;
esac
expect_eq "recorder_hooks: registers a match-all matcher" \
  ".*" "$(jq -r '.hooks.PreToolUse[0].matcher' "$proj/.grok/hooks/probe.json")"
# Registering hooks without trusting the project is a run with NO hooks — silently.
[ -f "$(_grok_home_for "$proj")/trusted_folders.toml" ] \
  && ok "recorder_hooks: trusts the project, without which the hooks are silently skipped" \
  || bad "recorder_hooks: did not write a trust record"

d="$proj/hook-events.d"
printf '{"hookEventName":"pre_tool_use","toolName":"spawn_subagent","toolInput":{"prompt":"p1","subagent_type":"alpha"},"sessionId":"s-main"}' | "$rec" "$d" PreToolUse
printf '{"hookEventName":"pre_tool_use","toolName":"web_fetch","toolInput":{"url":"https://example.test/x"},"sessionId":"s-main"}' | "$rec" "$d" PreToolUse
printf '{"hookEventName":"subagent_stop","subagentType":"alpha","sessionId":"s-a","lastAssistantMessage":"ALPHA_ANSWER"}' | "$rec" "$d" SubagentStop
printf '{"hookEventName":"subagent_stop","subagentType":"beta","sessionId":"s-b","lastAssistantMessage":"BETA_ANSWER"}'  | "$rec" "$d" SubagentStop

expect_eq "payloads: every same-tag firing is recorded whole" \
  "3" "$(grok_hook_payloads "$proj" PreToolUse | grep -c .)"
expect_eq "payloads: tags do not bleed into each other" \
  "2" "$(grok_hook_payloads "$proj" SubagentStop | grep -c .)"
expect_eq "payloads: unknown tag yields nothing" \
  "0" "$(grok_hook_payloads "$proj" NeverFired | grep -c .)"

printf '{"hookEventName":"pre_tool' > "$d/PreToolUse.truncated.json"
expect_eq "payloads: a truncated payload is dropped, not merged" \
  "3" "$(grok_hook_payloads "$proj" PreToolUse | grep -c .)"

if grok_hook_payloads "$tmproot/no-such-proj" PreToolUse >/dev/null 2>&1; then
  bad "payloads: missing recorder dir should fail, not return empty"
else
  ok "payloads: missing recorder dir fails loudly"
fi

# tool_inputs is the CONTAMINATION-CHECK channel: probes 03 and 04 discard a run whose spawn
# prompt already carried the sentinel. A reader that returned every tool's input, or nothing,
# would make that check either meaningless or vacuously passing.
expect_eq "tool_inputs: returns only the named tool's input" \
  '{"prompt":"p1","subagent_type":"alpha"}' "$(grok_tool_inputs "$proj" spawn_subagent)"
expect_eq "tool_inputs: a tool never called yields nothing" \
  "" "$(grok_tool_inputs "$proj" read_file)"
expect_eq "subagent_messages: each child's OWN final answer" \
  "ALPHA_ANSWER BETA_ANSWER" "$(grok_subagent_messages "$proj" | sort | paste -sd' ' -)"
expect_eq "subagent_answer: keyed by subagent type, not by spawn order" \
  "BETA_ANSWER" "$(grok_subagent_answer "$proj" beta)"
expect_eq "subagent_answer: an unknown type yields nothing, never another child's answer" \
  "" "$(grok_subagent_answer "$proj" gamma)"

# ---------------------------------------------------------------- persisted session context
#
# A synthetic session tree with INDEPENDENTLY AUTHORED contents: two sessions, one primary and
# one subagent, each carrying different sentinels in different places. The expected values
# below are written by hand from that fixture, not recomputed from the readers.

home="$(_grok_home_for "$proj")"
mksession() { # <id> <audience> <prompt_body> <agents_md content> <system prompt> <chat line>
  local dir="$home/sessions/%2Fp/$1"
  mkdir -p "$dir"
  jq -n --arg a "$2" --arg b "$3" --arg m "$4" \
    '{version:1, audience:$a, prompt_body:$b,
      agents_md_files:[{file_name:"Agents.md", file_path:"/p/Agents.md", content:$m}],
      persona_summaries:[]}' > "$dir/prompt_context.json"
  printf '%s\n' "$5" > "$dir/system_prompt.txt"
  printf '%s\n' "$6" > "$dir/chat_history.jsonl"
  jq -n --arg i "$1" '{info:{id:$i}, current_model_id:"grok-4.6", reasoning_effort:"low"}' > "$dir/summary.json"
}
mksession s-main    primary  "BRIEF_SENT is B1."  "ORIENT_SENT is O1." "system prompt with BRIEF_SENT is B1." '{"role":"user","content":"hello"}'
mksession s-child   subagent "generic child body" "ORIENT_SENT is O1." "child system prompt"                  '{"role":"user","content":"HISTORY_ONLY_SENT is H1"}'

expect_eq "session_dirs: finds every session when unfiltered" \
  "2" "$(grok_session_dirs "$proj" | grep -c .)"
expect_eq "session_dirs: filters to the primary" \
  "s-main" "$(basename "$(grok_session_dirs "$proj" primary)")"
expect_eq "session_dirs: filters to the subagent" \
  "s-child" "$(basename "$(grok_session_dirs "$proj" subagent)")"
expect_eq "session_dirs: an audience nothing matches yields nothing, not everything" \
  "0" "$(grok_session_dirs "$proj" nosuchaudience | grep -c .)"

main_dir="$home/sessions/%2Fp/s-main"; child_dir="$home/sessions/%2Fp/s-child"

# THE FIELD NAME IS THE FINDING. These four assertions are the ones that keep probe 04 honest.
expect_eq "context_fields: names prompt_body for the agent definition's system prompt" \
  "prompt_body" "$(grok_context_fields "$main_dir" "BRIEF_SENT is B1.")"
expect_eq "context_fields: names agents_md_files for an orientation file" \
  "agents_md_files" "$(grok_context_fields "$main_dir" "ORIENT_SENT is O1.")"
expect_eq "context_fields: an absent sentinel names no field at all" \
  "" "$(grok_context_fields "$child_dir" "BRIEF_SENT is B1.")"
expect_eq "context_fields: a missing session directory yields nothing rather than erroring into a match" \
  "" "$(grok_context_fields "$tmproot/nowhere" "BRIEF_SENT is B1." 2>/dev/null)"

expect_eq "in_system_prompt: counts a hit in the rendered prompt" \
  "1" "$(grok_in_system_prompt "$main_dir" "BRIEF_SENT is B1.")"
expect_eq "in_system_prompt: a missing file is a single 0, never an empty string" \
  "0" "$(grok_in_system_prompt "$tmproot/nowhere" "anything")"

# The widest search: a sentinel present ONLY in the raw chat history must still be found, or
# every absence probe reports a clean isolation it never verified.
expect_eq "in_session: finds a sentinel that exists only in chat_history.jsonl" \
  "1" "$(grok_in_session "$child_dir" "HISTORY_ONLY_SENT is H1")"
expect_eq "in_session: finds a sentinel in the structured context" \
  "1" "$(grok_in_session "$child_dir" "ORIENT_SENT is O1.")"
expect_eq "in_session: reports 0 for a sentinel that is genuinely absent" \
  "0" "$(grok_in_session "$child_dir" "BRIEF_SENT is B1.")"
expect_eq "in_session: a missing session directory is 0, not a crash" \
  "0" "$(grok_in_session "$tmproot/nowhere" "anything")"

expect_eq "orientation_contents: reports each rendered file with its CONTENT length (the truncation channel)" \
  "Agents.md	18" "$(grok_orientation_contents "$main_dir")"
expect_eq "orientation_contents: a missing session yields nothing" \
  "" "$(grok_orientation_contents "$tmproot/nowhere")"

# ---------------------------------------------------------------- account refusals
#
# Both shapes, because the CLI uses both — and an ordinary failure must NOT be mistaken for a
# refusal, or a genuine harness divergence would be excused as "we ran out of allowance".
blk="$tmproot/blk"; mkdir -p "$blk"
: > "$blk/out.json"; printf 'Error: You’ve reached your free Grok Build usage limit for now.\n' > "$blk/err.txt"
expect_eq "blocked: detects the refusal on stderr" "0" "$(grok_blocked "$blk"; echo $?)"
printf '{"type":"error","message":"You’ve reached your free Grok Build usage limit for now."}\n' > "$blk/out.json"; : > "$blk/err.txt"
expect_eq "blocked: detects the same refusal on stdout as a JSON error object" "0" "$(grok_blocked "$blk"; echo $?)"
case "$(grok_block_reason "$blk")" in
  *"usage limit"*) ok "block_reason: quotes the CLI's own words" ;;
  *) bad "block_reason: did not quote the refusal ('$(grok_block_reason "$blk")')" ;;
esac
printf '{"text":"a perfectly ordinary answer"}\n' > "$blk/out.json"; printf 'some unrelated warning\n' > "$blk/err.txt"
expect_eq "blocked: an ordinary run is not a refusal" "1" "$(grok_blocked "$blk"; echo $?)"
: > "$blk/out.json"; : > "$blk/err.txt"
expect_eq "blocked: empty streams are not a refusal (they are an honest nothing)" "1" "$(grok_blocked "$blk"; echo $?)"

expect_eq "failed: an empty answer is a failed run" "0" "$(grok_failed "$blk"; echo $?)"
printf '{"text":"OK"}\n' > "$blk/out.json"
expect_eq "failed: a real answer is not a failed run" "1" "$(grok_failed "$blk"; echo $?)"
expect_eq "failed: whitespace-only is still failure, never a pass" \
  "0" "$(printf '{"text":"  \\n "}\n' > "$blk/out.json"; grok_failed "$blk"; echo $?)"

# ---------------------------------------------------------------- the circuit breaker
#
# Once the account has refused, every later probe would be refused too — and the runner retries
# every `inconclusive`. The breaker must stop the CLI being invoked at all, or a limited
# account is charged three refusals per remaining probe.
cbwork="$tmproot/cbwork"; mkdir -p "$cbwork"
fakebin="$tmproot/fake-grok"
cat > "$fakebin" <<'SH'
#!/usr/bin/env bash
printf 'RAN\n' >> "$FAKE_GROK_LOG"
printf '{"text":"OK"}\n'
SH
chmod +x "$fakebin"
export FAKE_GROK_LOG="$tmproot/fake-grok.log"; : > "$FAKE_GROK_LOG"
cbproj="$tmproot/cbproj"; mkdir -p "$cbproj" "$cbproj.home" "$cbproj.fakehome"
( PROBE_WORKDIR="$cbwork/probe" GROK_BIN="$fakebin"; mkdir -p "$PROBE_WORKDIR"
  . "$LIB"; . "$GK"
  grok_run "$cbproj" 'hello' >/dev/null
  printf 'You’ve reached your free Grok Build usage limit for now.\n' > "$cbwork/account-blocked.txt"
  grok_run "$cbproj" 'hello again' >/dev/null )
expect_eq "circuit breaker: the CLI runs once, then not at all once the marker exists" \
  "1" "$(grep -c RAN "$FAKE_GROK_LOG")"
expect_eq "circuit breaker: the short-circuited run still reports the recorded refusal" \
  "0" "$(grok_blocked "$cbproj"; echo $?)"

# THE WRITE PATH, which is the half that has to work unaided: a real refusal must CREATE the
# marker. The test above only proves the short-circuit once a marker exists — planted by hand,
# which is exactly the step a live run does not get. Both refusal shapes are exercised, because
# grok_run has to recognise the one it is actually handed.
refuse_bin() { # <stream> -> a fake grok that refuses on that stream
  local f="$tmproot/refuse-$1"
  if [ "$1" = stdout ]; then
    printf '#!/usr/bin/env bash\nprintf %s\n' \
      "'{\"type\":\"error\",\"message\":\"You have reached your free Grok Build usage limit for now.\"}\\n'" > "$f"
  else
    printf '#!/usr/bin/env bash\nprintf %s >&2\n' \
      "'Error: You have reached your free Grok Build usage limit for now.\\n'" > "$f"
  fi
  chmod +x "$f"; printf '%s' "$f"
}
for stream in stdout stderr; do
  wdir="$tmproot/wr-$stream"; mkdir -p "$wdir/probe"
  wproj="$tmproot/wrproj-$stream"; mkdir -p "$wproj" "$wproj.home" "$wproj.fakehome"
  ( PROBE_WORKDIR="$wdir/probe" GROK_BIN="$(refuse_bin "$stream")"
    . "$LIB"; . "$GK"; grok_run "$wproj" 'hello' >/dev/null )
  expect_eq "circuit breaker: a refusal on $stream WRITES the marker for the probes after it" \
    "1" "$([ -f "$wdir/account-blocked.txt" ] && echo 1 || echo 0)"
  case "$(cat "$wdir/account-blocked.txt" 2>/dev/null)" in
    *"usage limit"*) ok "circuit breaker: the marker carries the CLI's own refusal text ($stream)" ;;
    *) bad "circuit breaker: marker written without the refusal text ($stream)" ;;
  esac
done

# A successful run must NOT write one — a breaker that trips on healthy runs would silently
# convert a whole suite into fabricated refusals.
okdir="$tmproot/wr-ok"; mkdir -p "$okdir/probe"
okproj="$tmproot/wrproj-ok"; mkdir -p "$okproj" "$okproj.home" "$okproj.fakehome"
( PROBE_WORKDIR="$okdir/probe" GROK_BIN="$fakebin" FAKE_GROK_LOG="$tmproot/ok.log"
  . "$LIB"; . "$GK"; grok_run "$okproj" 'hello' >/dev/null )
expect_eq "circuit breaker: a healthy run leaves no marker behind" \
  "0" "$([ -f "$okdir/account-blocked.txt" ] && echo 1 || echo 0)"

# STALE MARKERS ARE THE DANGEROUS CASE. The runs directory is date-stamped and therefore shared
# by every run on the same day, so a marker left by an earlier run would make a later one
# report "refused by the ACCOUNT" for every probe WITHOUT invoking anything — an observation
# nothing witnessed. run.sh must clear it at suite start. Driven for real here, with a fake
# binary and only the manual probes selected, so no CLI call and no cost.
verbin="$tmproot/fake-version-grok"
printf '#!/usr/bin/env bash\nprintf "grok 1.0.5 (test)\\n"\n' > "$verbin"; chmod +x "$verbin"
staleruns="$tmproot/stale-runs"; mkdir -p "$staleruns"
printf 'a refusal from an EARLIER run today\n' > "$staleruns/account-blocked.txt"
( GROK_BIN="$verbin" PROBES_FILTER='5*-manual-*.sh' PROBES_RUNS_DIR="$staleruns" \
  PROBES_RECORD="$tmproot/stale-record.md" "$DIR/run.sh" ) >/dev/null 2>&1
expect_eq "run.sh: clears a stale breaker marker at suite start, so it cannot speak for a run it never witnessed" \
  "0" "$([ -f "$staleruns/account-blocked.txt" ] && echo 1 || echo 0)"

# ---------------------------------------------------------------- credential residue
scrubroot="$tmproot/scrub"; mkdir -p "$scrubroot/probe-a/proj.home" "$scrubroot/probe-b/proj.home"
printf '{"tokens":"fake"}' > "$scrubroot/probe-a/proj.home/auth.json"
printf '{"tokens":"fake"}' > "$scrubroot/probe-b/proj.home/auth.json"
printf 'evidence that must survive\n' > "$scrubroot/probe-a/evidence.txt"
grok_scrub_auth "$scrubroot"
expect_eq "scrub_auth: removes every staged credential copy under the runs tree" \
  "0" "$(find "$scrubroot" -name auth.json | grep -c . || true)"
expect_eq "scrub_auth: leaves the evidence a divergence is read from" \
  "1" "$([ -f "$scrubroot/probe-a/evidence.txt" ] && echo 1 || echo 0)"

# ---------------------------------------------------------------- aborting across a subshell
#
# THE BUG THIS PINS. probe_abort's `exit 0` exits only the subshell when the aborting helper
# ran inside `$( … )` — which is how every probe assigns its scratch project
# (`proj="$(grok_project …)"`). Without the marker the probe carries on with an empty path and
# its closing `else` emits a confident verdict OVER the honest `inconclusive`: README rule 1,
# exactly inverted.
abort_probe="$tmproot/abort-probe.sh"
cat > "$abort_probe" <<'SH'
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"
proj="$(grok_project scratch)"     # no auth.json under the fake HOME -> aborts inside $( )
grok_abort_check
# Only reachable if the guard failed. Emitting here is what an unguarded probe did.
probe_emit --verdict diverged --register r --claim c --observed "guard failed: proj='$proj'"
SH
abort_rf="$tmproot/abort-result.json"
mkdir -p "$tmproot/no-auth-home"
( PROBE_RESULT_FILE="$abort_rf" PROBE_ID=aborttest PROBE_WORKDIR="$tmproot/abort-wd" \
  PROBE_LIB="$LIB" PROBE_HARNESS_LIB="$GK" HOME="$tmproot/no-auth-home" \
  bash "$abort_probe" ) >/dev/null 2>&1
expect_eq "abort: a missing credential stays inconclusive, never becomes a verdict" \
  "inconclusive" "$(jq -r '.verdict // ""' "$abort_rf" 2>/dev/null)"
if [ -f "$tmproot/abort-wd/.grok-probe-aborted" ]; then
  ok "abort: the marker survives the subshell that exited"
else
  bad "abort: no marker written, so grok_abort_check could never fire"
fi
# A guard that always exited would take every probe to inconclusive and look very well behaved.
( PROBE_ID=aborttest PROBE_WORKDIR="$tmproot/clean-wd" bash -c \
    "mkdir -p '$tmproot/clean-wd'; . '$LIB'; . '$GK'; grok_abort_check; echo CONTINUED" ) \
  > "$tmproot/clean.out" 2>/dev/null
expect_eq "abort: the check does not fire when nothing aborted" \
  "CONTINUED" "$(cat "$tmproot/clean.out" 2>/dev/null)"

# ---------------------------------------------------------------- scratch project + isolation
#
# grok_project is the isolation boundary: a scratch GROK_HOME (so the user's config, plugins
# and trusted folders are not measured as harness facts) AND a scratch HOME (because Grok
# scans ~/.claude and ~/.cursor by default — observed live: the user's own Claude Code Stop
# hook loading into a Grok session).
fakehome="$tmproot/with-auth-home"; mkdir -p "$fakehome/.grok"
printf '{"tokens":"fake"}' > "$fakehome/.grok/auth.json"
sp="$( PROBE_ID=grtest PROBE_WORKDIR="$tmproot/w3" HOME="$fakehome" bash -c \
      ". '$LIB'; . '$GK'; grok_project scratchy" )"
expect_eq "project: stages a credential copy into the scratch home" \
  "1" "$([ -f "$sp.home/auth.json" ] && echo 1 || echo 0)"
expect_eq "project: the staged credential is 0600" \
  "600" "$(stat -f '%Lp' "$sp.home/auth.json" 2>/dev/null || stat -c '%a' "$sp.home/auth.json" 2>/dev/null)"
expect_eq "project: creates the scratch HOME that keeps ~/.claude out of the measurement" \
  "1" "$([ -d "$sp.fakehome" ] && echo 1 || echo 0)"
expect_eq "project: is a git repo (discovery walks repo-root→cwd inside one, cwd only outside)" \
  "1" "$([ -d "$sp/.git" ] && echo 1 || echo 0)"
# Ten `= false` lines: five surfaces (hooks/rules/skills/agents/mcps) for each of the two
# vendors Grok scans by default.
expect_eq "project: compat is OFF by default, so a probe measures Grok and not this machine's Claude install" \
  "10" "$(grep -c 'false' "$sp.home/config.toml")"
grok_compat_default "$sp"
expect_eq "compat_default: clears the overrides so the compat probe can measure shipped defaults" \
  "0" "$(grep -c . "$sp.home/config.toml" || true)"

# The trust record must key on the CANONICAL path: $TMPDIR is a symlink on macOS
# (/var → /private/var), and an entry written against the uncanonicalised path never matches,
# so project hooks are skipped SILENTLY and the probe records an empty hook log as a harness
# fact. That happened, and cost a probe run.
grok_trust "$sp"
canon="$(cd "$sp" && pwd -P)"
if grep -qF "[folders.\"$canon\"]" "$sp.home/trusted_folders.toml"; then
  ok "trust: keys the entry on the canonical (symlink-resolved) project path"
else
  bad "trust: entry is not keyed on the canonical path ($(head -1 "$sp.home/trusted_folders.toml"))"
fi
grok_untrust "$sp"
expect_eq "untrust: removes the record, so the negative half of the trust probe is real" \
  "0" "$([ -f "$sp.home/trusted_folders.toml" ] && echo 1 || echo 0)"

# ---------------------------------------------------------------- guard PLACEMENT, per probe
#
# A guard above the substitution it is meant to guard protects nothing — and the sibling Codex
# suite shipped exactly that in one probe of twelve while three separate prose comments
# asserted the invariant held. Prose in three places is what failed there, so the ordering is
# asserted here per file instead (P7: discovery hardens into a check).
#
# INVARIANT: in every probe that sources the harness lib, the LAST line calling an
# abort-capable helper (grok_project) must come BEFORE the LAST grok_abort_check. Stated on
# last-of-each rather than pairwise so that a probe scaffolding inside a function still passes
# as long as no abort-capable call is left unguarded after it.
#
# The cost of getting this wrong is not cosmetic here either: with an empty project path,
# `cd ""` succeeds on a writable /, and GROK_HOME="" would point a real `grok` run at the
# user's own ~/.grok — a rule-8 isolation break feeding a verdict.
guard_violation() { # <probe-file> -> "" when ordered correctly, else a diagnosis
  local f="$1" scaffold check
  grep -q 'PROBE_HARNESS_LIB' "$f" || { printf ''; return 0; }
  scaffold="$(grep -nE '(^|[^#[:alnum:]_])grok_project[[:space:]]' "$f" \
              | grep -vE '^[0-9]+:[[:space:]]*#' | tail -1 | cut -d: -f1)"
  [ -n "$scaffold" ] || { printf ''; return 0; }
  # A trailing comment is allowed; anything else on the line is not, because a guard buried in
  # a compound statement may not run.
  check="$(grep -nE '^[[:space:]]*grok_abort_check([[:space:]]*#.*)?$' "$f" | tail -1 | cut -d: -f1)"
  if [ -z "$check" ]; then
    printf 'no grok_abort_check at all (abort-capable call at line %s)' "$scaffold"; return 0
  fi
  [ "$check" -gt "$scaffold" ] && { printf ''; return 0; }
  printf 'abort-capable call at line %s is AFTER the last guard at line %s' "$scaffold" "$check"
}
placement_bad=0
for pf in "$DIR"/probes/*.sh; do
  v="$(guard_violation "$pf")"
  [ -z "$v" ] || { bad "guard placement: $(basename "$pf") — $v"; placement_bad=1; }
done
[ "$placement_bad" -eq 0 ] && ok "guard placement: every probe guards its scaffold from below, not above"

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ grok lib self-test failed — probe evidence cannot be trusted."
  exit 1
fi
echo "✓ grok lib records evidence whole, names the context field it came from, tells an account refusal from a harness fact, and keeps the real ~/.grok and ~/.claude out of every run"
