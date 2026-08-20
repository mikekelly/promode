#!/usr/bin/env bash
# Is a broken `@`-import silently dropped, leaving the session to start as if nothing was
# missing — and do the SURVIVING imports still land?
#
# This is the exact failure mode scripts/check-claude-md-imports.sh exists to catch: a
# renamed or moved target makes the opinion register vanish from every agent's context with
# no error, no warning, and a session that looks perfectly healthy. The guard is only worth
# running if the harness really is silent; if the harness started failing loudly, the guard
# would be redundant and the register's note would need amending. So the probe asserts both
# halves: the run completes AND a good import beside the broken one still arrives.
set -uo pipefail
. "$PROBE_LIB"; . "$(dirname "$PROBE_LIB")/../claude-code/lib/cc.sh"

REGISTER="⚙ @-import semantics — silent drop on missing target"
CLAIM="A missing @-import target is dropped silently: the session starts normally and sibling imports still land."

S="$(probe_sentinel PRESENT)"
proj="$(cc_project import-missing)"
cc_hook_recorder "$proj"
printf '# Project notes\n\n@present-notes.md\n\n@no-such-file-here.md\n' > "$proj/CLAUDE.md"
printf 'PROBE_PRESENT_SENTINEL=%s\n' "$S" > "$proj/present-notes.md"

cc_run "$proj" \
  'Search your context for a line of the form PROBE_PRESENT_SENTINEL=<value>. Reply with exactly that line if present, or exactly PROBE_PRESENT_SENTINEL=ABSENT.' \
  --tools "" >/dev/null

ev="$proj/evidence.txt"
{ printf 'final-text: '; cc_final_text "$proj"; printf '\n'
  printf 'stderr: '; head -c 500 "$proj/stderr.txt" 2>/dev/null; printf '\n'
} > "$ev"

cc_failed "$proj" && probe_abort "the session did not complete — a broken import may now be fatal (itself a divergence; re-run by hand to confirm)"

verdict="$(probe_verdict_contains "$ev" "$S")"
observed="the session started normally with a broken @-import present, and the sibling import still landed — the drop is silent"
if [ "$verdict" = diverged ]; then
  observed="the session started, but the sibling import did not land — a broken import may now poison the whole import block"
fi
[ "$verdict" = inconclusive ] && observed="no answer recorded; could not tell whether the sibling import landed"
probe_emit --verdict "$verdict" --register "$REGISTER" --claim "$CLAIM" \
  --observed "$observed" --evidence-file "$ev"
