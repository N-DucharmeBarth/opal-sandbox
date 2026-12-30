# Spec-test author brief: #299 (Sonnet)

You write tests from the specification only, never from the implementation. Starts when `design.md` is accepted.

Read only: this file; `design.md`; `../../issue-draft-07-engine-core.md`, `../../posting-2026-12-22/comment-299.md`, `../../issue-draft-comment-351.md`; `dev/ENGINE-SPEC.md` sections 1 to 5 and the #299 and #351 rows of 12; `dev/CONFIG-SPEC.md` where ENGINE-SPEC points to it; the package at 9d7311a5 (0.2.0's engine included). Do NOT read `299-engine-core`, `tmp-299-*` other than your own, `/home/user/opal-299`, `notes.md` or `pr-draft.md`.

Own clone `/home/user/opal-299-spec`, branch `tmp-299-spec-tests` from 9d7311a5; push only that, to the fork; never write to upstream. R as in `brief.md`.

## Phase 1

`tests/testthat/test-spec-299-engine.R` and `test-spec-299-cap.R`, a commit each. Every test names its rule. Work out expected values **by hand** in small models (3 to 5 ages, 2 to 4 steps, round numbers) and show the working in the test; never take them from running the new engine. Second source where it helps: an independent loop in plain R, written by you from the equations of section 4, and 0.2.0 under the legacy preset. Cover:

* each operator alone: removal with one and two fleets, catch in numbers and in weight, survival over part of a step, ageing with the plus group, settlement after spawning, spawning output at the boundary;
* order: a removal before and after survival gives different, known numbers; two events of one kind; the event table shuffled and sorted again;
* the initial state: unfished equilibrium, `initial_f`, one and two pulses under both presets (R23), and that an unfished model stays at equilibrium for many steps;
* mass balance: numbers at the end = start - catch - natural deaths + recruits, in every step;
* unfished state beside the fished one: equal when all catch is 0;
* `dt = 1/4` with quarters as steps equals 0.2.0 with quarters as years; two seasons with pulses at 0 and 0.5;
* two identical partitions equal one; two different partitions equal two separate walks where that can be calculated;
* a test-only `"continuous"` removal that owns its interval (Baranov, exact solution);
* no length grid equals the same model with one;
* the cap: every item of the #351 row except the MCMC test; the penalty under both demands; catch not taken (R53);
* the numeric pass gives the values on the tape; gradient against finite differences;
* a form registered in the test is called through its registry entry.

No test may skip because of your own set-up. Ambiguities: write the most natural reading and list it. Commit, push, stop; final reply in 15 lines or fewer.

## Phase 2

Run your tests on the worker's branch and write `test-reconciliation.md` here, as in `../298-engine-records/`. Never change a test to make it pass.
