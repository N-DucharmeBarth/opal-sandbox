# Wave 3: how it went, and proposed changes to the workflow (2026-12-22)

Figures and sources: `figures.md`. Costs are the tool's list-price estimates in US dollars, for sessions since 17 December; the orchestrator and the CI reader are counted over their whole life.

## What the figures say

* **Merged**: PRs 343 to 346, 353 to 355 and 367, by 22 December (target: 24 December).
* **Gemini finds what the Claude reviews miss.** It reported blocking problems in 9 of 11 PRs that had already passed a Claude review.
* **The second Claude review earns little.** Seven sessions, about $68, one blocking finding.
* **Orchestration is the largest cost**, not the code: the top-level orchestrator about $553 and three sub-orchestrators about $383, against $149 for all workers and $100 for the pre-PR reviewers.
* **CI found what local runs could**: the memory limit on two PRs (344, 354), after the reviews.
* **The separate test author** found 2 real bugs in #359 and none in #307, #349, #356 and #338.
* **Conflicts between parallel PRs** cost four extra rounds; most were in one table of CONFIG-SPEC.

## Proposed changes (each needs the user's yes or no)

1. **Gemini straight after the pre-PR review; no second Claude review** for code PRs. Documentation and test-only PRs keep one Claude review.
2. **Memory, extended tests and timing before the review.** The worker runs the memory benchmark cases it can affect and the extended tests, and puts the numbers in the notes.
3. **A fresh orchestrator per wave.** The rule exists and was not followed: this session has run since 10 December. The next one starts from the files. The CI reader is also replaced each wave; the present one re-reads about 660,000 tokens of its own history for each check.
4. **Separate test authors only where rules can be tested**: new statistical rules, new user-facing functions, engine code. Not for small fixes.
5. **One PR at a time edits a shared specification table.** Other PRs put their rows in `pr-draft.md`, and the documentation PR at the end of the wave adds them.

## Already adopted in this wave

Costs stated before a decision is asked for; one decision at a time; credit for borrowed work; correctness before speed; every check on the final head read to the end.
