<!-- claude-projects-attribution: {"github_login":"N-DucharmeBarth"} -->
_Requested by **Nicholas** · [project thread](https://claude.ai/code/project/chan_0121rmURzPv1fnme9m4LE8jm?thread=cmsg_0121rmURzPv1fnme9m4LE8jmLFKmUDyBzMQ9qWNT4u78io)_

Closes #328.

## Changes
1. `opal_check()` records `metrics$hessian_error` only from the Hessian test that decides (a full-Hessian error is dropped when the reduced Hessian, parameters at bounds, decides), so "The Hessian test failed" is no longer printed beside `positive_hessian = TRUE`.
2. The BLAS advice says "the Hessian test" when `positive_hessian` is `FALSE`, else "the estimability check".
3. `opal_read()` checks `makeadfun_args` before converting a legacy `opal_fit` file (the recovery advice now reaches it). When `profile` or `integrate` is dropped, the snippet omits `bounds = y$bounds` (they belong to the altered layout) and says the default bounds apply, so `opal_build()` of the result works. For a legacy fit with random effects saved with `intern` or `integrate` the stored `parameters` are shifted by the altered layout (and padded with NA), so the snippet takes the user's own starting `parameters` instead; the snippet keeps `model` when `opal_obj()` accepts it as a bundled alias (one shared alias list); malformed `makeadfun_args` names keep the usual error.
4. `metrics$status` is `"check failed"` when `opal_check(scope = "fit")` catches an evaluation error.
5. The `opal_mcmc()` posterior-at-bounds warning reads "The fitted point has parameters at bounds: ..." without the `metrics$at_bounds` pointer when no current fit check exists, and is issued after the argument checks.
6. NEWS only (below).

No change to fitted values, the model contract or passing checks.

## NEWS (0.2.3, under Bug fixes)
* `opal_check()` and `opal_read()`: failure-path messages are accurate (#328). `hessian_error` and the BLAS advice describe the test that decided; `opal_read()` advice for unsupported `makeadfun_args` also covers legacy fits and builds for objects saved with `profile` or `integrate`; a fit check that catches an evaluation error has `status = "check failed"`; `opal_mcmc()`'s at-bounds warning no longer cites a missing fit check and follows the argument checks. Fit-check records stored under 0.2.2 keep their old `status`/`hessian_error` until `opal_check()` is re-run.
* Completes the 0.2.2 NEWS entry for #284: `opal_check()` also runs the BLAS check, and, on a passing check, warns when it finds a fault (`check_estimability()` erroring for a reason other than high gradients triggers the check); a factorisation error is recorded in the fit metric `hessian_error`; `opal_fit(newton_steps > 0, verbose >= 1)` prints the BLAS note when the Newton polish stops on a non-positive-definite Hessian.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
