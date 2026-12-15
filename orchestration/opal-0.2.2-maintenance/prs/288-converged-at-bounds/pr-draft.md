Accept convergence at bounds in opal_check(), with a warning (#288)

## What this changes

Closes #288.

A fit whose optimum lies on a parameter bound satisfies the optimiser's
first-order (Karush-Kuhn-Tucker) conditions: its gradient is non-zero only
in the direction of the active bound. `opal_check()` computed the
corresponding masked gradient (#183), but decided on the raw gradient, so
such fits failed. As SS3 does, the check now accepts convergence at bounds,
with a warning:

* **At a bound** means within `1e-6` of the bound range (`1e-8` of the
  bound's magnitude when the other bound is infinite), with the gradient
  pointing out of the feasible range. A parameter at a bound whose gradient
  points into the range is not held, and its gradient still counts.
* **Criteria**: the gradient criterion uses the free parameters'
  maximum gradient (`max_gradient_kkt`), and the positive-definite Hessian
  criterion leaves out the held parameters whose gradient is above the
  tolerance (at a boundary optimum the full Hessian need not be positive
  definite). A parameter at a bound with a gradient of about zero stays in
  the Hessian test, so a flat parameter parked at a bound still fails it. Every other criterion (optimiser
  code, bounds, population, biology) decides as before.
* **Reporting**: new fit metrics `status` (`"converged"`, `"converged at
  bounds"` or `"not converged"`, from the check's result), `at_bounds`
  (parameter, value, bound, bound value, gradient) and
  `positive_hessian_full`. `summary()` keeps `checks$fit` as "passed" or
  "failed" and lists the parameters in `at_bounds`; `print()` shows "Fit
  check: passed (at bounds: log_B0)". Long lists are shortened to five names
  in messages.
* **`opal_profile()`** judges each conditional fit the same way: its table
  gains `max_gradient_kkt`, and `passes` uses it.
* **Warnings**: the check warns (class `opal_converged_at_bounds`) that
  Hessian-based uncertainty and estimability for the held parameters are
  unreliable, and says to fix them or change their bounds, as SS3 users do
  (`opal_update(x, bounds = ...)`, `lower`/`upper` in `parameter_values()`,
  a map to `NA`, or `parameter_values(..., estimate = FALSE)`).
  `opal_mcmc()` warns (class `opal_posterior_at_bounds`) that their
  posteriors are truncated by the bounds, also for a fit made with
  `check = FALSE`. A failed check's warning names them without claiming
  convergence.

A fit with an interior optimum is checked exactly as before. The Newton
polish keeps its own bound tolerance. Stored validation records are not
versioned anew: a stored record keeps its result until the fit is
re-checked.

**NEWS** (for the 0.2.2 section):

```
* `opal_check()` accepts a fit that converged at a parameter bound, as SS3
  does (#288): a parameter within 1e-6 of its bound range with the gradient
  pointing out of the bounds is held, and the gradient and positive-definite
  Hessian criteria use the other parameters. The check warns (class
  `opal_converged_at_bounds`) and names them, `print()` shows them, and
  `opal_mcmc()` warns that their posteriors are truncated. Fix such
  parameters or change their bounds. New fit metrics `status`, `at_bounds`
  and `positive_hessian_full`; `opal_profile()` judges conditional fits the
  same way (new column `max_gradient_kkt`).
```

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

Fitted values are unchanged; only the check's decision for fits at bounds,
its metrics and messages change.

## Checklist

- [x] `devtools::check()` passes locally (R CMD check, tests OK; see below)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output change)
- [x] Backward compatibility considered, and any breaking change documented (fits at bounds that failed now pass with a warning; new metrics only add fields)
- [x] Roxygen documentation regenerated if signatures changed (`opal_check.Rd`)

Verification: `test-converged-at-bounds.R` (14 tests, covering the
interior optimum, the pass with warning, an inward gradient at a bound, a
bound fit failing another criterion, the free-block Hessian, weakly active
parameters, the tolerance, shortened messages, `opal_mcmc()` with and
without a check, `opal_profile()`, `opal_grid()`/`opal_grid_mcmc()`), all
failing on `dev`; #183's `test-gradient-kkt.R` updated to the new rule.
Full suite 0 failures, 0 errors, 3 skips, 10438 passes; R CMD check: tests
OK, the 2 NOTEs already on `dev`. The issue's io_yft acceptance case is
emulated with the quickstart model (`log_B0`'s upper bound below its
optimum): it passes with the warning naming `log_B0`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JHudn1DakJg5uocLi
