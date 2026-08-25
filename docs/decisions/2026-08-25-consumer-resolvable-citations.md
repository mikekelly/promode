# Copied files cite upstream by banner, not by rewriting every citation to a URL

**Decided 2026-08-25** (task 95), from the first real consumer audit —
`docs/audits/2026-08-24-overlay-mono-first-field-audit.md`, finding I-11.

## The defect

Opinionate's `methodology/` text is written for the repo it lives in, where `docs/decisions/…`,
`goals/GOALS.md`, `runbooks/…` and `scripts/check-*.sh` all exist. The install copies that text
into a project that has none of them, so every repo-relative path arrives unresolvable.

Measured in the staged consumer tree (pinned at `0a8a6736`): **37 backtick citations to 12
upstream-only `docs/decisions|design/…` nodes**, plus **3 hard-broken relative links** in
`.claude/opinionate/docs/main-agent-delivery.md:5,7,54`. Re-derived at upstream HEAD with a
fence-aware extractor over the full delivered set and the whole upstream file list (not just
`docs/decisions|design`): **106** unresolvable citations across 12 of the 46 delivered files, 71
of them in the copied opinion register alone.

**Hash-matching structurally cannot see this class.** Every copy was byte-perfect against its
template; it is the destination tree that changed. That is why it needed a check of its own
rather than a widening of `check-inlined-copies.sh`.

## Decided

1. **The provenance banner carries the upstream origin.** `scripts/inline-methodology.sh` derives
   it from the checkout's own `origin` remote and appends it to the C8 stamp, so every copy's
   line 1 reads `opinionate-source: <tag> (<sha>, <date>) — upstream <url> ; repo-relative paths
   cited here are upstream's, not this project's`. A bare `docs/decisions/x.md` then resolves as
   `<origin>/blob/<sha>/docs/decisions/x.md`.
2. **An old-format stamp on an unchanged body is upgraded in place**, keeping its tag/SHA/date.
   The origin clause is a fact about the banner's *format*, not about which revision the bytes
   came from — and without this it would only ever reach copies whose bodies happened to change
   (3 of 46 on the reconcile that introduced it).
3. **The three hard-broken links become backticked node names**, covered by (1).
4. **The brief gets no banner rescue** and its one upstream citation became an absolute URL: the
   delivery hook strips HTML comments from the chunk it emits, so the brief is the one delivered
   file whose banner never reaches its reader.
5. **`scripts/check-consumer-resolvable-citations.sh`** crystallises the rule, and is
   **framework-dev-only** (like `check-inlined-copies.sh`): it stops *upstream* shipping
   unresolvable copies. A consumer install taken from a fixed upstream is right by construction,
   and pointing the guard at a project would also judge that project's *derived* files, which are
   not opinionate's to judge (owner ruling 4).

## Rejected: rewrite all 106 citations to inline upstream URLs

This was the field audit's own suggested disposition, and it is the obvious reading of "make the
copy resolvable". Rejected on three counts:

- **Cost against benefit (F9, M8).** ~7KB of URL boilerplate threaded through the corpus's densest
  prose — 71 insertions into the opinion register alone — to repair a finding the audit graded
  *Low*. One machine-written line per file does the same work.
- **Fork-incorrectness (M0).** A baked-in `github.com/mikekelly/promode` URL points a fork's copies
  at the *origin* repo, not at the fork where its edited opinions actually live. The banner's
  remote-derived origin follows the fork; a hardcoded address cannot.
- **A standing authoring tax.** Every future citation would have to be written as a URL or fail the
  guard, forever, in prose whose readers are agents already paying for it in context (F1).

The rejected option survives as **rule 2** of the guard: an absolute URL is always accepted, and
it is the prescribed repair where the banner cannot help (the brief).

## Rejected: annotate once in a delivered note doc

A single `upstream-citations.md` explaining the resolution rule is cheaper still, but it is a
*link*, and a link is not a load (K6) — an agent meeting a dead citation has no reason to know the
note exists. The banner is line 1 of the file it is already reading.
