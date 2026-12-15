# #288 convergence at bounds in opal_check(): worker notes

Fork branch `288-converged-at-bounds`, one commit (51a3dbf) on `upstream/dev`
5a24c5c. Files: `R/opal-lifecycle.R` (check, KKT helpers, progress line),
`R/opal-object.R` (summary line), `R/opal-mcmc.R` (warning),
`man/opal_check.Rd`, `tests/testthat/test-converged-at-bounds.R` (new),
`tests/testthat/test-gradient-kkt.R` (updated, see below). Not
touched: `R/opal-config*.R`, `R/config-*.R`, `R/opal-legacy.R`,
`R/opal-data-weights.R`, `dev/CONFIG-SPEC.md`, `NEWS.md`.

Design as agreed with the orchestrator (defaults a-d, plus: other criteria
unchanged; the warning says to fix or re-bound, as SS3 users do).

## Before

`opal_check()` already computed the KKT-masked gradient (#183:
`.opal_kkt_held()`, `max_gradient_kkt`, `kkt_masked`, absolute tolerance
1e-8), but only reported it. The decision used the raw `max_gradient` and the
full Hessian.

## Change

* `.opal_bound_tolerance()`: 1e-6 of the bound range, or 1e-8 of the bound's
  magnitude (at least 1e-8) when the other bound is infinite. It is the
  default of `.opal_kkt_held()` and `.opal_kkt_gradient()`, so the
  optimisation records' `max_gradient_kkt`/`kkt_masked` use it too. The
  Newton polish passes its own `bound_tolerance = 1e-8`, unchanged.
* `opal_check()`, fit scope:
  * held parameters: `.opal_kkt_held()` at the fitted point;
  * gradient criterion: `max_gradient_kkt <= gradient_tolerance` (equal to
    `max_gradient` when nothing is held);
  * Hessian criterion: `.opal_hessian_pd()` on the free block when something
    is held (TRUE when everything is held), else the full Hessian as before;
    `positive_hessian_full` keeps the full result;
  * every other criterion is unchanged;
  * new metrics `status` and `at_bounds` (data frame: parameter, value,
    bound, bound_value, gradient);
  * warning `.opal_at_bounds_warning()`, class `opal_converged_at_bounds`,
    issued after the record whenever something is held (also when the check
    fails for another reason). It names the parameters, says Hessian-based
    uncertainty and estimability for them are unreliable, and gives the fix
    (widen the bounds with `opal_update(x, bounds = ...)` or `lower`/`upper`
    in `parameter_values()`, or fix them by mapping to NA or with
    `parameter_values(..., estimate = FALSE)`).
* `summary()`/`print()`: "Fit check: passed (converged at bounds: log_B0)".
  The progress line (`verbose >= 1`) reports the free parameters' gradient
  and the names.
* `opal_mcmc()`: if the current fit check lists parameters at bounds, it
  warns (class `opal_posterior_at_bounds`) that their posteriors are
  truncated by the bounds, with the same fix.
* No validation version bump (default c): stored records keep their result
  until re-checked.

opal has no `opal_sdreport()`; Hessian-based uncertainty is covered by the
check's warning (estimability) and by `opal_mcmc()`'s.

## Acceptance (emulated, default d)

The io_yft C2 run from #246 is not on `dev`. It is emulated with the
quickstart model: `log_B0`'s upper bound is placed 0.05 below its optimum,
and the model is fitted with `newton_steps = 5` (`trial.R`):

* interior fit: passes, status "converged", no warning (unchanged);
* at the bound: `log_B0` = 8.361625 on its upper bound, gradient -11.0,
  `max_gradient` 11.0, `max_gradient_kkt` 5.2e-12, free and full Hessian
  positive definite; passes with status "converged at bounds" and the
  warning; `print()` shows "Fit check: passed (converged at bounds:
  log_B0)".

Side note: the quickstart model fitted with the defaults (no Newton steps)
stops at a max gradient of 5.8e-3 and fails the 1e-3 check, with nothing at
a bound; that is unchanged by this PR.

## Tests (`test-converged-at-bounds.R`, 7)

1. Interior optimum: no warning, passes, status "converged", no at-bounds
   rows, `max_gradient_kkt == max_gradient`, same Hessian results.
2. At a bound: classed warning, message text, passes, metrics, `print()`,
   fitted values untouched.
3. The same point with `log_B0` at its lower bound (its gradient points into
   the bounds): not held, fails.
4. At a bound but `convergence = 1`: fails, still warns and shows the
   status (the other criteria decide as before).
5. Free-block Hessian: with the full-matrix test mocked to fail, an at-bound
   fit passes on the free block; an interior fit fails on the full matrix.
6. Tolerance: `.opal_bound_tolerance()` values, held at 9e-6 of a range of
   10 but not at 2e-5, gradient direction, no bounds.
7. `opal_mcmc()` (mock sampler) warns for the at-bound fit and not for the
   interior one.

## Verification

On 51a3dbf (R 4.6.2, installed package):

* `test-converged-at-bounds.R`: 7 tests, all fail on 5a24c5c (installed in a
  separate library) and pass here.
* `test-gradient-kkt.R` (#183) encoded the old rule and is updated: the
  near-bound case now uses the relative tolerance (1e-7 held, 2e-6 not, range
  1), and the active-bound check test now expects a pass with the
  `opal_converged_at_bounds` warning, not a failure on the raw gradient.
* Full suite: 0 failures, 0 errors, 3 skips, 10406 passes.
* R CMD check: tests OK, the 2 NOTEs already on `dev`.

## Open questions

* The tolerance also changes which parameters the optimisation records list
  in `kkt_masked` (relative instead of absolute 1e-8). With nlminb's exact
  hits there is no difference in the tests; a parameter within 1e-6 of a
  range but not on it may now be listed.

## Review round (review.md on claude/opal-0.2.2-288-review, ea7067b)

Commit d6496a9 on 51a3dbf, on fork branch `tmp-288-review-fixes` only
(`288-converged-at-bounds` stays at 51a3dbf).

* S1: only strictly active parameters (held with |gradient| >
  `gradient_tolerance`) leave the Hessian test, and only they appear in
  `at_bounds`, the warning and the summary. Weakly active ones (held, with a
  rounding-level gradient) stay in the Hessian test; `kkt_masked` still lists
  all held ones. Test: `log_B0` parked on a bound at the interior optimum
  (gradient about 0), with the full-matrix test mocked to fail: the check
  fails (on 51a3dbf it passed on the reduced block).
* S2: `status` comes from the result: "converged", "converged at bounds" or
  "not converged". Tests 3 and 4 now expect "not converged"; test 4 still
  sees `log_B0` in `at_bounds` and the warning. The summary line reads
  "passed (at bounds: log_B0)" or "failed (at bounds: log_B0)".
* S3: `opal_profile()` uses `.opal_kkt_gradient()`: `passes` uses
  `max_gradient_kkt <= 1e-3`, and the table gains a `max_gradient_kkt`
  column next to `max_gradient` (also in the error rows). Documented in
  Details. Test: profiling `log_cpue_q` on the at-bound fit
  (`newton_steps = 5`): `log_B0` stays on its bound, `max_gradient` > 1,
  `max_gradient_kkt` <= 1e-3, passes. On 51a3dbf it failed.
* Nits:
  * N1: roxygen paragraph break.
  * N2: bound values are formatted one by one.
  * N3: messages name the first five parameters, then "and k more"
    (`.opal_at_bounds_names()`); `metrics$at_bounds` stays complete. Test.
  * N4: a failed check's progress line gives `max_gradient_kkt`.
  * N5: `opal_mcmc()` warns after validating its arguments.
  * N4's `opal_multistart()` table: not changed (no scope creep).
* README quickstart (the default fit fails the gradient check): left alone,
  as instructed.

Verification on d6496a9: `test-converged-at-bounds.R` (10 tests),
`test-gradient-kkt.R` and `test-assessment-tools.R` pass. The new and changed
tests fail on 51a3dbf (5 of 10 tests in the file). Full suite (`NOT_CRAN=true`):
0 failures, 0 errors, 3 skips, 10420 passes. R CMD check: tests OK, the 2
NOTEs already on `dev`. Roxygen writes `opal_check.Rd` and `opal_profile.Rd`.

## Copilot review 6359641046 on PR 292 (copilot-292.md on claude/opal-milestone-1-orchestrator, 5190bac)

Commit cb57809 on d6496a9, on fork branch `tmp-288-copilot-fixes` only.
Replies: `copilot-replies-292.md`.

* C4 (4936339734): `summary()$checks$fit` is again exactly
  "passed"/"failed"/"not run"/"stale". The parameters at bounds are
  `summary()$at_bounds`, shown by `print()`. Grep of consumers of
  `checks$fit`, `checks$mcmc` and the status strings in R/, the tests and the
  vignettes: only `opal_grid()` and `opal_grid_mcmc()` compare `checks$fit`;
  both work again. Tests: `summary()` stays plain; `opal_grid()` on the
  one-parameter fixture with `log_B0` bounded below its optimum passes, and
  `opal_grid_mcmc()` samples it.
* C2 (4936339583): `at_bounds`, `status` and the warnings use every held
  parameter; only the Hessian reduction uses the strictly active ones (this
  refines S1). Tests: a parked parameter with a rounding-level gradient is
  listed and warned about and passes; with the full Hessian mocked
  non-positive-definite it still fails.
* C1 (4936339514): the warning of a failed check reads "The fit has
  parameters at bounds: ..." and makes no convergence claim. Test.
* C3 (4936339653): `.opal_fit_at_bounds()` (in `R/opal-mcmc.R`) takes the
  current check's `at_bounds` when present; otherwise it derives them from
  the fitted point with the stored optimisation gradient, or a gradient on a
  separate fresh runtime, so the sampler's runtime is untouched. Tests: an
  unchecked fit warns in `opal_mcmc()`; without a stored gradient the
  derivation still names `log_B0`; an interior fit gives none.
* C5 (4936339826): a profile point also needs a finite raw max gradient.
  Test with the KKT gradient mocked to Inf/0.

Verification on cb57809: `test-converged-at-bounds.R` (14 tests),
`test-gradient-kkt.R`, `test-assessment-tools.R` and
`test-biological-validation.R` pass. The new and changed tests fail on
d6496a9 (8 of 14 in the file). Full suite (`NOT_CRAN=true`): 0 failures,
0 errors, 3 skips, 10438 passes. R CMD check: tests OK, the 2 NOTEs already
on `dev`.
