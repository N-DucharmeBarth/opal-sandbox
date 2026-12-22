Report test-suite time per file on pull requests, warn on large increases, and set a test-time budget

Part of milestone "Configuration contract and stage 1a".

## Problem

Nothing in CI tracks how long the test suite takes. PR 324 (#321) made each `R CMD check` job about 15 minutes longer:

| Job | dev | PR 324 |
| --- | --- | --- |
| release | 10 min | 25 min |
| oldrel | 15 min | 30 min |
| coverage | 17 min | 24 min |

This was noticed only by looking at the PR's checks.

The cause was a heavier bundled fixture plus a new test file that rebuilt it many times:
* 730 s in `test-opal-baseline.R`;
* each build of the bigeye model takes 15-25 s, against about 3 s before.

`timing-ab` did not flag it: it times the engine's `fn`/`gr` smoke cases, not tests. #319 benchmarks the R-side pipeline functions, which measures package speed, not suite time.

Wall time on hosted runners is noisy: the same release check took 10 and 17.6 min on runs with no relevant change, and the runner CPU varies. A hard gate would either fail at random or be too loose to help. Per-file times say where to look; a suite total does not.

## Proposed

1. **Record per-file test durations on every PR.**
   * Do it in the `R CMD check` release job, or a cheap dedicated step: testthat's timing, e.g. `ListReporter` results or `system.time()` per `test_file()`.
   * Write a table to the job summary (`$GITHUB_STEP_SUMMARY`): the 15 slowest files and the per-file change against dev.
   * Upload the timings as an artifact.
2. **Baseline:** the per-file timings of the latest dev push run (artifact), or a committed `tests/testthat/_test-times.csv` refreshed with the benchmark baselines.
3. **Soft check.** A warning annotation, never a failure, when:
   * the suite total grows by more than about 25% against dev, or
   * a new or changed test file takes more than about 60 s.
   The PR text then carries a one-line `Test-time rationale:`, like `Performance rationale:` for timing.
4. **Test-time budget** in the contributor notes:
   * about 15 min for the release `R CMD check` job;
   * heavy end-to-end tests go behind `OPAL_EXTENDED_TESTS` (added in #321), which only the test-coverage job sets, so every PR still runs them once;
   * prefer cached runtimes, direct tests of decision helpers, and the smaller bundled models (opakapaka, io_yft) where a test is not about a large fixture's structure.

## Acceptance

* Every PR's check run shows the per-file timing table in its summary, with the change against dev.
* A throwaway branch that adds a 90-second test file gets the warning and still passes.
* The budget and the `OPAL_EXTENDED_TESTS` convention are documented for contributors.
