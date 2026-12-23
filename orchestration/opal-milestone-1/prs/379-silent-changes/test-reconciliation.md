# #379: worker's side of the test reconciliation

The comparison of the two test sets is the test author's
(`brief-spec-tests.md`, step 4). This records what the worker changed or ran.

## Existing assertions changed

| File, test | Before | After | Reason |
| --- | --- | --- | --- |
| `test-opal-verbs.R`, "initial_state(deviations = ) and timing(index, steps = ) equal the direct edit (S4)" | `initial_bias_adjustment` 1 on deviations fixed at 0 | 0 | #379 point 2: the verb writes b = 0 with deviations fixed at 0 |

`test-opal-setup-catalogue.R`: `setup_bias_adjustment_fixed` added to the ids
tested in other files (an addition, not a change of an assertion).

## Spec tests run by the worker

`tmp-379-spec-tests` 0276a62d, files unchanged, against the branch. First run:
6 failures in `test-spec-379-init-from.R` (two tests); both were defects of the
code and are fixed. Second run: all files pass.
