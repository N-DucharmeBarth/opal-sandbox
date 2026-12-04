# Phased estimation 2/4: fit fixed-effect models in phases

Sub-issue of #<phased estimation>. Depends on P1 and on the optimisation
diagnostics sub-issues D2 and D3 (per-phase timing and gradient).

## Change

- [ ] In `.opal_optimise()`, for each phase: the object's `map` with the
      elements not free in the phase set to `NA`, the parameters at their
      current values (starting values, then the previous phase's
      estimates), `n_passes` `nlminb` passes on the free elements with the
      matching subset of `x$bounds`, estimates copied back.
- [ ] The last phase estimates the full layout; its result is attached with
      `opal_attach_fit()` and checked as now. #178's Newton polish runs once,
      after the last phase.
- [ ] Per-phase record in `x$fit$diagnostics$optimisation$phases`: free
      parameter names, `nlminb` results per pass, objective, max gradient
      and elapsed time at the end of the phase.
- [ ] A single phase takes exactly the current code path: same `opt`, same
      `fn`/`gr` evaluation counts, same tape.
- [ ] Models with random effects and more than one phase error in this PR
      ("not yet supported"; P3 lifts it).
- [ ] Document in `opal_fit()` details, NEWS.

## Tests

* `phases = NULL` and all-ones give results identical to the current
  `opal_fit()`.
* Elements not free in a phase keep their values through that phase.
* A two- or three-phase Opakapaka fit reaches the one-phase optimum
  (objective within tolerance) and passes `opal_check()`.
* Per-phase records present and consistent with the passes.

## Hosted check

Benchmark smoke dispatch on the branch: `opaka_fit` and the other counts
unchanged (the default is one phase).
