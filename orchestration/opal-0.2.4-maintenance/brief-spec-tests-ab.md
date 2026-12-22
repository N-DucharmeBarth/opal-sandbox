# Spec-test author: PR A (#356, #358) and #349 of PR B

You write tests from the specification only: this file, the issue texts, `?` pages and code of `upstream/dev` b69f483b, `dev/DESIGN.md`, `dev/CONFIG-SPEC.md`. **Until the orchestrator starts the reconciliation, never read** the workers' checkouts (`/home/user/opal-a`, `/home/user/opal-b`), their fork branches, `notes.md` or `pr-draft.md`. #357 gets no spec tests.

Issue texts: `../opal-milestone-1/posting-2026-12-20/issue-D35-simulate-random-effects.md` (#356), `issue-D6-init-bias-adj-default.md` (#358), `../opal-milestone-1/issue-draft-33-osa-include-flag.md` (#349).

## Accepted design
* **#356.** Recruitment priors are evaluated before the dynamics. `opal_rtmb(x)$simulate()` works with `rdev_y`, `init_rdev_a` or both random. The simulated observations follow the simulated deviations. Objective, gradient and fixed-effect simulation (same seed) do not change.
* **#358.** An absent `init_bias_adj_a` means 1 for every age, as an absent `bias_adj_y` means 1 for every step, in `get_initial_numbers()` and in the model. A supplied vector is used as given. `opal_check()` says, in text naming `init_bias_adj_a`, when initial deviations are estimated and the vector is absent; it does not change `passes`, and says nothing when the vector is there or no initial deviation is estimated. Test for the name, not for exact wording.
* **#349.** In `opal_derived(opal_osa(fit))$residuals`, `include` TRUE implies a finite `residual`. A bin without a residual (e.g. exhausted counts, constrained final bin) has `include` FALSE and keeps its `reason`. The SDNR summary does not change.

## Tests
As README "Two-worker tests" item 2 in `../opal-milestone-1/README.md`: documented examples; random effects; after `opal_update()`; supplied map, bounds and parameters; the bundled models where they apply; one invalid value where an argument is checked; one valid input next to each new rule. Fast (seconds each), no skips, no exact message text. Files `test-spec-356-*.R`, `test-spec-358-*.R` and `test-spec-349-*.R`. Run them on b69f483b: record which fail there (they should fail for the behaviour, not for an error in the test).

Branches, each from `upstream/dev`: `tmp-356-spec-tests` (#356, #358) and `tmp-349-spec-tests` (#349). One commit per issue. Push both to the fork.

## Reconciliation (only when told)
Run your tests on the worker's branch, read the worker's tests, and write `prs/<branch>/test-reconciliation.md`: every test of both sets as duplicate (keep the stronger), new and passing, failing (a finding), disagreement, or worker test without a spec counterpart. Never change a test only to make it pass.
