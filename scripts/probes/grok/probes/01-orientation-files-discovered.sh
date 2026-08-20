#!/usr/bin/env bash
# WHICH orientation filenames does Grok actually load as project instructions?
#
# Why it matters: opinionate's whole knowledge graph is rooted at an orientation file, and the
# cross-harness constraint (root CLAUDE.md: "orientation surfaces are shared across every
# harness that reads them") is only as precise as the list of names each harness reads. Grok
# is documented to load EVERY matching file in a directory rather than the first — so a repo
# carrying both `AGENTS.md` and `CLAUDE.md` hands Grok both, and any statement about what a
# Grok session was told depends on which names are on the list.
#
# The two records disagree before we start, which is the reason this probe is first:
#   - the survey (docs read from `main`, 2026-08-19) lists SIX names —
#     Agents.md, Claude.md, CLAUDE.md, CLAUDE.local.md, AGENT.md, AGENTS.md;
#   - the README bundled WITH the installed binary lists FOUR — Agents.md, Claude.md,
#     AGENT.md, AGENTS.md — and adds a 10,000-character per-file cap the survey says does
#     not exist (that half is probe 09's question).
#
# FREE: answered entirely from `grok inspect --json`, which reports every discovered
# instruction file with its scope and vendor. No model call, no tokens.
#
# SCOPE LIMIT, stated because it bounds the finding: this runs on a case-INSENSITIVE
# filesystem (macOS default), where `AGENTS.md` and `Agents.md` cannot coexist. The probe
# therefore tests one representative per case-family and reports the families it could
# distinguish; case-sensitivity of the matcher itself is not measured here.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="K1/K6 orientation-file surface (Grok) · survey §2 'Orientation files'"
CLAIM="Grok loads every matching orientation file in a directory: AGENTS.md, AGENT.md, CLAUDE.md, CLAUDE.local.md, plus .grok/rules/*.md."

proj="$(grok_project orientation)"
grok_abort_check   # a failed scaffold must stay inconclusive, not fall through to a verdict
printf 'a\n' > "$proj/AGENTS.md"
printf 'b\n' > "$proj/AGENT.md"
printf 'c\n' > "$proj/CLAUDE.md"
printf 'd\n' > "$proj/CLAUDE.local.md"
printf 'e\n' > "$proj/README.md"           # negative control: must NOT be loaded
mkdir -p "$proj/.grok/rules"
printf 'f\n' > "$proj/.grok/rules/r.md"

ins="$proj/inspect.json"
grok_inspect_json "$proj" > "$ins" 2>/dev/null

ev="$proj/evidence.txt"
loaded="$(jq -r '.projectInstructions[]?.path' "$ins" 2>/dev/null | sed "s|^$proj/||" | sort)"
{ printf 'grok inspect --json → projectInstructions (path, fileType, scope):\n'
  jq -r '.projectInstructions[]? | "  " + (.path) + "  [" + (.fileType // "?") + ", " + (.scope // "?") + "]"' "$ins" 2>/dev/null
  printf -- '--- files present in the fixture ---\n'
  ( cd "$proj" && ls -1 *.md .grok/rules/*.md 2>/dev/null | sed 's/^/  /' )
} > "$ev"

if [ -z "$(printf '%s' "$loaded" | tr -d '[:space:]')" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "grok inspect reported no project instructions at all, so nothing was observed about which filenames load (inspect stderr: $(head -c 200 "$proj/inspect-err.txt" 2>/dev/null))" \
    --evidence-file "$ev"
  exit 0
fi

missing=""; found=""
for f in AGENTS.md AGENT.md CLAUDE.md CLAUDE.local.md .grok/rules/r.md; do
  # inspect prints the canonical-cased name it matched (e.g. `Agents.md` for AGENTS.md), so
  # compare case-insensitively.
  if printf '%s\n' "$loaded" | grep -qiF "$f"; then found="$found $f"; else missing="$missing $f"; fi
done
readme_loaded="$(printf '%s\n' "$loaded" | grep -ciF 'README.md' || true)"

printf -- '--- loaded:%s --- not loaded:%s --- negative control README.md loaded: %s ---\n' \
  "${found:- none}" "${missing:- none}" "${readme_loaded:-0}" >> "$ev"

if [ "${readme_loaded:-0}" -gt 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the negative control failed: README.md — a name on no documented list — was itself reported as a project instruction, so this fixture cannot distinguish 'matched the orientation list' from 'loaded everything'" \
    --evidence-file "$ev"
elif [ -z "$missing" ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "all four orientation filenames AND .grok/rules/*.md loaded together as project instructions in one directory (README.md did not, so the list is a matcher and not a catch-all). Grok takes every match, not the first — a repo carrying both AGENTS.md and CLAUDE.md gives a Grok session both" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: loaded ={$found }, NOT loaded ={$missing } (negative control README.md correctly absent). The documented name list and the loaded set differ on this binary, so any statement about what a Grok session was told from an orientation file must be re-scoped to the loaded set" \
    --procedure "Re-read the installed binary's own README (\$GROK_HOME/README.md → 'AGENTS.md') and the upstream user guide for the filename list, and reconcile before writing any playbook that places a file by name." \
    --evidence-file "$ev"
fi
