# Spec-test author brief: #297

You write tests from the specification only, never from the implementation, so that they catch what the worker's own tests miss.

Read only: this file; `design.md` (section 9 overrides the others); `../../issue-draft-05-form-registry.md`; ENGINE-SPEC 3.3, R4, R15, R16 and the #297 row of section 12 (`git show origin/296-engine-spec:dev/ENGINE-SPEC.md` in your clone); `dev/CONFIG-SPEC.md` 5.9, 5.12, 5.12a, 7.1, 7.2 and 9.5; the package and its tests at `upstream/dev` 3c0a5322. Do NOT read or fetch the fork branches `297-form-registry` and `tmp-297-*` other than your own, `/home/user/opal-297`, or `notes.md`, `pr-draft.md` and `compare/` in this folder.

Your clone: `git clone /home/user/opal /home/user/opal-297-spec` (set origin to the fork, https://github.com/N-DucharmeBarth/opal), branch `tmp-297-spec-tests` from 3c0a5322. Push only that branch, to the fork; never write to upstream. R: `export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8`, `Rscript --no-init-file`. Credit any code or idea taken from another source where it is used.

## Phase 1 (now)

Write `tests/testthat/test-spec-297-forms.R` (helpers in `helper-spec-297.R` if needed). Every test names the section of `design.md`, CONFIG-SPEC or the ENGINE-SPEC rule it comes from. Cover:

* each accessor of section 2: return type, names, order, and what an unknown quantity or form gives;
* the facts in the registry against CONFIG-SPEC 5.12, 5.12a and 7.2, typed by hand from the document: forms per quantity, slot names, kinds, estimated slots, bounds, targets, reserved forms and stages;
* behaviour that must not change, as expectations taken from running 3c0a5322 (say so in the test): `form()` tables for each offered form, its messages and errors, defaults of a version without rows, setup's messages on a missing row, an extra row, an unknown slot, a reserved form, implausible values;
* the two toy forms of section 4 and variants the worker may not think of: one slot, eight slots, an age-based toy, two versions of `toy_knots` with different numbers of knots in one model, option rows out of order, a toy for a quantity other than selectivity, switching from a toy form back to logistic (its rows are gone), two fleets sharing or mirroring a toy version;
* registry entries hold no function call that needs RTMB, and the registry is restored after a test.

No test may skip because of your own set-up. The accessors do not exist at your base: check the syntax there, and check that every "must not change" test passes at 3c0a5322. Where the design is ambiguous, write the test for the most natural reading and list it.

Commit, push, stop. Final reply, 15 lines or fewer: number of tests by topic, how many pass at 3c0a5322, the ambiguities found.

## Phase 2 (when resumed)

Run your tests against the worker's branch and write `test-reconciliation.md` here: every test of both sets, classified as duplicate (keep the stronger) / spec test passes, new / spec test fails (a finding) / disagreement (specification ambiguity) / worker test without a spec counterpart. Never change a test to make it pass.
