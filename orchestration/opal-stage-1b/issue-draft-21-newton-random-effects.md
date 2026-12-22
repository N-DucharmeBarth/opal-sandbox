Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §5.6 "process error and random effects"; follows #178 and #281). Not on the stage 1b critical path.

## Context

`opal_fit(newton_steps = )` (#178) polishes a fit after `nlminb()` with Newton steps on RTMB's exact Hessian: bounded, step-halving, stopping at a maximum gradient of 1e-8 or when the Hessian is not positive definite. It is opal's equivalent of ADMB's `-hess_step` (documented for SS3 in nmfs-ost/ss3-doc#131), with bounds and safeguards ADMB lacks.

For models with random effects it is skipped with a warning (`.opal_optimise_check_args()`): the marginal (Laplace) objective has no exact Hessian on the tape. #281 makes phased random-effect fits routine, and DESIGN §5.6 makes state-space estimation a design requirement, so these fits will more often stop with a maximum gradient above `opal_check()`'s tolerance.

## Goal

Newton steps for random-effect models on the marginal objective, using a finite-difference Hessian of its gradient (`stats::optimHess()` on `obj$fn`/`obj$gr`, as TMB users do).

## Scope

* `.opal_newton_polish()` takes a Hessian function: exact (`obj$he()`) for fixed-effect models, finite differences of `obj$gr()` for random-effect models; the same bounds, KKT holding, step-halving and stopping rules.
* The inner (random-effect) optimisation at each step starts from the previous step's mode, so the result does not depend on evaluation history (#232 note).
* The record in `fit$diagnostics$optimisation$newton` says which Hessian was used.
* Remove the warning; document the cost (one finite-difference Hessian per step, about 2 x the number of fixed effects gradient evaluations).

## Acceptance

* On the Opakapaka random-effects example (phased-estimation article), `newton_steps = 5` brings the maximum gradient below `opal_check()`'s tolerance from a stopped `nlminb()` pass, and never raises the objective.
* The finite-difference Hessian agrees with `sdreport()`'s Hessian of the fixed effects within a stated tolerance.
* Fixed-effect fits unchanged (same steps, same result).
* Timing on the largest bundled random-effect configuration reported in the PR.

## Dependencies

#281 (both touch the fit and phases code). Independent of the engine issues; works on either engine.

## Design note

§5.6 (random effects on the same model); invariant 2 (no tape change); principle 2 (cost measured, documented).
