# Phased estimation: a `phases` setting alongside `map`

## Context

Work on #178 (the stored Opakapaka fit misses the gradient check) is under
way. It adds an optional, bounded Newton polish after the `nlminb` passes
(`opal_fit(newton_steps = )`). Phasing is independent of that fix; when both
exist, the polish runs once, after the last phase, on the parameters free in
that phase (it is fixed-effect only, so it is skipped when the last phase has
random effects).

## Problem

`opal_fit()` estimates every parameter the map leaves free at once, from the
starting values. For larger or less well-conditioned models (the SS3 and
MFCL conversions in particular) a fit from poor starting values can wander
or stop at a worse minimum, and the usual remedy in stock assessment,
estimating parameters in phases (scale first, then selectivity, then
recruitment deviations and so on), is only available by hand: several
`opal_obj`s with different maps, refitting and copying `opt$par` back into
`parameters` between them.

## Proposal

A `phases` setting on the `opal_obj`, shaped like `map`, that says in which
phases each estimated element is free.

### Specification

* **Default (cumulative, ADMB-style).** `phases` is a named list like `map`:
  each entry has the length (and `dim`) of the parameter, and holds a
  positive integer `k` for each estimated element, meaning "fixed at its
  current value in phases `1, ..., k - 1`, estimated in phase `k` and every
  later phase". Elements fixed by `map` (`NA`) are `NA` here. Parameters
  omitted from `phases` are in phase 1. With `phases = NULL` (the default)
  everything is in phase 1, so there is one phase and `opal_fit()` behaves
  exactly as now.
* **Explicit phase sets (general form).** A list with one entry per phase,
  each a map-shaped named list of logicals saying which elements are free in
  that phase. This lets a parameter be estimated in phase 1, fixed in
  phase 2 and estimated again in phase 3. The cumulative form is a special
  case and is converted to this form internally, so there is one code path.
* **Validation.**
  * Elements that share a `map` factor level must have the same phase(s).
  * The last phase may leave elements fixed that the map estimates, with a
    warning naming them. The fit is still attached with the object's `map`,
    so those elements appear in `opt$par` at the values the earlier phases
    gave them, and the gradient check and Hessian in `opal_check()` cover
    them: their gradients are usually not zero, so the check usually fails.
    The warning says so and recommends fixing an element in `map` instead
    when it is meant to stay fixed at the reported optimum.
  * Phase numbers are contiguous from 1, and every phase frees at least one
    element.
  * Random-effect parameters (`random`) can be free only in the last phase,
    and if any element of a random parameter is free there, all of them must
    be. In earlier phases they are held at their current values (normally
    the starting values, e.g. zero deviations) and dropped from that phase's
    `random`, so the earlier phases are fixed-effect fits and the Laplace
    approximation is used only in the last. An error if a random parameter
    is free in an earlier phase. Leaving a random parameter fixed in the
    last phase falls under the warning above.

### Where it lives

* Stored on the `opal_obj` like `map`: an argument of `opal_obj()` and
  `opal_update()`, saved with the object, validated in
  `.opal_obj_parameters()` / `validate_opal_obj()` and printed by
  `summary()`.
* Like `control`, it is an optimisation setting, not part of the objective:
  it does not enter `.opal_obj_identity()`'s `target` hash, and changing it
  does not clear an existing fit. (The fit hash still changes when a refit
  lands on a different optimum.)
* `opal_fit()` reads it from the object; no new `opal_fit()` argument is
  needed.

### Behaviour of `opal_fit()` / `.opal_optimise()`

* For each phase: build the phase's map (the object's `map`, with the
  elements not free in this phase set to `NA`) and its `random` (the
  object's `random` in the last phase, none before), with the parameters at
  their current values (the starting values, then the previous phase's
  estimates), run `n_passes` `nlminb` passes on the free elements with the
  matching subset of `x$bounds`, and copy the estimates back (including the
  random effects' last inner-optimisation values, from `last.par.best`).
* The final point is expanded to the object's full layout (elements fixed
  in the last phase at their held values) and attached with
  `opal_attach_fit()`, and `opal_check()` runs on the full model.
* Record per phase in `x$fit$diagnostics$optimisation$phases`: the free
  parameter names, the `nlminb` results of each pass, the objective and
  max gradient at the end of the phase (and the elapsed time, if the
  optimisation-diagnostics issue lands first).
* With a single phase the code path must give the same `opt`, the same
  number of `fn`/`gr` evaluations and the same tape as now, so the
  benchmark counts (`opaka_fit`, fit-count gate from #174) do not move.

### Tests

* `phases = NULL` and an all-ones `phases` give results identical to the
  current `opal_fit()`.
* Cumulative and the equivalent explicit form give the same result.
* Elements not free in a phase keep their values through that phase.
* A two-phase Opakapaka fit reaches the same optimum as the one-phase fit
  (objective within tolerance) and passes `opal_check()`.
* A last phase that leaves an element fixed warns, names the element, keeps
  its value and attaches a fit in the object's full layout.
* A model with random effects in the last phase only matches the one-phase
  random-effects fit (objective within tolerance); random effects free in
  an earlier phase error.
* Validation errors: shape mismatch, shared map level with different
  phases, gaps in phase numbers, random effects free before the last
  phase or only partly free in it.
* `save_opal_fit()` / `opal_read()` round-trip keeps `phases`.

## Open questions

* Should `n_passes` (and `control`) apply to every phase, or only to the
  last, with intermediate phases using one pass? The proposal applies it to
  every phase; per-phase values could be added later.
* When the last phase leaves elements fixed, should `opal_check()` leave
  them out of the gradient check (as the KKT mask in the optimisation
  diagnostics issue does for elements at a bound) rather than fail? The
  proposal keeps the check on the full map and relies on the warning.
* Should random effects also be allowed in earlier phases (Laplace fits in
  every phase from the one where they are introduced)? The proposal limits
  them to the last phase, which keeps earlier phases cheap.
* Each phase builds a new `MakeADFun` (the map changes the tape). For the
  large conversions this costs a few seconds per phase. An alternative is a
  single tape with the fixed elements held through `nlminb` bounds
  (`lower == upper`), which `nlminb` does not support cleanly; the proposal
  uses one tape per phase.
* Helpers to build `phases` from parameter names (e.g.
  `opal_phases(log_B0 = 1, par_sel = 2, rdev_y = 3)`, with all elements of a
  parameter in the same phase) would cover most uses; worth adding with the
  first version?

## Suggested order

Start after #178 and the optimisation diagnostics issue, whose timing and
gradient code the per-phase records reuse. Each step is one PR:

1. **Storage and validation only.** `phases` in `opal_obj()`,
   `opal_update()`, validation, `summary()`, save/read round-trip, and the
   conversion of the cumulative form to explicit phase sets. `opal_fit()`
   ignores it, so nothing changes in fitting.
2. **Fixed-effect phasing.** The phase loop in `.opal_optimise()`, the
   per-phase records, the warning for a last phase that leaves elements
   fixed, and the Newton polish after the last phase. Check that a single
   phase gives identical results and benchmark counts (smoke dispatch).
3. **Random effects in the last phase.**
4. **Helpers and documentation.** `opal_phases()` if wanted, and a
   vignette example (for instance a phased fit of one of the converted
   models from poor starting values).
