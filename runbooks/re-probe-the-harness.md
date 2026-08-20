# Re-probe the harness after an upgrade

**When:** the installed agent CLI changed version, or you are about to build a technique on a
harness behaviour the register marks **⚙ harness-pinned**. Opinionate's overriding design goal
is to optimise for the *current* harness, and those facts decay silently — nothing fails, the
technique just stops doing what its rationale says it does.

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
   records stay, so movement between versions is readable.
2. **Route each `diverged`.** A divergence is evidence, not a licence to edit the register —
   amending an opinion is its own ratified change, and it drags agent definitions, guards and
   decision nodes along with it (see [sync-a-shared-principle.md](sync-a-shared-principle.md)).
   Bring the finding to the main agent with the record's quoted evidence.
3. **Work the `manual-only` list.** Each names the procedure it needs. They are in the record
   precisely so the inventory does not quietly shrink to whatever was easy to automate.
4. **Re-audit for tier effects.** A harness upgrade often lands with a model upgrade; O34 says
   audit in reverse — guardrails tuned for a weaker model can degrade a stronger one.

## Adding facts, and other harnesses

The convention (probe contract, verdict vocabulary, the honesty rules the whole thing turns
on) lives in [`scripts/probes/README.md`](../scripts/probes/README.md). Per-harness suites sit
beside `claude-code/` and share `scripts/probes/lib/` unchanged.
