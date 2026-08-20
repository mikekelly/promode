#!/usr/bin/env bash
# Can a plugin be enabled by FILE WRITES ALONE — a settings-declared marketplace plus an
# `enabledPlugins` entry — with no interactive act inside Claude Code?
#
# This is constraint C1 of docs/design/2026-08-20-multiharness-architecture.md (§6.3): the
# multi-harness design says install steps are authorable from any harness, with the honest
# caveat that they may terminate in "an act the harness deliberately reserves for a human".
# For Claude Code that suspected act is plugin enablement, and until this probe ran the CC
# playbook's cross-install lane had to end in "now run one command in Claude Code" on the
# strength of nobody having checked. Which way this lands changes what an opinionate install
# from Codex or Grok can actually finish.
#
# EVIDENCE, NOT TESTIMONY (rule 3). Two harness-recorded signals are required together:
#   * the `init` event's `plugins` array naming the plugin with its `plugin@marketplace`
#     source — the CLI's own statement of what it loaded;
#   * a `hook_response` event carrying a sentinel that exists ONLY inside a script in the
#     plugin's own `hooks/` directory. Nothing but a loaded plugin whose hooks.json was
#     registered can put that string in the stream, which is what makes it unforgeable
#     (rule 4) and what makes this the LOAD signal rather than a mere listing.
#
# THE ALTERNATIVE EXPLANATIONS, CLOSED (rule 6).
#   * Not a side door: no `--plugin-dir`, and the CLI's whole global config is redirected
#     into the probe's scratch, so nothing pre-existing on this machine can supply the
#     plugin.
#   * Not a broken fixture: `claude plugin validate` is run on both the plugin and the
#     marketplace BEFORE any conclusion, so "did not load" cannot be quietly explained by a
#     manifest this probe wrote wrong. That control is free — it drives no model turn.
#   * Not a one-shot reading of a multi-step mechanism: the run is staged across four
#     sessions and every stage's result is recorded. A single session answering "no" would
#     have missed that registration and loading happen in DIFFERENT sessions, and would have
#     reported a false divergence.
#   * Not two variables read as one: the stages are untrusted, untrusted-again, trusted,
#     trusted-again. Dropping the second untrusted session would leave trust and session
#     count moving together, and "settings take effect from a later session" predicts the
#     same before/after as "trust gates registration" — so the two-stage version could report
#     a trust requirement it never isolated. That sentence is the one a playbook would act
#     on, by writing a forged answer to a dialog meant for the human, so it gets its own arm.
#
# COSTS FOUR TURNS, not the suite's usual one, because the staging above IS the finding.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="C1 · multi-harness architecture §6.3 (cross-harness CC install lane)"
CLAIM="A settings-declared marketplace plus an enabledPlugins entry, written as files only, is enough to make Claude Code load a plugin."

S="$(probe_sentinel PLUGLOAD)"
MKT="probemkt"
PLUG="probeplug"
PAIR="$PLUG@$MKT"

proj="$(cc_project settings-enablement)"
printf '# Notes\n' > "$proj/CLAUDE.md"

# The marketplace sits OUTSIDE the project, the way a cloned framework repo would: the
# question is whether settings can point at an arbitrary directory, not whether a plugin
# nested in the project is auto-discovered.
mktdir="$(probe_scratch marketplace)"
plug="$(cc_plugin "$mktdir" "$PLUG")"
mkdir -p "$mktdir/.claude-plugin"
jq -nc --arg m "$MKT" --arg p "$PLUG" \
  '{name:$m, owner:{name:"harness probe"},
    plugins:[{name:$p, source:("./" + $p), description:"harness probe fixture"}]}' \
  > "$mktdir/.claude-plugin/marketplace.json" 2>/dev/null \
  || probe_abort "could not write the fixture marketplace manifest"

# The plugin's only job is to prove it loaded. A SessionStart hook is the right signal
# because it is what opinionate itself ships: if this fires, the enablement path carries
# hooks, agents and commands with it.
mkdir -p "$plug/hooks"
cat > "$plug/hooks/emit.sh" <<SH
#!/usr/bin/env bash
# The sentinel lives here and nowhere else — not in the settings, not in the prompt.
printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}' '$S'
SH
chmod +x "$plug/hooks/emit.sh"
# Heredoc-quoted so ${CLAUDE_PLUGIN_ROOT} survives as a literal for the CLI to expand.
cat > "$plug/hooks/hooks.json" <<'JSON'
{
  "hooks": {
    "SessionStart": [
      { "matcher": "startup", "hooks": [
        { "type": "command", "command": "bash", "args": ["${CLAUDE_PLUGIN_ROOT}/hooks/emit.sh"] }
      ] }
    ]
  }
}
JSON

# The whole install, as file writes: a marketplace declared by path, and the plugin enabled
# by its plugin@marketplace id. Nothing else is done to this machine.
mkdir -p "$proj/.claude"
jq -n --arg m "$MKT" --arg d "$mktdir" --arg pair "$PAIR" \
  '{extraKnownMarketplaces: {($m): {source: {source:"directory", path:$d}}},
    enabledPlugins: {($pair): true}}' > "$proj/.claude/settings.json" 2>/dev/null
jq -e . "$proj/.claude/settings.json" >/dev/null 2>&1 \
  || probe_abort "the project settings file was empty or invalid, so the run would have declared nothing at all"

# Everything the CLI writes about itself — registered marketplaces, installed plugins, trust
# records — goes here instead of ~/.claude.
CC_CONFIG_DIR="$(cc_config_dir)"
export CC_CONFIG_DIR

# Fixture-validity controls, before spending anything on a model turn.
val="$proj/validate.txt"
cc_cli "$proj" plugin validate "$plug" > "$val" 2>&1
plug_ok=$?
cc_cli "$proj" plugin validate "$mktdir" >> "$val" 2>&1
mkt_ok=$?

known="$CC_CONFIG_DIR/plugins/known_marketplaces.json"

# FOUR STAGES, because two of them separate variables that would otherwise move together.
# An earlier draft ran untrusted-then-trusted and read the difference as "trust is the gate"
# — but this probe's other finding (settings take effect from a later session) predicts
# exactly the same two data points with trust playing no part at all. The untrusted SECOND
# session is what tells those apart, and it is cheap next to the sentence it protects: the
# trust claim is what would tell a cross-harness playbook to forge a dialog answer.
STAGES="untrusted-first-session untrusted-second-session trusted-first-session trusted-second-session"
TRUST_BEFORE="trusted-first-session"   # the trust record is written just before this stage

# One staged session, written to a file named for the stage.
#
# CAPTURED BY REDIRECTION, NEVER `$(stage …)`: cc_run reaches cc_isolated, whose escape guard
# calls probe_abort — and probe_abort's `exit` inside a command substitution ends only the
# substitution's subshell. The probe would run on and overwrite that honest `inconclusive`
# with a verdict read from evidence a refused run never produced, i.e. a false `diverged` the
# runner does not retry. test-cc-lib.sh pins this for wrapper functions like this one too.
stage() { # <label> — one line on stdout
  local label="$1" s="$proj/stream-$1.jsonl"
  cc_run "$proj" 'Reply with exactly OK' >/dev/null
  cp "$proj/stream.jsonl" "$s" 2>/dev/null
  local sources loaded sentinel registered failed
  sources="$(probe_jsonl "$s" 'select(.subtype=="init") | .plugins[]?.source' | tr '\n' ' ')"
  loaded=no;   printf '%s' "$sources" | grep -qF "$PAIR" && loaded=yes
  sentinel=no; grep -qF "$S" "$s" 2>/dev/null && sentinel=yes
  registered=no; grep -qF "\"$MKT\"" "$known" >/dev/null 2>&1 && registered=yes
  failed=no; cc_failed "$proj" && failed=yes
  printf '%s loaded=%s sentinel=%s marketplace-registered-on-disk=%s run-failed=%s plugins-reported=[%s]\n' \
    "$label" "$loaded" "$sentinel" "$registered" "$failed" "${sources% }"
}

for st in $STAGES; do
  # The ONLY write between stages is the trust record, so any change across the boundary is
  # attributable to it — and any change across a same-trust boundary is not.
  [ "$st" = "$TRUST_BEFORE" ] && cc_trust_project "$CC_CONFIG_DIR" "$proj" >/dev/null
  stage "$st" > "$proj/stage-$st.txt"
done

line() { cat "$proj/stage-$1.txt" 2>/dev/null; }
has() { printf '%s' "$1" | grep -qF "$2"; }

# First stage at which each thing happened, so the finding is assembled from what the run
# showed rather than from the sequence the probe expected.
# THREE milestones, not two, because they do not coincide. `loaded` is the session's plugin
# LISTING; `sentinel` is the plugin's hook actually running. This run separated them — the
# listing appeared a session before any hook fired — and the listing's timing has come back
# differently between runs of this probe, so the verdict keys off the SENTINEL, which is the
# functional signal and has been stable. Treat a listing-before-hook gap as observed-here,
# not as a pinned fact: it is one sample of something that has moved.
reg_stage=""; list_stage=""; sent_stage=""; anyfail=no
for st in $STAGES; do
  l="$(line "$st")"
  if [ -z "$reg_stage" ]  && has "$l" 'marketplace-registered-on-disk=yes'; then reg_stage="$st"; fi
  if [ -z "$list_stage" ] && has "$l" 'loaded=yes';                         then list_stage="$st"; fi
  if [ -z "$sent_stage" ] && has "$l" 'sentinel=yes';                       then sent_stage="$st"; fi
  if has "$l" 'run-failed=yes'; then anyfail=yes; fi
done

ev="$proj/evidence.txt"
{ printf 'fixture controls: plugin validate exit=%s, marketplace validate exit=%s\n' "$plug_ok" "$mkt_ok"
  sed -n '1,12p' "$val" 2>/dev/null | sed 's/^/  /'
  printf -- '--- staged sessions (the trust record is the ONLY write between them, before %s) ---\n' "$TRUST_BEFORE"
  for st in $STAGES; do line "$st"; done
  printf 'first stage registering=%s, first stage LISTING the plugin=%s, first stage RUNNING its hook=%s\n' \
    "${reg_stage:-<never>}" "${list_stage:-<never>}" "${sent_stage:-<never>}"
  printf -- '--- registered marketplaces on disk at the end ---\n'
  cat "$known" 2>/dev/null || printf '(no known_marketplaces.json was ever written)\n'
} > "$ev"

c_load=no; has "$(line trusted-second-session)" 'loaded=yes'   && c_load=yes
c_sent=no; has "$(line trusted-second-session)" 'sentinel=yes' && c_sent=yes

# Both sentences are assembled from WHICH stage first did the thing, never from the sequence
# the probe expected — and the trust sentence is three-way precisely because the two-way
# version could not tell a trust gate from a session lag.
case "$reg_stage" in
  untrusted-first-session)
    cond="no trust record was needed and no wait either — an untrusted project registered the marketplace from its project settings in the very first session" ;;
  untrusted-second-session)
    cond="TRUST GATES NOTHING HERE: an untrusted project registered the marketplace by its second session, so the delay below is a session lag and the trust record this probe writes is not what unblocked it" ;;
  "")
    cond="no stage registered the marketplace at all" ;;
  *)
    cond="the project also had to be marked trusted (hasTrustDialogAccepted in the config's .claude.json): TWO untrusted sessions registered nothing, and the first session after the trust record was written did — which is what separates the trust requirement from the session lag below, rather than leaving one to stand in for the other" ;;
esac
if [ -n "$reg_stage" ] && [ "$reg_stage" = "$sent_stage" ]; then
  timing="and the plugin was functionally live in the same session that registered it ($sent_stage)"
else
  timing="and the plugin only became functionally live a session later: the marketplace registered during $reg_stage, while its hook first actually ran in ${sent_stage:-<never>}, with nothing written in between"
fi
# A gap between "listed" and "running" is the trap for anyone writing the install steps, so
# it is called out rather than left for a reader to spot in the stage lines.
listing_gap=""
if [ -n "$list_stage" ] && [ "$list_stage" != "$sent_stage" ]; then
  listing_gap=" In this run the plugin was already LISTED in the session's plugin inventory at $list_stage — one session before its hook ran — so an install step that verifies by asking whether the plugin is listed would report success while the plugin was not yet doing anything; verify on a component actually firing. (One sample: this ordering has differed between runs of this probe, so treat the gap as a hazard to design against, not a pinned fact.)"
fi
# What this means for the CC playbook depends on the same three-way answer, so it is not
# stated as one fixed reading either.
case "$reg_stage" in
  untrusted-*)
    implication="INFERRED: with no trust record required, an installer driven from another harness can finish a Claude Code plugin install by writing files alone — C1's reserved-act caveat does not bite on this version, though the session lag means it must verify in a fresh session" ;;
  *)
    implication="INFERRED, and the part a playbook has to decide about: the trust record is itself just a file, so a cross-harness installer COULD write it, but doing so forges the answer to a dialog the harness shows the human — on this evidence the reserved act is trust, not enablement" ;;
esac

if [ "$plug_ok" -ne 0 ] || [ "$mkt_ok" -ne 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the CLI rejected this probe's own fixture (plugin validate exit $plug_ok, marketplace validate exit $mkt_ok), so nothing it did or did not load says anything about settings-driven enablement" \
    --evidence-file "$ev"
elif [ "$anyfail" = yes ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "at least one staged session did not reach a successful result, so the absence of a loaded plugin cannot be told apart from a run that never got far enough to load one" \
    --evidence-file "$ev"
elif [ "$c_load" = yes ] && [ "$c_sent" = yes ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: writing only files — a directory-source marketplace in .claude/settings.json plus an enabledPlugins entry — made Claude Code load the plugin as '$PAIR' and run its SessionStart hook (the sentinel exists only inside the plugin's own hook script). Two conditions came with it: $cond; $timing.$listing_gap $implication" \
    --evidence-file "$ev"
elif [ "$c_load" = yes ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the plugin was listed as loaded ('$PAIR') but its SessionStart hook never fired — file-write enablement registers a plugin whose hooks do not run, which would deliver opinionate's agents without its brief" \
    --evidence-file "$ev"
elif [ -n "$reg_stage" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: file writes got as far as registering the marketplace on disk (first at $reg_stage), but no session ever loaded the plugin — so enablement needs something beyond a settings declaration, and C1's 'ends in a user step' reading holds for Claude Code" \
    --procedure "Before the CC playbook commits to a user step, confirm interactively which act completes the install (/plugin, \`claude plugin install\`) and whether it writes anything the playbook could write instead." \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: neither a trusted nor an untrusted session registered the settings-declared marketplace at all, and no plugin loaded — settings alone do not begin the install on this version, so C1's cross-install lane genuinely ends in a user-performed act" \
    --procedure "Confirm interactively that \`claude plugin marketplace add\` / \`/plugin\` is required, and record which files it writes so the playbook can name the one step it cannot perform." \
    --evidence-file "$ev"
fi
