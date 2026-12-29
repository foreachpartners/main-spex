---
name: spex-assembly-line
description: Implement a plan or ad-hoc request, loop review and fix until clean or a 3-pass cap, then add tests. Use when the user wants a change or implement something while automatically reviewed, fixed in loop until it passes, and tested.
---

- **Orchestrator** — you, running this skill. Drives the loops below and never implements, reviews, or edits code itself.
- **Implement agent** — a subagent that runs `spex-implement` to produce the change.
- **Rule review agent** — a subagent that reviews the change's code via `spex-review-rule`.
- **Spec review agent** — a subagent that reviews the change via `spex-review-spec`.
- **Fix agent** — a subagent that runs `spex-fix` to resolve what a review agent found.
- **Test agent** — a subagent that runs `spex-test` to add tests for the change.

Every agent is a new subagent with its own context, so a reviewer judges the diff without the reasoning of the Implement or Fix agent that wrote it.

The Rule review agent also reports improvements, which are judgement calls, so you decide which count as findings: those with a clear gain from a local edit. Leave out matters of taste and anything that needs a major change or goes beyond the requested scope, which would stop the Fix agent.

One review/fix loop repeats until no review needs to run again or **3 passes** are reached. Each pass runs the review agents in parallel, since reviewing changes nothing, then runs the Fix agents one after the other, since each edits the same change.

After a pass's fixes, both reviews run again only if the fixes were substantial: many findings fixed, or any fix that changed more than a local detail — behavior, or what other code or the user relies on. Judge this from the findings and the Fix agents' reports of what they changed; when unsure, run the reviews again. Rerunning the reviews costs full agent runs, and minor fixes are already verified by the Fix agent and rarely break anything a review checks, while substantial ones can — so skip the rerun only when the fixes were clearly minor.

The Fix agent follows `spex-fix`, which stops and asks instead of making a major change. If it stops, end the run and go to Report with its evidence and proposed solution called out, for the user to decide.

## Process

### 1. Implement

Spawn one **Implement agent** with the plan or request the user gave you, instructing it to run the `spex-implement` skill's process to completion. Wait for it to finish before moving on.

If the Implement agent reports a failure it couldn't resolve, stop here and report it — don't move on to Review on a broken implementation.

### 2. Review/fix loop, up to 3 passes

For pass 1 through 3:

1. **Review** — spawn both review agents at once and wait for both to finish:
   - one **Rule review agent**, instructing it to run the `spex-review-rule` skill's process against the uncommitted changes (starting point `HEAD`), change nothing, and report its findings and improvements back verbatim.
   - one **Spec review agent** with the plan or request the user gave you, instructing it to run the `spex-review-spec` skill's process for the spec(s) the change implements, change nothing, and report its findings back verbatim.
2. Pick the improvements worth fixing (see above). If there are none and neither review agent reported findings, stop this loop and move to Test.
3. Otherwise, for each review agent with something to fix, one at a time, Rules first: spawn one **Fix agent** with its findings and picked improvements verbatim, instructing it to run the `spex-fix` skill's process for them, and wait for it to finish before spawning the next.
4. If the fixes were minor (see above), stop this loop and move to Test. If this was pass 3, stop this loop, note the findings of this pass as residual, and move to Test anyway. Otherwise continue to the next pass.

### 3. Test

Spawn one **Test agent** with the plan or request the user gave you, instructing it to run the `spex-test` skill's process to completion against the reviewed change. Wait for it to finish before moving on.

Testing runs last, against the change after the review/fix loop settles, so tests target the final shape of the code rather than a version a Fix agent then rewrites.

If the Test agent reports a failure it couldn't resolve, stop here and go to Report with it called out.

## Report

Report the outcome, not the steps:

- Whether the job is done, or what remains open: residual findings, a stop by a Fix agent, or an unresolved Test failure.
- Anything changed outside the requested scope.
- Improvements left unfixed that are worth the user's decision.

---

# Project

Everything above `Project` is overridden on `spex update`, any project specific data should be added here
