# Record timing, the gradient vector and a bound-aware gradient for every fit

## Context

Work on #178 (the stored Opakapaka fit misses the gradient check) is under
way. It adds an optional, bounded Newton polish after the `nlminb` passes
(`opal_fit(newton_steps = )`, default `0L`) and stores the polish record in
`x$fit$diagnostics$optimisation$newton`. This issue is separate from that
fix and should land after it, so the new fields describe the final point
(after any polish). Nothing here changes which fits pass `opal_check()` or
the optimiser's path, so the benchmark counts and baseline stay the same.

## Problem

`.opal_optimise()` (`R/opal-lifecycle.R`) stores only the raw `nlminb`
results in `x$fit$diagnostics$optimisation` (`n_passes`, `passes`).
Diagnosing a fit such as the one in #178 needs more than that, and most of it
is cheap to record:

* **No timing.** How long each pass took, and the whole fit, is not stored,
  so it is not possible to compare optimisation cost across models, runners
  or versions from a saved fit.
* **Only the maximum gradient, and only in the check.** `opal_check()`
  computes the full gradient at the optimum but keeps `max(abs(gradient))`.
  Which parameters carry the remaining gradient (the question #178 had to
  answer by hand) cannot be read from a saved fit.
* **Bounds are not taken into account.** A parameter at an active bound with
  the gradient pushing outward (a Karush-Kuhn-Tucker point) contributes its
  full gradient to `max_gradient`, although the optimum there is correct.
  The raw metric cannot tell such a fit apart from one that stopped early.
* **Externally optimised fits cannot record the same fields.**
  `opal_attach_fit()` resets `x$fit$diagnostics` to `list()` and has no
  argument for them, so custom-optimiser workflows (multi-start, other
  optimisers, case-study scripts) put timings and gradients in
  `provenance$metadata`, where nothing reads them.

## Proposal

Low-cost additions to `.opal_optimise()`, `opal_check()` and
`opal_attach_fit()`:

- [ ] Wrap the pass loop in `system.time()` and store the elapsed time per
      pass and in total
      (`x$fit$diagnostics$optimisation$elapsed`, with one value per pass and
      a total; the total includes the Newton polish from #178 when it runs,
      and the polish record gets its own elapsed time).
- [ ] Store the full gradient vector at the optimum, named like `opt$par`
      (`x$fit$diagnostics$optimisation$gradient`). It costs one `gr()` call.
- [ ] Store a KKT-masked max gradient alongside the raw one, both in the
      diagnostics and in `opal_check()`'s metrics
      (`metrics$max_gradient_kkt`). A component is masked when its parameter
      is within a small tolerance of a bound and the gradient points out of
      the feasible region (at the lower bound `g > 0`, at the upper bound
      `g < 0`, for minimisation). Also record which parameters were masked.
      `opal_check()` keeps gating on the raw `max_gradient`; the masked value
      is reported only, so no fit changes from passing to failing or back.
- [ ] Give `opal_attach_fit()` a `diagnostics` argument (named list,
      validated with `.opal_validate_named_list()`, default `list()`), so
      externally optimised fits can record the same fields instead of
      putting them in metadata. `.opal_optimise()` then passes its own
      record through this argument instead of writing
      `x$fit$diagnostics$optimisation` after the call.

## Notes

* The gradient and masked gradient in the diagnostics are computed once, at
  attach time, from the stored point; `opal_check()` recomputes its own (it
  already calls `gr()`), so the check does not depend on stored diagnostics
  and stays valid for objects read from older versions.
* Elapsed times are machine-dependent and are not part of the fit identity
  (`x$fit$diagnostics` is not hashed), so they do not affect
  `opal_fit_compatibility()` or `dev/compare-stored-fits.R`.
* Stored fits do not need regenerating: the new fields are absent on older
  objects, and readers must treat them as optional.
* Tests: fields present and named after `opal_fit()`; elapsed times
  non-negative and the total at least the sum of the passes; masked gradient
  equals the raw one when no parameter is at a bound, and drops an
  at-bound component with an outward gradient (synthetic fit with a tight
  bound); `opal_attach_fit(diagnostics = )` round-trips through
  `save_opal_fit()` / `opal_read()`; invalid `diagnostics` errors.
* Docs: roxygen for `opal_attach_fit()` and `opal_check()`'s metrics,
  `man/` regenerated, NEWS entry.

## Sub-issues

One PR each. D1 first, after #178 is merged; D2 and D3 are independent of
each other.

- [ ] D1. Optimisation diagnostics 1/3: `opal_attach_fit(diagnostics = )`
- [ ] D2. Optimisation diagnostics 2/3: elapsed time per pass and in total
- [ ] D3. Optimisation diagnostics 3/3: gradient vector and KKT-masked max gradient

Phased estimation (separate issue) builds on D2 and D3: its per-phase
records reuse their code.
