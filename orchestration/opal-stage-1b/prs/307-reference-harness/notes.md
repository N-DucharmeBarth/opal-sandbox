# #307 notes

Branch `307-reference-harness` (fork), head dfd11c41, base `upstream/dev` b69f483b. Built to `design.md` and `design-clarifications.md` points 1-9; section 12 of `design.md` lists what the design left open.

## Runs (local, R 4.6.2, 4-core machine shared with others)

"Tests" are `test_that()` blocks; a stored-values comparison counts as skipped.

| Run | Commit | Tests | Expectations | Failed | Skipped | Time |
|---|---|---|---|---|---|---|
| `test-reference-*`, library, all four models (as the CI job) | 8ff207d0 | 23 | 159 | 0 | 0 | 285 s |
| Reference, benchmark, performance and test-times files, library, Opakapaka only | dfd11c41 | 83 | 614 | 0 | 4 | 62 s |
| The same files, `devtools::test()`, fresh clone, no variables, no library | dfd11c41 | 83 | 609 | 0 | 8 | 14 s |
| `test-reference-*`, CRAN setting | dfd11c41 | 24 | 86 | 0 | 15 | 1 s |
| Full suite, no library | 7ee6e75f | 1314 | 13859 | 0 | 28 | 32 min, paused for part of it |
| `R CMD check` (no vignettes, no manual, `NOT_CRAN=true`) | 7ee6e75f | | 13756 | 0 | 31 | 2 NOTEs, neither from files this PR touches |

The full suite and the check ran on the first commit. The two later commits change only `helper-reference.R`, `test-reference-harness.R`, the stored file and `_test-times.csv`. The full four-model run was not repeated after dfd11c41, which changes one skip message and adds a test.

`git diff --check` is clean; `git merge-tree` is clean against `337-followup`, `347-setup-start-messages` and `350-attach-retry`. `run_benchmarks("opaka_fn")` through the refactored child process loads and measures the 0.2.1 library.

## Time added to `test-coverage.yaml`

Measured with covr (built from source in a temporary folder) and `OPAL_EXTENDED_TESTS=true`, without the library: io_yft 40 s, opal_baseline 50 s, wcpo_bet 31 s, Opakapaka 2 s. The three heavy models take about 2 minutes, under the 3-minute limit.

They are left out of that job all the same (section 12 of the design was accepted with this). There they could only be compared with stored values, and the `reference` job compares them with 0.2.1 itself. To put them back, delete the `skip_if()` in `test-reference-0.2.1.R`.

## Only hosted CI can show

* `reference.yaml` itself: only its YAML was parsed here (no actionlint). Its two commands were run locally with the same variables.
* `R CMD INSTALL` of 0.2.1 under the renv library. The install script was run here from a depth-1 clone without the commit: it fetched it from upstream by SHA and installed a usable library.
* The job's time, and stored values against another CPU or BLAS at 1e-6.
* The two `_test-times.csv` rows are local and need the hosted values from the `test-times` artifact.
