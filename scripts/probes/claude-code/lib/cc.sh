#!/usr/bin/env bash
# cc.sh — Claude-Code-specific helpers, sourced by every probe in this suite after
# ../../lib/probe.sh. Harness-agnostic machinery stays in probe.sh; everything that knows
# what a `claude` flag means lives here, so the Codex and Grok suites can copy the
# convention without inheriting Claude's CLI.

# ------------------------------------------------------------------ scratch projects

# cc_project <name> — a scratch project directory the probe owns. Every probe builds its own
# from nothing: a probe that reads the real repo would be measuring this repo's config, not
# the harness.
cc_project() { probe_scratch "$1"; }

# cc_hook_recorder <project-dir> — writes the hook script every probe records evidence
# through. Hook stdin is the harness's own account of an event, immune to the model deciding
# to narrate something else, so this is the suite's primary evidence channel.
#
# ONE FILE PER INVOCATION, NOT ONE SHARED LOG. Hooks fire concurrently, and appending
# `<TAG> <payload>` lines to a single file races: caught live on 2.1.237, where an exact
# `startup` matcher and a `.*` matcher fired together and produced the interleaved line
# `SessionStartWild SessionStart {…}` plus four orphan fragments. Every count taken from that
# file was wrong, in the probe whose whole job is counting which events fired. Separate files
# make the race structurally impossible rather than unlikely.
cc_hook_recorder() {
  local proj="$1"
  mkdir -p "$proj/hook-events.d"
  cat > "$proj/record-hook.sh" <<'SH'
#!/usr/bin/env bash
# $1 = tag; stdin = the hook payload. Emits nothing on stdout so the recorder never
# perturbs the very injection behaviour other probes are measuring.
umask 022
cat > "$CC_HOOK_DIR/$1.$$.$RANDOM.json"
SH
  chmod +x "$proj/record-hook.sh"
}

# cc_settings <project-dir> <json> — writes a settings file inside the project and echoes
# its path, for passing to `--settings`. Never touches ~/.claude.
#
# The JSON is validated here because `claude -p` silently ignores a settings file that fails
# validation ("Settings files that fail validation are silently ignored in this mode"). A
# probe that built its settings with a broken jq expression therefore runs with NO hooks and
# observes nothing — which reads as a harness fact rather than as a typo. Caught live: a
# missing pair of parentheses produced an empty settings file and a probe reporting that
# SessionStart never fired at all.
cc_settings() {
  local proj="$1" json="$2"
  if ! printf '%s' "$json" | jq -e . >/dev/null 2>&1; then
    probe_abort "settings JSON was empty or invalid, so the run would have had no hooks at all"
  fi
  printf '%s' "$json" > "$proj/probe-settings.json"
  printf '%s' "$proj/probe-settings.json"
}

# cc_recorder_hooks <project-dir> <event...> — settings JSON registering the recorder on
# each named event.
#
# SessionStart is registered on all four documented sources, mirroring what opinionate's own
# hooks.json does. An empty matcher does NOT mean match-all there (observed 2026-08-20 — a
# `""` entry never fired), but a `.*` matcher DOES match (observed 2026-08-20 — it fired on
# `source: "startup"` alongside the exact matcher, i.e. matching is pattern-based and every
# matching entry runs). Probe 04 registers `.*` deliberately, as a wildcard whose firing for
# the main agent is the control that makes its silence for subagents mean something; the
# generic helper stays on the documented four so probes measure the configuration opinionate
# actually ships.
cc_recorder_hooks() {
  local proj="$1"; shift
  local cmd="bash $proj/record-hook.sh"
  local hooks="{}" ev
  for ev in "$@"; do
    if [ "$ev" = "SessionStart" ]; then
      hooks="$(printf '%s' "$hooks" | jq --arg c "$cmd" --arg ev "$ev" '
        .[$ev] = ([ "startup","resume","clear","compact" ]
                  | map({matcher:., hooks:[{type:"command", command:($c + " SessionStart")}]}))')"
    else
      hooks="$(printf '%s' "$hooks" | jq --arg c "$cmd" --arg ev "$ev" '
        .[$ev] = [{matcher:"", hooks:[{type:"command", command:($c + " " + $ev)}]}]')"
    fi
  done
  printf '%s' "$hooks" | jq -c '{hooks: .}'
}

# cc_plugin <project-dir> <plugin-name> — scaffolds a minimal loadable plugin inside the
# project and echoes its directory. The plugin carries a `marker.txt` whose content is a
# sentinel, so any component that can resolve ${CLAUDE_PLUGIN_ROOT} can prove it by reading
# the file. Components are added by the caller under agents/ and commands/.
cc_plugin() {
  local proj="$1" name="$2" dir="$1/$2"
  mkdir -p "$dir/.claude-plugin" "$dir/agents" "$dir/commands"
  jq -nc --arg n "$name" '{name:$n, version:"0.0.1", description:"harness probe fixture"}' \
    > "$dir/.claude-plugin/plugin.json"
  printf '%s' "$dir"
}

# ------------------------------------------------------------------ driving the CLI

# cc_run <project-dir> <prompt> [extra-args...] — one headless Claude Code turn, isolated.
#
# Isolation is load-bearing, not hygiene. `--setting-sources project` drops the user's
# ~/.claude settings, so the only hooks and agents in play are the ones this probe wrote
# (observed 2026-08-20: without any restriction, a user-level Stop hook from
# ~/.claude/settings.json fired inside a probe run and would have been misread as a harness
# fact). `--no-session-persistence` keeps transcripts out of ~/.claude/projects. The real
# ~/.claude is read for credentials only and is never written by a probe.
#
# WHY `project` AND NOT `""`: on 2.1.237, `--setting-sources ""` ALSO suppresses project
# CLAUDE.md discovery — an A/B on one scratch project (sentinel present in CLAUDE.md only)
# had the subagent answer ABSENT under `""` and echo the sentinel under `project`. So memory
# loading is coupled to the `project` setting source, and a probe suite that isolated with
# `""` would silently measure a context-free harness and report every CLAUDE.md fact as
# diverged. Keep this flag as-is unless a probe re-establishes the coupling.
#
# Writes the stream to $project/stream.jsonl and echoes that path. Always
# --output-format stream-json: the event stream carries hook firings, tool_use inputs and
# task lifecycle, none of which the text output shows.
cc_run() {
  local proj="$1" prompt="$2"; shift 2
  local bin="${CC_BIN:-claude}"
  mkdir -p "$proj/hook-events.d"
  ( cd "$proj" && CC_HOOK_DIR="$proj/hook-events.d" "$bin" -p "$prompt" \
      --setting-sources "${CC_SETTING_SOURCES:-project}" \
      --permission-mode bypassPermissions \
      --max-budget-usd "${CC_BUDGET_USD:-0.35}" \
      --model "${CC_MODEL:-haiku}" \
      --output-format stream-json --include-hook-events --verbose \
      --no-session-persistence \
      "$@" ) > "$proj/stream.jsonl" 2> "$proj/stderr.txt"
  printf '%s' "$proj/stream.jsonl"
}

# ------------------------------------------------------------------ reading the stream

# cc_hook_payloads <project-dir> <tag> — the recorded hook stdin objects for one event tag,
# one JSON object per line. Each invocation wrote its own file (see cc_hook_recorder), so
# this re-serialises them; jq -c both validates and flattens, which means a truncated or
# half-written payload drops out rather than corrupting the line count.
cc_hook_payloads() {
  local proj="$1" tag="$2" dir="$1/hook-events.d" f found=0
  [ -d "$dir" ] || return 1
  for f in "$dir/$tag."*.json; do
    [ -f "$f" ] || continue
    found=1
    jq -c . < "$f" 2>/dev/null
  done
  [ "$found" -eq 1 ]
}

# cc_count_lines <file> — number of non-empty lines, 0 for a missing file. Exists because
# `grep -c . f || echo 0` prints "0\n0" (grep both prints its count and exits 1 on no
# match), and a two-line "count" silently poisons every arithmetic comparison after it.
cc_count_lines() {
  local n; n="$(grep -c . "$1" 2>/dev/null)"; printf '%s' "${n:-0}"
}

# cc_count_matching <file> <jq-filter> — number of JSONL records the filter selects.
cc_count_matching() {
  [ -f "$1" ] || { printf '0'; return 0; }
  local n; n="$(jq -r "$2" < "$1" 2>/dev/null | grep -c .)"; printf '%s' "${n:-0}"
}

# cc_subagent_message <project-dir> — what the SUBAGENT itself finished with, taken from the
# SubagentStop payload. This is the honest channel for any "did X reach the subagent"
# question: the main agent's relay of a subagent's answer is narration and can be
# fabricated, `last_assistant_message` is recorded by the harness.
cc_subagent_message() {
  cc_hook_payloads "$1" SubagentStop | jq -r '.last_assistant_message // empty' 2>/dev/null
}

# cc_tool_inputs <project-dir> <tool> — the parameters the harness actually accepted for a
# tool call, as seen by a PreToolUse hook (post-validation), one JSON object per line.
cc_tool_inputs() {
  local proj="$1" tool="$2"
  cc_hook_payloads "$proj" PreToolUse \
    | jq -c --arg t "$tool" 'select(.tool_name==$t) | .tool_input' 2>/dev/null
}

# cc_emitted_tool_inputs <project-dir> <tool> — the parameters the MODEL emitted, from the
# assistant tool_use block (pre-validation). Comparing this against cc_tool_inputs is how a
# silently-dropped parameter becomes visible.
cc_emitted_tool_inputs() {
  local proj="$1" tool="$2"
  probe_jsonl "$proj/stream.jsonl" \
    "select(.type==\"assistant\") | .message.content[]? | select(.type==\"tool_use\") | select(.name==\"$tool\") | .input" \
    2>/dev/null | jq -c . 2>/dev/null
}

# cc_final_text <project-dir> — the run's final result text (model testimony; use only when
# no recorded channel can answer the question, and say so in the finding).
cc_final_text() {
  probe_jsonl "$1/stream.jsonl" 'select(.type=="result") | .result // empty'
}

# cc_failed <project-dir> — true when the run never reached a successful result, so a probe
# can report `inconclusive` instead of reading meaning into an empty stream.
cc_failed() {
  local ok
  ok="$(probe_jsonl "$1/stream.jsonl" 'select(.type=="result") | .subtype' 2>/dev/null | grep -c '^success$')"
  [ "${ok:-0}" -eq 0 ]
}
