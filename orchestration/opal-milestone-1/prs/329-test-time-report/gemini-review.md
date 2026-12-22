# Gemini review of PR 333 (#329) at 763acb2, condensed (user-run, 2026-12-17), with orchestrator triage

Gemini ran the report tests, a full R CMD check with and without OPAL_TEST_TIMES_FILE (identical results, 0 E/W, 2 existing NOTEs), and mutation checks. Every finding was reproduced by Gemini.

## Blocking
* **B1. Baseline schema mismatch.** testthat.R writes 4 columns (file, seconds, test_seconds, expectations). The committed `_test-times.csv` has 3 (from before c8fdaaa) and lacks the row for `test-test-times-report.R`. Pasting a 4-column artifact row, as CONTRIBUTING says to, corrupts the read:
  * inside the first 5 lines, read.csv moves file names into row.names, so no file matches, base_total becomes 0 and every warning is silently off;
  * further down, fill = TRUE wraps the 4th field into a fake row.
  Fix: refresh `_test-times.csv` from a hosted release-leg run of the current reporter (4 columns, wall seconds, all 79 files). Harden `read_times()` with `row.names = NULL, fill = FALSE`, or an equivalent column check that errors or notes clearly. **Do it.**
* **B2. All 9 report tests skip** under devtools::test(), test_local() and a local R CMD check, because `source_report()` only reads OPAL_SOURCE_ROOT. Fix: fall back to `test_path("..", "..")`, as in test-opal-setup-catalogue.R, and skip only when `dev/` is absent. **Do it.**

## Should-fix
* **S3. Deleted, split or renamed files give false warnings.** base_total drops baseline files missing from current, so splitting a slow file, or a `git mv`, looks like growth; a rename also counts as "new". Fix: keep a missing baseline file in base_total when it no longer exists in tests/testthat (the PR removed it). Exclude it only when it still exists, which means a partial run. Rename mapping through `--name-status -M` is optional. **Do the existence rule; renames optional.**
* **S4. git diff path handling.** Non-ASCII names are quoted (core.quotepath). Files in subdirectories of tests/testthat (`_snaps/`, `_fixtures/`) flag the same-named top-level test file through basename(). Fix: `git -c core.quotepath=false diff`, normalise slashes, and keep only direct `tests/testthat/<file>` entries. **Do it.**
* **S5. A file run twice gives duplicate rows,** and the second run's wall time is lost. Fix: aggregate wall time by file in end_reporter, keeping first-seen order. **Do it (cheap).**
* **S6. Test gaps (mutation survivors).**
  * FILE_GROWTH_MIN_REL set to 0, FILE_GROWTH_MIN_S set to 0, and reverting `& !no_file` all still pass.
  * Add boundary cases for both branches of `pmax(15, 0.25*base)`: e.g. +23 s on 137 s must not warn, and 50 to 63 s, +13 s, must not warn.
  * The NA fixture should be `file = "", seconds = NA`.
  * Add a fast-runner case (f = 0.75) where raw growth is under 25% but normalised growth is over.
  * Add small tests of `read_times()` (including the real `_test-times.csv`), `main()` (GITHUB_STEP_SUMMARY, baseline env, changed list) and TimesReporter (wall time outside test_that).
  **Do it. Keep the file fast (seconds, not tens of seconds), and show each named mutation fails.**

## Nits
* **N7.** The table's "Change (s)" is raw while the warnings and CONTRIBUTING use speed-adjusted values, so a fast runner can show opposite signs. Fix: show the adjusted change, or label it "Raw change (s)" consistently. Also:
  * pluralise "A warning was raised";
  * drop "in this PR" and the Test-time rationale instruction on push and schedule runs (no diff).
  **Do it.**
* **N8.** `clean_times()` lets Inf and negative seconds through. If everything is cleaned away, the summary prints a 0-file table. Fix: check `is.finite` and `>= 0`, and handle an empty table after cleaning with the "No per-file test times were recorded." message. **Do it.**
* **N9.** Fix the stale column comment on line 4 of dev/test-times-report.R. A relative OPAL_TEST_TIMES_FILE lands inside tests/testthat; normalise it with normalizePath(mustWork = FALSE). **Do it.**

## Design questions
* **DQ1.** MultiReporter forces parallel_support TRUE. If parallel testthat is turned on, TimesReporter's scalar state is corrupted. Fix: set `mr$capabilities$parallel_support <- FALSE`, with a comment. **Do it (one line).**
* **DQ2.** The steps are gated on `r == 'release'` only. A future Windows or macOS release leg would give a duplicate artifact name and compare against an Ubuntu baseline. Fix: gate on the Ubuntu release leg as well, or put the OS in the artifact name. **Do it.**
* **DQ3.** The weekly scheduled dev run already uploads test-times, so baseline refreshes can come from it. Document that in CONTRIBUTING. Extended tests show as skipped (about 0 s) in the baseline, so the coverage job's growth is unmeasured. **Document the refresh source. The coverage-job breakdown goes to the cleanup backlog (orchestrator).**
