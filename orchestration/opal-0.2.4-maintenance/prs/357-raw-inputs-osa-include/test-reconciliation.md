# Test reconciliation: #349 (PR B)

* Code tested: `357-raw-inputs-osa-include` at a2658c7f.
* Spec tests: `tmp-349-spec-tests` c3ef62d6 (10 tests), written on b69f483b without the code.
* For the PR: `tmp-349-reconcile` da6593f0, one commit on a2658c7f, adding `test-spec-349-osa-include.R` (8 tests).
* #357 has no spec tests.

## Runs

* At a2658c7f: all 10 spec tests and all of `test-osa-residuals.R` (the worker's two tests included) pass.
* At b69f483b: 8 of the 10 spec tests fail. The two "SDNR summary does not change" tests pass there, as they should.
* The kept file passes at da6593f0. The full suite and `R CMD check` were not run again here.

## Every test of both sets

| Set | Test | Class | In PR |
| --- | --- | --- | --- |
| spec | constrained final bin, every family | new, passing (adds Dirichlet to the worker's families) | yes |
| spec | bins with exhausted counts | duplicate of worker 1 (worker's is stronger) | no |
| spec | rows excluded as a whole keep their reason (lambda 0, removed fishery) | new, passing | yes |
| spec | zero-sample row after `opal_update()` | new, passing | yes |
| spec | random-effect OSA, real `oneStepPredict()` | new, passing (worker 1 mocks the latent path) | yes |
| spec | numerical failure | duplicate of worker 2 (worker's is stronger) | no |
| spec | bundled opakapaka fit | new, passing | yes |
| spec | SDNR summary of the opakapaka fit unchanged | new, passing (regression guard) | yes |
| spec | SDNR summary of every family unchanged | new, passing (regression guard) | yes |
| spec | bundled io_yft fit | new, passing (about 35 s) | yes |
| worker 1 | included row has a finite residual, any other a reason | duplicate of the spec exhausted-counts test; keep this one | already there |
| worker 2 | numerical failure is not an included row | duplicate of the spec numerical-failure test; keep this one | already there |

## Counts

* Duplicate pairs: 2.
* New and passing: 8.
* Failing: 0.
* Disagreements: 0.
* Worker tests without a spec counterpart: 0.

## For the orchestrator

* The new spec file takes about a minute locally, mostly the io_yft fit and the random-effect test. `_test-times.csv` needs a row for it from the PR's `test-times` artifact.
