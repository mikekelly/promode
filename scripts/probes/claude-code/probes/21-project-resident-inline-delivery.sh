#!/usr/bin/env bash
# Does THIS repository's INLINED `.claude/` binding actually work in a real session — brief
# delivered as every chunk, the whole agent roster exposed, and only the hooks it registers?
#
# SUCCESSOR TO RETIRED PROBE 20 (`retired/20-shipped-plugin-marketplace-load.sh.retired`),
# which asked the same question of the shipped plugin. Rev 7's owner ruling removed all
# plugin packaging (§6.4), so the pairing probe 20 loaded no longer exists; the delivery
# binding it measured moved to a project-resident `.claude/` tree written by real copy
# (T-9b). This is the same assertion, retargeted — and it is why the runbook's live-load lane
# could retire rather than simply vanish.
#
# WHY IT MATTERS MORE HERE THAN IT DID THERE (§8-C12): the project-resident CC form is LESS
# PROBED than the plugin form it replaces. P3/P4/P5 and probe 20 all measured *plugin*
# agents, commands and hook delivery; the project form rested on task 49's docs-derived guide
# research for agents and on nothing at all for commands. `scripts/check-hooks.sh` SIMULATES
# delivery by running the hook the way Claude Code would — it cannot see whether Claude Code
# still runs it, or whether a `.claude/agents/` def is a thing this harness dispatches. A
# framework whose own inlined binding no real session had ever loaded is exactly the
# claims-outrun-evidence failure this corpus exists to catch.
#
# EVERYTHING ASSERTED IS HARNESS-RECORDED (rule 3), no model testimony:
#   * `hook_response` events — the brief chunks as the harness actually received them,
#     counted against the `<!-- CHUNK -->` markers in the inlined brief;
#   * `init.agents` — the definitions the session can dispatch, counted against the def files
#     in the inlined tree (their NAMES are recorded too: under the project form the harness
#     exposes no project namespace, so what a project def is dispatchable as is itself a C12
#     fact this probe is the first to observe — whether a colon may appear in a project def's
#     name at all is a separate question, measured by probe 23, not asserted here);
#   * `hook_started` events [ISOLATION CONTROL] — exactly the hooks `.claude/settings.json`
#     registers and no others, which is what proves nothing outside the probe's scratch
#     config contributed. A developer's real ~/.claude carries its own hooks; if user
#     settings had leaked in, more would have fired.
#
# TRUST + SESSION LAG (probe 19, same suite): a project's own `.claude/settings.json` only
# takes effect once the directory is trusted, and a registration can go live a session late.
# So this probe writes a trust record into ITS OWN SCRATCH config for ITS OWN SCRATCH project
# — never the user's config, never this repo (cc_trust_project refuses to write outside the
# probe workdir) — and then runs a warm-up session before the measured one. Both stages are
# recorded, so a reader can see whether the lag was real on this run rather than take the
# probe's word that it handled it.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="T-9b · multi-harness architecture §6.3/§6.4 · §8-C12 · M4 chunk delivery"
CLAIM="This repository's inlined project-resident .claude/ binding loads in a real session, delivering every brief chunk and exposing every agent definition, with exactly the hooks it registers."

repo="$(cd "$(dirname "$PROBE_LIB")/../../.." 2>/dev/null && pwd -P)" \
  || probe_abort "could not locate the repository root from \$PROBE_LIB"
src="$repo/.claude"
[ -d "$src/agents" ] && [ -f "$src/settings.json" ] \
  || probe_abort "no inlined binding at $src — run scripts/inline-methodology.sh first (there is nothing to load)"

# What the inlined configuration says SHOULD arrive. Every number is derived from the tree
# under test, never hardcoded, so this keeps measuring the binding across the next reshuffle
# instead of failing as a stale constant.
briefrel="$(jq -r '[.hooks.SessionStart[]?.hooks[]?.args[]?] | map(select(endswith(".md")))[0] // empty' "$src/settings.json")"
[ -n "$briefrel" ] || probe_abort ".claude/settings.json registers no brief-delivery hook, so there is no delivery to measure"
brief="$repo/$briefrel"
[ -f "$brief" ] || probe_abort "settings.json points its brief at '$briefrel', which does not resolve to a file"

markers="$(grep -c '^[[:space:]]*<!-- CHUNK -->[[:space:]]*$' "$brief" 2>/dev/null)"; markers="${markers:-0}"
exp_chunks=$((markers + 1))
exp_startup="$(jq '[.hooks.SessionStart[]? | select(.matcher=="startup") | .hooks[]?] | length' "$src/settings.json")"
exp_other="$(jq '[.hooks | to_entries[] | select(.key != "SessionStart") | .value[]?.hooks[]?] | length' "$src/settings.json")"
exp_hooks=$((exp_startup + exp_other))
exp_agents="$(ls "$src"/agents/*.md 2>/dev/null | grep -c .)"; exp_agents="${exp_agents:-0}"
exp_cmds="$(find "$src/commands" -name '*.md' 2>/dev/null | grep -c .)"; exp_cmds="${exp_cmds:-0}"

proj="$(cc_project inlined-binding-load)"
printf '# Notes\n' > "$proj/CLAUDE.md"
mkdir -p "$proj/.claude"
# A REAL COPY of the real inlined tree — the same artifact a consumer receives, not a
# reconstruction. `check-inlined-copies.sh` guarantees it byte-matches `methodology/`, so
# loading this loads the templates.
cp -R "$src/agents" "$src/commands" "$src/opinionate" "$src/settings.json" "$proj/.claude/"

CC_CONFIG_DIR="$(cc_config_dir)"
export CC_CONFIG_DIR
cc_trust_project "$CC_CONFIG_DIR" "$proj" >/dev/null

# Stage 1: warm-up. Probe 19 saw a settings-declared registration go live only a session
# late, so a single session would leave "the binding is broken" and "the binding is one
# session behind" indistinguishable.
cc_run "$proj" 'Reply with exactly OK' >/dev/null
warm_hooks="$(cc_count_matching "$proj/stream.jsonl" 'select(.subtype=="hook_started") | .hook_name')"
cp "$proj/stream.jsonl" "$proj/stream-warm.jsonl" 2>/dev/null

# Stage 2: the measured session.
cc_run "$proj" 'Reply with exactly OK' >/dev/null

s="$proj/stream.jsonl"
probe_jsonl "$s" 'select(.subtype=="init") | .agents[]?' | sort > "$proj/roster.txt"
got_agents_list="$(tr '\n' ' ' < "$proj/roster.txt")"
got_agents="$(cc_count_lines "$proj/roster.txt")"
# CONTAINMENT, not equality — and the difference is itself the C12 finding. The retired
# plugin probe could count `startswith("opinionate:")` because the pairing namespaced every
# def. A project-resident def gets NO prefix (no project namespace exists; probe 23 measures
# separately that a colon in a def's name keeps it out of the roster entirely), so opinionate's
# defs sit in one flat list beside the harness's own built-ins
# (Explore, Plan, general-purpose, …). Asserting a count would therefore measure how many
# built-ins this binary ships, not whether the inlined roster loaded. What must hold is that
# every def FILE is dispatchable by name.
missing=""
for f in "$src"/agents/*.md; do
  n="$(basename "$f" .md)"
  grep -qxF "$n" "$proj/roster.txt" || missing="$missing $n"
done
missing="${missing# }"
extra="$(comm -23 "$proj/roster.txt" <(ls "$src"/agents/*.md | xargs -n1 basename | sed 's/\.md$//' | sort) | tr '\n' ' ')"
got_cmds_list="$(probe_jsonl "$s" 'select(.subtype=="init") | (.slash_commands // .commands // [])[]?' | grep -i 'opinionate\|audit\|handoff' | sort | tr '\n' ' ')"
got_hooks="$(cc_count_matching "$s" 'select(.subtype=="hook_started") | .hook_name')"
# One chunk per line, JSON-escaped: a brief chunk is many lines of markdown, so emitting it
# raw would make the line count the number of NEWLINES IN THE BRIEF rather than the number of
# chunks that arrived — a count that looks plausible and answers a different question.
chunks="$proj/chunks.txt"
_arrived='select(.subtype=="hook_response" and .hook_event=="SessionStart")
          | (.output | fromjson? | .hookSpecificOutput.additionalContext // empty)
          | select(length > 0)'
probe_jsonl "$s" "$_arrived | @json" > "$chunks" 2>/dev/null
got_chunks="$(cc_count_lines "$chunks")"
max_chunk="$(probe_jsonl "$s" "$_arrived | length" 2>/dev/null | sort -n | tail -1)"; max_chunk="${max_chunk:-0}"
banner="$(probe_jsonl "$s" "$_arrived" 2>/dev/null | grep -m1 -o 'source: [^—]*' || true)"
# Is the roster namespaced? Read off the observed names rather than asserted from doc
# research — this is precisely the C12 fact the plugin-form probes could not answer.
case "$got_agents_list" in
  *:*) nsnote="the exposed names ARE namespaced (a ':' appears in the roster)" ;;
  *)   nsnote="the exposed names carry NO namespace prefix" ;;
esac

ev="$proj/evidence.txt"
{ printf 'binding under test: %s (REAL COPY of the repo tree, not a reconstruction)\n' "$src"
  printf 'checkout: rev %s%s\n' \
    "$(git -C "$repo" rev-parse --short HEAD 2>/dev/null || printf '<not a git checkout>')" \
    "$(git -C "$repo" diff --quiet HEAD -- "$src" 2>/dev/null || printf ' (.claude dirty vs HEAD)')"
  printf 'trust: a hasTrustDialogAccepted record was written for the SCRATCH project in the SCRATCH config (%s) — never the user config, never this repo\n' "$CC_CONFIG_DIR"
  printf 'stage 1 (warm-up) hooks fired: %s\n' "$warm_hooks"
  printf 'brief chunks: expected %s (%s <!-- CHUNK --> marker(s) in %s), arrived %s, longest %s chars\n' \
    "$exp_chunks" "$markers" "$briefrel" "$got_chunks" "$max_chunk"
  printf '  delivered source banner: %s\n' "${banner:-<none found>}"
  printf '  opening of each chunk that arrived (JSON-escaped, truncated):\n'
  cut -c1-72 "$chunks" 2>/dev/null | sed 's/^/    /'
  printf 'agent definitions: %s file(s) in .claude/agents; missing from the session roster: [%s]\n' \
    "$exp_agents" "${missing:-none}"
  printf '  DISPATCH NAMES the session exposes [C12 — first observation of the project form]:\n'
  printf '    %s\n' "${got_agents_list:-<none>}"
  printf '  of which NOT from .claude/agents (the harness'"'"'s own built-ins, %s total exposed):\n' "$got_agents"
  printf '    %s\n' "${extra:-<none>}"
  printf 'commands: %s file(s) inlined under .claude/commands; session inventory matching opinionate/audit/handoff:\n' "$exp_cmds"
  printf '    %s\n' "${got_cmds_list:-<none reported in the init event>}"
  printf 'hooks fired [ISOLATION CONTROL]: expected %s from .claude/settings.json (%s on SessionStart:startup + %s on other events), fired %s\n' \
    "$exp_hooks" "$exp_startup" "$exp_other" "$got_hooks"
} > "$ev"

if cc_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the measured session did not reach a successful result, so an empty roster cannot be told apart from a run that never started" \
    --evidence-file "$proj/stderr.txt"
elif [ "$got_chunks" -ne "$exp_chunks" ] || [ -n "$missing" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the inlined binding loaded but delivery is incomplete — $got_chunks of $exp_chunks brief chunk(s) arrived, and these def(s) were not dispatchable: [${missing:-none}]. A missing chunk is silently dropped context, which is the failure mode check-hook-chunk-registration.sh exists to catch statically" \
    --evidence-file "$ev"
elif [ "$max_chunk" -gt 10000 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: a delivered chunk was $max_chunk chars, over the 10,000-char hook-output cap — Claude Code truncates it to a preview and drops the tail" \
    --evidence-file "$ev"
elif [ "$got_hooks" -ne "$exp_hooks" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the isolation control failed: $got_hooks hook(s) fired where .claude/settings.json registers $exp_hooks, so hooks from outside this probe's scratch config were in play and the delivery counts cannot be attributed to the inlined binding alone" \
    --procedure "Check whether the redirected config dir took effect (CC_CONFIG_DIR) before reading anything into this run." \
    --evidence-file "$ev"
else
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: a real session loaded this repository's project-resident .claude/ binding — no plugin involved — delivered all $exp_chunks brief chunk(s) as SessionStart hook output (longest $max_chunk chars, under the 10k cap) and made all $exp_agents agent definition(s) dispatchable by name, with exactly the $exp_hooks hook(s) .claude/settings.json registers and no others. The dispatch names the session exposes are recorded in the evidence: $nsnote — the first live observation of what the project form does to the roster's names (C12)" \
    --evidence-file "$ev"
fi
