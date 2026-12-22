# Test reconciliation: #356 and #358 (PR A)

* Code tested: `356-recruitment-deviations` at 4fd4e8c5.
* Spec tests: `tmp-356-spec-tests` 73dcbf69 (25 tests), written without the code, with the two later rulings.
* For the PR: `tmp-356-reconcile`, 4fd4e8c5 plus one commit per issue (11 tests).

## Runs

* At 4fd4e8c5: all 25 spec tests pass, the map-fixed one included. The worker's `test-simulate-random-effects.R` and `test-initial-devs.R` pass.
* Kept files at the new head: #356 about 42 s wall, #358 about 21 s (load included). Before trimming: 3.4 min and 2.1 min.
* Kept tests on b69f483b: #356, 3 of 5 fail (simulation errors); the 2 regression guards pass. #358, 1 of 6 fails (no message); the other 5 guard the unchanged default.
* The full suite and `R CMD check` were not run again here.

## #356: every test of both sets

| Set | Test | Class | In PR |
| --- | --- | --- | --- |
| spec | opakapaka random `rdev_y` simulates | duplicate of worker A | no |
| spec | dynamics and observations follow `rdev_y` | duplicate of worker A | no |
| spec | random `init_rdev_a` | duplicate of worker B | no |
| spec | `rdev_y` and `init_rdev_a` together | duplicate of worker B | no |
| spec | supplied map and parameters | duplicate of worker C | no |
| spec | map-fixed `rdev_y` keep their values | duplicate of worker C | no |
| spec | random effects set by `opal_update()` | new, passing (now on the small model) | yes |
| spec | fitted object, with and without `par` | new, passing | yes |
| spec | bundled io_yft | new, passing (about 32 s, 2 GB) | yes |
| spec | random-effect objective and gradient unchanged | new, passing (now on the small model) | yes |
| spec | fixed-effect objective, gradient, simulation unchanged | new, passing (simulation only) | yes |
| worker A | random `rdev_y`, observations use the draws | duplicate, stronger | already there |
| worker B | random `init_rdev_a`, alone and with `rdev_y` | duplicate, stronger | already there |
| worker C | map-fixed deviations kept, objective as built directly | duplicate, stronger | already there |

## #358: every test of both sets

| Set | Test | Class | In PR |
| --- | --- | --- | --- |
| spec | `get_initial_numbers()` absent means 0 | new, passing | yes |
| spec | partly or wholly fixed map takes zeros | new, passing | yes |
| spec | `opal_model()` direct, simulation included | new, passing | yes |
| spec | random `init_rdev_a` objective takes zeros | new, passing | yes |
| spec | removed with `opal_update()` | new, passing | yes |
| spec | message for random initial deviations | new, passing | yes |
| spec | model takes absent as supplied zeros (opakapaka) | duplicate of worker D | no |
| spec | message for fixed-effect fits, `passes` unchanged | duplicate of worker D | no |
| spec | silent cases | duplicate of worker D | no |
| spec | supplied vector used as given | dropped guard (repeats "Initial Age Deviations ...") | no |
| spec | vector without initial deviations has no effect | dropped guard (unchanged code) | no |
| spec | absent `bias_adj_y` means 1 | dropped guard (unchanged code) | no |
| spec | io_yft objective does not move | dropped guard (stored io_yft fit rebuild catches it) | no |
| spec | stored bundled fits report | dropped guard (`test-golden-opaka.R`, `test-atomic-matmul.R`) | no |
| worker D | `opal_check()` says when the vector is absent | duplicate, stronger | already there |

## Counts

| | #356 | #358 |
| --- | --- | --- |
| Duplicate spec tests (dropped) | 6 | 3 |
| New and passing (kept) | 5 | 6 |
| Dropped regression guards | 0 (parts, below) | 5 |
| Failing | 0 | 0 |
| Disagreements | 0 | 0 |
| Worker tests without a spec counterpart | 0 | 0 |

## Dropped parts of kept #356 tests

* Fixed-effect opakapaka objective and gradient reference: repeats the golden tests.
* Random-effect opakapaka references (`rdev_y`, `init_rdev_a`, partly mapped): replaced by one small-model reference, for run time.

## For the orchestrator

* The worker's `test-simulate-random-effects.R` peaks at 5.1 GB (opakapaka, several random-effect runtimes in one process). It was killed once here while other R jobs ran, and passed on a later run. Worth checking against the CI runners' memory.
* The worker's #358 test matches message wording (two fragments).
* `_test-times.csv` needs rows for the two new spec files from the PR's `test-times` artifact.
