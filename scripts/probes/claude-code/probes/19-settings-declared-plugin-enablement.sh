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
#   * Not a one-shot reading of a multi-step mechanism: the run is staged, untrusted →
#     trusted → trusted-again, and every stage's result is recorded. A single session
#     answering "no" would have missed that registration and loading happen in DIFFERENT
#     sessions, and would have reported a false divergence.
#
# COSTS THREE TURNS, not the suite's usual one, because the staging above IS the finding.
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

# One staged session. Records what the CLI reported and what it had registered on disk by
# the time the session ended.
stage() { # <label>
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

# A: exactly what an installer that only writes files would leave behind.
a="$(stage untrusted)"
# B: plus the record the interactive trust dialog would have written. Splitting it out is
# what lets the finding say whether trust is the gate rather than guessing.
cc_trust_project "$CC_CONFIG_DIR" "$proj" >/dev/null
b="$(stage trusted-first-session)"
# C: no further writes at all — only a second session.
c="$(stage trusted-second-session)"

ev="$proj/evidence.txt"
{ printf 'fixture controls: plugin validate exit=%s, marketplace validate exit=%s\n' "$plug_ok" "$mkt_ok"
  sed -n '1,12p' "$val" 2>/dev/null | sed 's/^/  /'
  printf -- '--- staged sessions (nothing written between B and C) ---\n'
  printf '%s\n%s\n%s\n' "$a" "$b" "$c"
  printf -- '--- registered marketplaces on disk at the end ---\n'
  cat "$known" 2>/dev/null || printf '(no known_marketplaces.json was ever written)\n'
} > "$ev"

got() { printf '%s' "$1" | grep -qF "$2"; }

a_reg=no;  got "$a" 'marketplace-registered-on-disk=yes' && a_reg=yes
b_reg=no;  got "$b" 'marketplace-registered-on-disk=yes' && b_reg=yes
b_load=no; got "$b" 'loaded=yes' && b_load=yes
c_load=no; got "$c" 'loaded=yes' && c_load=yes
c_sent=no; got "$c" 'sentinel=yes' && c_sent=yes
b_sent=no; got "$b" 'sentinel=yes' && b_sent=yes
anyfail=no; for r in "$a" "$b" "$c"; do got "$r" 'run-failed=yes' && anyfail=yes; done

# How the finding reads depends on WHICH stage first worked, so the sentence is assembled
# from the stage results rather than asserting a story the run may not have shown.
if [ "$a_reg" = yes ]; then
  cond="no trust record was needed — the marketplace registered from project settings alone"
else
  cond="the project also had to be marked trusted (hasTrustDialogAccepted in the config's .claude.json): while untrusted, nothing was registered and nothing loaded"
fi
if [ "$b_load" = yes ] && [ "$b_sent" = yes ]; then
  timing="and it took effect in the very session that read the settings"
else
  timing="and it took effect only in the NEXT session: the first trusted session registered the marketplace but reported no plugin, the second loaded it with no further writes in between"
fi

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
    --observed "OBSERVED: writing only files — a directory-source marketplace in .claude/settings.json plus an enabledPlugins entry — made Claude Code load the plugin as '$PAIR' and run its SessionStart hook (the sentinel exists only inside the plugin's own hook script). Two conditions came with it: $cond; $timing. INFERRED, and the part a playbook has to decide about: the trust record is itself just a file, so a cross-harness installer COULD write it, but doing so forges the answer to a dialog the harness shows the human — the reserved act is trust, not enablement" \
    --evidence-file "$ev"
elif [ "$c_load" = yes ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the plugin was listed as loaded ('$PAIR') but its SessionStart hook never fired — file-write enablement registers a plugin whose hooks do not run, which would deliver opinionate's agents without its brief" \
    --evidence-file "$ev"
elif [ "$b_reg" = yes ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: file writes got as far as registering the marketplace on disk, but no session ever loaded the plugin — so enablement needs something beyond a settings declaration, and C1's 'ends in a user step' reading holds for Claude Code" \
    --procedure "Before the CC playbook commits to a user step, confirm interactively which act completes the install (/plugin, \`claude plugin install\`) and whether it writes anything the playbook could write instead." \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: neither a trusted nor an untrusted session registered the settings-declared marketplace at all, and no plugin loaded — settings alone do not begin the install on this version, so C1's cross-install lane genuinely ends in a user-performed act" \
    --procedure "Confirm interactively that \`claude plugin marketplace add\` / \`/plugin\` is required, and record which files it writes so the playbook can name the one step it cannot perform." \
    --evidence-file "$ev"
fi
