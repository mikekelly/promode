#!/usr/bin/env bash
# Do hooks run at all on a machine that has never reviewed them — and what is the headless
# way past that gate?
#
# WHY IT MATTERS: it is the first thing a Codex install hits and the least documented. Opinionate
# delivers its main-agent brief through a hook; on Claude Code a settings file is enough, and
# the whole delivery design assumes writing the hook IS installing it. Codex adds a separate
# review gate in front of every non-managed command hook, so an install can write a perfectly
# correct hooks.json onto a fresh machine and have it never fire — with no error, because a
# hook that was never invoked looks exactly like a hook that did nothing. Anyone porting the
# delivery needs to know the gate exists before they debug the hook.
#
# This measures HOOK trust in isolation. Both arms use the SAME user-level hooks.json in the
# same scratch CODEX_HOME, with no project-scoped layer involved at all, so nothing here is
# entangled with the project-trust gate probe 11 measures.
#
# THE CONTROL IS THE SECOND ARM. "No payload without the flag" is only a fact about the gate
# if the identical setup DOES produce a payload with it — otherwise it is just a hook that
# does not work. So the bypassed run is required to fire before the un-bypassed run's silence
# is allowed to mean anything.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="Codex hook-trust gate · survey §1 [D] — 'non-managed command hooks need trust review; --dangerously-bypass-hook-trust bypasses per invocation'"
CLAIM="On a CODEX_HOME that has reviewed nothing, command hooks do not run; --dangerously-bypass-hook-trust is the per-invocation act that lets them."

home="$(codex_home home)"
proj="$(codex_project project)"
dir="$(codex_recorder "$home")"
codex_hooks "$home" "$(codex_recorder_hooks "$home" SessionStart)"
printf '# Notes\n' > "$proj/AGENTS.md"

# Scaffolding is done. probe_abort inside a `$( … )` assignment above would have exited
# only that subshell, leaving this probe running with empty paths and free to overwrite
# its own honest `inconclusive` with a verdict (see codex_abort in lib/codex.sh).
codex_abort_check

count() { codex_hook_payloads "$home" SessionStart 2>/dev/null | grep -c .; }

CODEX_HOOK_TRUST_BYPASS=0 codex_exec "$home" "$proj" 'Reply with exactly the word OK.' >/dev/null
n_plain="$(count)"
ran_plain=1; codex_failed "$proj" && ran_plain=0

rm -f "$dir"/*.json 2>/dev/null
codex_exec "$home" "$proj" 'Reply with exactly the word OK.' >/dev/null
n_bypass="$(count)"
ran_bypass=1; codex_failed "$proj" && ran_bypass=0

ev="$proj/evidence.txt"
{ printf 'identical user-level hooks.json in a scratch CODEX_HOME; no project-scoped layer involved\n'
  printf 'arm 1, no flag:                       turn completed=%s, SessionStart payloads=%s\n' "$ran_plain" "$n_plain"
  printf 'arm 2, --dangerously-bypass-hook-trust [CONTROL]: turn completed=%s, SessionStart payloads=%s\n' "$ran_bypass" "$n_bypass"
  printf -- '--- stderr of arm 1, last lines ---\n'; tail -3 "$proj/stderr.txt" 2>/dev/null
} > "$ev"

if [ "$ran_plain" -eq 0 ] || [ "$ran_bypass" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "one of the two arms never completed a turn (no-flag=$ran_plain bypassed=$ran_bypass), so the pair cannot be compared" \
    --evidence-file "$ev"
elif [ "$n_bypass" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL FAILED: the bypassed arm produced no payload either, so this setup's hooks were not running for some other reason and the un-bypassed arm's silence says nothing about a trust gate" \
    --evidence-file "$ev"
elif [ "$n_plain" -eq 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the same hooks.json in the same scratch CODEX_HOME produced no payload without the flag and $n_bypass payload(s) with it — hook trust gates even the user's OWN hook file on a home that has reviewed nothing. An install that writes hooks.json is therefore not finished: on Codex, unlike Claude Code, writing the hook and enabling the hook are two separate acts, and the only headless lever found here is a per-invocation bypass flag rather than persisted trust" \
    --procedure "The per-invocation flag is not an install outcome for a user who then runs plain \`codex\`; the PERSISTED act is probe 13's finding — [hooks.state.\"<hook key>\"] trusted_hash = \"<currentHash>\" in \$CODEX_HOME/config.toml, with both values read back from \`codex app-server\` → hooks/list." \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the user-level hooks fired WITHOUT the bypass flag ($n_plain payload(s)) on a CODEX_HOME that has reviewed nothing. Hook trust does not gate a user-level hooks.json on this version, so writing the file is enough to install it — and, read the other way, anything that can write \$CODEX_HOME/hooks.json gets command execution on the next codex run with no review step" \
    --evidence-file "$ev"
fi
