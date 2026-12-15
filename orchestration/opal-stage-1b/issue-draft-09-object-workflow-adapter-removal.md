Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §8.1 "adapter removed"; §5.6 random effects; invariants 4, 5).

## Goal

Run the portable object workflow on the new engine for every configuration, and remove the stage 1a adapter.

## Scope

* `opal_obj(setup, ...)` builds the new engine's tape; `opal_fit()`, `opal_mcmc()`, `opal_multistart()`, phases (`opal_phases()`, with #281's rule), `opal_profile()`, `opal_sensitivity()`, `opal_residuals()`, `opal_compare()`, `opal_data_weights()`, `opal_save()` / `opal_read()` work on new-engine objects.
* The 0.2.0-shaped report fields for one-partition models (#{{B3}}), so projections, plots, MSY and validation keep working unchanged.
* The 0.2.0 engine stays, frozen, for v6 objects and the 0.2.0 call form `opal_obj(data, parameters, map)` (#{{B1}}); new-engine objects carry the development contract label from #{{S0}}.
* Remove `.opal_adapter()` and `cfg$legacy` (CONFIG-SPEC §8.4); `opal_from_legacy()` writes tables only; the `setup_legacy_recomputed` path goes.
* Table-keyed `init_from()`: a data-frame method keyed by quantity, parameter, version, target, group and index (#242 review D1), alongside the list method for 0.2.0 names.
* `opal_globals()` covers the new engine for MCMC workers.

## Acceptance

* Every exported function that takes a fitted object runs on a new-engine object of each bundled model, with results equal to the 0.2.0 object's (one test per function).
* Laplace inner state independent of evaluation history: `obj$fn(par)` on a random-effects model is the same after any earlier sequence of evaluations as on a fresh runtime (#232 note).
* Saved v6 fits read and refit on the 0.2.0 engine, unchanged.
* No reference to the adapter or `cfg$legacy` in the package.

## Dependencies

#{{E4}}; after #281 merges (both touch `R/opal-phases.R`).

## Design note

Invariants 4, 5 (v6 fits never reinterpreted); principle 1 (the setup output stays internal). Stage 2 and 3 retire the 0.2.0-shaped report.
