#!/usr/bin/env bash
# Test harness for codex/lib/codex.sh — the per-harness half of the guard's guard.
#
# WHY THIS FILE EXISTS. `scripts/probes/test-probe-lib.sh` covers the harness-agnostic libs,
# leaving everything that knows what a `codex` flag or a Codex rollout record means uncovered —
# and in the Claude Code suite that is exactly where the two worst bugs lived, both of which
# produced wrong numbers in a committed findings record before a human caught them.
#
# The Codex lib carries the same hazards plus two of its own, and every assertion below exists
# because getting one wrong would make a probe lie rather than fail:
#
#   * THE RECORD DIRECTORY IS AN ARGUMENT, NOT AN ENVIRONMENT VARIABLE. A hook that inherits
#     nothing writes nowhere, and "wrote nowhere" is indistinguishable from "never fired" —
#     which is the confusion every absence probe in this suite depends on not having. The
#     argv form is pinned here so a refactor back to $REC_DIR fails loudly instead of turning
#     every absence probe into a false confirmation.
#   * THE ROLLOUT READERS ARE THE PRIMARY EVIDENCE CHANNEL. Observed live on 2026-08-20: a
#     subagent whose rollout demonstrably carried an injected sentinel still answered
#     "ABSENT". The suite trusts the file over the model precisely because of runs like that,
#     so a reader that silently returns nothing would quietly demote every probe back to
#     testimony. They are exercised here against a synthetic rollout with known contents.
#
# Everything runs offline: no CLI, no API calls, no money.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$DIR/.." && pwd)"
LIB="$ROOT/lib/probe.sh"
CX="$DIR/lib/codex.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

ok()  { printf 'ok    %s\n' "$1"; }
bad() { printf 'FAIL  %s\n' "$1"; fail=1; }
expect_eq() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1 (expected '$2', got '$3')"; fi; }

# Exported, not prefixed: an assignment in front of `.` does not reliably survive the source
# in non-POSIX bash, and the helpers under test (codex_home → probe_scratch) read both.
export PROBE_ID=codextest PROBE_WORKDIR="$tmproot/w"
# shellcheck source=lib/probe.sh
. "$LIB"
# shellcheck source=codex/lib/codex.sh
. "$CX"

# ---------------------------------------------------------------- counting helpers
#
# `grep -c . f || echo 0` prints "0\n0" — grep both prints its count AND exits 1 on no match,
# and a two-line "count" poisons every arithmetic comparison after it.

empty="$tmproot/empty.jsonl"; : > "$empty"
three="$tmproot/three.jsonl"
printf '{"a":1}\n{"a":2,"agent_id":"x"}\n{"a":3}\n' > "$three"

expect_eq "count_lines: counts non-empty lines" "3" "$(codex_count_lines "$three")"
expect_eq "count_lines: empty file is a single 0" "0" "$(codex_count_lines "$empty")"
expect_eq "count_lines: missing file is a single 0" "0" "$(codex_count_lines "$tmproot/nope.jsonl")"
expect_eq "count_matching: selects records" "1" "$(codex_count_matching "$three" 'select(.agent_id != null) | .agent_id')"
expect_eq "count_matching: no match is a single 0" "0" "$(codex_count_matching "$three" 'select(.no != null) | .no')"
expect_eq "count_matching: missing file is a single 0" "0" "$(codex_count_matching "$tmproot/nope.jsonl" '.a')"

# ---------------------------------------------------------------- hook recording

home="$tmproot/home"; mkdir -p "$home"
dir="$(codex_recorder "$home")"
expect_eq "recorder: reports its own payload directory" "$home/hook-events.d" "$dir"

# The record dir must travel in argv. If this ever needs an environment variable, the probes
# stop being able to tell silence from unreachability.
cmd="$(codex_hook_cmd "$home" SessionStart)"
case "$cmd" in
  *"$home/hook-events.d"*) ok "hook_cmd: bakes the absolute record dir into argv" ;;
  *) bad "hook_cmd: record dir is not in the command line ('$cmd')" ;;
esac
case "$cmd" in
  *'$'*) bad "hook_cmd: contains an unexpanded variable, so the hook would write nowhere" ;;
  *) ok "hook_cmd: no unexpanded variables" ;;
esac

rec="$home/record-hook.sh"
printf '{"hook_event_name":"SessionStart","source":"startup"}' | "$rec" "$dir" SessionStart >/dev/null
printf '{"hook_event_name":"SessionStart","source":"resume"}'  | "$rec" "$dir" SessionStart >/dev/null
printf '{"hook_event_name":"SessionStart","source":"clear"}'   | "$rec" "$dir" SessionStart >/dev/null
printf '{"hook_event_name":"SubagentStop","agent_id":"a1"}'    | "$rec" "$dir" SubagentStop >/dev/null

expect_eq "payloads: every same-tag firing is recorded whole" \
  "3" "$(codex_hook_payloads "$home" SessionStart | grep -c .)"
expect_eq "payloads: each is valid JSON on its own line" \
  "clear resume startup" "$(codex_hook_payloads "$home" SessionStart | jq -r '.source' | sort | paste -sd' ' -)"
expect_eq "payloads: tags do not bleed into each other" \
  "1" "$(codex_hook_payloads "$home" SubagentStop | grep -c .)"
expect_eq "payloads: unknown tag yields nothing" \
  "0" "$(codex_hook_payloads "$home" NeverFired | grep -c .)"

printf '{"hook_event_name":"Session' > "$dir/SessionStart.truncated.json"
expect_eq "payloads: a truncated payload is dropped, not merged" \
  "3" "$(codex_hook_payloads "$home" SessionStart | grep -c .)"

if codex_hook_payloads "$tmproot/no-such-home" SessionStart >/dev/null 2>&1; then
  bad "payloads: missing recorder dir should fail, not return empty"
else
  ok "payloads: missing recorder dir fails loudly"
fi

# The recorder doubles as the injection channel: text after the tag goes to stdout, where
# Codex picks it up as extra context. With no text it must stay SILENT — a recorder that
# echoed anything would inject into the very sessions other probes are measuring.
out_silent="$(printf '{}' | "$rec" "$dir" Quiet)"
expect_eq "recorder: emits nothing on stdout when given no injection text" "" "$out_silent"
out_inject="$(printf '{}' | "$rec" "$dir" Loud "HELLO_SENTINEL")"
expect_eq "recorder: echoes injection text verbatim" "HELLO_SENTINEL" "$out_inject"

# ---------------------------------------------------------------- aborting across a subshell
#
# THE BUG THIS PINS, because it is the only one this suite has had that produced a confident
# WRONG verdict rather than an honest inconclusive. probe_abort's `exit 0` exits only the
# subshell when the aborting helper ran inside `$( … )` — which is how every probe assigns its
# scratch paths. The probe then carried on with empty fields, `[ "" -eq 0 ]` errored through
# every branch, and the closing `else` emitted `diverged`, OVERWRITING the honest inconclusive
# that probe_abort had already written. README rule 1, exactly inverted.
#
# Two properties are asserted: the marker survives the subshell (so codex_abort_check can see
# it), and the result file still holds the honest verdict at that point.
abort_home="$tmproot/abort"; mkdir -p "$abort_home"
abort_probe="$tmproot/abort-probe.sh"
cat > "$abort_probe" <<'SH'
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"
inner() { local h; h="$(probe_scratch x)"; codex_hooks "$h" 'not valid json'; printf 'REACHED'; }
out="$(inner)"
codex_abort_check
# Only reachable if the guard failed. Emitting here is what the old code did.
probe_emit --verdict diverged --register r --claim c --observed "guard failed: substitution returned '$out'"
SH
abort_rf="$tmproot/abort-result.json"
( PROBE_RESULT_FILE="$abort_rf" PROBE_ID=aborttest PROBE_WORKDIR="$tmproot/abort-wd" \
  PROBE_LIB="$LIB" PROBE_HARNESS_LIB="$CX" bash "$abort_probe" ) >/dev/null 2>&1
expect_eq "abort: a scaffolding failure inside \$( ) stays inconclusive, never becomes a verdict" \
  "inconclusive" "$(jq -r '.verdict // ""' "$abort_rf" 2>/dev/null)"
if [ -f "$tmproot/abort-wd/.codex-probe-aborted" ]; then
  ok "abort: the marker survives the subshell that exited"
else
  bad "abort: no marker written, so codex_abort_check could never fire"
fi

# codex_abort_check must be a no-op on a healthy run — a guard that always exits would take
# every probe to inconclusive and look like a very well-behaved suite.
( PROBE_ID=aborttest PROBE_WORKDIR="$tmproot/clean-wd" bash -c \
    "mkdir -p '$tmproot/clean-wd'; . '$LIB'; . '$CX'; codex_abort_check; echo CONTINUED" ) \
  > "$tmproot/clean.out" 2>/dev/null
expect_eq "abort: the check does not fire when nothing aborted" \
  "CONTINUED" "$(cat "$tmproot/clean.out" 2>/dev/null)"

# ---------------------------------------------------------------- guard PLACEMENT, per probe
#
# The mechanism above is only worth anything if each probe puts the guard in the right place,
# and review found probe 08 with it ABOVE the only substitutions that could abort — protecting
# nothing, while the invariant was asserted as true in the lib header, the run notes and a
# commit message. Prose in three places is what failed; this is the same rule as a check.
#
# The cost of the misplacement was not cosmetic. With empty paths, `cd ""` succeeds and
# CODEX_HOME="" would run a real `codex` against the user's own ~/.codex — a rule-8 isolation
# break feeding a verdict.
#
# INVARIANT: in every probe that sources the harness lib, the LAST line calling an abort-capable
# helper (codex_home / codex_project / codex_hooks / codex_hook_trust_write) must come BEFORE
# the LAST codex_abort_check. Stated on last-of-each rather than pairwise because probe 09 defines its
# scaffolding inside a function near the top and calls it much lower down; what matters is that
# no abort-capable call is left with no guard after it.
#
# KNOWN GAP (do not over-trust this check): line order is a proxy for EXECUTION order. A
# scaffolding function defined above the last guard but *called* below it — probe 09's shape,
# if a later call site were added after its final codex_abort_check — passes this check while
# actually unguarded. When adding a call site late in a probe, add a guard after it; a real
# execution-order analysis in bash would be disproportionate (reviewer-ratified, task 50).
guard_violations() { # <probe-file> -> "" if ordered correctly, else a diagnosis
  local f="$1" scaffold check
  grep -q 'PROBE_HARNESS_LIB' "$f" || { printf ''; return 0; }
  scaffold="$(grep -nE '(^|[^#[:alnum:]_])codex_(home|project|hooks|hook_trust_write)[[:space:]]' "$f" \
              | grep -vE '^[0-9]+:[[:space:]]*#' | tail -1 | cut -d: -f1)"
  [ -n "$scaffold" ] || { printf ''; return 0; }
  check="$(grep -nE '^[[:space:]]*codex_abort_check[[:space:]]*$' "$f" | tail -1 | cut -d: -f1)"
  if [ -z "$check" ]; then
    printf 'no codex_abort_check at all (abort-capable call at line %s)' "$scaffold"; return 0
  fi
  if [ "$scaffold" -gt "$check" ]; then
    printf 'abort-capable call at line %s is AFTER the last guard at line %s' "$scaffold" "$check"
  fi
}

for probe in "$DIR"/probes/*.sh; do
  v="$(guard_violations "$probe")"
  if [ -z "$v" ]; then ok "guard placement: $(basename "$probe")"
  else bad "guard placement: $(basename "$probe") — $v"; fi
done

# RED-CAPABLE: the check must actually fail on the shape review caught, or it is decoration.
# A copy of a real probe with its guard hoisted above the scaffolding is exactly probe 08's bug.
broken="$tmproot/broken-probe.sh"
{ printf '#!/usr/bin/env bash\n. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"\n'
  printf 'codex_abort_check\n'
  printf 'home="$(codex_home home)"\n'
} > "$broken"
if [ -n "$(guard_violations "$broken")" ]; then
  ok "guard placement: the check FAILS on a guard hoisted above the scaffolding"
else
  bad "guard placement: the check passed a probe whose guard protects nothing — it is decoration"
fi

# ...and must not fire on the correct shape, or it would just fail everything.
fixed="$tmproot/fixed-probe.sh"
{ printf '#!/usr/bin/env bash\n. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"\n'
  printf 'home="$(codex_home home)"\n'
  printf 'codex_abort_check\n'
} > "$fixed"
expect_eq "guard placement: the check passes a correctly ordered probe" \
  "" "$(guard_violations "$fixed")"

# ---------------------------------------------------------------- locating child rollouts
#
# Two payload shapes name a child's rollout, and the rule that picks between them is
# load-bearing: on SubagentStop `transcript_path` is the PARENT's file while
# `agent_transcript_path` is the child's; on SubagentStart `transcript_path` already IS the
# child's. An unscoped `// .transcript_path` fallback would hand probe 04 the main session's
# rollout as if it were a child's — and probe 04's entire finding is that a sentinel appears
# in one and not the other, so it would end up comparing a file against itself and confirming
# a leak that never happened.
lookup="$tmproot/lookup"; mkdir -p "$lookup"
ldir="$(codex_recorder "$lookup")"
printf '{"hook_event_name":"SessionStart","transcript_path":"/roll/main.jsonl"}' | "$rec" "$ldir" SessionStart >/dev/null
printf '{"hook_event_name":"SubagentStart","agent_id":"c1","transcript_path":"/roll/child1.jsonl"}' | "$rec" "$ldir" SubagentStartWild >/dev/null
printf '{"hook_event_name":"SubagentStop","agent_id":"c2","transcript_path":"/roll/main.jsonl","agent_transcript_path":"/roll/child2.jsonl"}' | "$rec" "$ldir" SubagentStop >/dev/null

expect_eq "all_payloads: reads every tag, not just the ones a probe remembered" \
  "3" "$(codex_all_payloads "$lookup" | grep -c .)"
expect_eq "child_transcripts: finds children recorded under ANY subagent-scoped tag" \
  "/roll/child1.jsonl /roll/child2.jsonl" "$(codex_child_transcripts "$lookup" | paste -sd' ' -)"
expect_eq "child_transcripts: never returns the parent rollout as a child's" \
  "0" "$(codex_child_transcripts "$lookup" | grep -c '/roll/main.jsonl')"
expect_eq "main_transcript: reads the SessionStart path" \
  "/roll/main.jsonl" "$(codex_main_transcript "$lookup")"

# ---------------------------------------------------------------- the reachability control
expect_eq "reachable: no payloads recorded is not reachable" \
  "1" "$(home2="$tmproot/home2"; mkdir -p "$home2"; codex_recorder "$home2" >/dev/null; codex_recorder_reachable "$home2"; echo $?)"
expect_eq "reachable: a main-agent SessionStart payload makes it reachable" \
  "0" "$(codex_recorder_reachable "$home"; echo $?)"

# ---------------------------------------------------------------- hooks.json validation
#
# A malformed hooks file leaves the run with NO hooks, and the probe then observes nothing —
# which reads as a harness fact rather than the typo it is. codex_hooks must refuse to build
# that run instead of writing junk.
hooks_result() { # <json> -> emitted verdict, or "" if nothing was emitted
  local rf="$tmproot/hooks-result.$RANDOM.json"
  ( PROBE_RESULT_FILE="$rf" PROBE_ID=codextest PROBE_WORKDIR="$tmproot/w" \
    bash -c ". '$LIB'; . '$CX'; codex_hooks '$home' \"\$1\"" _ "$1" ) >/dev/null 2>&1
  jq -r '.verdict // ""' "$rf" 2>/dev/null
}
expect_eq "hooks: invalid JSON aborts as inconclusive" "inconclusive" "$(hooks_result 'not json')"
expect_eq "hooks: empty JSON aborts as inconclusive"   "inconclusive" "$(hooks_result '')"
expect_eq "hooks: valid JSON does not abort"           ""             "$(hooks_result '{"hooks":{}}')"

codex_hooks "$home" "$(codex_recorder_hooks "$home" SessionStart SubagentStart)"
expect_eq "recorder_hooks: registers each named event with a match-all matcher" \
  "SessionStart SubagentStart" \
  "$(jq -r '.hooks | keys | join(" ")' "$home/hooks.json")"
expect_eq "recorder_hooks: matcher is the empty string (match-all on this CLI)" \
  "" "$(jq -r '.hooks.SessionStart[0].matcher' "$home/hooks.json")"

# ---------------------------------------------------------------- credentials
#
# An unauthenticated run fails at the API and every downstream absence reads as a harness
# fact, so a missing auth.json must stop the probe rather than let it proceed and "observe".
auth_result() { # <fake-home> -> emitted verdict
  local rf="$tmproot/auth-result.$RANDOM.json"
  ( PROBE_RESULT_FILE="$rf" PROBE_ID=codextest PROBE_WORKDIR="$tmproot/w2" CODEX_REAL_HOME="$1" \
    bash -c ". '$LIB'; . '$CX'; codex_home scratch >/dev/null" ) >/dev/null 2>&1
  jq -r '.verdict // ""' "$rf" 2>/dev/null
}
mkdir -p "$tmproot/no-auth"
expect_eq "home: absent credentials abort as inconclusive (never worked around)" \
  "inconclusive" "$(auth_result "$tmproot/no-auth")"

mkdir -p "$tmproot/with-auth"; printf '{"tokens":"fake"}' > "$tmproot/with-auth/auth.json"
staged="$(CODEX_REAL_HOME="$tmproot/with-auth" codex_home staged)"
if [ -f "$staged/auth.json" ]; then ok "home: stages a credential copy"; else bad "home: no credential copy staged"; fi
expect_eq "home: the staged copy is 0600" "600" "$(stat -f '%Lp' "$staged/auth.json" 2>/dev/null || stat -c '%a' "$staged/auth.json" 2>/dev/null)"
codex_scrub_auth "$PROBE_WORKDIR"
if [ -f "$staged/auth.json" ]; then bad "scrub_auth: left a credential copy behind"; else ok "scrub_auth: removes every staged copy"; fi

# ---------------------------------------------------------------- trust act
proj="$tmproot/proj"; mkdir -p "$proj"
codex_trust "$home" "$proj"
if grep -qF "[projects.\"$proj\"]" "$home/config.toml" && grep -q 'trust_level = "trusted"' "$home/config.toml"; then
  ok "trust: writes the project trust key with an absolute quoted path"
else
  bad "trust: did not write a usable projects trust entry"
fi

# ---------------------------------------------------------------- the app-server channel
#
# The DRIVE half needs a live CLI and is not exercised here (this file is offline by contract).
# The two properties that can be pinned offline are the two that would silently corrupt a
# record, and both are:
#
#   * THE PARSE. `codex_parse_response` is what turns a JSON-RPC reply into hook/skill facts.
#     If the response envelope ever moves (`.data` → something else), a parser that returned
#     empty rather than failing would hand probe 13 "no hook is configured" and probe 15 "no
#     skill registered" — findings about the harness manufactured by a shape change.
#   * NOT HANGING. codex_app_server opens its FIFO read-write precisely so a server that never
#     starts cannot block the probe forever. A write-only `exec 8>fifo` would hang here, so
#     pointing CODEX_BIN at a nonexistent binary is the red-capable version of that claim.
resp="$tmproot/appserver-resp.jsonl"
{ printf '{"id":1,"result":{"codexHome":"/x"}}\n'
  printf '{"method":"remoteControl/status/changed","params":{}}\n'
  printf '{"id":2,"result":{"data":[{"cwd":"/p","hooks":[{"key":"K1","currentHash":"sha256:abc","trustStatus":"untrusted"}],"warnings":[],"errors":[]}]}}\n'
} > "$resp"
expect_eq "app-server parse: reads the hook entry out of the id-2 result" \
  "K1" "$(codex_parse_response "$resp" '.data[]? | .hooks[]?' | jq -r '.key')"
expect_eq "app-server parse: does not mistake the handshake reply for data" \
  "1" "$(codex_parse_response "$resp" '.data[]? | .hooks[]?' | grep -c .)"

empty_resp="$tmproot/appserver-empty.jsonl"
printf '{"id":1,"result":{}}\n' > "$empty_resp"
codex_parse_response "$empty_resp" '.data[]? | .hooks[]?' >/dev/null 2>&1
expect_eq "app-server parse: an unanswered request FAILS rather than reading as 'nothing configured'" \
  "1" "$?"
codex_parse_response "$tmproot/does-not-exist.jsonl" '.data[]? | .hooks[]?' >/dev/null 2>&1
expect_eq "app-server parse: a missing responses file FAILS" "1" "$?"

moved="$tmproot/appserver-moved.jsonl"
printf '{"id":2,"result":{"entries":[{"hooks":[{"key":"K1"}]}]}}\n' > "$moved"
codex_parse_response "$moved" '.data[]? | .hooks[]?' >/dev/null 2>&1
expect_eq "app-server parse: a MOVED response envelope FAILS instead of returning empty" "1" "$?"

# Run it in a child that a watchdog can kill. Measuring elapsed time only works if the call
# RETURNS: a genuine `8>` regression blocks forever, and a self-test that hangs is a CI job
# that hangs — indistinguishable from a slow machine, and never red. The watchdog turns that
# failure mode back into a FAIL line.
ashome="$tmproot/as-home"; mkdir -p "$ashome"
( CODEX_BIN="$tmproot/no-such-codex" CODEX_APPSERVER_TIMEOUT_SECS=3 \
    codex_app_server "$ashome" nobin 2 '{"id":2,"method":"hooks/list","params":{}}' >/dev/null 2>&1 ) &
as_pid=$!
as_waited=0
while kill -0 "$as_pid" 2>/dev/null; do
  if [ "$as_waited" -ge 20 ]; then kill -9 "$as_pid" 2>/dev/null; break; fi
  sleep 1; as_waited=$((as_waited + 1))
done
wait "$as_pid" 2>/dev/null
if [ "$as_waited" -lt 20 ]; then
  ok "app-server: a missing binary returns promptly instead of blocking on the FIFO (${as_waited}s)"
else
  bad "app-server: still running after ${as_waited}s with no server — the FIFO is blocking, so a failed start hangs a probe"
fi

# ---------------------------------------------------------------- persisted hook trust
#
# The key and hash are Codex's, read back from hooks/list, never computed here — so the only
# thing this helper can get wrong is the TOML it writes, and a malformed or empty entry would
# leave probe 13 measuring a trust act that never landed and reporting the gate as unbeatable.
thome="$tmproot/trust-home"; mkdir -p "$thome"
codex_hook_trust_write "$thome" '/h/hooks.json:session_start:0:0' 'sha256:deadbeef'
if grep -qF '[hooks.state."/h/hooks.json:session_start:0:0"]' "$thome/config.toml" \
   && grep -qF 'trusted_hash = "sha256:deadbeef"' "$thome/config.toml"; then
  ok "hook trust: writes the hooks.state key with the harness's own hook key and hash"
else
  bad "hook trust: did not write a usable hooks.state entry"
fi
# The written file must be parseable TOML, or Codex reads NO config at all and the probe's
# other arms measure a home whose settings silently vanished.
if command -v python3 >/dev/null 2>&1; then
  if python3 -c 'import tomllib,sys; tomllib.load(open(sys.argv[1],"rb"))' "$thome/config.toml" 2>/dev/null; then
    ok "hook trust: the appended entry is valid TOML"
  else
    bad "hook trust: the appended entry is not valid TOML, so the whole config.toml would be ignored"
  fi
fi

qhome="$tmproot/trust-quote"; mkdir -p "$qhome"
( PROBE_WORKDIR="$tmproot/trust-quote-w"; mkdir -p "$PROBE_WORKDIR"
  PROBE_RESULT_FILE="$PROBE_WORKDIR/r.json"
  codex_hook_trust_write "$qhome" 'bad"key' 'sha256:x' ) >/dev/null 2>&1
if [ -s "$qhome/config.toml" ]; then
  bad "hook trust: wrote a key containing a quote, producing invalid TOML"
else
  ok "hook trust: refuses a key that would produce invalid TOML"
fi

ehome="$tmproot/trust-empty"; mkdir -p "$ehome"
( PROBE_WORKDIR="$tmproot/trust-empty-w"; mkdir -p "$PROBE_WORKDIR"
  PROBE_RESULT_FILE="$PROBE_WORKDIR/r.json"
  codex_hook_trust_write "$ehome" '' 'sha256:x' ) >/dev/null 2>&1
if [ -s "$ehome/config.toml" ]; then
  bad "hook trust: wrote an entry with an empty key — a trust act Codex would never match"
else
  ok "hook trust: refuses an empty key or hash rather than writing a no-op trust act"
fi

# ---------------------------------------------------------------- rollout readers
#
# A synthetic rollout with known contents. These readers ARE the suite's evidence channel;
# one silently returning nothing would demote every probe to model testimony without a
# single verdict changing.
roll="$tmproot/rollout.jsonl"
{ printf '{"type":"session_meta","payload":{"id":"s1"}}\n'
  printf '{"type":"response_item","payload":{"role":"developer","content":[{"type":"input_text","text":"PROBE_INJECTED=ZZZ"}]}}\n'
  printf '{"type":"response_item","payload":{"role":"user","content":[{"type":"input_text","text":"do the thing"}]}}\n'
  printf '{"type":"world_state","payload":{"full":true,"state":{"agents_md":{"directory":"/p","text":"# Notes\\nPROBE_AGENTS=QQQ\\n"}}}}\n'
  printf '{"type":"turn_context","payload":{"model":"gpt-5.4","effort":"low"}}\n'
} > "$roll"

expect_eq "rollout: agents_md text is read from world_state" \
  "1" "$(codex_rollout_agents_md "$roll" | grep -c 'PROBE_AGENTS=QQQ')"
expect_eq "rollout: developer items are read (where injected context lands)" \
  "1" "$(codex_rollout_developer_items "$roll" | grep -c 'PROBE_INJECTED=ZZZ')"
expect_eq "rollout: developer reader does not return user items" \
  "0" "$(codex_rollout_developer_items "$roll" | grep -c 'do the thing')"
expect_eq "rollout: turn model and effort are read together" \
  "gpt-5.4/low" "$(codex_rollout_turn_model "$roll")"

noworld="$tmproot/noworld.jsonl"; printf '{"type":"turn_context","payload":{"model":"m"}}\n' > "$noworld"
expect_eq "rollout: a rollout without world_state yields nothing, not an error string" \
  "" "$(codex_rollout_agents_md "$noworld")"
expect_eq "rollout: a missing effort renders as 'unset', never as a fabricated value" \
  "m/unset" "$(codex_rollout_turn_model "$noworld")"

# ---------------------------------------------------------------- stream readers
sproj="$tmproot/sproj"; mkdir -p "$sproj"
{ printf '{"type":"thread.started","thread_id":"t0"}\n'
  printf '{"type":"item.completed","item":{"type":"collab_tool_call","tool":"spawn_agent","receiver_thread_ids":["c1"]}}\n'
  printf '{"type":"item.completed","item":{"type":"agent_message","text":"DONE"}}\n'
  printf '{"type":"turn.completed","usage":{"input_tokens":10}}\n'
} > "$sproj/stream.jsonl"
expect_eq "stream: spawned thread ids are read from spawn_agent calls" "c1" "$(codex_spawned_thread_ids "$sproj")"
expect_eq "stream: final agent message is the last one" "DONE" "$(codex_final_text "$sproj")"
expect_eq "stream: a completed turn is not a failure" "1" "$(codex_failed "$sproj"; echo $?)"

fproj="$tmproot/fproj"; mkdir -p "$fproj"; printf '{"type":"thread.started"}\n' > "$fproj/stream.jsonl"
expect_eq "stream: a stream with no completed turn IS a failure" "0" "$(codex_failed "$fproj"; echo $?)"
eproj="$tmproot/eproj"; mkdir -p "$eproj"; : > "$eproj/stream.jsonl"
expect_eq "stream: an empty stream IS a failure, not an empty success" "0" "$(codex_failed "$eproj"; echo $?)"

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ codex lib self-test failed — probe evidence cannot be trusted."
  exit 1
fi
echo "✓ codex lib records evidence whole, refuses a hookless or unauthenticated run, and leaves no credentials behind"
