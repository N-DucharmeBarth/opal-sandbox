# #307 notes

Branch `307-reference-harness` (fork) at 5662d2c5, with the review fixes on `tmp-307-review-fixes` at 089b6096; base `upstream/dev` b69f483b. Built to `design.md` and `design-clarifications.md` points 1-9, and the points of `test-reconciliation.md`; section 12 of `design.md` lists what the design left open.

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

## Round 4, after the Gemini review

Head 13aaad5e, one commit on 0d096b8b; findings and evidence in `gemini-triage.md`. All runs are on that head, on Linux, with one BLAS thread.

| Run | Tests | Expectations | Failed | Skipped | Time |
|---|---|---|---|---|---|
| The job's command from `reference.yaml`, library, all four models | 44 | 320 | 0 | 0 | 315 s, exit 0 |
| The same on a merge with `upstream/dev` (0163d856), no conflicts | 44 | 320 | 0 | 0 | 327 s, exit 0 |
| `test-reference-*`, no library | 44 | 311 | 0 | 9 | 33 s |
| `test-reference-*`, CRAN setting | 44 | 204 | 0 | 25 | 2 s |
| Full spec file of e28edeb, library, all models | 75 | 768 | 0 | 0 | 340 s |
| Full suite, no library | 1336 | 14031 | 0 | 30 | 24 min |
| `R CMD check` (no vignettes, no manual, `NOT_CRAN=true`) | | 13926 | 0 | 33 | 2 NOTEs, the same as before |

The two `_test-times.csv` rows are unchanged: `test-reference-harness.R` took 20 to 22 s, the row says 20.73. No run on Windows has been made since the fixes.

## Round 3, after the review

Head 089b6096, three commits on 5662d2c5: the fixes, the random-effects specification test (unchanged, with its two helpers), and a check against skips outside `test_that()`. All runs are on that head, with one BLAS thread.

| Run | Tests | Expectations | Failed | Skipped | Time |
|---|---|---|---|---|---|
| The job's command from `reference.yaml`, library, all four models | 39 | 286 | 0 | 0 | 300 s, exit 0 |
| The same without `OPAL_EXTENDED_TESTS` | 39 | 280 | 0 | 3 | exit 1, names the three models |
| Full spec file of e28edeb, library, all models | 75 | 768 | 0 | 0 | 324 s |
| Full suite, no library | 1331 | 13997 | 0 | 30 | 23 min |
| `R CMD check` (no vignettes, no manual, `NOT_CRAN=true`) | | 13892 | 0 | 33 | 2 NOTEs, the same as before |

**The job's snippet** was tried on a small package. It exits 1 for a skip, a skip after passing expectations, an empty test, an error in a test, an error or a syntax error in a file, and a failure. It exits 0 for a `skip()` outside `test_that()`, which testthat's results leave out; a harness test now forbids that in `test-reference-*.R` files.

**Time:** with the random-effects test, `test-reference-harness.R` took 21 s without the library, against 9 s before it was added.

**The install script** was run on a folder that holds only the right `opal/DESCRIPTION`: it stops and says which folder to delete.

## Round 2, after the spec tests

Head 5662d2c5: argument checks, the caller's threads in the reference child, and the five spec tests of 215d994 cherry-picked unchanged as their own commit.

"Helper files" are the reference, benchmark, performance and test-times test files. Their four runs were made just before the commit; only `_test-times.csv` changed after them. The other runs are on the head itself.

| Run | Thread variables | Tests | Expectations | Failed | Skipped | Time |
|---|---|---|---|---|---|---|
| Helper files, no library | 1 | 90 | 685 | 0 | 9 | 22 s |
| Helper files, library, Opakapaka only | 1 | 90 | 690 | 0 | 4 | 61 s |
| Helper files, no library | unset | 90 | 685 | 0 | 9 | 21 s |
| Helper files, library, Opakapaka only | unset | 90 | 690 | 0 | 4 | 60 s |
| `test-reference-*`, library, all four models | unset | 31 | 240 | 0 | 0 | 295 s |
| `test-reference-*`, CRAN setting | unset | 31 | 151 | 0 | 18 | 1 s |
| Full spec file of e28edeb, unchanged, library, all models | 1 | 75 | 768 | 0 | 0 | 328 s |

The full suite and `R CMD check` were repeated in round 3.

**Threads, 20 runs.** Opakapaka with `rdev_y` random, thread variables unset, 4 cores: the whole record was identical to 0.2.1 in 20 of 20 runs when the child took the caller's settings. With the old one-thread child, the first three of those runs each differed in the gradient (40 of 52 and 38 values, max abs 3.7e-13). So the child takes the caller's settings, and no extra line in the failure text was needed.

## Time added to `test-coverage.yaml`

Measured with covr (built from source in a temporary folder) and `OPAL_EXTENDED_TESTS=true`, without the library: io_yft 40 s, opal_baseline 50 s, wcpo_bet 31 s, Opakapaka 2 s. The three heavy models take about 2 minutes, under the 3-minute limit.

They are left out of that job all the same (section 12 of the design was accepted with this). There they could only be compared with stored values, and the `reference` job compares them with 0.2.1 itself. To put them back, delete the `skip_if()` in `test-reference-0.2.1.R`.

## Only hosted CI can show

* `reference.yaml` itself: only its YAML was parsed here (no actionlint). Its two commands were run locally with the same variables.
* `R CMD INSTALL` of 0.2.1 under the renv library. The install script was run here from a depth-1 clone without the commit: it fetched it from upstream by SHA and installed a usable library.
* The job's time, and stored values against another CPU or BLAS at 1e-6.
* The two `_test-times.csv` rows are local and need the hosted values from the `test-times` artifact.
