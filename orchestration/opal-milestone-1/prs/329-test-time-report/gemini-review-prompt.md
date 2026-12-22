You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-329 && cd opal-review-329
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 329-test-time-report
  git diff origin/dev...fork/329-test-time-report     # issue #329, head 763acb2
  git checkout fork/329-test-time-report
Read the diff in full: tests/testthat.R, .github/workflows/R-CMD-check.yaml, dev/test-times-report.R, tests/testthat/_test-times.csv, tests/testthat/test-test-times-report.R and .github/CONTRIBUTING.md. If R is available, run devtools::test(filter = "test-times-report") and an R CMD check with and without OPAL_TEST_TIMES_FILE set, and reproduce any claim you make.

What the PR does:
* With OPAL_TEST_TIMES_FILE set (only in R-CMD-check's release leg), tests/testthat.R adds a reporter next to the check reporter that writes per-file wall time to a CSV. The suite runs once.
* A report step, which runs always() and never fails the job, compares the CSV with a committed baseline (from a hosted run). It writes the slowest files and their changes to the job summary, and emits ::warning:: annotations.
* A CONTRIBUTING section sets a test-time budget, and OPAL_EXTENDED_TESTS (from PR 324) gates heavy end-to-end tests to the coverage job.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. Warn, never fail. The total is normalised by runner speed (the median ratio of unchanged files of 5 s or more), with a raw backstop above 60%.
2. A changed or new file warns when it is over 60 s and, for changed files, grew by more than max(15 s, 25%) on the normalised scale.
3. On PR runs only files in the PR diff are flagged; a stale baseline must not make unchanged files warn. Without a diff (push runs) the summary says so.
4. A failing test fails R CMD check exactly as before, with or without the variable; CRAN and local runs are unaffected.
5. The baseline CSV is refreshed at the end-of-milestone benchmark refresh, and by a PR that adds or removes test files.

Already found and fixed (do not repeat):
* the total warning firing on runner noise;
* files already over 60 s warning on any touch;
* code outside test_that() not being timed;
* a stale baseline flagging merged files;
* missing-name rows reported as missing times;
* an untested stale-baseline rule;
* the partial-run total.

Review areas (examples, not a checklist):
1. Bugs: the pull_request path for a fork PR into upstream (checkout depth, base ref, read-only token); a check that fails before the tests write the CSV; renamed or deleted test files; a test file run twice; non-ASCII names; Windows paths if any.
2. Consistency: the CONTRIBUTING text against the code and thresholds; the summary wording against the warnings.
3. Downstream: anything else that sources tests/testthat.R or depends on the check reporter (covr in test-coverage, devtools::test(), testthat::test_local()); the R6 dependency.
4. Tests: each test fails with its code change reverted; no leaks of files or environment variables; the tests run in the normal suite.
5. Forward compatibility (design questions, never blocking): parallel testthat, more matrix legs, a scheduled refresh of the baseline.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
