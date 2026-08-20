#!/usr/bin/env bash
# codex.sh — Codex-CLI-specific helpers, sourced by every probe in this suite after
# ../../lib/probe.sh. Harness-agnostic machinery (sentinels, verdicts, emission, the runner)
# stays in ../../lib/; everything that knows what a `codex` flag or a Codex rollout record
# means lives here. That boundary is what let this suite be added beside claude-code/ without
# either one forking the convention — see ../../README.md.
#
# ---------------------------------------------------------------------------------------
# ISOLATION: a scratch $CODEX_HOME, not flags.
#
# Claude Code's suite isolates with `--setting-sources project`. Codex has no equivalent
# flag that keeps the layers a probe needs (`--ignore-user-config` drops ~/.codex/config.toml
# but leaves the rest of the home, and gives no control over ~/.codex/agents or hooks.json).
# Codex does something better: $CODEX_HOME redirects the ENTIRE user layer — config.toml,
# hooks.json, agents/, skills/, sessions/, caches — to a directory of our choosing. Every
# probe builds a fresh one under its own workdir, so:
#
#   * the user's real ~/.codex is READ exactly once, for auth.json, and never written;
#   * a probe can write a "user-level" hooks.json or agents/*.toml and measure it, without
#     the namespaced-file-then-delete dance a shared home would force;
#   * two probes cannot contaminate each other through persisted global state.
#
# The one thing that cannot be redirected is credentials, so codex_home copies auth.json
# (mode 0600) into the scratch home. That copy is a real secret sitting in $TMPDIR: run.sh
# scrubs every copy on exit via codex_scrub_auth, and probes must never move one elsewhere.
#
# SO: NEVER RUN A PROBE DIRECTLY — always through run.sh, including for a single probe
# (`PROBES_FILTER='07-*.sh' scripts/probes/codex/run.sh`). run.sh is what owns the scrub trap.
# A probe invoked as `bash probes/07-….sh` stages its 0600 auth.json under
# $TMPDIR/probe-<id>-$$ and NOTHING removes it, so a debugging shortcut quietly leaves a
# credential on disk. If you already did, clean up with:
#   find "${TMPDIR:-/tmp}" -maxdepth 2 -name auth.json -path '*probe-*' -delete
#
# ---------------------------------------------------------------------------------------
# NO BUDGET CAP EXISTS. `codex exec` has no --max-budget-usd. The substitutes are: the
# cheapest model ($CODEX_MODEL, default gpt-5.4-mini), one-sentence prompts, a read-only
# sandbox so no run can wander into real work, and codex_exec's watchdog — a hung or
# runaway turn is killed rather than billed. Do not remove the watchdog to "let a slow probe
# finish"; a probe that needs minutes is a probe that stopped measuring one fact.

# ---------------------------------------------------------------------------------------
# ABORTING FROM INSIDE A COMMAND SUBSTITUTION.
#
# probe_abort writes an honest `inconclusive` and calls `exit 0`. That exits only the
# SUBSHELL when the aborting helper was invoked inside `$( … )` — and every probe assigns its
# scratch paths exactly that way (`home="$(codex_home home)"`). The probe then carries on
# with empty paths, and any later probe_emit OVERWRITES the honest inconclusive with a real
# verdict.
#
# Caught in review on probe 09 and reproduced in isolation: a failing codex_hooks left the
# caller's parsed fields empty, `[ "" -eq 0 ]` errored through every branch, and the closing
# `else` emitted `diverged` with an observed line reading "head= mid= tail=". That is README
# rule 1 exactly inverted — a scaffolding failure rendered as a finding about the harness,
# which is the one outcome this whole suite exists to make impossible.
#
# The fix is to put the abort somewhere a subshell cannot forget it: the filesystem. codex_abort
# drops a marker before delegating to probe_abort, and every probe calls codex_abort_check at
# TOP LEVEL once its scaffolding is built. The already-written `inconclusive` stands.

# codex_abort <reason> — probe_abort, made survivable across command substitution.
codex_abort() {
  : > "${PROBE_WORKDIR:-.}/.codex-probe-aborted" 2>/dev/null
  probe_abort "$1"
}

# codex_abort_check — call at TOP LEVEL after scaffolding, and after any `$( … )` that may
# have aborted inside itself. Re-exits the probe where `exit` actually ends it.
codex_abort_check() {
  [ -f "${PROBE_WORKDIR:-.}/.codex-probe-aborted" ] || return 0
  exit 0
}

# ------------------------------------------------------------------ scratch home + project

# codex_home <name> — a scratch $CODEX_HOME with credentials, echoed.
# Aborts (inconclusive, never a pass) if there is no auth.json to copy: an unauthenticated
# run fails at the API and every downstream absence would read as a harness fact.
codex_home() {
  local d; d="$(probe_scratch "$1")"
  local src="${CODEX_REAL_HOME:-$HOME/.codex}/auth.json"
  [ -f "$src" ] || codex_abort "no credentials at $src — cannot drive codex (log in first; do NOT work around this)"
  install -m 600 "$src" "$d/auth.json" 2>/dev/null || codex_abort "could not stage credentials into the scratch CODEX_HOME"
  printf '%s' "$d"
}

# codex_project <name> — a scratch project directory the probe owns outright. `git init`
# because Codex resolves the project root (the top of the AGENTS.md chain) from the git root;
# a non-repo directory changes which files are discovered and would silently reshape the
# very chain most of these probes measure.
codex_project() {
  local d; d="$(probe_scratch "$1")"
  ( cd "$d" && git init -q . ) >/dev/null 2>&1 || codex_abort "git init failed in the scratch project"
  printf '%s' "$d"
}

# codex_trust <home> <project-dir> — the NON-INTERACTIVE trust act, appended to the scratch
# home's config.toml. Codex skips every project-scoped `.codex/` layer (config, hooks, agents,
# rules) until the project is trusted, and the TUI's trust prompt has no headless twin; this
# key is what a playbook would have to write. Observed 2026-08-20 to flip a project-local
# `.codex/config.toml` from ignored to applied (probe 10).
codex_trust() {
  local home="$1" proj="$2"
  printf '[projects."%s"]\ntrust_level = "trusted"\n' "$proj" >> "$home/config.toml"
}

# ------------------------------------------------------------------ the app-server channel
#
# THE SECOND FREE EVIDENCE CHANNEL, and the more powerful one.
#
# `codex debug prompt-input` renders the main session's assembled prompt without contacting
# the API, which answers context-membership questions for free. `codex app-server` is the
# other half: a local JSON-RPC server, also free, that exposes the harness's OWN VIEW of its
# configuration state — `hooks/list` reports every hook it resolved with its trust status and
# hash, `skills/list` reports every skill it discovered with its scope and path. Both honour
# $CODEX_HOME, so a scratch home's state can be read exactly as the TUI would read it.
#
# WHY THAT MATTERS BEYOND SAVING MONEY: a driven-model run can only show a hook's EFFECT, so
# "the hook did not fire" and "the hook was never resolved" look identical. The app-server
# separates them — it says whether Codex found the hook, what it thinks its trust status is,
# and what hash it computed — which is what turned probe 12's open question (where does the
# interactive trust review store its decision?) into a readable, writable file fact.
#
# The protocol is generated by the binary itself: `codex app-server generate-json-schema --out
# <dir>` writes the full request/response schema set, so the shapes used here are checkable
# against the installed version rather than remembered. `ClientRequest.json` lists 95 methods;
# only the two read-only ones are used here, deliberately — the same protocol carries
# `config/value/write`, `turn/start` and friends, and a probe suite has no business driving
# those against a real home.
#
# NOTE: `hooks/list` and `skills/list` need no credentials (verified 2026-08-20 against a
# scratch home holding no auth.json). Probes still build their home with codex_home, because
# the same home is usually driven with `codex exec` afterwards.

# codex_app_server <home> <tag> <await-id> <request-json>... — one app-server conversation.
# Prepends the initialize/initialized handshake, writes every request, waits for the response
# carrying <await-id>, then closes stdin so the server exits. Echoes the responses file path.
#
# THREE MECHANICS, EACH LOAD-BEARING:
#
# (1) STDIN MUST STAY OPEN. The server shuts down the moment stdin closes, and a request
#     written into a closed pipe is simply never answered — which reads as "the harness
#     returned nothing about this hook", i.e. a scaffolding failure wearing a finding's
#     clothes. So the requests go through a FIFO held open on fd 8.
# (2) THE FIFO IS OPENED READ-WRITE (`8<>`), never write-only. `exec 8>fifo` BLOCKS until a
#     reader appears, so a server that failed to start would hang the probe forever instead
#     of failing it. Read-write never blocks; closing fd 8 still delivers EOF to the server,
#     because it is then the only write end.
# (3) THE WAIT IS A FOREGROUND POLL, for the same reason codex_exec's watchdog is — a
#     backgrounded `( sleep N; kill )` orphans its sleep and leaves stray processes on the
#     user's machine after the suite has finished.
codex_app_server() {
  local home="$1" tag="$2" await="$3"; shift 3
  local dir="$home/appserver.d"; mkdir -p "$dir"
  local out="$dir/$tag.resp.jsonl" err="$dir/$tag.err.txt" fifo="$dir/$tag.fifo"
  rm -f "$out" "$err" "$fifo"
  mkfifo "$fifo" 2>/dev/null || { : > "$out"; printf '%s' "$out"; return 1; }
  : > "$out"
  ( CODEX_HOME="$home" "${CODEX_BIN:-codex}" app-server --listen stdio:// < "$fifo" ) \
    > "$out" 2> "$err" &
  local pid=$!
  exec 8<> "$fifo"
  printf '%s\n' '{"id":1,"method":"initialize","params":{"clientInfo":{"name":"opinionate-probe","version":"0"}}}' >&8
  printf '%s\n' '{"method":"initialized"}' >&8
  local r
  for r in "$@"; do printf '%s\n' "$r" >&8; done
  local waited=0 secs="${CODEX_APPSERVER_TIMEOUT_SECS:-60}"
  while ! grep -q "\"id\":$await" "$out" 2>/dev/null; do
    [ "$waited" -ge "$secs" ] && break
    kill -0 "$pid" 2>/dev/null || break
    sleep 1; waited=$((waited + 1))
  done
  exec 8>&-
  local closing=0
  while kill -0 "$pid" 2>/dev/null; do
    if [ "$closing" -ge 10 ]; then kill -9 "$pid" 2>/dev/null; break; fi
    sleep 1; closing=$((closing + 1))
  done
  wait "$pid" 2>/dev/null
  rm -f "$fifo"
  printf '%s' "$out"
}

# codex_parse_response <responses-file> <jq-filter-on-the-id-2-result> — the parsing half,
# kept separate from the driving half ON PURPOSE: the drive needs a live CLI and cannot be
# self-tested offline, while the parse is exactly where a silent-empty bug would live (a
# changed response envelope, a `.data` that became `.entries`) and would turn "the harness
# reported nothing" into a finding. Returns non-zero when it selected nothing, so no caller
# can mistake an unanswered request for an empty configuration.
codex_parse_response() {
  local f="$1" filter="$2" lines
  [ -f "$f" ] || return 1
  lines="$(jq -c "select(.id==2) | .result | $filter" < "$f" 2>/dev/null)"
  [ -n "$lines" ] || return 1
  printf '%s\n' "$lines"
}

# codex_hooks_list <home> <project> [tag] — every hook Codex resolved for that project, one
# HookMetadata object per line (key, currentHash, trustStatus, source, sourcePath, eventName).
codex_hooks_list() {
  local home="$1" proj="$2" tag="${3:-hookslist}" out
  out="$(codex_app_server "$home" "$tag" 2 \
    "$(jq -nc --arg p "$proj" '{id:2, method:"hooks/list", params:{cwds:[$p]}}')")"
  codex_parse_response "$out" '.data[]? | .hooks[]?'
}

# codex_skills_list <home> <project> [tag] — every skill Codex discovered for that project,
# one SkillMetadata object per line (name, scope, path, enabled, description). forceReload
# bypasses the skills cache: a probe that wrote a skill file milliseconds earlier must not be
# answered from a cache populated before it existed.
codex_skills_list() {
  local home="$1" proj="$2" tag="${3:-skillslist}" out
  out="$(codex_app_server "$home" "$tag" 2 \
    "$(jq -nc --arg p "$proj" '{id:2, method:"skills/list", params:{cwds:[$p], forceReload:true}}')")"
  codex_parse_response "$out" '.data[]? | .skills[]?'
}

# codex_hook_trust_write <home> <key> <hash> — the PERSISTED hook-trust act, written into the
# scratch home's config.toml as `[hooks.state."<key>"] trusted_hash = "<hash>"`.
#
# The key and the hash are NOT derivable offline — the key is Codex's own hook identity
# (`<hooks.json path>:<event>:<block index>:<hook index>`) and the hash is over the resolved
# hook spec, not over the file (verified 2026-08-20: the file's own sha256 differs). Both must
# be read back from `hooks/list`, which is why this helper takes them rather than computing
# them: an installer that guessed either would write a key Codex never reads, and the hook
# would stay untrusted with no error. Probe 13 is the measurement.
codex_hook_trust_write() {
  local home="$1" key="$2" hash="$3"
  [ -n "$key" ] && [ -n "$hash" ] \
    || codex_abort "hook key or hash was empty, so the trust act would have written a key Codex never reads"
  case "$key" in
    *'"'*) codex_abort "hook key contains a quote and would produce invalid TOML" ;;
  esac
  printf '[hooks.state."%s"]\ntrusted_hash = "%s"\n' "$key" "$hash" >> "$home/config.toml"
}

# ------------------------------------------------------------------ hook recording

# codex_recorder <home> — writes the hook script this suite records evidence through, and
# echoes the directory its payloads land in. Hook stdin is the harness's own account of an
# event and cannot be re-narrated by the model, so it is the primary evidence channel here
# exactly as it is in the Claude Code suite.
#
# TWO DELIBERATE CHOICES, BOTH LEARNED THE HARD WAY:
#
# (1) ONE FILE PER INVOCATION, never a shared append log. Hooks fire concurrently and
#     appending races; the claude-code suite caught interleaved lines poisoning the very
#     counts a probe existed to take. Separate files make the race structurally impossible.
# (2) THE RECORD DIRECTORY IS BAKED INTO THE HOOK COMMAND LINE, not passed via the
#     environment. A hook that inherits nothing writes nowhere, and "wrote nowhere" is
#     indistinguishable from "never fired" — which is the exact confusion every absence probe
#     in this suite depends on not having. An argv path cannot be stripped by an environment
#     policy.
codex_recorder() {
  local home="$1" dir="$1/hook-events.d"
  mkdir -p "$dir"
  cat > "$home/record-hook.sh" <<'SH'
#!/usr/bin/env bash
# $1 = record dir (absolute), $2 = tag, $3... = optional text to echo back to Codex as
# injected context. stdin is the hook payload.
umask 077
d="$1"; tag="$2"; shift 2
mkdir -p "$d"
cat > "$d/$tag.$$.$RANDOM.json"
[ $# -gt 0 ] && printf '%s\n' "$*"
exit 0
SH
  chmod +x "$home/record-hook.sh"
  printf '%s' "$dir"
}

# codex_hook_cmd <home> <tag> [injected-text...] — the command string for a hooks.json entry.
codex_hook_cmd() {
  local home="$1" tag="$2"; shift 2
  printf 'bash %s/record-hook.sh %s/hook-events.d %s %s' "$home" "$home" "$tag" "$*"
}

# codex_hooks <home> <json> — writes the scratch home's hooks.json.
#
# The JSON is validated here, not trusted. A malformed hooks file leaves the run with NO
# hooks and the probe then observes nothing — which reads as a harness fact rather than as
# the typo it is. (The claude-code suite lost a probe to exactly this and now validates in
# the same place; the failure mode is the library's, not the harness's, so it is caught here.)
codex_hooks() {
  local home="$1" json="$2"
  printf '%s' "$json" | jq -e . >/dev/null 2>&1 \
    || codex_abort "hooks JSON was empty or invalid, so the run would have had no hooks at all"
  printf '%s' "$json" > "$home/hooks.json"
}

# codex_recorder_hooks <home> <event...> — hooks JSON registering the recorder on each named
# event with a match-all matcher.
#
# `""` IS a match-all matcher on Codex 0.148.0 (observed 2026-08-20: an empty SessionStart
# matcher fired on `source: "startup"`). That is the opposite of Claude Code, where an empty
# matcher never fires and a `.*` wildcard is needed — do not port that workaround here
# without re-observing, and do not assume it stayed true after an upgrade: probe 03's
# main-agent control is what would catch the day it changes.
codex_recorder_hooks() {
  local home="$1"; shift
  local hooks="{}" ev
  for ev in "$@"; do
    hooks="$(printf '%s' "$hooks" | jq --arg ev "$ev" --arg c "$(codex_hook_cmd "$home" "$ev")" \
      '.[$ev] = [{matcher:"", hooks:[{type:"command", command:$c}]}]')"
  done
  printf '%s' "$hooks" | jq -c '{hooks: .}'
}

# ------------------------------------------------------------------ driving the CLI

# codex_exec <home> <project> <prompt> [extra args...] — one headless Codex turn, isolated.
# Writes the JSONL event stream to <project>/stream.jsonl and echoes that path.
#
# Flags, and why each is load-bearing:
#   --json                              the event stream; the text output hides tool calls,
#                                       spawned-agent state and usage
#   --dangerously-bypass-hook-trust     hooks are trust-reviewed, and a FRESH $CODEX_HOME has
#                                       reviewed nothing — observed 2026-08-20: without this
#                                       flag not even the scratch home's own hooks.json fires.
#                                       It is scoped to the invocation and writes no trust
#                                       state. Set CODEX_HOOK_TRUST_BYPASS=0 to omit it; that
#                                       is probe 12's measurement and nothing else's, because
#                                       every other probe needs its hooks to actually run.
#   -s read-only                        no probe needs to write; a read-only sandbox is what
#                                       stops a driven model turning a probe into real work
#   -C <project>                        the project root the AGENTS.md chain is built from
#   < /dev/null                         `codex exec` reads stdin and appends it as a <stdin>
#                                       block; a pipeline's stdin would silently join the prompt
#
# The watchdog stands in for the budget cap Codex does not have. Killing a stuck turn costs
# a verdict (the probe reports inconclusive, honestly); letting it run costs money.
#
# IT IS A FOREGROUND POLL, NOT A BACKGROUND TIMER, and that is deliberate. The obvious shape —
# `( sleep "$secs"; kill -9 "$pid" ) & wd=$!` … `kill "$wd"` — kills the SUBSHELL and orphans
# its `sleep`, which then survives the whole suite. Observed: a handful of stray `sleep 360`
# processes still running long after the run that spawned them finished. They are inert (the
# subshell holding the `kill -9` is gone), but leaving stray processes behind on a user's
# machine is not something a probe suite gets to do. Polling keeps every process this function
# starts inside its own lifetime.
codex_exec() {
  local home="$1" proj="$2" prompt="$3"; shift 3
  local bin="${CODEX_BIN:-codex}" secs="${CODEX_TIMEOUT_SECS:-360}"
  local bypass=(--dangerously-bypass-hook-trust)
  [ "${CODEX_HOOK_TRUST_BYPASS:-1}" = "0" ] && bypass=()
  ( cd "$proj" && CODEX_HOME="$home" "$bin" exec --json \
      "${bypass[@]+"${bypass[@]}"}" \
      -m "${CODEX_MODEL:-gpt-5.4-mini}" \
      -s "${CODEX_SANDBOX:-read-only}" \
      -C "$proj" "$@" "$prompt" < /dev/null ) > "$proj/stream.jsonl" 2> "$proj/stderr.txt" &
  local pid=$! waited=0
  while kill -0 "$pid" 2>/dev/null; do
    if [ "$waited" -ge "$secs" ]; then kill -9 "$pid" 2>/dev/null; break; fi
    sleep 2; waited=$((waited + 2))
  done
  wait "$pid" 2>/dev/null
  printf '%s' "$proj/stream.jsonl"
}

# codex_prompt_input <home> <project> [prompt] — the FREE evidence channel: `codex debug
# prompt-input` renders the model-visible prompt item list without contacting the API.
# It is the harness's own account of what a session's context is built from, so any question
# answerable here should be asked here — it costs nothing and cannot be re-narrated by a
# model. Its limit is scope: it renders the MAIN session only, so nothing about subagents,
# hooks or injection can be answered from it.
codex_prompt_input() {
  local home="$1" proj="$2" prompt="${3:-hello}"
  ( cd "$proj" && CODEX_HOME="$home" "${CODEX_BIN:-codex}" debug prompt-input "$prompt" ) \
    2>/dev/null
}

# ------------------------------------------------------------------ reading the evidence

# codex_hook_payloads <home> <tag> — recorded hook stdin objects for one event tag, one JSON
# object per line. `jq -c` both validates and flattens, so a half-written payload drops out
# rather than corrupting a count.
codex_hook_payloads() {
  local dir="$1/hook-events.d" tag="$2" f found=0
  [ -d "$dir" ] || return 1
  for f in "$dir/$tag."*.json; do
    [ -f "$f" ] || continue
    found=1
    jq -c . < "$f" 2>/dev/null
  done
  [ "$found" -eq 1 ]
}

# codex_recorder_reachable <home> — THE control every absence probe in this suite runs first.
#
# Hook firing on 0.148.0 was observed to be intermittent across otherwise-identical
# invocations (2026-08-20; cause not isolated — see the findings record). Without a control,
# a silent recorder makes every "no payload" read as evidence of absence, which is the single
# way this suite could produce confident lies. So: a main-agent SessionStart payload is
# required before any absence is allowed to mean anything. Probes registering SessionStart
# for their own measurement get this control for free; the rest register it deliberately.
codex_recorder_reachable() {
  local home="$1" n
  n="$(codex_hook_payloads "$home" SessionStart 2>/dev/null | grep -c .)"
  [ "${n:-0}" -gt 0 ]
}

# codex_count_lines <file> — non-empty lines, 0 for a missing file. `grep -c . f || echo 0`
# prints "0\n0" (grep prints its count AND exits 1 on no match), and a two-line "count"
# poisons every arithmetic comparison downstream.
codex_count_lines() {
  local n; n="$(grep -c . "$1" 2>/dev/null)"; printf '%s' "${n:-0}"
}

# codex_count_matching <file> <jq-filter> — number of JSONL records the filter selects.
codex_count_matching() {
  local n
  [ -f "$1" ] || { printf '0'; return 0; }
  n="$(jq -r "$2" < "$1" 2>/dev/null | grep -c .)"; printf '%s' "${n:-0}"
}

# codex_all_payloads <home> — every recorded hook payload, whatever tag it was written under,
# one JSON object per line. Used where the QUESTION is about subagents rather than about a
# particular event, so a probe is not silently blind to a payload that arrived under a tag it
# forgot to read.
codex_all_payloads() {
  local dir="$1/hook-events.d" f found=0
  [ -d "$dir" ] || return 1
  for f in "$dir"/*.json; do
    [ -f "$f" ] || continue
    found=1
    jq -c . < "$f" 2>/dev/null
  done
  [ "$found" -eq 1 ]
}

# codex_child_transcripts <home> — absolute paths of the rollout files of every subagent that
# ran, taken from ANY payload that carries an agent_id.
#
# Two payload shapes name a child's rollout and the probes must not depend on which one
# arrived: SubagentStop carries `agent_transcript_path` (its own `transcript_path` is the
# PARENT's), while SubagentStart's `transcript_path` already IS the child's. Reading only
# SubagentStop cost a real probe run — subagent hooks did not fire under a custom agent_type
# and a probe that could have located the children another way reported that nothing ran.
#
# This is the best evidence channel Codex offers and the reason most of this suite reads
# files rather than model prose: a subagent's rollout is the harness's own record of what
# that child session was assembled from and what it replied. Observed live on 2026-08-20: a
# subagent whose context demonstrably CONTAINED an injected sentinel (its rollout carries the
# developer item verbatim) nonetheless answered "ABSENT". Testimony was wrong and the record
# was right, in the same run — treat a model's answer as corroboration, never as the finding.
codex_child_transcripts() {
  # The fallback is scoped to SubagentStart deliberately. On SubagentStop `transcript_path` is
  # the PARENT's rollout, so an unscoped `// .transcript_path` would hand back the main
  # session's file as if it were a child's — and probe 04, whose whole finding is that a
  # sentinel is in one and not the other, would then compare a file against itself.
  codex_all_payloads "$1" 2>/dev/null \
    | jq -r 'select(.agent_id != null)
             | if .agent_transcript_path then .agent_transcript_path
               elif .hook_event_name == "SubagentStart" then (.transcript_path // empty)
               else empty end' 2>/dev/null | sort -u
}

# codex_session_rollouts <home> — every rollout file the scratch home holds, oldest first.
# The filename carries an ISO timestamp, so lexicographic order IS chronological and the
# first entry is the session that started earliest.
codex_session_rollouts() {
  find "$1/sessions" -name 'rollout-*.jsonl' 2>/dev/null | sort
}

# codex_child_rollouts <home> — the subagents' rollouts, by the best channel available.
#
# WHY A SECOND CHANNEL EXISTS AT ALL. Hook payloads are the authoritative answer — a payload
# NAMES the child — so they are used whenever they arrived. But subagent hooks were observed
# on 2026-08-20 not to fire for a spawn carrying a CUSTOM agent_type (neither an empty nor a
# ".*" matcher recorded anything, while the same registration recorded reliably for
# agent_type "default"). That took out exactly the two probes about custom roles, which
# reported "no subagent ran" while three rollout files sat on disk with the roles' own
# instructions inside them. The rollout directory is written by the harness and does not
# depend on hooks, so it is the fallback: everything except the main session's file.
#
# The main session is identified from SessionStart when available, else as the earliest
# rollout. The empty-main guard is not paranoia — `grep -vF ""` matches every line and would
# silently return NOTHING, turning a fallback meant to find more children into one that finds
# none.
codex_child_rollouts() {
  local hooked main
  hooked="$(codex_child_transcripts "$1")"
  if [ -n "$hooked" ]; then printf '%s\n' "$hooked"; return 0; fi
  main="$(codex_main_transcript "$1")"
  [ -n "$main" ] || main="$(codex_session_rollouts "$1" | head -1)"
  if [ -z "$main" ]; then codex_session_rollouts "$1"; return 0; fi
  codex_session_rollouts "$1" | grep -vF -- "$main"
}

# codex_main_transcript <home> — the main session's rollout path, from SessionStart.
codex_main_transcript() {
  codex_hook_payloads "$1" SessionStart 2>/dev/null \
    | jq -r '.transcript_path // empty' 2>/dev/null | head -1
}

# codex_subagent_messages <home> — each subagent's final message, from SubagentStop's
# `last_assistant_message`. Recorded by the harness, so it beats the parent's relay of what a
# child "said" (which is narration and can be fabricated).
codex_subagent_messages() {
  codex_hook_payloads "$1" SubagentStop 2>/dev/null \
    | jq -r '.last_assistant_message // empty' 2>/dev/null
}

# codex_rollout_agents_md <rollout-file> — the AGENTS.md text Codex assembled for THAT
# session, from the `world_state` record's `state.agents_md.text`. Session-scoped and
# recorded, so it answers "did the instruction chain reach this session" without depending on
# whether the session also inherited its parent's turn history.
codex_rollout_agents_md() {
  jq -r 'select(.type=="world_state") | .payload.state.agents_md.text // empty' < "$1" 2>/dev/null
}

# codex_rollout_developer_items <rollout-file> — the developer-role prompt items of a
# session, which is where hook-injected context lands (observed 2026-08-20: SubagentStart
# stdout appears as its own developer item in the child's rollout).
codex_rollout_developer_items() {
  jq -r 'select(.type=="response_item" and .payload.role=="developer")
         | .payload.content[]?.text // empty' < "$1" 2>/dev/null
}

# codex_rollout_turn_model <rollout-file> — "<model>/<effort>" per turn, from `turn_context`.
# The recorded channel for probe 06: what a role file's `model` / `model_reasoning_effort`
# actually resolved to for a spawned session, rather than what anyone says it should be.
codex_rollout_turn_model() {
  jq -r 'select(.type=="turn_context") | .payload | ((.model // "?") + "/" + (.effort // "unset"))' \
    < "$1" 2>/dev/null
}

# codex_spawned_thread_ids <project> — receiver thread ids of every spawn_agent call in the
# stream, i.e. which agents this run actually created.
codex_spawned_thread_ids() {
  probe_jsonl "$1/stream.jsonl" \
    'select(.type=="item.completed") | .item | select(.type=="collab_tool_call")
     | select(.tool=="spawn_agent") | .receiver_thread_ids[]?' 2>/dev/null | sort -u
}

# codex_final_text <project> — the run's last agent message (model testimony; use only as
# corroboration, and say so in the finding).
codex_final_text() {
  probe_jsonl "$1/stream.jsonl" \
    'select(.type=="item.completed") | .item | select(.type=="agent_message") | .text' 2>/dev/null \
    | tail -1
}

# codex_usage <project> — the turn's token usage, for the cost line of the findings record.
codex_usage() {
  probe_jsonl "$1/stream.jsonl" 'select(.type=="turn.completed") | .usage | tostring' 2>/dev/null \
    | tail -1
}

# codex_failed <project> — true when the run never reached a completed turn, so a probe can
# report inconclusive instead of reading meaning into an empty stream.
codex_failed() {
  local ok; ok="$(probe_jsonl "$1/stream.jsonl" 'select(.type=="turn.completed") | "ok"' 2>/dev/null | grep -c '^ok$')"
  [ "${ok:-0}" -eq 0 ]
}

# codex_scrub_auth <dir> — delete every staged credential copy under a directory tree. Called
# by run.sh from an EXIT trap so a crashed suite still leaves no secret in $TMPDIR.
codex_scrub_auth() {
  [ -d "$1" ] || return 0
  find "$1" -name auth.json -type f -delete 2>/dev/null
  return 0
}
