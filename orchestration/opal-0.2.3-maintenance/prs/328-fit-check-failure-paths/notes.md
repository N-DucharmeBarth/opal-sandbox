# #328 notes
Base 80a27ec (upstream/dev); head 0395c78 on fork branch `328-fit-check-failure-paths`.

## Files
R/opal-lifecycle.R (opal_check, `.opal_blas_test`, `.opal_at_bounds_warning(listed=)`), R/opal-io.R (`.opal_read_check_args`), R/opal-mcmc.R; tests in test-converged-at-bounds.R, test-blas-check.R, test-makeadfun-args-reserved.R.

## Verification
Touched files pass. With R/ reverted: blas-check 3 failures, converged-at-bounds 5, makeadfun-args-reserved 2 failures + 1 error (the error aborts that test before the legacy-fit part, so the legacy assertions are not individually shown failing; they fail on the old code since the check was after `opal_from_fit()`). Full suite / R CMD check: see report.

## Decisions
* Bounds "were defaults" cannot be told from a built object, so bounds are dropped only when profile/integrate is dropped (and x$bounds exists); a note says custom bounds are reapplied with opal_update(). Conservative.
* Legacy snippet reads `readRDS(file)` (no `$object`).
* hessian_error reset whenever any parameter is strictly active (reduced or all-active), as the full test no longer decides.
* Warning condition class unchanged (opal_posterior_at_bounds).

## Design questions
None blocking. Valid inputs the changed paths might mishandle: legacy fits without `$bounds` (layout flag then FALSE, bounds = NULL kept); a file whose makeadfun_args is NULL (unchanged path); fits with at-bound parameters and a valid reduced Hessian (hessian_error now NULL, correct).
Edits in opal_check are local to the catch handler, the hessian_error reset and the two BLAS call sites (rebase with #322 should be trivial).

## Review fixes (branch tmp-328-review-fixes, on 0395c78)
B1 helper moved next to `.opal_at_bounds_warning`; roxygenise: NAMESPACE unchanged, man/opal_check.Rd only (N1 doc text). N2 fixture refreshes runtime_id (on base the intern case now fails with the TMB Eigen "empty matrix" error). N3 pr-draft wording fixed. N4, D1, D2 left.

## Gemini round (branch tmp-328-gemini-fixes, on d2920ec)
* B1: legacy opal_fit with random effects and intern/integrate (or NA in stored parameters): snippet no longer uses `y$parameters`, says the stored ones are unreliable and takes the user's `parameters`. Fixtures from real RTMB::MakeADFun(random = "log_cpue_q", intern = TRUE) and integrate = list(log_cpue_q = list(method = "laplace")) (both cheap); the snippet runs verbatim and builds, the stored parameters fail with NA.
* S2/DQ2: `.opal_bundled_model_aliases()` (get-data.R) is the one alias source; the snippet normalises as `.resolve_bundled_model()` (tolower, "-" -> "_").
* S3: `.opal_read_check_args()` returns unless makeadfun_args is a list and validates names first.
* S4: tests for `listed = FALSE` with 7 rows, and stale / errored `validation$fit` in opal_mcmc().
* N5: needless skip and trailing comma removed. N6: errored scope = "mcmc" metrics pinned (`list()`); lifecycle comment lists all criteria.
* DQ1: one NEWS sentence in pr-draft.md / pr-body.md. DQ3 left.
* Mutations (each fix reverted alone): all caught by its test.
