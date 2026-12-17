## Report per-file test times on pull requests, with a soft warning and a test-time budget

Closes #329.

* `tests/testthat.R`: with `OPAL_TEST_TIMES_FILE` set, a second reporter (MultiReporter next to the default check reporter, parallel support switched off) writes `file,seconds,test_seconds,expectations` to that path: `seconds` is the file's wall time (code outside `test_that()` counts; a file run twice is summed). The suite runs once; with the variable unset the file behaves as before, and a failing test still fails `R CMD check` with the same output.
* `R-CMD-check.yaml`: the Ubuntu release leg sets the variable and, after the check (`if: always()`, `continue-on-error`), runs `dev/test-times-report.R`, which writes the 15 slowest files with the runner-adjusted change against `tests/testthat/_test-times.csv` to the job summary, and uploads the CSV as the `test-times` artifact. Checkout depth is 2 so the PR's changed test files come from `HEAD^1..HEAD` (direct `tests/testthat/<file>` entries only); if that fails, only files absent from the baseline count as new (noted in the summary).
* Warning annotations (never a failure): the suite total, adjusted for runner speed (the median current/baseline ratio over unchanged files), more than 25% above the baseline, or the raw total more than 60% above it; a file the PR adds over 60 s; a file the PR changes over 60 s that also grew by more than max(15 s, 25%). Baseline files removed by the PR (split or renamed) stay in the baseline total. Then add a `Test-time rationale:` line to the PR text.
* `tests/testthat/_test-times.csv`: baseline from hosted run 50146780424 (release leg, this reporter, dev tip plus this PR's tests), 4 columns, all 79 files; run ID and date in its header. A baseline that cannot be read gets a note saying why.
* `.github/CONTRIBUTING.md`: test-time budget (about 15 min for the release job, which the dev tip already exceeds, `OPAL_EXTENDED_TESTS`, smaller bundled models) and who refreshes the baseline, from where, and when.
* Tests: `tests/testthat/test-test-times-report.R` (the report's rules and boundaries, `read_times()`, `main()`, and the reporter in a subprocess; runs from a checkout or with `OPAL_SOURCE_ROOT`, about 7 s).

Test-time rationale:` line to the PR text.
* `tests/testthat/_test-times.csv`: baseline from hosted run 50146780424 (release leg, this reporter, dev tip plus this PR's tests), 4 columns, all 79 files; run ID and date in its header. A baseline that cannot be read gets a note saying why.
* `.github/CONTRIBUTING.md`: test-time budget (about 15 min for the release job, `OPAL_EXTENDED_TESTS`, smaller bundled models) and the baseline refresh procedure.
* Test: `tests/testthat/test-test-times-report.R` (needs `OPAL_SOURCE_ROOT`, like the catalogue test).

Test-time rationale: adds about 7 s of tests.

NEWS: none (CI and contributor tooling only).

Not changed: `render-rmarkdown.yaml`'s cost on fork pushes (a #248 finding).
