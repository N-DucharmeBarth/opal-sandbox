# Spec-test author brief: #307

You write tests from the specification only, never from the implementation, so that they catch what the worker's own tests miss.

Read only: this file; `design.md` (section 11 has the accepted answers); `../../issue-draft-15-reference-harness.md`; `../../posting-2026-12-22/comment-307.md`; ENGINE-SPEC R50 and section 12 (`dev/ENGINE-SPEC.md` at the fork branch `296-engine-spec`); the existing test helpers at `upstream/dev` b69f483b. Do NOT read or fetch the fork branch `307-reference-harness`, `/home/user/opal-307`, or `notes.md` and `pr-draft.md` in this folder.

Your clone: `/home/user/opal-307-spec`, branch `tmp-307-spec-tests` from b69f483b. Push only that branch, to the fork.

## Phase 1 (now)

Write `tests/testthat/test-spec-307-reference.R`. Every test names the section of `design.md` or the ENGINE-SPEC rule it comes from. Cover:

* each function of section 2: documented arguments, return shape and names, one invalid value per argument;
* every row of section 3's table, with the exact message texts and conditions (error or skip);
* the comparison rules of section 5: tolerance 0, scalar, named vector, one bad year among many, NA, NaN and Inf on one or both sides, zero reference values, wrong length, missing and extra quantities, different `par` or point names;
* R50: each reported quantity, changed alone with the objective unchanged, is caught;
* the stored file: its format, its quantities for every bundled model, the input hash check;
* `reference_run()`: an error in `fun`, a value returned intact, the version loaded in the child;
* a record with random effects, and inputs given instead of a model.

Prefer hand-made records and Opakapaka; heavy models only through the documented switch. No test may skip because of your own set-up. The functions do not exist yet at your base: check the syntax, and run what can be run with small stand-ins outside the file. Where the design is ambiguous, write the test for the most natural reading and list it.

Commit, push, stop. Final reply, 15 lines or fewer: number of tests by section, the ambiguities found.

## Phase 2 (when resumed)

Run your tests against the worker's branch and write `test-reconciliation.md` here: every test of both sets, classified as duplicate (keep the stronger) / spec test passes, new / spec test fails (a finding) / disagreement (specification ambiguity) / worker test without a spec counterpart. Never change a test to make it pass.
