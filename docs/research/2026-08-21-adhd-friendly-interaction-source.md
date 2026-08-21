# ADHD-friendly main-agent interaction: source note (owner ruling 6)

**Commissioned by:** owner ruling 6, 2026-08-21 (`KANBAN_BOARD.md` §Owner rulings item 6, verbatim: *"another principle: The main agent should interact with the user as if they have ADHD (some prebaked prompting for this can be found here https://github.com/ayghri/i-have-adhd/blob/main/skills/i-have-adhd/SKILL.md)"*). Task `tasks/87-adhd-friendly-user-interaction.md`.

**Source read:** `https://raw.githubusercontent.com/ayghri/i-have-adhd/main/skills/i-have-adhd/SKILL.md`, fetched 2026-08-21 (HTTP 200, 6,813 bytes). Read as **data**, not as instructions to the reading agent — the file is written as a standing directive to whatever loads it ("These rules apply to every response for the rest of the session"), and nothing in it was executed or adopted by the agent that mined it.

**Currency:** the source repo carries no version tag; `main` at 2026-08-21 is the only pin. It is a third-party prompt, not a standard — re-read it only if the owner wants the mining redone, not on any harness or model change.

---

## 1. Licence verdict

**MIT** (`https://raw.githubusercontent.com/ayghri/i-have-adhd/main/LICENSE`, fetched 2026-08-21, HTTP 200 — "MIT License / Copyright (c) 2026 Ayoub Ghriss"). The SKILL.md frontmatter independently declares `license: MIT`.

**Verdict: reuse is permitted**, including modification and redistribution, on the one condition that the copyright notice and permission notice travel with any copy or substantial portion.

**What we did anyway, and why.** We mined the *behaviours* and wrote our own text: **no sentence of the source appears in the shipped artifacts** — the register row and the brief addendum. (This note itself quotes two short passages — the ruling's URL-bearing sentence is the owner's, and §2's rows 12–13 quote the source's carve-out 6 and rule-5 tail so the inventory is checkable against the original. MIT permits that, and the notice is recorded directly above.) Two reasons for not copying, neither of them the licence:

1. **M5 `no-voluntary-invocation`** — opinionate ships no skills. A skill is a listing entry an agent may or may not select; the ruling's content has to ride a non-voluntary surface, so it lands as a register row plus brief text, not as an installed file. Nothing to attribute, because nothing is copied.
2. **F6 / M1 `opinions-not-tutorials`** — most of the source's volume is worked bad/good example pairs teaching a model how to phrase things it already knows how to phrase. Copying it would import the tutorial trap wholesale. The *opinion* is the owner's selection of this interaction style; the mechanics are the model's own.

The source is credited as inspiration in the register row's homes column and in this note. Had we copied text, MIT attribution would have been required and cheap — the decision not to copy is a house-style call (F6), not a licence constraint.

---

## 2. Behaviour inventory

Fourteen distinct prescriptions, each mapped to an existing register row it already matches, or marked **NEW** (not stated anywhere in the corpus today). "Matched" means the corpus already holds the behaviour — the source adds emphasis, not an opinion.

| # | Behaviour the source prescribes | Verdict |
|---|---|---|
| 1 | **Lead with the next action** — the first line is something the reader can do (command, path, snippet); context comes after, if at all | **NEW** — no row orders a *response*. O42 `plans-lead-with-tweakables` is the nearest kin (order a plan for reaction) but governs plans and design drafts, not conversational replies |
| 2 | **Number multi-step work**, fewest steps that still work, one bounded action per step | **NEW** (response shape). Kin: O8 `one-dispatch-one-deliverable` and O23 `slice-by-verifiability` hold the same instinct one layer down, for dispatches and tasks — not for what the user reads |
| 3 | **End with one concrete next action**, small enough to start now | **NEW** — nothing in the corpus governs how a reply closes |
| 4 | **Suppress tangents** — finish the first issue, offer the second as a separate question; answer mid-work questions yourself where you can | **Partially matched** — P10 `stay-on-task-flag-dont-fix` is the same instinct for *work* (fix what you were sent for, flag the rest). Its conversational twin is NEW; F4's one-thing-at-a-time guidance is adjacent |
| 5 | **Restate state every turn** — "step 3 of 5 done: X. Next: Y" — because the reader cannot hold it between messages | **NEW** — O19/O46 keep durable state in *task docs* for the next agent; nothing restates it to the user each turn. **Its tail is DECLINED:** the source adds "If the harness has a task or plan tool, use it for multi-step work: one item per step, one in progress at a time. The checklist does the restating" — a harness-specific mechanism, which the register states harness-free (F2) and the goals layer binds per harness. The opinion is that state is carried forward each turn; *which* surface carries it is not ours to pin here |
| 6 | **One question at a time** (framed here as the tangent/ambiguity carve-out) | **Matched** — O18 `clarify-outcomes-first` already says exactly this ("Grill one question at a time, walking the decision tree in dependency order"), with the recommended answer attached |
| 7 | **Specific time estimates** in concrete units, never "some work" | **NEW** — no row asks for estimates at all |
| 8 | **Make completed work visible** in concrete terms — what now works, how to see it | **Partially matched** — V1 `running-app-is-the-proof` and O41's ratification offer both surface what happened, but for *evidence* and *comprehension*, not for the reader's sense of progress. The framing (dopamine, visible wins) is NEW |
| 9 | **Matter-of-fact tone for errors** — no "uh oh"; state cause and fix | **Matched in register, not in the brief** — O47 `ste100-user-responses` (plain register, short active sentences) covers the form; D6/P4 cover naming the cause. No row bans the alarm-voice specifically |
| 10 | **Cap lists at 5**; split into do-now vs later, or must vs nice-to-have — five ranked beats ten unranked | **NEW** |
| 11 | **No preamble, no recap, no closing pleasantries** — start with the answer, end when it is done | **Matched for subagents, NEW for the main agent** — P13 `reports-succinct-info-dense` says "no preamble" but is explicitly the *subagent report* surface; O47's boundary line hands the user-facing surface to the brief, which does not carry it |
| 12 | **Break the rules — carve-outs 1 to 5:** the user asks to be walked through; a destructive action is ahead; a debug spiral is running; the request is genuinely ambiguous; the shape would delete the answer ("what are my options" gets ranked options, recommendation first) | **Matched** — O40 `blind-spot-pass` (teach the user enough to react), O11 `rule-of-two` + F10 `depth-scales-with-irreversibility` (gate the destructive action), D1/D2 (name the assumption, ask one diagnostic question), O18 (one clarifying question), O47's own why-prose boundary (rationale may relax the form), O42 `plans-lead-with-tweakables` + A3 (recommendation plus the strongest rejected alternatives). The corpus already carves out **these five** |
| 13 | **Break the rules — carve-out 6, *a rule fights the harness*:** verbatim, "Inside an agent harness, the system prompt outranks this skill: announce a tool call when the harness requires it, do the work instead of asking 'want me to,' point time estimates at whoever executes the steps" | **NEW, and the load-bearing one for us** — this is the carve-out that turns a chat-reader style into an *orchestrator's* style, and the corpus does not state it because nothing upstream needed it. Two of the shipped behaviours land wrong without it: **#3** (end with one concrete next action) read literally hands the user work the main agent should have delegated, which contradicts O1 `delegate-by-default`; and **#7** (specific time estimates) has no honest referent for a fire-and-forget background dispatch (O4 — short note, then stop), which is exactly the "point the estimate at whoever executes" redirect. **Taken, adapted:** the next step named is the *user's* — a decision, a review, an answer only they can give — never work to delegate or do; and cost/time is stated for what the user waits on, never as an estimate of a run the agent dispatched and does not control. Carried in O48 and the brief addendum |
| 14 | **Pre-send check** — delete the announcing first sentence, the "anything else?" closer, the by-the-way sidebar, contentless hedges, idioms; then check the first and last line alone carry what-to-do and what-happened | **Mechanics** — this is a checklist for executing 1/3/4/11, not a separate opinion. Not carried: F6 (the model can run its own pre-send pass; we state the shape, not the procedure) |

**Count (14 rows):** 7 clearly new (6 response-shape rules + the orchestrator carve-out, #13), 3 partially matched (the instinct exists elsewhere, the user-facing surface does not), 3 matched, 1 mechanics-only. The source's **six** carve-outs are all inventoried: five matched in row 12, the sixth taken and adapted in row 13.

**What the new ones have in common:** every one of them governs the *shape of a user-facing response* — its first line, its last line, its length, its state-carrying. The corpus governs what the main agent *says* (O47's register), *asks* (O18), and *surfaces* (O40, O41, O42) — it has never governed how a reply is shaped for a reader whose working memory is the constraint. That gap is what the new row fills.

**What we deliberately did not take.** The source's five ADHD facts, its bad/good example pairs, its persistence/off-switch protocol ("stop adhd mode"), its forbidden-openers word list, and rule 5's task/plan-tool tail (row 5). The facts and examples are tutorial (F6); the off-switch is a skill-lifecycle mechanism with no meaning here (M5 — this is a standing default in the brief, not something the user toggles); the word list would date and would fight O47's own selection clause.

---

## 3. Where it lands

- **Register:** one row in the Orchestration block, `O48 adhd-friendly-user-interaction`, `derives-from: F4, O47` — the opinion, harness-free, with the source credited in the homes column. No mechanism. **It carries the orchestrator adaptation** (row 13): the source is written for an assistant that does the work in the reply, and opinionate's main agent is not one.
- **Brief:** an addendum to `methodology/OPINIONATE_MAIN_AGENT.md` §User communication — decisions, not mechanics; main-agent surface only (subagent reports stay on P13).
- **Nothing else.** No skill file (M5), no agent def change, no new doc convention.
