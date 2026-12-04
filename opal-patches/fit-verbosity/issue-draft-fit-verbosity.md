# `opal_fit(verbose = )`: optional progress output while fitting

## Context

Several planned changes extend `opal_fit()`: #178 (Newton polish,
`newton_steps`), the multi-start issue (#<multi-start>: `start`,
`opal_multistart()`) and phased estimation (#<phased estimation>). Each adds
steps that take minutes on the larger models (IO yellowfin, the SS3 and
MFCL conversions) and that a user would want to follow. This issue adds one
verbosity setting they all report through. It changes no results.

## Problem

`opal_fit()` prints nothing while it runs:

* The RTMB objective is built with `silent = TRUE`
  (`.opal_obj_make_runtime()`), so random-effect fits show no inner
  optimisation output.
* `nlminb`'s own trace is reachable only through `control = list(trace = 1)`,
  which `.opal_optimise()` stores in `x$control` with the other optimiser
  settings. A display preference then travels with the saved object and is
  reused by later refits.
* There is no summary per pass (objective, max gradient, elapsed time), so a
  long fit gives no sign of progress, and the only feedback at the end is
  `opal_check()`'s warning when the check fails.

## Proposal

* **`verbose` argument** of `opal_fit()` (the `opal_obj` path), default
  `getOption("opal.verbose", 0L)`:
  * `0`: silent, as now.
  * `1`: one line per step: each `nlminb` pass (objective, convergence
    code, max gradient, iterations, elapsed time), the Newton polish
    (steps, max gradient before and after, why it stopped), and a final
    line with the `opal_check()` result. Later work adds one line per phase
    (phased estimation) and per start (`opal_multistart()`).
  * `2`: level 1 plus `nlminb`'s iteration trace (`trace = 1` for this call
    only) and RTMB's inner-optimisation output for random-effect models
    (`silent = FALSE` for this call only).
* **Output through `message()`**, so `suppressMessages()` silences it and
  knitr can route it; no `cat()`.
* **Not stored on the object.** `verbose` is not written to `x$control` or
  anywhere else on `x`, does not enter any identity hash, and does not
  change the optimiser's path: the same `opt` and evaluation counts at every
  level. A `trace` already in `x$control` keeps working as now.
* `opal_attach_fit()` and `opal_check()` are unchanged (`opal_check()`
  already warns on failure).

## Tests

* `verbose = 0`: no messages, and the same `opt` and `fn`/`gr` evaluation
  counts as now.
* `verbose = 1`: one message per pass (and per polish step, once #178 has
  landed), with the expected fields; `suppressMessages()` silences it.
* `verbose = 2`: the `nlminb` trace appears, and `x$control` is unchanged
  afterwards.
* Identical `opt` at levels 0, 1 and 2.
* `options(opal.verbose = 1)` sets the default; invalid values error.

## Notes

* No benchmark baseline change: the default is silent and the optimiser's
  path does not depend on the level.
* Vignettes keep the default (silent) so rendered output does not change.

## Suggested order

Right after #178, before the other planned `opal_fit()` work. It depends on
nothing else: it measures the elapsed time of each pass itself (D2 of the
optimisation diagnostics issue later stores that same measurement rather
than timing again), and the multi-start (J1, J2), diagnostics (D1-D3) and
phased estimation (P1-P4) PRs then report through `verbose` as they add
their steps.
