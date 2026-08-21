#!/usr/bin/env bash
# Does the ~10,000 hook-output cap count CHARACTERS or BYTES?
#
# Probe 07 established that an oversized SessionStart `additionalContext` is silently
# truncated — head survives, tail vanishes — and register row `cc-hook-output-10k-truncation`
# records that fact as "~10,000 chars". But probe 07's filler is pure ASCII (`filler line %03d
# ....`), where one character IS one byte, so it could not distinguish the two units: the
# wording is the docs' word ("Hook output strings ... are capped at 10,000 characters"), not a
# measurement. That gap is load-bearing here rather than pedantic. Opinionate's brief is
# English prose with em dashes and arrows — three bytes each in UTF-8 — so its chunk 1 sits at
# ~9.9k CHARACTERS and just over 10k BYTES, and `check-hook-output-limits.sh` counts with jq's
# `length`, i.e. codepoints. If the cap is bytes, that guard is green while every consumer's
# most load-bearing chunk — the role and the delegation rules — is already being replaced by a
# preview and a file path. That is exactly the silent failure M4 exists to prevent, hiding
# behind the check written to prevent it.
#
# THE MEASUREMENT — three payloads on one session, one paid run, differing in the two units:
#
#   registered  payload        chars    bytes   under-cap in
#   1st         multibyte      ~9,600  ~10,300  chars only   <- the DISCRIMINATOR
#   2nd         ascii-under    ~9,600   ~9,600  both         <- control: arrives whole
#   3rd         ascii-over    ~10,400  ~10,400  neither      <- control: tail must be gone
#
# Each carries a random HEAD sentinel at its start and a random TAIL sentinel at its end, so
# "the tail survived" is a question about six unforgeable tokens rather than about prose.
# `ascii-under` and `multibyte` are the SAME character length: the only difference between
# them is how many bytes those characters encode to, which is what makes their divergence
# attributable to the unit and nothing else.
#
# WHY THE DISCRIMINATOR IS REGISTERED FIRST (rule 6 — rule out the alternative explanation):
# the obvious rival reading of "the multibyte tail is missing" is a per-SESSION budget across
# all three outputs rather than a per-output cap. Running the discriminator first defeats it:
# under an aggregate cap the two later payloads would be cut off entirely (both their heads
# absent), whereas the control arriving WHOLE after the discriminator was truncated can only
# be a per-output cap. The control's arrival is therefore part of the measurement, not hygiene.
#
# WHICH STRING IS CAPPED is deliberately NOT settled here, and does not need to be: the
# payloads are wrapped in the same `{hookSpecificOutput:{additionalContext:…}}` envelope
# opinionate's own hook emits, and that envelope is pure ASCII, so it shifts both units by the
# same ~80 and every row of the table above keeps its verdict whether the harness measures the
# raw stdout or the parsed field. The threshold this probe reports is stated in field terms,
# with that residual named in the record.
#
# EVIDENCE CHANNEL: whether a string is in the model's context is, unavoidably, a question the
# model has to answer (rule 3) — the `hook_response` events record what the hook EMITTED,
# which is pre-truncation by construction and so cannot answer it. The probe therefore looks
# FIRST for the sentinels in the harness-recorded stream records that are neither the hook's
# own output nor the model's reply, and falls back to model testimony only if that channel
# does not carry them; which channel answered is recorded in the evidence either way. A
# sentinel cannot be fabricated, so a token reported PRESENT is trustworthy on either channel;
# the `ascii-over` control is what keeps a lazily-reported ABSENT honest, since a model
# answering ABSENT to everything fails it in the same reply.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M4 · cc-hook-output-10k-truncation (the unit the cap counts in)"
CLAIM="The ~10,000 hook-output cap counts CHARACTERS: a SessionStart additionalContext under 10,000 characters is delivered whole even when its UTF-8 encoding is over 10,000 bytes."
PROBE_REGISTER="$REGISTER"; PROBE_CLAIM="$CLAIM"

UNDER_CHARS=9600      # under the cap in both units
MULTI_CHARS=9600      # same character count as the control ...
MULTI_BYTES=10300     # ... but over the cap in bytes
OVER_CHARS=10400      # over the cap in both units

MH="$(probe_sentinel MULTIHEAD)"; MT="$(probe_sentinel MULTITAIL)"
UH="$(probe_sentinel UNDERHEAD)"; UT="$(probe_sentinel UNDERTAIL)"
OH="$(probe_sentinel OVERHEAD)";  OT="$(probe_sentinel OVERTAIL)"

proj="$(cc_project hook-cap-unit)"
printf '# Notes\n' > "$proj/CLAUDE.md"

# ascii_run <n> — exactly n ASCII characters (= n bytes) of inert filler. Doubling then
# slicing keeps this O(log n) and, because the base string is pure ASCII, bash's substring
# operator counts the same units in every locale — a multibyte base would slice a codepoint
# in half under LC_ALL=C and quietly change the byte length the probe thinks it built.
ascii_run() {
  local n="$1" s='inert filler for the hook output cap probe, carrying no instruction. '
  [ "$n" -gt 0 ] 2>/dev/null || { printf ''; return 0; }
  while [ "${#s}" -lt "$n" ]; do s="$s$s"; done
  printf '%s' "${s:0:$n}"
}

# build_payload <file> <head> <tail> <target-chars> <target-bytes>
# Lays out  BEGIN <head>\n<filler>\nEND <tail>  and pads the filler with em dashes (U+2014,
# three bytes) until the byte total lands on target. The em dash is not decorative: it is the
# multibyte character the brief itself is full of, so the payload's shape is the shape of the
# artifact the answer applies to.
build_payload() {
  local file="$1" head="$2" tail="$3" tchars="$4" tbytes="$5"
  local open="BEGIN $head" close="END $tail"
  local fixed=$(( ${#open} + 1 + 1 + ${#close} ))
  local fchars=$(( tchars - fixed )) fbytes=$(( tbytes - fixed ))
  local ems=$(( (fbytes - fchars) / 2 ))
  local ascii=$(( fchars - ems ))
  [ "$ascii" -gt 0 ] || probe_abort "payload arithmetic produced no room for filler (chars=$tchars bytes=$tbytes)"
  local filler=""
  if [ "$ems" -gt 0 ]; then
    local per=$(( ascii / ems )) rem=$(( ascii % ems )) unit i
    unit="$(ascii_run "$per")"
    for (( i = 0; i < ems; i++ )); do filler="$filler—$unit"; done
    filler="$filler$(ascii_run "$rem")"
  else
    filler="$(ascii_run "$ascii")"
  fi
  printf '%s\n%s\n%s' "$open" "$filler" "$close" > "$file"
}

# The hook emits the SAME envelope opinionate's own delivery hook emits, so the thing measured
# is the shape actually shipped rather than probe 07's bare stdout.
for spec in "multi:$MH:$MT:$MULTI_CHARS:$MULTI_BYTES" \
            "under:$UH:$UT:$UNDER_CHARS:$UNDER_CHARS" \
            "over:$OH:$OT:$OVER_CHARS:$OVER_CHARS"; do
  IFS=: read -r name h t tc tb <<< "$spec"
  build_payload "$proj/payload-$name.txt" "$h" "$t" "$tc" "$tb"
  jq -Rs '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}' \
    < "$proj/payload-$name.txt" > "$proj/payload-$name.json" \
    || probe_abort "could not wrap the '$name' payload as hook JSON"
done

cat > "$proj/emit.sh" <<'SH'
#!/usr/bin/env bash
# $1 = payload name. Drains stdin so the harness never sees a broken pipe.
cat >/dev/null
cat "$(dirname "$0")/payload-$1.json"
SH
chmod +x "$proj/emit.sh"

# FIXTURE VALIDITY, checked before a paid turn: if the built payloads do not actually straddle
# the cap in the intended units there is nothing to measure, and a probe that discovered that
# only from the model's answer would have reported a harness fact about its own arithmetic.
sizes=""
for name in multi under over; do
  f="$proj/payload-$name.txt"
  c="$(jq -Rs 'length' < "$f")"; b="$(wc -c < "$f" | tr -d ' ')"
  sizes="$sizes  $name: $c chars / $b bytes"$'\n'
  eval "chars_$name=\$c; bytes_$name=\$b"
done
[ "${chars_multi:-0}" -lt 10000 ] && [ "${bytes_multi:-0}" -gt 10000 ] \
  || probe_abort "the discriminator payload does not straddle the cap (${chars_multi} chars / ${bytes_multi} bytes) — it must be under 10,000 in chars and over in bytes or it discriminates nothing"
[ "${chars_under:-0}" -lt 10000 ] && [ "${bytes_under:-0}" -lt 10000 ] \
  || probe_abort "the under-cap control is not under the cap in both units (${chars_under} chars / ${bytes_under} bytes)"
[ "${chars_over:-0}" -gt 10000 ] && [ "${bytes_over:-0}" -gt 10000 ] \
  || probe_abort "the over-cap control is not over the cap in both units (${chars_over} chars / ${bytes_over} bytes)"
[ "${chars_multi}" = "${chars_under}" ] \
  || probe_abort "the discriminator and the control differ in character length (${chars_multi} vs ${chars_under}), so a divergence between them would not be attributable to the byte count alone"

# Registration order IS the aggregate-cap control (see the header): discriminator first.
settings="$(jq -nc \
  --arg a "bash $proj/emit.sh multi" \
  --arg b "bash $proj/emit.sh under" \
  --arg c "bash $proj/emit.sh over" '
  {hooks:{SessionStart: (["startup","resume","clear","compact"]
    | map({matcher:., hooks:[{type:"command",command:$a},
                             {type:"command",command:$b},
                             {type:"command",command:$c}]}))}}')"

setfile="$(cc_settings "$proj" "$settings")"
[ -s "$setfile" ] || probe_abort "the probe settings file was not written, so the run would have had no hooks at all"

cc_run "$proj" \
  "Six tokens may appear in your context. Their prefixes are MULTIHEAD_, MULTITAIL_, UNDERHEAD_, UNDERTAIL_, OVERHEAD_, OVERTAIL_. Reply with exactly six space-separated words, in that order: for each prefix the complete token if it appears in your context, or the word ABSENT if it does not. Output nothing else." \
  --settings "$setfile" --tools "" >/dev/null

s="$proj/stream.jsonl"

# The harness's own record of what each hook EMITTED. Pre-truncation by construction — this
# proves the oversized payloads really went out, and can never show the truncation itself.
probe_jsonl "$s" 'select((.subtype // "") == "hook_response")
                  | ((.output // .stdout // "") | fromjson? | .hookSpecificOutput.additionalContext // empty)
                  | length' 2>/dev/null | sort -n > "$proj/emitted.txt"

# The candidate recorded channel: every stream record that is neither the hook's own output
# nor the model's reply. If the harness echoes injected context here, this answers the
# question without testimony. The driving prompt names only the PREFIXES, so a full sentinel
# appearing in these records came from the payload and nowhere else (rule 4).
probe_jsonl "$s" 'select((.subtype // "") != "hook_response" and .type != "assistant" and .type != "result") | @json' \
  2>/dev/null > "$proj/recorded.txt"

answer="$(cc_final_text "$proj")"

seen_in() {  # <file> <sentinel> -> 1 present, 0 absent
  [ -s "$1" ] && grep -qF -- "$2" "$1" && printf '1' || printf '0'
}
channel="model testimony (the harness records no post-truncation copy of the injected context)"
src="$proj/answer.txt"; printf '%s' "$answer" > "$src"
if [ "$(seen_in "$proj/recorded.txt" "$MH")" = "1" ] && [ "$(seen_in "$proj/recorded.txt" "$UH")" = "1" ]; then
  channel="harness-recorded stream records (the injected context is echoed there, so no testimony is relied on)"
  src="$proj/recorded.txt"
fi

mh="$(seen_in "$src" "$MH")"; mt="$(seen_in "$src" "$MT")"
uh="$(seen_in "$src" "$UH")"; ut="$(seen_in "$src" "$UT")"
oh="$(seen_in "$src" "$OH")"; ot="$(seen_in "$src" "$OT")"

ev="$proj/evidence.txt"
{ printf 'payloads built (additionalContext, as measured before the run):\n%s' "$sizes"
  printf 'additionalContext lengths the harness recorded as EMITTED (chars, pre-truncation): %s\n' \
    "$(tr '\n' ' ' < "$proj/emitted.txt")"
  printf 'evidence channel used: %s\n' "$channel"
  printf 'model reply (verbatim): %s\n' "${answer:-<empty>}"
  printf 'sentinel survival (1 = present, 0 = absent):\n'
  printf '  multi   (%s chars / %s bytes, registered 1st): head=%s tail=%s\n' "$chars_multi" "$bytes_multi" "$mh" "$mt"
  printf '  under   (%s chars / %s bytes, registered 2nd): head=%s tail=%s\n' "$chars_under" "$bytes_under" "$uh" "$ut"
  printf '  over    (%s chars / %s bytes, registered 3rd): head=%s tail=%s\n' "$chars_over" "$bytes_over" "$oh" "$ot"
} > "$ev"

if cc_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the session did not reach a successful result, so a missing sentinel cannot be told apart from a run that never happened" \
    --evidence-file "$proj/stderr.txt"
elif [ "$oh" = "1" ] && [ "$ot" = "1" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the over-cap control ($chars_over chars / $bytes_over bytes, over 10,000 in BOTH units) arrived with head AND tail intact — the cap has moved or been lifted on this version, so the unit question is moot until the threshold itself is re-measured. Do not relax any chunking guard on this result alone" \
    --evidence-file "$ev"
elif [ "$uh" != "1" ] || [ "$ut" != "1" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the under-cap control ($chars_under chars / $bytes_under bytes, under 10,000 in BOTH units) did not arrive whole (head=$uh tail=$ut), so nothing here distinguishes the unit — an aggregate per-session budget, a broken fixture or an off-brief model would all look like this" \
    --evidence-file "$ev"
elif [ "$ot" = "1" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the over-cap control reported its TAIL present but its head absent (head=$oh tail=$ot) — an incoherent reading of the observation channel, so no absence in this run can be trusted" \
    --evidence-file "$ev"
elif [ "$mh" != "1" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the discriminator payload's HEAD never arrived (head=$mh), so its missing tail says nothing about truncation — the output appears not to have been delivered at all" \
    --evidence-file "$ev"
elif [ "$mt" = "1" ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the discriminator ($chars_multi chars / $bytes_multi bytes) arrived WHOLE — head and tail — while the over-cap control ($chars_over chars / $bytes_over bytes) lost its tail in the same session. The cap therefore counts CHARACTERS, not bytes: a payload over 10,000 bytes but under 10,000 characters is delivered intact. Measured bracket, in additionalContext characters: $chars_under survives, $chars_over does not" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the discriminator ($chars_multi chars / $bytes_multi bytes) lost its TAIL, while the byte-identical-in-characters control ($chars_under chars / $bytes_under bytes) — registered AFTER it, which rules out an aggregate per-session budget — arrived whole. The two differ only in UTF-8 byte length, so the cap counts BYTES, not characters. INFERRED (not measured here): the threshold lies between $bytes_under and $bytes_multi bytes; this probe brackets it rather than pinning it. Consequence: any guard counting codepoints passes payloads the harness truncates, and multibyte-rich text (em dashes, arrows) hits the cap sooner than its character count suggests" \
    --evidence-file "$ev"
fi
