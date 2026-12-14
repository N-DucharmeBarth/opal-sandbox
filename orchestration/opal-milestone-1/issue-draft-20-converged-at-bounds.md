Follow-up to #246 (data-driven defaults acceptance) and #270 (both touch R/opal-lifecycle.R).

## Problem

`opal_fit()`'s checks (`opal_check()`) pass a fit only when the raw maximum gradient is small. A fit whose optimum lies on a parameter bound satisfies the optimiser's first-order (KKT) conditions: the gradient is non-zero only in the direction of the active bound. Such a fit is converged, but today it fails the check. Found in #246's acceptance: io_yft with C2's double-normal selectivity converges (KKT gradient 6e-9) with one width slot at its bound of 7, and the check fails on the raw gradient.

## Proposal (project lead, 2026-12-14: follow what SS3 does)

* A parameter is "at a bound" when it lies within a small tolerance of its lower or upper bound (SS3 flags parameters within a set fraction of the bound range; state opal's tolerance, relative to the bound range).
* Convergence uses the gradient of the free parameters plus, for parameters at a bound, the condition that the gradient points out of the feasible range (KKT). The fit converges with status "converged at bounds".
* The fit object and `print()`/`summary()` list every parameter at a bound, and a warning names them (as SS3 writes warnings for parameters on bounds). `opal_check()` passes with that warning, it does not fail.
* `opal_sdreport()` and `opal_mcmc()` warn that standard errors or posteriors for parameters at bounds are unreliable.
* Fixing the parameter or changing its bounds stays the user's job; the message says how (`parameter_values(estimate = FALSE)` or new `lower`/`upper`).

## Acceptance

* io_yft with C2's forms (#246 run B) passes with a warning naming the width slot.
* A fit with an interior optimum is unchanged (no new message; same check result).
* A fit with a gradient pointing into the feasible range at a bound still fails.
* Tests for each case; no change to fitted values.

## Design note

DESIGN §2 (diagnostics visible, principle 3 messages); no change to the model or saved-fit contract.

Labels: bug or enhancement; milestone: 0.2.2 maintenance (after #270), or milestone 1 if preferred.
