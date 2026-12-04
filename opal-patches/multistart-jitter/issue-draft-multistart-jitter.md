# Jittered starts and multi-start fits: `opal_fit(start = )`, `opal_jitter()`, `opal_multistart()`

## Context

Work on #178 (the stored Opakapaka fit misses the gradient check) is under
way and also changes `.opal_optimise()`; this issue should land after it to
avoid conflicts, but does not depend on its Newton polish. The IO yellowfin
multiple-minima issue (#<io yft multiple minima>) uses what this issue adds.

## Problem

There is no package support for fitting a model from several starting points:

* **`opal_fit()` always starts from the object's `parameters`.** The only
  way to start elsewhere is `opal_update(parameters = )`, which changes the
  target identity, so the result is a fit of a different `opal_obj` (its
  `parameters` differ) and cannot be compared with, or stored as, the fit of
  the canonical object without rebuilding and reattaching by hand. The IO
  yellowfin generator does this with `par_list()` and `build()`.
* **Jitter code is written ad hoc.** The benchmark harness has its own:
  `obj$par` plus seven uniform ±0.1 jitters, seed 174, clipped to the bounds
  (`tests/testthat/helper-benchmark.R`, around line 177). Checking a fit for
  other minima, or a phased fit from poor starting values, needs the same
  code again.
* **Nothing tabulates or groups the end points.** Which starts reach which
  minimum, and how the minima differ, is worked out by hand.

## Proposal

Work in the space of the fixed-effect vector `obj$par` (the names of
`opal_rtmb(x)$par`). Elements tied by `map` are one element there, so they
move together, and random effects are not jittered (the inner optimisation
finds them).

### `opal_fit(x, start = NULL)`

* A named numeric vector matching `opal_rtmb(x)$par` (names and length),
  finite and inside `x$bounds`. `NULL` keeps today's behaviour.
* The fit starts there but is attached to `x` itself: `x$parameters`, the
  target identity and the RTMB tape are unchanged. The start is recorded in
  `x$fit$diagnostics$optimisation$start` (label, if given, and vector).

### `opal_jitter(x, n, scale = 0.1, parameters = NULL, method = c("uniform", "normal"), seed = NULL, include_start = TRUE)`

* Returns a named list of start vectors in `obj$par` space, centred on the
  object's starting values (or on `x$fit$opt$par` with `around = "fit"`):
  `start` (unchanged, if `include_start`) and `jitter_1` ... `jitter_n`.
* `scale` is absolute on the model's (mostly log and logit) scale; a scalar
  or a vector named by parameter (`c(log_B0 = 0.5, par_sel = 0.2)`).
  `uniform` draws from `[-scale, scale]`, `normal` uses `scale` as the SD.
* `parameters` restricts the jitter to the named parameters (e.g.
  `c("log_B0", "par_sel")`); the rest stay at their values.
* Values are clipped to `x$bounds`.
* `seed` sets the RNG for the draw only; the caller's RNG state is restored
  afterwards (as the benchmark harness does).

### `opal_multistart(x, starts, ..., summarise = NULL, tolerance = 1e-4, keep = c("best", "minima", "all"))`

* Fits `x` from each start with `opal_fit(x, start = , ...)` (so `n_passes`,
  `control`, `check_args` and, once #178 lands, `newton_steps` pass
  through). Errors and non-convergence are recorded, not thrown.
* Returns a list with:
  * `table`: one row per start: label, objective, convergence, max
    gradient, positive-definite Hessian, `opal_check()` pass, elapsed time,
    the minimum it reached, and the columns returned by `summarise(fit)`
    (e.g. B0 and terminal depletion);
  * `minima`: one row per distinct minimum: objective, number of starts
    reaching it, representative start, and the `summarise` columns.
    End points are grouped by objective within `tolerance` (and by the
    `summarise` columns within a relative tolerance, if given);
  * `fit`: the lowest-objective fit that passes `opal_check()` (the lowest
    converged one if none passes), attached to `x`;
  * `fits`: per minimum (`keep = "minima"`) or per start (`"all"`).

## Not in scope

* Switching the benchmark harness to `opal_jitter()`. It may follow only if
  `opal_jitter(seed = 174L, n = 7L, method = "uniform", scale = 0.1)` gives
  byte-identical starts, so the #174 fit-count gate does not move; that is a
  separate PR with a smoke dispatch.
* Parallel fitting (`opal_multistart()` is sequential; a `lapply`-style
  hook could be added later).

## Sub-issues

- [ ] J1. Multi-start 1/2: `opal_fit(start = )` and `opal_jitter()`
- [ ] J2. Multi-start 2/2: `opal_multistart()`
