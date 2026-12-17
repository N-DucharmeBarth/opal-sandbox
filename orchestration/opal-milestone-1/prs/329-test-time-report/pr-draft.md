## Report per-file test times on pull requests, with a soft warning and a test-time budget

Closes #329.

* `tests/testthat.R`: with `OPAL_TEST_TIMES_FILE` set, a second reporter (MultiReporter next to the default check reporter) writes `file,seconds,tests` to that path. The suite runs once; with the variable unset the file behaves as before, and a failing test still fails `R CMD check` with the same output.
* `R-CMD-check.yaml`: the release leg sets the variable and, after the check (`if: always()`, `continue-on-error`), runs `dev/test-times-report.R`, which writes the 15 slowest files with the change against `tests/testthat/_test-times.csv` to the job summary, and uploads the CSV as the `test-times` artifact. Checkout depth is 2 so the PR's changed test files come from `HEAD^1..HEAD`; if that fails, only new files count as changed (noted in the summary).
* Warning annotation (never a failure): suite total more than 25% above the baseline, or a new or changed test file over 60 s. Then add a `Test-time rationale:` line to the PR text.
* `tests/testthat/_test-times.csv`: baseline from a hosted release-leg run at the dev tip (run ID in its header).
* `.github/CONTRIBUTING.md`: test-time budget (about 15 min for the release job, `OPAL_EXTENDED_TESTS`, smaller bundled models) and the baseline refresh procedure.
* Test: `tests/testthat/test-test-times-report.R` (needs `OPAL_SOURCE_ROOT`, like the catalogue test).

Test-time rationale: adds about 1 s of tests.

NEWS: none (CI and contributor tooling only).

Not changed: `render-rmarkdown.yaml`'s cost on fork pushes (a #248 finding).
