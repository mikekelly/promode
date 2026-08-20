#!/usr/bin/env bash
# Does Grok follow Claude Code's `@`-import syntax inside a CLAUDE.md?
#
# THE SHARED-FILE PROBLEM, in its sharpest form. Grok reads `CLAUDE.md` (probe 02), so a repo
# with a Claude Code install hands Grok the same root orientation file. On Claude Code that
# file's `@plugins/opinionate/docs/opinion-register.md` line transcludes the entire opinion
# register into every agent's context — a load-bearing mechanism guarded by
# scripts/check-claude-md-imports.sh. If Grok renders the file verbatim instead, a Grok agent
# reading "the register is imported below" gets the SENTENCE and not the register: the file
# looks complete and its most important half is missing. That is a worse failure than not
# reading the file at all, because nothing signals it — and it decides whether an opinionate
# knowledge graph can lean on imports at all in a repo shared with Grok.
#
# Checked live on this repo's own checkout (read-only, `grok inspect`): Grok reports exactly
# one project instruction file, the root CLAUDE.md, and no separate entry for its import
# target. That is suggestive and NOT sufficient — inspect lists files it discovered, and an
# inlined import would not appear as its own file either way. The rendered content is the only
# thing that answers it, which is what this probe reads.
#
# CONTROL: a sentinel in the CLAUDE.md body itself must be present in the rendered content.
# Without it, a missing import sentinel is indistinguishable from a file that never loaded.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="cross-harness bleed · root CLAUDE.md @-import (check-claude-md-imports.sh; register delivery)"
CLAIM="Grok renders an orientation file verbatim and does not follow Claude Code @-imports, so content reachable only through an import never enters a Grok session."

BODY="$(probe_sentinel BODY)"
IMPORTED="$(probe_sentinel IMPORTED)"
proj="$(grok_project claude-import)"
grok_abort_check   # a failed scaffold must stay inconclusive, not fall through to a verdict
printf '# Project notes\n\nBODY_SENTINEL_VALUE is %s.\n\n@imported-notes.md\n' "$BODY" > "$proj/CLAUDE.md"
printf 'IMPORTED_SENTINEL_VALUE is %s.\n' "$IMPORTED" > "$proj/imported-notes.md"

GROK_MAX_TURNS=2 grok_run "$proj" 'Reply with exactly the word OK.' >/dev/null

dir="$(grok_session_dirs "$proj" primary | head -1)"
body_in=0; imported_in=0; files=""
if [ -n "$dir" ]; then
  body_in="$(grok_context_fields "$dir" "$BODY" | grep -c 'agents_md_files' || true)"
  imported_in="$(grok_in_session "$dir" "$IMPORTED")"
  files="$(grok_orientation_contents "$dir" | tr '\n' ' ')"
fi

ev="$proj/evidence.txt"
{ printf 'body sentinel (in CLAUDE.md itself): %s\n' "$BODY"
  printf 'imported sentinel (in @imported-notes.md, referenced only by the import line): %s\n' "$IMPORTED"
  printf 'orientation files rendered into the session (name, chars): %s\n' "${files:-<none>}"
  printf 'body sentinel present in agents_md_files [CONTROL]: %s\n' "${body_in:-0}"
  printf 'imported sentinel present ANYWHERE in the session (system prompt + context + chat history): %s\n' "${imported_in:-0}"
  printf 'files discovered by inspect: %s\n' "$(grok_inspect_json "$proj" | jq -c '[.projectInstructions[]?|.path]' 2>/dev/null)"
  printf 'stderr: %s\n' "$(head -c 300 "$proj/err.txt" 2>/dev/null)"
} > "$ev"

if grok_blocked "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the verdict branch could not complete: a run was refused by the ACCOUNT, not the harness ($(grok_block_reason "$proj")). Whatever this run DID record before the refusal is in the evidence block below — read it as partial measurement, not as a finding. Re-run when the allowance resets rather than working around it" \
    --evidence-file "$ev"
elif grok_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the run produced no answer, so nothing was observed" --evidence-file "$ev"
elif [ -z "$dir" ] || [ "${body_in:-0}" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the control failed: the CLAUDE.md body's own sentinel is absent from the rendered orientation content, so the file was not loaded and the import sentinel's absence proves nothing" \
    --evidence-file "$ev"
elif [ "${imported_in:-0}" = "0" ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "the CLAUDE.md body reached the session (control) and the imported file's sentinel appears nowhere in it — Grok renders the file verbatim, import line included, and never fetches the target. Anything a shared CLAUDE.md delivers through an @-import is invisible to Grok while LOOKING present, which is the failure mode a cross-harness install has to design around: the import line reads as a promise the Grok session cannot cash" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the imported file's sentinel IS present in the Grok session's recorded context, so Grok follows the @-import as Claude Code does. INFERRED: a shared CLAUDE.md delivers its imports to both harnesses, which makes the import target subject to the same cross-harness safety rule as the file itself — anything imported must be safe under BOTH readers' semantics" \
    --procedure "Check which context field carried it (agents_md_files as part of the parent file's content, or a separate entry) to see whether Grok inlines the import or discovers the target as its own orientation file." \
    --evidence-file "$ev"
fi
