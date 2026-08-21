# Re-probe the harness after an upgrade

**When:** the installed agent CLI changed version, or you are about to build a technique on a
harness behaviour the register marks **harness-pinned**. Opinionate's overriding design goal is to
optimise for *each supported harness and model, at its current version* (root `CLAUDE.md`), and
those facts decay silently — nothing fails, the technique just stops doing what its rationale says
it does. Re-probing is how that currency is maintained; it serves M0 (opinions applied in accord
with the register, whichever harness and model runs), it is not a goal of its own.

**What it replaces:** re-deriving one-off manual probes from scratch, then losing them again.
The suite is the crystallised form (P7); this runbook is the two-command version.

## Do it

```bash
scripts/probes/test-probe-lib.sh          # free: proves the suite can still report honestly
scripts/probes/claude-code/run.sh         # drives the CLI; writes findings/<date>-claude-code-<version>.md
```

Costs real money (roughly $0.02 a live probe, capped per invocation). Run the whole suite on
an upgrade, not on a whim. `PROBES_FILTER='0*.sh'` runs a subset; `PROBES_RECORD=/tmp/x.md`
keeps a dry run out of the committed findings directory.

Green means every probe produced a verdict — **not** that every fact was confirmed. Read the
record.

## Then

1. **Commit the findings record.** It is dated evidence about a named binary; the previous
   records stay, so movement between versions is readable. If you hand-add a dated note to a
   record after the fact — a correction, a caveat a later reviewer found — wrap it in
   `<!-- PRESERVED-NOTES:START -->` / `<!-- PRESERVED-NOTES:END -->` (probes README rule 9): a
   note left outside those markers reads as machine output and is silently overwritten the next
   time `runner_write_record` regenerates that file, which is what re-probing this very runbook
   describes doing.
2. **Route each `diverged`.** A divergence is evidence, not a licence to edit the register —
   amending an opinion is its own ratified change, and it drags agent definitions, guards and
   decision nodes along with it (see [sync-a-shared-principle.md](sync-a-shared-principle.md)).
   Bring the finding to the main agent with the record's quoted evidence.
3. **Work the `manual-only` list.** Each names the procedure it needs. They are in the record
   precisely so the inventory does not quietly shrink to whatever was easy to automate.
4. **Update the harness/model register rows the currency lane covers.** A re-probe that
   *re-confirms* an existing claim is the currency lane (architecture spec §2a) — mechanical,
   no ratification needed: find the row in `methodology/docs/harness-register.md` (or
   `model-register.md`) by its slug, point its citation at the new findings file, and update
   only `verified-as-of` + `verdict` — the slug and claim text must stay byte-unchanged, or it's
   the semantic lane instead (a wording change or a verdict flip like `confirmed`→`diverged`
   drags playbooks/goal-bindings with it and needs ratification, same as step 2). Run
   `scripts/check-register-integrity.sh` after — a citation into a superseded or renamed
   findings file is exactly the index-drift the checker exists to catch (§8-C6). A `manual-only`
   row whose procedure was *not* actually re-run this pass keeps its older `verified-as-of` —
   do not stamp the new run's date onto a fact nothing in this pass re-verified.
5. **Re-audit for tier effects.** A harness upgrade often lands with a model upgrade; O34 says
   audit in reverse — guardrails tuned for a weaker model can degrade a stronger one.

## Adding facts, and other harnesses

The convention (probe contract, verdict vocabulary, the honesty rules the whole thing turns
on) lives in [`scripts/probes/README.md`](../scripts/probes/README.md). Per-harness suites sit
beside `claude-code/` and share `scripts/probes/lib/` unchanged.
