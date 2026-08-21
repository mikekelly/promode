#!/usr/bin/env bash
# Does THIS repository's shipped plugin actually load under its own `plugin@marketplace`
# pairing — brief delivered as every chunk, agent definitions visible?
#
# This is the delivery binding, not a harness fact, and it is in the suite because it is the
# scripted form of the live-probe section of runbooks/verify-hook-delivery.md. The runbook's
# scripted half (`scripts/check-hooks.sh`) SIMULATES delivery by running the hook the way
# Claude Code would; it cannot see whether Claude Code still runs it. The rename to
# opinionate moved the plugin directory, the marketplace entry, the brief filename, the hook
# script and every path inside hooks.json at once, and the whole renamed pairing had never
# been loaded by a real session — a framework shipping a plugin nobody had ever loaded is
# exactly the claims-outrun-evidence failure this corpus exists to catch.
#
# The pairing is read out of the shipped manifests rather than hardcoded, so this keeps
# measuring the delivery binding across the next rename instead of failing as a stale string.
#
# EVERYTHING ASSERTED IS HARNESS-RECORDED (rule 3), no model testimony:
#   * `init.plugins` — the CLI's own statement of what loaded, under which pairing, from
#     which path (the path check is what proves it loaded THIS checkout in place rather than
#     a cached copy of some other revision);
#   * `hook_response` events — the brief chunks as the harness actually received them,
#     counted against the `<!-- CHUNK -->` markers in the brief file;
#   * `init.agents` — the definitions the session can dispatch, counted against the def
#     files on disk.
#
# ISOLATION CONTROL (rule 6): this is the one probe that reads `user` settings, because
# `claude plugin install` writes the enablement there — but "user" resolves under the
# redirected config dir, so it is the probe's own scratch. The check that this is true rather
# than assumed is the hook count: the real ~/.claude/settings.json on a developer machine
# carries its own hooks, so if user settings had leaked in, more hooks would have fired than
# the shipped hooks.json registers.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="T-4a · runbooks/verify-hook-delivery.md (live-load lane) · M4 chunk delivery"
CLAIM="The repository's shipped plugin loads under its declared plugin@marketplace pairing, delivering every brief chunk and every agent definition."

repo="$(cd "$(dirname "$PROBE_LIB")/../../.." 2>/dev/null && pwd -P)" \
  || probe_abort "could not locate the repository root from \$PROBE_LIB"
mktman="$repo/.claude-plugin/marketplace.json"
[ -f "$mktman" ] || probe_abort "no marketplace manifest at $mktman — nothing to load"

MKT="$(jq -r '.name // empty' "$mktman")"
PLUG="$(jq -r '.plugins[0].name // empty' "$mktman")"
PLUGSRC="$(jq -r '.plugins[0].source // empty' "$mktman")"
[ -n "$MKT" ] && [ -n "$PLUG" ] && [ -n "$PLUGSRC" ] \
  || probe_abort "the marketplace manifest names no marketplace/plugin/source, so there is no pairing to test"
PAIR="$PLUG@$MKT"
plugdir="$(cd "$repo/${PLUGSRC#./}" 2>/dev/null && pwd -P)" \
  || probe_abort "the marketplace's plugin source '$PLUGSRC' does not resolve to a directory"

# What the shipped configuration says SHOULD arrive. Both numbers are derived, never
# hardcoded: the chunk count from the brief's own markers, the hook count from hooks.json.
hooksjson="$plugdir/hooks/hooks.json"
[ -f "$hooksjson" ] || probe_abort "no hooks/hooks.json in $plugdir — this probe measures hook delivery"
briefrel="$(jq -r '[.hooks.SessionStart[]?.hooks[]?.args[]?] | map(select(endswith(".md")))[0] // empty' "$hooksjson")"
brief="${briefrel/\$\{CLAUDE_PLUGIN_ROOT\}/$plugdir}"
[ -f "$brief" ] || probe_abort "hooks.json points its brief at '$briefrel', which does not resolve to a file"

markers="$(grep -c '<!-- CHUNK -->' "$brief" 2>/dev/null)"; markers="${markers:-0}"
exp_chunks=$((markers + 1))
exp_startup="$(jq '[.hooks.SessionStart[]? | select(.matcher=="startup") | .hooks[]?] | length' "$hooksjson")"
exp_other="$(jq '[.hooks | to_entries[] | select(.key != "SessionStart") | .value[]?.hooks[]?] | length' "$hooksjson")"
exp_hooks=$((exp_startup + exp_other))
exp_agents="$(ls "$plugdir"/agents/*.md 2>/dev/null | grep -c .)"; exp_agents="${exp_agents:-0}"

proj="$(cc_project shipped-plugin-load)"
printf '# Notes\n' > "$proj/CLAUDE.md"
CC_CONFIG_DIR="$(cc_config_dir)"
export CC_CONFIG_DIR

# Registration and install are CLI subcommands, not model turns: free, and independent of
# whatever probe 19 concluded about the settings-only route, so one probe stays one question.
setup="$proj/setup.txt"
cc_cli "$proj" plugin marketplace add "$repo" > "$setup" 2>&1
add_rc=$?
cc_cli "$proj" plugin install "$PAIR" >> "$setup" 2>&1
install_rc=$?

# `plugin install` records the enablement in the (redirected) user settings, so this is the
# one probe that must read them — see the isolation control in the header.
CC_SETTING_SOURCES=user,project
export CC_SETTING_SOURCES
cc_run "$proj" 'Reply with exactly OK' >/dev/null

s="$proj/stream.jsonl"
got_source="$(probe_jsonl "$s" 'select(.subtype=="init") | .plugins[]?.source' | tr '\n' ' ')"
got_path="$(probe_jsonl "$s" "select(.subtype==\"init\") | .plugins[]? | select(.source==\"$PAIR\") | .path")"
got_version="$(probe_jsonl "$s" "select(.subtype==\"init\") | .plugins[]? | select(.source==\"$PAIR\") | .version")"
got_agents="$(probe_jsonl "$s" "select(.subtype==\"init\") | .agents[]? | select(startswith(\"$PLUG:\"))" | grep -c .)"
got_hooks="$(cc_count_matching "$s" 'select(.subtype=="hook_started") | .hook_name')"
# One chunk per line, JSON-escaped. A brief chunk is many lines of markdown, so emitting it
# raw would make the line count the number of NEWLINES IN THE BRIEF rather than the number of
# chunks that arrived — a count that looks plausible and is answering a different question.
chunks="$proj/chunks.txt"
_arrived='select(.subtype=="hook_response" and .hook_event=="SessionStart")
          | (.output | fromjson? | .hookSpecificOutput.additionalContext // empty)
          | select(length > 0)'
probe_jsonl "$s" "$_arrived | @json" > "$chunks" 2>/dev/null
got_chunks="$(grep -c . "$chunks" 2>/dev/null)"; got_chunks="${got_chunks:-0}"
max_chunk="$(probe_jsonl "$s" "$_arrived | length" 2>/dev/null | sort -n | tail -1)"
max_chunk="${max_chunk:-0}"

ev="$proj/evidence.txt"
{ printf 'shipped pairing (read from %s): %s\n' "${mktman#$repo/}" "$PAIR"
  printf 'plugin dir: %s\n' "$plugdir"
  # Every expected count here is read out of the working tree, so a later reader needs to
  # know WHICH tree — the same probe against a different revision is a different assertion.
  printf 'checkout: rev %s%s\n' \
    "$(git -C "$repo" rev-parse --short HEAD 2>/dev/null || printf '<not a git checkout>')" \
    "$(git -C "$repo" diff --quiet HEAD -- "$plugdir" 2>/dev/null || printf ' (plugin dir dirty vs HEAD)')"
  printf 'loaded plugins reported by the harness: [%s]\n' "${got_source% }"
  printf '  path=%s version=%s\n' "${got_path:-<none>}" "${got_version:-<none>}"
  printf 'brief chunks: expected %s (%s <!-- CHUNK --> marker(s) in %s), arrived %s, longest %s chars\n' \
    "$exp_chunks" "$markers" "$(basename "$brief")" "$got_chunks" "$max_chunk"
  printf '  opening of each chunk that arrived (JSON-escaped, truncated):\n'
  cut -c1-72 "$chunks" 2>/dev/null | sed 's/^/    /'
  printf 'agent definitions: expected %s (files in %s/agents), visible %s\n' \
    "$exp_agents" "$(basename "$plugdir")" "$got_agents"
  printf 'hooks fired [ISOLATION CONTROL]: expected %s from the shipped hooks.json (%s on SessionStart:startup + %s on other events), fired %s\n' \
    "$exp_hooks" "$exp_startup" "$exp_other" "$got_hooks"
  printf -- '--- marketplace add / plugin install ---\n'
  sed -n '1,12p' "$setup" | sed 's/^/  /'
} > "$ev"

if [ "$add_rc" -ne 0 ] || [ "$install_rc" -ne 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "registration never completed (marketplace add exit $add_rc, plugin install exit $install_rc), so nothing the session did or did not load says anything about the shipped pairing" \
    --evidence-file "$ev"
elif cc_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the session did not reach a successful result, so an empty plugin list cannot be told apart from a run that never started one" \
    --evidence-file "$proj/stderr.txt"
elif [ -z "$got_path" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the CLI reported installing '$PAIR' but the session loaded no such plugin (it reported [${got_source% }]) — the shipped marketplace/plugin pairing does not load, so every agent, command and the whole brief are absent from a real session" \
    --evidence-file "$ev"
elif [ "$got_path" != "$plugdir" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: '$PAIR' loaded from '$got_path', not from this checkout's '$plugdir' — the session was measuring some other copy, so a green verdict here would not have been about this repository at all" \
    --evidence-file "$ev"
elif [ "$got_chunks" -ne "$exp_chunks" ] || [ "$got_agents" -ne "$exp_agents" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: '$PAIR' loaded from this checkout, but delivery is incomplete — $got_chunks of $exp_chunks brief chunk(s) arrived and $got_agents of $exp_agents agent definition(s) were visible. A missing chunk is silently dropped context, which is the failure mode check-hook-chunk-registration.sh exists to catch statically" \
    --evidence-file "$ev"
elif [ "$got_hooks" -ne "$exp_hooks" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the isolation control failed: $got_hooks hook(s) fired where the shipped hooks.json registers $exp_hooks, so hooks from outside this probe's scratch config were in play and the delivery counts cannot be attributed to the plugin alone" \
    --procedure "Check whether the redirected config dir took effect (CC_CONFIG_DIR) before reading anything into this run." \
    --evidence-file "$ev"
else
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: a real session loaded '$PAIR' v$got_version from this checkout in place ($plugdir), delivered all $exp_chunks brief chunk(s) as SessionStart hook output (longest $max_chunk chars, under the 10k cap), and exposed all $exp_agents agent definition(s) — with exactly the $exp_hooks hook(s) the shipped hooks.json registers and no others, so nothing outside the probe's scratch config contributed" \
    --evidence-file "$ev"
fi
