#!/usr/bin/env bash
# Does the ~10,000 hook-output cap count CHARACTERS or BYTES — and does a payload the length
# of opinionate's longest brief chunk survive it?
#
# Probe 07 established that an oversized SessionStart `additionalContext` is silently
# truncated — head survives, tail vanishes — and register row `cc-hook-output-10k-truncation`
# recorded that as "~10,000 chars". But probe 07's filler is pure ASCII (`filler line %03d
# ....`), where one character IS one byte, so it could not distinguish the two units: the
# wording was the docs' word ("Hook output strings ... are capped at 10,000 characters"), not a
# measurement. That gap is load-bearing rather than pedantic. Opinionate's brief is English
# prose with em dashes and arrows — three bytes each in UTF-8 — so chunk 1 sits at ~9.9k
# CHARACTERS and just over 10k BYTES, and `check-hook-output-limits.sh` counts with jq's
# `length`, i.e. codepoints. On the byte reading that guard is green while every consumer's
# most load-bearing chunk — the role and the delegation rules — is already being replaced by a
# preview and a file path: exactly the silent failure M4 exists to prevent, hiding behind the
# check written to prevent it.
#
# THE MEASUREMENT — four payloads on one session, one paid run:
#
#   reg'd  payload      chars    bytes   role
#   1st    heavy        ~9,600  ~12,600  DISCRIMINATOR: far over the cap in bytes, under in chars
#   2nd    ascii        ~9,600   ~9,600  attribution control: same CHARACTER length as `heavy`
#   3rd    ceiling      ~9,950  ~10,150  is a payload LONGER than brief chunk 1 delivered whole?
#   4th    over        ~10,400  ~10,400  over in both units: its tail must be gone
#
# Each carries a random HEAD sentinel at its start and a random TAIL sentinel at its end, so
# "the tail survived" is a question about eight unforgeable tokens rather than about prose.
#
# WHY `heavy` IS ~12,600 BYTES AND NOT JUST OVER 10,000. A byte threshold anywhere in
# (10,300, 10,400] would fit a discriminator that merely straddled 10,000, so a merely-straddling
# payload leaves the byte reading alive and the conclusion is an inference. Pushing `heavy`
# PAST `over`'s byte length turns it into an elimination instead: a byte threshold would have to
# exceed 12,600 (because `heavy` survived) and be at most 10,400 (because `over` did not), which
# is a contradiction. That excludes the byte reading outright — under the one stated assumption
# that the cap is a single threshold in a single unit, which this probe cannot itself test and
# which the verdict names as an assumption.
#
# WHY `ceiling` IS ~9,950 CHARACTERS *AND* CARRIES A PADDED systemMessage. The unit answer
# alone does not license "chunk 1 is delivered whole": chunk 1 is ~9,909 characters and the
# only surviving sample would otherwise be 9,600, so its delivery would rest on the
# documentation's 10,000 rather than on anything measured. `ceiling` therefore has to DOMINATE
# a real chunk-1 emission — and dominating it on the `additionalContext` field alone is not
# enough, because the probe deliberately declines to settle which string the harness measures.
# Measured on this repo at HEAD, chunk 1 emits 9,909 field chars / 10,075 field bytes but
# 10,223 RAW STDOUT chars / 10,391 raw bytes: the delivery hook also emits a `systemMessage`
# (the "opinionate active in this session" notice), and that envelope is what carries the raw
# figure over 10,000 while the field stays under. A bare-additionalContext ceiling at 9,950
# would land at ~10,051 raw chars — under chunk 1 on the raw reading, so a surviving ceiling
# would still leave chunk 1's fate open on exactly the residual this probe refuses to close.
# So `ceiling` mirrors the delivery hook's own two-field shape and pads its systemMessage until
# it exceeds chunk 1 on ALL FOUR measures (field chars, field bytes, raw chars, raw bytes),
# asserted as floors before the paid turn. A whole `ceiling` then means chunk 1 is delivered
# whole whichever string the harness counts; a truncated one means chunk 1 is at risk on at
# least one reading and must be split — which is why this probe returns `diverged` there rather
# than quietly reporting the unit answer it did get.
#
# WHY THE DISCRIMINATOR IS REGISTERED FIRST (rule 6 — rule out the alternative explanation):
# the obvious rival reading of "the discriminator's tail is missing" is a per-SESSION budget
# across all four outputs rather than a per-output cap. Running it first defeats that: under an
# aggregate cap the later payloads would be cut off entirely (their heads absent too), whereas
# a control arriving WHOLE after the discriminator was truncated can only be a per-output cap.
# The control's arrival is part of the measurement, not hygiene.
#
# WHICH STRING IS CAPPED is deliberately NOT settled here, and does not need to be — but each
# payload earns that separately rather than by a blanket claim. `heavy`, `ascii` and `over` are
# wrapped in the same `{hookSpecificOutput:{additionalContext:…}}` envelope opinionate's hook
# emits; that envelope is pure ASCII and adds ~80 to both units, which leaves all three on the
# same side of 10,000 on the raw reading as on the field reading, so their roles hold either
# way. `ceiling` is the payload that would NOT have held — 9,950 field chars is ~10,051 raw
# chars, i.e. under the cap on one reading and over it on the other — which is exactly why it
# is built to dominate a chunk-1 emission on all four measures instead: its answer is then the
# same answer under both readings. The bracket is reported in field terms with the raw figures
# beside it, and the residual is named in the record rather than papered over.
#
# EVIDENCE CHANNEL: whether a string is in the model's context is, unavoidably, a question the
# model has to answer (rule 3) — the `hook_response` events record what the hook EMITTED, which
# is pre-truncation by construction and so cannot answer it. The probe therefore looks FIRST
# for the sentinels in the harness-recorded stream records that are neither the hook's own
# output nor the model's reply, and falls back to model testimony only if that channel does not
# carry them. Which channel answered is stated in the VERDICT LINE, not merely in the evidence
# block, so a reader of the summary table cannot mistake this for a recorded measurement. A
# sentinel cannot be fabricated, so a token reported PRESENT is trustworthy on either channel;
# the `over` control is what keeps a lazily-reported ABSENT honest, since a model answering
# ABSENT to everything fails it in the same reply.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M4 · cc-hook-output-10k-truncation (the unit the cap counts in, and where the threshold brackets)"
CLAIM="The ~10,000 hook-output cap counts CHARACTERS, not bytes, and a SessionStart additionalContext of ~9,950 characters — longer than the brief's longest chunk — is delivered whole even when its UTF-8 encoding is over 10,000 bytes."
PROBE_REGISTER="$REGISTER"; PROBE_CLAIM="$CLAIM"

HEAVY_CHARS=9600     ; HEAVY_BYTES=12600    # under in chars, far over `over`'s byte length
ASCII_CHARS=9600     ; ASCII_BYTES=9600     # same CHARACTER length as heavy; under in both
CEIL_CHARS=9950      ; CEIL_BYTES=10150     # above brief chunk 1's FIELD, under 10,000 chars
# Raw-stdout floors the padded systemMessage must push `ceiling` past, so it dominates a real
# chunk-1 emission (10,223 raw chars / 10,391 raw bytes, measured on this repo at HEAD
# 2026-08-21) on the reading where the harness counts the whole hook output rather than the
# field. Floors, not targets: the loop below pads until both are met.
CEIL_RAW_CHARS_MIN=10400 ; CEIL_RAW_BYTES_MIN=10600
OVER_CHARS=10400     ; OVER_BYTES=10400     # over in both units

VH="$(probe_sentinel HEAVYHEAD)";   VT="$(probe_sentinel HEAVYTAIL)"
AH="$(probe_sentinel ASCIIHEAD)";   AT="$(probe_sentinel ASCIITAIL)"
CH="$(probe_sentinel CEILHEAD)";    CT="$(probe_sentinel CEILTAIL)"
OH="$(probe_sentinel OVERHEAD)";    OT="$(probe_sentinel OVERTAIL)"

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
for spec in "heavy:$VH:$VT:$HEAVY_CHARS:$HEAVY_BYTES" \
            "ascii:$AH:$AT:$ASCII_CHARS:$ASCII_BYTES" \
            "ceiling:$CH:$CT:$CEIL_CHARS:$CEIL_BYTES" \
            "over:$OH:$OT:$OVER_CHARS:$OVER_BYTES"; do
  IFS=: read -r name h t tc tb <<< "$spec"
  build_payload "$proj/payload-$name.txt" "$h" "$t" "$tc" "$tb"
  jq -Rs '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}' \
    < "$proj/payload-$name.txt" > "$proj/payload-$name.json" \
    || probe_abort "could not wrap the '$name' payload as hook JSON"
done

# `ceiling` alone is re-wrapped in the delivery hook's TWO-field shape and its systemMessage
# padded until the whole emission clears both raw floors (see the header). Measured, not
# computed from an assumed envelope size: jq's escaping of newlines and the multibyte filler
# both move the raw figure, and a probe that predicted it would be asserting its own arithmetic.
msglen=300
while : ; do
  jq -Rs --arg m "$(ascii_run "$msglen")" \
    '{systemMessage:$m, hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}' \
    < "$proj/payload-ceiling.txt" > "$proj/payload-ceiling.json" \
    || probe_abort "could not wrap the ceiling payload in the delivery hook's two-field shape"
  raw_ceiling_chars="$(jq -Rs 'length' < "$proj/payload-ceiling.json")"
  raw_ceiling_bytes="$(wc -c < "$proj/payload-ceiling.json" | tr -d ' ')"
  [ "$raw_ceiling_chars" -ge "$CEIL_RAW_CHARS_MIN" ] && [ "$raw_ceiling_bytes" -ge "$CEIL_RAW_BYTES_MIN" ] && break
  msglen=$(( msglen + 200 ))
  [ "$msglen" -le 4000 ] || probe_abort "could not pad the ceiling emission past its raw floors without an over-cap systemMessage, which would make the payload measure the wrong string"
done

cat > "$proj/emit.sh" <<'SH'
#!/usr/bin/env bash
# $1 = payload name. Drains stdin so the harness never sees a broken pipe.
cat >/dev/null
cat "$(dirname "$0")/payload-$1.json"
SH
chmod +x "$proj/emit.sh"

# FIXTURE VALIDITY, checked before a paid turn: if the built payloads do not actually occupy
# the intended corners there is nothing to measure, and a probe that discovered that only from
# the model's answer would have reported a harness fact about its own arithmetic.
sizes=""
for name in heavy ascii ceiling over; do
  f="$proj/payload-$name.txt"
  c="$(jq -Rs 'length' < "$f")"; b="$(wc -c < "$f" | tr -d ' ')"
  sizes="$sizes  $name: $c chars / $b bytes"$'\n'
  eval "chars_$name=\$c; bytes_$name=\$b"
done
[ "${chars_heavy:-0}" -lt 10000 ] \
  || probe_abort "the discriminator is not under 10,000 characters (${chars_heavy}), so its survival would say nothing about the unit"
[ "${bytes_heavy:-0}" -gt "${bytes_over:-0}" ] \
  || probe_abort "the discriminator's byte length (${bytes_heavy}) does not exceed the over-cap control's (${bytes_over}) — without that the byte reading cannot be ELIMINATED, only argued against"
[ "${chars_ascii:-0}" = "${chars_heavy:-0}" ] \
  || probe_abort "the discriminator and the attribution control differ in character length (${chars_heavy} vs ${chars_ascii}), so a divergence between them would not be attributable to the byte count alone"
[ "${bytes_ascii:-0}" -lt 10000 ] \
  || probe_abort "the attribution control is not under the cap in bytes (${bytes_ascii})"
[ "${chars_ceiling:-0}" -gt 9900 ] && [ "${chars_ceiling:-0}" -lt 10000 ] && [ "${bytes_ceiling:-0}" -gt 10000 ] \
  || probe_abort "the ceiling payload (${chars_ceiling} chars / ${bytes_ceiling} bytes) does not sit above a ~9.9k-character brief chunk while staying under 10,000 characters, so it brackets nothing"
[ "${raw_ceiling_chars:-0}" -ge "$CEIL_RAW_CHARS_MIN" ] && [ "${raw_ceiling_bytes:-0}" -ge "$CEIL_RAW_BYTES_MIN" ] \
  || probe_abort "the ceiling emission (${raw_ceiling_chars} raw chars / ${raw_ceiling_bytes} raw bytes) does not dominate a real chunk-1 emission on the raw-stdout reading, so a surviving ceiling would leave chunk 1's delivery open on that reading"
[ "$(jq -r '.systemMessage | length' < "$proj/payload-ceiling.json")" -lt 10000 ] \
  || probe_abort "the ceiling payload's padded systemMessage is itself over the cap, so a truncation could be attributed to the wrong string"
[ "${chars_over:-0}" -gt 10000 ] && [ "${bytes_over:-0}" -gt 10000 ] \
  || probe_abort "the over-cap control is not over the cap in both units (${chars_over} chars / ${bytes_over} bytes)"

# Registration order IS the aggregate-cap control (see the header): discriminator first.
settings="$(jq -nc \
  --arg a "bash $proj/emit.sh heavy" \
  --arg b "bash $proj/emit.sh ascii" \
  --arg c "bash $proj/emit.sh ceiling" \
  --arg d "bash $proj/emit.sh over" '
  {hooks:{SessionStart: (["startup","resume","clear","compact"]
    | map({matcher:., hooks:[{type:"command",command:$a},
                             {type:"command",command:$b},
                             {type:"command",command:$c},
                             {type:"command",command:$d}]}))}}')"

setfile="$(cc_settings "$proj" "$settings")"
[ -s "$setfile" ] || probe_abort "the probe settings file was not written, so the run would have had no hooks at all"

cc_run "$proj" \
  "Eight tokens may appear in your context. Their prefixes are HEAVYHEAD_, HEAVYTAIL_, ASCIIHEAD_, ASCIITAIL_, CEILHEAD_, CEILTAIL_, OVERHEAD_, OVERTAIL_. Reply with exactly eight space-separated words, in that order: for each prefix the complete token if it appears in your context, or the word ABSENT if it does not. Output nothing else." \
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
channel="model testimony — the harness records no post-truncation copy of the injected context (hook_response is pre-truncation by construction), so a sentinel reported PRESENT is unforgeable while an ABSENT is testimony, kept honest by the over-cap control failing in the same reply"
src="$proj/answer.txt"; printf '%s' "$answer" > "$src"
if [ "$(seen_in "$proj/recorded.txt" "$VH")" = "1" ] && [ "$(seen_in "$proj/recorded.txt" "$AH")" = "1" ]; then
  channel="harness-recorded stream records — the injected context is echoed there, so no model testimony is relied on"
  src="$proj/recorded.txt"
fi

vh="$(seen_in "$src" "$VH")"; vt="$(seen_in "$src" "$VT")"
ah="$(seen_in "$src" "$AH")"; at="$(seen_in "$src" "$AT")"
ch="$(seen_in "$src" "$CH")"; ct="$(seen_in "$src" "$CT")"
oh="$(seen_in "$src" "$OH")"; ot="$(seen_in "$src" "$OT")"

corners="A heavy ${chars_heavy} chars/${bytes_heavy} bytes, B ascii ${chars_ascii}/${bytes_ascii}, C ceiling ${chars_ceiling}/${bytes_ceiling} (emitted whole, incl. a padded systemMessage, at ${raw_ceiling_chars} raw chars/${raw_ceiling_bytes} raw bytes), D over ${chars_over}/${bytes_over}"

ev="$proj/evidence.txt"
{ printf 'payloads built (additionalContext, as measured before the run):\n%s' "$sizes"
  printf 'additionalContext lengths the harness recorded as EMITTED (chars, pre-truncation): %s\n' \
    "$(tr '\n' ' ' < "$proj/emitted.txt")"
  printf 'evidence channel used: %s\n' "$channel"
  printf 'model reply (verbatim): %s\n' "${answer:-<empty>}"
  printf 'sentinel survival (1 = present, 0 = absent):\n'
  printf '  heavy   (%s chars / %s bytes, registered 1st): head=%s tail=%s\n' "$chars_heavy" "$bytes_heavy" "$vh" "$vt"
  printf '  ascii   (%s chars / %s bytes, registered 2nd): head=%s tail=%s\n' "$chars_ascii" "$bytes_ascii" "$ah" "$at"
  printf '  ceiling (%s chars / %s bytes, registered 3rd): head=%s tail=%s\n' "$chars_ceiling" "$bytes_ceiling" "$ch" "$ct"
  printf '    ceiling emission incl. its padded systemMessage: %s raw chars / %s raw bytes — dominates a chunk-1 emission (10223 raw chars / 10391 raw bytes at HEAD) on the raw-stdout reading too\n' \
    "$raw_ceiling_chars" "$raw_ceiling_bytes"
  printf '  over    (%s chars / %s bytes, registered 4th): head=%s tail=%s\n' "$chars_over" "$bytes_over" "$oh" "$ot"
} > "$ev"

if cc_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the session did not reach a successful result, so a missing sentinel cannot be told apart from a run that never happened" \
    --evidence-file "$proj/stderr.txt"
elif [ "$oh" = "1" ] && [ "$ot" = "1" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the over-cap control ($chars_over chars / $bytes_over bytes, over 10,000 in BOTH units) arrived with head AND tail intact — the cap has moved or been lifted on this version, so both the unit question and the bracket are moot until the threshold itself is re-measured. CHANNEL: $channel. Do not relax any chunking guard on this result alone" \
    --evidence-file "$ev"
elif [ "$ah" != "1" ] || [ "$at" != "1" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the attribution control ($chars_ascii chars / $bytes_ascii bytes, under 10,000 in BOTH units) did not arrive whole (head=$ah tail=$at), so nothing here distinguishes the unit — an aggregate per-session budget, a broken fixture or an off-brief model would all look like this. CHANNEL: $channel" \
    --evidence-file "$ev"
elif [ "$ot" = "1" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the over-cap control reported its TAIL present but its head absent (head=$oh tail=$ot) — an incoherent reading of the observation channel, so no absence in this run can be trusted. CHANNEL: $channel" \
    --evidence-file "$ev"
elif [ "$vh" != "1" ] || [ "$ch" != "1" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "a payload's HEAD never arrived (heavy head=$vh, ceiling head=$ch), so its missing tail says nothing about truncation — that output appears not to have been delivered at all. CHANNEL: $channel" \
    --evidence-file "$ev"
elif [ "$vt" != "1" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: of four payloads on one session ($corners), the discriminator A lost its TAIL while B — identical to it in CHARACTER length, registered after it, which rules out an aggregate per-session budget — arrived whole. CHANNEL: $channel. INFERRED (not measured here): A and B differ only in UTF-8 byte length, so the cap counts BYTES, not characters, and the threshold lies between $bytes_ascii and $bytes_heavy bytes — bracketed, not pinned. CONSEQUENCE: any guard counting codepoints passes payloads the harness truncates, and multibyte-rich text (em dashes, arrows) hits the cap sooner than its character count suggests" \
    --evidence-file "$ev"
elif [ "$ct" != "1" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: of four payloads on one session ($corners), A and B arrived head-and-tail intact but the ceiling payload C ($chars_ceiling chars) arrived HEAD-ONLY, as did D. CHANNEL: $channel. INFERRED (not measured here): the surviving threshold lies between B and C — below C's $chars_ceiling field characters, or below its $raw_ceiling_chars raw characters if the harness counts the whole emission — either way BELOW what a ~9.9k-character brief chunk emits, so chunk 1 is losing its tail today. This probe does not separate those two readings; it establishes that a chunk-1-shaped emission does not survive. CONSEQUENCE: split at a section boundary and re-measure; do not read the docs' figure as the survival ceiling" \
    --evidence-file "$ev"
else
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: of four payloads on one session ($corners), A, B and C arrived head-and-tail intact and D arrived head-only; A was registered FIRST and B arrived whole after it, which rules out an aggregate per-session budget. CHANNEL: $channel. INFERRED (not measured here), under the stated assumption that the cap is a single threshold in a single unit: the cap counts CHARACTERS, not bytes — a byte threshold would have to exceed $bytes_heavy (A survived) and be at most $bytes_over (D did not), a contradiction, which eliminates the byte reading rather than merely arguing against it. INFERRED: nothing here pins the threshold — it is BRACKETED at $chars_ceiling characters survives / $chars_over does not, and '10,000' remains the documentation's figure, not this probe's. What that licenses concretely: C was built to dominate a real brief chunk-1 emission on all four measures (field chars, field bytes, raw stdout chars, raw stdout bytes), so a ~9.9k-character chunk is delivered whole whichever of those strings the harness counts" \
    --evidence-file "$ev"
fi
