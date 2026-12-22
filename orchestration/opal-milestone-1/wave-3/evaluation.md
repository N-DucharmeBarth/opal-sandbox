# Wave 3: how it went, and proposed changes to the workflow (2026-12-22)

Figures and sources: `figures.md`. Costs are the tool's list-price estimates in US dollars, for sessions since 17 December; the orchestrator and the CI reader are counted over their whole life.

## What the figures say

* **Merged**: PRs 343 to 346, 353 to 355 and 367, by 22 December (target: 24 December).
* **Gemini finds what the Claude reviews miss.** It reported blocking problems in 9 of 11 PRs that had already passed a Claude review.
* **The second Claude review earns little.** Seven sessions, about $68, one blocking finding.
* **Orchestration is the largest cost**, not the code: the top-level orchestrator about $553 and three sub-orchestrators about $383, against $149 for all workers and $100 for the pre-PR reviewers.
* **CI found what local runs could**: the memory limit on two PRs (344, 354), after the reviews.
* **The separate test author** found 2 real bugs in #359 and none in #307, #349, #356 and #338.
* **Conflicts between parallel PRs**: six rebases. Four were in code (two of them small), one of these also in CONFIG-SPEC; one was only in a CONFIG-SPEC table row; one only in a help text. An earlier version of this file said that most were in one CONFIG-SPEC table, which was wrong.

## Changes put to the user, and the answers (2026-12-22)

1. **Gemini straight after the first Claude review; no second Claude review** for code PRs. ADOPTED, with a fallback: a second Claude review when the user cannot run Gemini within a day or so. The first reviewer checks the fixes to both. Documentation-only and test-only PRs keep one Claude review.
2. **Memory check and extended tests before the review.** ADOPTED. The worker runs the memory cases when a change affects building or fitting a model, and the extended tests for what it touches, and puts the numbers in the notes.
3. **A fresh orchestrator per wave.** ADOPTED. First handover after 0.2.4 is released, before the stage 1a wave of 2 January. It includes how the user likes to work. The CI reader is replaced at the same time.
4. **Separate test authors only for statistical rules, new user-facing functions and engine code.** DECLINED: they stay on every code PR with a specification.
5. **One PR at a time edits a shared specification table.** WITHDRAWN: it rested on the wrong statement about conflicts, and CONFIG-SPEC rows belong in the PR that implements them.

## Already adopted in this wave

Costs stated before a decision is asked for; one decision at a time; credit for borrowed work; correctness before speed; every check on the final head read to the end.
