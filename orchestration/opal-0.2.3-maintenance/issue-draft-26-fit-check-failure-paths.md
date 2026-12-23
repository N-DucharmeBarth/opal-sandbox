opal_check() and opal_read(): accurate messages on rare failure paths (0.2.2 release review)

Milestone "0.2.3 maintenance".

## Problem

The independent review of the 0.2.2 release found these on failure and recovery paths added by #274, #279, #284 and #288. None changes a fitted value or a passing check's result.

1. **`hessian_error` from the wrong matrix.** `opal_check()` keeps a factorisation error from the full Hessian in `metrics$hessian_error` even when the deciding test is on the reduced Hessian (parameters at bounds), and that test passes. A failing check on another criterion then says "The Hessian test failed: ..." while `positive_hessian` is `TRUE`. `hessian_positive()` sets one shared `hessian_error` for both calls (`R/opal-lifecycle.R`, ~l.795-825).
2. **BLAS advice names the wrong test.** When `check_estimability()` triggered the BLAS probe and the check fails on another criterion (e.g. convergence), the warning says the BLAS fault "makes the Hessian test fail" although `positive_hessian` is `TRUE` (~l.887-903).
3. **`opal_read()` recovery advice for unsupported `makeadfun_args` (#279):**
   * it is bypassed for legacy `opal_fit` files, which reach `opal_from_fit()` first and fail without the advice;
   * for a built object saved with `profile` or `integrate`, the printed recovery snippet keeps `bounds = y$bounds` of the altered layout, so `opal_build()` of the result fails with "Stored bounds do not match `opt$par`" (`R/opal-io.R`, ~l.30-170).
4. **`metrics$status` is `NULL`** when `opal_check(scope = "fit")` catches an evaluation error (gradient, Hessian or report); it should be "check failed" (~l.872).
5. **`opal_mcmc()` posterior-at-bounds warning:**
   * it says "The fit check lists parameters at bounds" and "see metrics$at_bounds" when no fit check exists (fitted with `check = FALSE`, or checked under 0.2.1);
   * it fires before the `laplace`/`metric` and `settings` argument checks (`R/opal-mcmc.R`, ~l.105-143).
6. **NEWS 0.2.2, the #284 entry, leaves out three user-visible behaviours:**
   * `opal_check()` also runs the BLAS check, and warns even on a passing check, when `check_estimability()` errors for a reason other than high gradients;
   * a factorisation error is recorded in the fit metric `hessian_error`;
   * `opal_fit(newton_steps > 0, verbose >= 1)` prints the BLAS note when the Newton polish stops on a non-positive-definite Hessian.

## Proposed

* (1) Reset `hessian_error` when the deciding test is the reduced Hessian, so the metric and the warning describe the deciding test.
* (2) Choose "the estimability check" or "the Hessian test" from `positive_hessian`.
* (3) Run the `makeadfun_args` check with the recovery remedy before `opal_from_fit()`. Omit `bounds = y$bounds` from the snippet when the bounds were defaults or when `profile`/`integrate` is dropped.
* (4) Error handler returns `list(status = "check failed")` for `scope = "fit"`.
* (5) Word the posterior context "The fitted point has parameters at bounds: ..." without the `metrics$at_bounds` pointer when there is no current metric, and move the warning after the argument checks.
* (6) In the 0.2.3 NEWS, add a short note completing 0.2.2's #284 entry with these three behaviours. Released NEWS sections are not rewritten.
* Tests for each, mocked where the failure needs a faulty LAPACK or BLAS (the reviewer's reproductions use `testthat::with_mocked_bindings`).

## Acceptance

* Each reproduction from the release review gives the corrected metric, warning or advice. The recovery snippet from `opal_read()` builds.
* No change to fitted values, the model contract or passing checks.
