# 186-phases-fixed: notes

Status: **not started** — waits for #182, #183 (and #185) to merge; uses
#193's `start` and #195's `verbose`. Written against the merged code, not
rebased across it ("Keeping collisions small").

## Design sketch (before the inputs merge; to be revised against them)

* Interpretation of `x$phases` is `.opal_phase_sets(x$phases, x$parameters,
  x$map, x$random)` from #185: a list of K named lists of logical vectors
  over every parameter (FALSE where the map fixes an element).
* `K == 1` (NULL, `list()`, all ones): `.opal_optimise()` takes exactly
  today's path (same `opt`, same evaluation counts, same tape). The phase
  loop is entered only when `K > 1`.
* Phase `k < K`:
  * map_k = `x$map` with the elements not free in phase k set to `NA`
    (factor levels kept for shared elements: `factor(ifelse(free, map, NA))`;
    parameters absent from `x$map` get a fresh factor `seq_along` with NA
    where held). Parameters at their current values: start values (or
    #193's `start`, mapped back to the parameter list), then the previous
    phase's estimates.
  * Tape: `MakeADFun` with map_k and the object's `makeadfun_args`, through
    the same constructor as `.opal_obj_make_runtime()` (refactor a small
    internal `.opal_make_adfun(x, parameters, map, random)` so phases do
    not duplicate it). Built as a transient object, not cached.
  * Bounds: `x$bounds` is in the full active order; subset to the phase's
    free active names (`.opal_expand_parameter_names()` on both layouts).
    Shared levels map one active element to many parameter elements, so
    match on the full layout's active names, not on positions.
  * `n_passes` nlminb passes with the effective control (open question in
    #184: every phase gets `n_passes`; proposal kept).
  * Copy back: `obj$env$parList(opt$par)` gives the full parameter list.
* Phase K: the object's own layout (`opal_rtmb(x, fresh = TRUE)` built with
  the current parameter values as start, i.e. the full-layout `object$par`
  taken from the parList), so the existing pass loop, the Newton polish
  (#178, once, after the last phase), `opal_attach_fit()` and
  `opal_check()` run unchanged on it. Simplest: feed phase K through the
  existing code path with `start` = the full-layout vector from the phase
  K-1 estimates (this is where #193's `start` plumbing is reused).
* Records: `x$fit$diagnostics$optimisation$phases[[k]]` = list(free =
  parameter names with any free element, passes = the pass records as
  #195/#182 shape them (incl. elapsed), objective, max_gradient (#183's
  helper) at the end of the phase). The top-level `passes` stay those of
  the last phase so existing consumers keep working.
* `verbose` (#195): a line per phase ("Phase k/K: n free parameters ...")
  before its pass lines.
* Random effects with K > 1: error "not yet supported" (#187 lifts it).
* `start` (#193) with phases: `start` is a full-layout vector; it sets the
  starting values for phase 1 (the held elements stay at `start`'s
  values). Test the combination.

## Tests planned

* NULL / all-ones: identical `opt` and fn/gr counts to the base commit.
* Held elements unchanged through their phases (compare parList after
  phase 1 with the start).
* Two/three-phase Opakapaka fit reaches the one-phase optimum (objective
  within tolerance), passes `opal_check()`.
* Per-phase records consistent with passes; `verbose` output per phase;
  `start` + phases; `newton_steps` + phases (polish once, last phase).
