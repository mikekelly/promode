#!/usr/bin/env bash
# grok.sh — Grok-Build-specific helpers, sourced by every probe in this suite after
# ../../lib/probe.sh. Harness-agnostic machinery stays in probe.sh; everything that knows
# what a `grok` flag, path or payload means lives here.
#
# ------------------------------------------------------------------ the evidence channels
#
# Grok gives a probe THREE recorded channels, in descending order of trustworthiness. Prefer
# the first that can answer the question, and say in the finding which one spoke.
#
#   1. THE PERSISTED SESSION CONTEXT (grok_session_dirs / grok_context_fields). Every session
#      — including each subagent's own child session — is written to
#      $GROK_HOME/sessions/<url-encoded-cwd>/<session-id>/ with `system_prompt.txt` (the
#      rendered system prompt), `prompt_context.json` (the STRUCTURED inputs that prompt was
#      built from, incl. an `audience` field of "primary" or "subagent", the agent
#      definition's `prompt_body`, and `agents_md_files[]` with each orientation file's full
#      content) and `chat_history.jsonl` (the raw messages sent to the model). This is the
#      harness's own account of what an agent was actually given. It is strictly better than
#      asking the model, and it answers per-FIELD — which is what separates "the child was
#      given the brief" from "the child was told the brief by its parent".
#      Live-caught by this channel: an agent definition parked at `<project>/agent.md` was
#      ALSO loaded as an orientation file (`AGENT.md` is on the orientation filename list,
#      matched case-insensitively) — so a probe that had trusted the model's answer would
#      have recorded "the primary agent's system prompt reaches subagents" when what actually
#      reached them was a project instruction file. Keep agent definitions under
#      `.grok/agents/` in probes for exactly this reason.
#
#   2. HOOK PAYLOADS (grok_recorder_hooks / grok_hook_payloads). Recorded by the harness at
#      the event, immune to the model narrating something else. `SubagentStop` carries
#      `lastAssistantMessage` (the child's own final answer, not the parent's relay) and
#      `subagentType`; `PreToolUse` carries `toolName` + `toolInput` (which is how a probe
#      proves a spawn prompt did NOT contain the sentinel it is testing for).
#
#   3. THE MODEL'S ANSWER (grok_final_text). Testimony. Use only where nothing else can
#      answer, and label it as testimony in the `observed` line.
#
# ------------------------------------------------------------------ isolation
#
# Two environment overrides, both load-bearing, both keeping the user's real config
# untouched (this suite NEVER writes ~/.grok or ~/.claude):
#
#   GROK_HOME  → a scratch grok home per probe. Without it a probe runs with the user's
#                config.toml, plugins, bundled skills, trusted folders and session history,
#                and would record those as harness facts. Auth is the one thing a scratch
#                home cannot invent, so `auth.json` is COPIED in (read-only from the real
#                home); no probe writes back.
#   HOME       → a scratch home directory, because Grok's Claude/Cursor compatibility scans
#                `~/.claude` and `~/.cursor` by default. Observed live on 1.0.5: the user's
#                own `~/.claude/settings.json` Stop hook loads into a Grok session. Left
#                alone, the probes would be measuring this machine's Claude Code install.
#
# Compat is additionally turned OFF in the scratch config for every probe except the one
# whose subject IS compat (grok_compat_default). Belt and braces: HOME is scratch anyway,
# but a probe that scaffolds `.claude/` fixtures in its own project must opt in explicitly
# rather than pick them up by accident.

# ------------------------------------------------------------------ aborting safely
#
# probe_abort ends with `exit 0`, which exits only the SUBSHELL when the aborting helper ran
# inside `$( … )` — and every probe here assigns its scratch project that way
# (`proj="$(grok_project …)"`). The probe would then carry on with an empty path, run its
# comparisons against nothing, and its closing `else` would emit a confident verdict OVER the
# honest `inconclusive` probe_abort had already written: README rule 1, exactly inverted.
# So the abort drops a marker that survives the subshell, and `grok_abort_check` — called
# immediately after the scaffold in every probe — turns it into a real exit.

_grok_abort_marker() {
  [ -n "${PROBE_WORKDIR:-}" ] || return 0
  printf '%s/.grok-probe-aborted' "$PROBE_WORKDIR"
}

# grok_abort <reason> — probe_abort plus the cross-subshell marker.
grok_abort() {
  local m; m="$(_grok_abort_marker)"
  [ -n "$m" ] && { mkdir -p "$(dirname "$m")" 2>/dev/null; printf '%s\n' "$1" > "$m"; }
  probe_abort "$1"
}

# grok_abort_check — no-op on a healthy run; exits the probe when a scaffolding step aborted
# inside a command substitution. The honest `inconclusive` is already in the result file by
# then, so exiting here is what preserves it.
grok_abort_check() {
  local m; m="$(_grok_abort_marker)"
  [ -n "$m" ] && [ -f "$m" ] && exit 0
  return 0
}

# ------------------------------------------------------------------ scratch projects

# _grok_home_for / _grok_fakehome_for — one handle (the project dir) determines all three
# directories, so probes pass a single path around.
_grok_home_for()     { printf '%s' "$1.home"; }
_grok_fakehome_for() { printf '%s' "$1.fakehome"; }

# grok_project <name> — a scratch git project plus its private GROK_HOME and HOME, echoed as
# the project path. A git repo, not a bare directory: Grok's orientation discovery walks
# repo-root→cwd inside a repo and reads only cwd outside one, so a non-repo fixture would
# measure a different code path than any real project.
#
# A note on reading `projectTrusted` from `grok inspect`, because it is easy to misread as a
# stored decision: a project carrying nothing that needs trust reports `true` (there is
# nothing to gate), and the same project reports `false` as soon as it carries `.grok/hooks/`
# without a matching trusted_folders entry. Treat it as "is anything currently being gated",
# not as "has the user approved this directory".
grok_project() {
  local proj home fake
  proj="$(probe_scratch "$1")"
  # CANONICALISE. $TMPDIR on macOS is a symlink (/var → /private/var) and often carries a
  # trailing slash, so the probe's idea of the project path and Grok's differ by more than
  # cosmetics: a `trusted_folders.toml` entry keyed on the uncanonicalised path never
  # matches, project hooks are silently skipped, and the probe records an empty hook log as
  # if the harness had not fired. Caught live exactly that way.
  proj="$(cd "$proj" && pwd -P)"
  home="$(_grok_home_for "$proj")"; fake="$(_grok_fakehome_for "$proj")"
  rm -rf "$home" "$fake"; mkdir -p "$home" "$fake"
  ( cd "$proj" && git init -q . >/dev/null 2>&1 )
  [ -f "$HOME/.grok/auth.json" ] || grok_abort "no ~/.grok/auth.json — grok is not signed in on this machine, so no probe can drive it (escalate: run \`grok login\`)"
  cp "$HOME/.grok/auth.json" "$home/auth.json" 2>/dev/null || grok_abort "could not copy ~/.grok/auth.json into the scratch home"
  chmod 600 "$home/auth.json" 2>/dev/null
  # The model catalogue, so a probe run does not depend on a live /v1/models fetch.
  [ -f "$HOME/.grok/models_cache.json" ] && cp "$HOME/.grok/models_cache.json" "$home/" 2>/dev/null
  grok_compat_off "$proj"
  printf '%s' "$proj"
}

# grok_compat_off <project> — the isolating default: no Claude/Cursor vendor surfaces.
grok_compat_off() {
  local home; home="$(_grok_home_for "$1")"
  cat > "$home/config.toml" <<'TOML'
[compat.claude]
hooks = false
rules = false
skills = false
agents = false
mcps = false

[compat.cursor]
hooks = false
rules = false
skills = false
agents = false
mcps = false
TOML
}

# grok_compat_default <project> — restore Grok's shipped defaults (all vendor surfaces on).
# Only the compat probe should call this; it is what makes that probe measure the harness's
# out-of-the-box behaviour rather than this suite's isolation settings.
grok_compat_default() { : > "$(_grok_home_for "$1")/config.toml"; }

# grok_config_append <project> <toml> — add to the scratch home's config.toml.
grok_config_append() { printf '\n%s\n' "$2" >> "$(_grok_home_for "$1")/config.toml"; }

# grok_trust <project> — mark the project trusted in the SCRATCH home's trusted_folders.toml.
# Project-local hooks under `.grok/hooks/` are silently skipped until this exists, so a probe
# that forgets it observes a hookless session and reads it as a harness fact.
grok_trust() {
  local proj home; home="$(_grok_home_for "$1")"
  proj="$(cd "$1" && pwd -P)"      # must be the canonical path Grok will compare against
  mkdir -p "$home"                 # a missing home would swallow the write and skip hooks silently
  printf '[folders."%s"]\ntrusted = true\ndecided_at = %s\n' "$proj" "$(date +%s)" > "$home/trusted_folders.toml"
}

# grok_untrust <project> — remove the trust record (the negative half of the trust probe).
grok_untrust() { rm -f "$(_grok_home_for "$1")/trusted_folders.toml"; }

# ------------------------------------------------------------------ hook recording

# grok_hook_recorder <project> — the script every recorded hook runs.
#
# ONE FILE PER INVOCATION, NOT ONE SHARED LOG: hooks fire concurrently (a single turn
# produced two `Stop` invocations), and appending to one file races. The recorder writes
# NOTHING to stdout, because `PreToolUse` and `Stop`/`SubagentStop` stdout is consumed by the
# harness — a chatty recorder would perturb the very behaviour other probes measure.
grok_hook_recorder() {
  local proj="$1"
  mkdir -p "$proj/hook-events.d"
  cat > "$proj/record-hook.sh" <<'SH'
#!/usr/bin/env bash
# $1 = event dir, $2 = tag; stdin = the hook payload.
umask 022
d="$1"; mkdir -p "$d"; cat > "$d/$2.$$.$RANDOM.json"
SH
  chmod +x "$proj/record-hook.sh"
}

# grok_recorder_hooks <project> <event...> — register the recorder on each named event in
# `<project>/.grok/hooks/probe.json`, and trust the project so they actually run.
#
# Event names are the CamelCase form (SessionStart, PreToolUse, SubagentStart, SubagentStop,
# Stop, SessionEnd, …); Grok normalises them to snake_case internally, which is how they come
# back from `grok inspect --json`. An unrecognised event name is dropped SILENTLY (observed:
# a `NotAnEvent` block simply never appears in inspect output), so a probe registering a
# misspelled event records nothing and would read that as the event never firing. Check
# `grok_inspect_json … .hooks` when a recorder is unexpectedly quiet.
grok_recorder_hooks() {
  local proj="$1"; shift
  local cmd="bash $proj/record-hook.sh $proj/hook-events.d"
  local hooks="{}" ev
  for ev in "$@"; do
    hooks="$(printf '%s' "$hooks" | jq --arg c "$cmd" --arg ev "$ev" \
      '.[$ev] = [{matcher:".*", hooks:[{type:"command", command:($c + " " + $ev)}]}]')"
  done
  mkdir -p "$proj/.grok/hooks"
  printf '%s' "$hooks" | jq -c '{hooks: .}' > "$proj/.grok/hooks/probe.json"
  grok_trust "$proj"
}

# grok_hook_payloads <project> <tag> — the recorded payloads for one event, one JSON object
# per line. `jq -c` both validates and flattens, so a half-written payload drops out rather
# than corrupting the count.
grok_hook_payloads() {
  local dir="$1/hook-events.d" f found=0
  [ -d "$dir" ] || return 1
  for f in "$dir/$2."*.json; do
    [ -f "$f" ] || continue
    found=1
    jq -c . < "$f" 2>/dev/null
  done
  [ "$found" -eq 1 ]
}

# grok_tool_inputs <project> <tool-name> — the parameters the harness accepted for a tool
# call, from PreToolUse. The spawn tool is `spawn_subagent` (the bundled README's tool table
# calls it `task`; the recorded payload says otherwise).
grok_tool_inputs() {
  grok_hook_payloads "$1" PreToolUse | jq -c --arg t "$2" 'select(.toolName==$t) | .toolInput' 2>/dev/null
}

# grok_subagent_messages <project> — each child's OWN final answer, from SubagentStop.
grok_subagent_messages() {
  grok_hook_payloads "$1" SubagentStop | jq -r '.lastAssistantMessage // empty' 2>/dev/null
}

# grok_subagent_answer <project> <subagent-type> — one child's own final answer, keyed by the
# type it was spawned as, for probes that spawn several children in one run.
grok_subagent_answer() {
  grok_hook_payloads "$1" SubagentStop \
    | jq -r --arg t "$2" 'select(.subagentType==$t) | .lastAssistantMessage // empty' 2>/dev/null
}

# ------------------------------------------------------------------ driving the CLI

# grok_run <project> <prompt> [extra-args...] — one headless Grok turn, isolated.
#
# `--permission-mode bypassPermissions` keeps a probe from stalling on an approval prompt it
# cannot answer; `--max-turns` is the only spend cap this CLI offers (there is no
# budget flag), so it is set low and every probe keeps its prompt tiny. Writes
# `<project>/out.json` (JSON result) and `<project>/err.txt`, and echoes the result path.
grok_run() {
  local proj="$1" prompt="$2"; shift 2
  local bin="${GROK_BIN:-grok}" marker
  marker="$(_grok_block_marker)"
  # CIRCUIT BREAKER. Once the ACCOUNT has refused a run (usage limit, quota, auth), every
  # later probe in the same suite run will be refused too — and the runner retries every
  # `inconclusive`, so without this each remaining probe burns two more refusals. The first
  # refusal drops a marker in the shared runs directory and subsequent calls short-circuit,
  # reusing the recorded reason: the record still says honestly that nothing was observed and
  # why, at no further cost. Delete the marker (or use a fresh runs dir) to re-run.
  if [ -n "$marker" ] && [ -f "$marker" ]; then
    printf '' > "$proj/out.json"
    cat "$marker" > "$proj/err.txt"
    printf '%s' "$proj/out.json"
    return 0
  fi
  ( cd "$proj" && GROK_HOME="$(_grok_home_for "$proj")" HOME="$(_grok_fakehome_for "$proj")" \
      "$bin" -p "$prompt" \
      --output-format json \
      --max-turns "${GROK_MAX_TURNS:-6}" \
      --permission-mode bypassPermissions \
      "$@" ) > "$proj/out.json" 2> "$proj/err.txt"
  if [ -n "$marker" ] && grok_blocked "$proj"; then grok_block_reason "$proj" > "$marker" 2>/dev/null; fi
  printf '%s' "$proj/out.json"
}

# _grok_block_marker — path to the suite-wide "the account refused us" marker, which lives one
# level above the probe's own workdir (the runner gives every probe $runs/<id>, so the parent
# is the run shared by all of them). Empty when there is no workdir to anchor it to.
_grok_block_marker() {
  [ -n "${PROBE_WORKDIR:-}" ] || return 0
  printf '%s/account-blocked.txt' "$(dirname "$PROBE_WORKDIR")"
}

# grok_inspect_json <project> [extra-args...] — the FREE structural channel: everything Grok
# discovers for a directory (orientation files with their scope/vendor, skills, agents,
# hooks, trust state, compat matrix), with no model call and no token cost. Several facts in
# this suite are settled here rather than by driving a turn.
grok_inspect_json() {
  local proj="$1"; shift
  local bin="${GROK_BIN:-grok}"
  ( cd "$proj" && GROK_HOME="$(_grok_home_for "$proj")" HOME="$(_grok_fakehome_for "$proj")" \
      "$bin" inspect --json "$@" ) 2>"$proj/inspect-err.txt"
}

# grok_final_text <project> — the model's final answer (TESTIMONY — see the channel note).
grok_final_text() { jq -r '.text // empty' < "$1/out.json" 2>/dev/null; }

# grok_cost <project> — the run's reported cost in USD, or empty. Reported inconsistently
# (present on some runs, null on others at 1.0.5), so treat a missing value as unknown
# rather than as zero.
grok_cost() { jq -r '.total_cost_usd // empty' < "$1/out.json" 2>/dev/null; }

# grok_failed <project> — true when the run produced no answer at all, so a probe reports
# `inconclusive` instead of reading meaning into an empty result.
grok_failed() {
  local t; t="$(grok_final_text "$1")"
  [ -z "$(printf '%s' "$t" | tr -d '[:space:]')" ]
}

# grok_blocked <project> — the run was refused by the ACCOUNT, not by the harness: usage
# limit, quota, or auth. Worth its own answer because "the suite ran out of allowance" and
# "the probe observed nothing about the harness" look identical in a results file and mean
# completely different things to whoever re-runs it — one is a fact about the wallet, the
# other a fact about the fact. Probes say which in the observed line, so a record can never
# quietly degrade into "we could not afford to look" (observed live: `You've reached your
# free Grok Build usage limit for now`).
#
# BOTH STREAMS ARE SEARCHED. The same refusal arrives on stderr in one shape ("Error: You've
# reached your free Grok Build usage limit…") and on stdout as a JSON error object in another
# ({"type":"error","message":"You've reached…"}), depending on where the refusal happens
# relative to the session starting. A check that watched only stderr classified the second
# shape as "the run produced no answer" — a harness-shaped verdict for a wallet-shaped event.
grok_blocked() {
  cat "$1/err.txt" "$1/out.json" 2>/dev/null \
    | grep -qiE 'usage limit|rate limit|quota|not authenticated|unauthorized|please sign in|please log in'
}

# grok_scrub_auth <dir> — delete every staged credential copy under a directory tree.
#
# The staged `auth.json` is a real credential. It is copied 0600 into each probe's scratch home
# because a scratch home cannot invent one, but nothing about a finished run needs it to
# survive, and the runs directory otherwise keeps it around indefinitely under $TMPDIR. run.sh
# calls this at the end of every suite run; the probe artifacts a divergence needs — sessions,
# hook payloads, evidence files — are untouched.
grok_scrub_auth() {
  [ -n "${1:-}" ] && [ -d "$1" ] || return 0
  find "$1" -name auth.json -type f -delete 2>/dev/null
  return 0
}

# grok_block_reason <project> — the CLI's own words for the refusal, for the evidence file.
grok_block_reason() {
  { grep -hoiE '[^"]*(usage limit|rate limit|quota|not authenticated|unauthorized)[^"]*' \
      "$1/err.txt" "$1/out.json" 2>/dev/null | head -1
  } | head -c 300 | tr '\n' ' '
}

# ------------------------------------------------------------------ persisted session context

# grok_session_dirs <project> [audience] — the session directories this project's runs
# produced, optionally filtered to `primary` or `subagent`. Each child session is its own
# directory, which is what makes a per-agent context question answerable at all.
grok_session_dirs() {
  local proj="$1" want="${2:-}" home d aud
  home="$(_grok_home_for "$proj")"
  [ -d "$home/sessions" ] || return 1
  while IFS= read -r d; do
    [ -f "$d/prompt_context.json" ] || continue
    if [ -n "$want" ]; then
      aud="$(jq -r '.audience // empty' "$d/prompt_context.json" 2>/dev/null)"
      [ "$aud" = "$want" ] || continue
    fi
    printf '%s\n' "$d"
  done < <(find "$home/sessions" -mindepth 2 -maxdepth 2 -type d 2>/dev/null)
}

# grok_context_fields <session-dir> <sentinel> — the prompt_context.json TOP-LEVEL FIELDS
# whose contents carry the sentinel, one per line, empty if none.
#
# The field name is the finding, not just the hit: `prompt_body` means the agent definition's
# system prompt, `agents_md_files` means an orientation file, `persona_summaries` means a
# persona overlay. "Present in the child's context" and "present via the channel we think"
# are different claims, and only the field name distinguishes them.
grok_context_fields() {
  local d="$1" s="$2"
  [ -f "$d/prompt_context.json" ] || return 1
  jq -r --arg s "$s" 'to_entries[] | select((.value|tostring) | contains($s)) | .key' \
    "$d/prompt_context.json" 2>/dev/null
}

# grok_in_system_prompt <session-dir> <sentinel> — 1 if the rendered system prompt carries it.
grok_in_system_prompt() {
  local n; n="$(grep -c -F -- "$2" "$1/system_prompt.txt" 2>/dev/null)"; printf '%s' "${n:-0}"
}

# grok_in_session <session-dir> <sentinel> — 1 if ANY recorded artifact of that session
# carries it (system prompt, structured context, or the raw message history). The broadest
# "was this in front of that agent at all" question.
grok_in_session() {
  local d="$1" s="$2" n
  n="$(cat "$d/system_prompt.txt" "$d/prompt_context.json" "$d/chat_history.jsonl" 2>/dev/null \
       | grep -c -F -- "$s")"
  [ "${n:-0}" -gt 0 ] && printf '1' || printf '0'
}

# grok_orientation_contents <session-dir> — `<file-name>\t<content-bytes>` per orientation
# file actually rendered into that session's context. The byte count is how a truncation cap
# becomes visible: the file on disk and the content in context are separately measurable.
grok_orientation_contents() {
  jq -r '.agents_md_files[]? | [.file_name, (.content | length)] | @tsv' \
    "$1/prompt_context.json" 2>/dev/null
}
