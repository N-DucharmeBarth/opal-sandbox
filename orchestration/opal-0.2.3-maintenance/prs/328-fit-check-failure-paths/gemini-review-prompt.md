You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-328 && cd opal-review-328
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 328-fit-check-failure-paths
  git diff origin/dev...fork/328-fit-check-failure-paths     # issue #328: 2 commits on dev 80a27ec, head d2920ec
  git checkout fork/328-fit-check-failure-paths
Read the diff in full: R/opal-lifecycle.R (opal_check(), hessian_positive(), .opal_blas_test(), .opal_at_bounds_warning()), R/opal-io.R (opal_read(), .opal_read_check_args()), R/opal-mcmc.R (opal_mcmc()), man/opal_check.Rd and tests/testthat/test-blas-check.R, test-converged-at-bounds.R, test-makeadfun-args-reserved.R. If R is available, run devtools::test(filter = "blas-check|converged-at-bounds|makeadfun-args-reserved") with NOT_CRAN=true and reproduce any claim you make.

What the PR does (failure and recovery paths found by the 0.2.2 release review; nothing changes fitted values, the model contract or a passing check):
1. opal_check() keeps metrics$hessian_error only from the Hessian test that decides (the reduced Hessian when parameters are at bounds), so a failing check no longer says "The Hessian test failed" beside positive_hessian = TRUE.
2. The BLAS-fault advice names "the Hessian test" when positive_hessian is FALSE, else "the estimability check".
3. opal_read(): the unsupported makeadfun_args check (with its recovery snippet) now runs before a legacy opal_fit file is converted; when profile or integrate is dropped, the snippet omits bounds = y$bounds (they belong to the altered layout) and says default bounds apply, so opal_build() of the result works.
4. metrics$status is "check failed" when opal_check(scope = "fit") catches an evaluation error.
5. opal_mcmc()'s posterior-at-bounds warning says "The fitted point has parameters at bounds: ..." without pointing at metrics$at_bounds when no current fit check exists, and is issued after the argument checks.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. Custom bounds are not carried into the recovery snippet when profile or integrate is dropped; the message tells the user to reapply them with opal_update(). Whether bounds were defaults cannot be told from a built object.
2. The full-Hessian factorisation error is dropped when the reduced Hessian decides (positive_hessian_full = FALSE remains).
3. Released NEWS sections are not rewritten; NEWS.md is not edited in PRs; the entry (including a note completing 0.2.2's #284 entry) is in the PR text.

Already found and fixed (do not repeat): a helper placed between opal_check()'s roxygen block and the function (roxygen dropped export(opal_check)); opal_check() docs on hessian_error; a stale runtime_id in the legacy test fixture; NEWS wording of when the BLAS warning fires.

Look hard for valid inputs whose messages or recovery advice are now wrong, and for consumers of metrics$hessian_error, metrics$status and the warning texts.

Review areas (examples, not a checklist):
1. Bugs. Each changed path with random effects (random = "log_cpue_q" is cheap); after opal_update(); with a user-supplied map, bounds and parameters; on bundled models (opal_baseline, opakapaka, io_yft). Fits with and without parameters at bounds; opal_check(scope = "mcmc"); fits checked under 0.2.2 then read with opal_read(); legacy opal_fit files with intern, profile, integrate and custom bounds: run each printed recovery snippet as written and build its result.
2. Consistency: warning and error classes and texts against sibling messages (.opal_at_bounds_warning(), the BLAS note in opal_fit()).
3. Downstream: summary()/print() of checked fits, opal_multistart(), opal_grid(resume = TRUE), saved fits in inst/extdata.
4. Tests: each new test fails with its code change reverted; no weakened assertions; mocks (with_mocked_bindings) scoped; no leaks.
5. Forward compatibility (design questions, never blocking).

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
