Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §8.1 "adapter removed"; §5.6 random effects; invariants 4, 5).

## Goal

Run the portable object workflow on the new engine for every configuration, and take the stage 1a adapter off the engine's path.

## Scope

* `opal_obj(setup, ...)` dispatches on `setup$engine` (`"event_walk"`) and builds the new engine's tape; `opal_fit()`, `opal_mcmc()`, `opal_multistart()`, phases (`opal_phases()`, with #281's rule), `opal_profile()`, `opal_sensitivity()`, `opal_residuals()`, `opal_compare()`, `opal_data_weights()`, `opal_save()` / `opal_read()` work on new-engine objects.
* The internal 0.2.0 view (#{{B3}}): the 0.2.0 data list and report fields for one-partition models, built off the tape, so projections, plots, MSY and validation keep working unchanged until stages 2-3.
* The 0.2.0 engine stays, frozen, for v6 objects and the 0.2.0 call form `opal_obj(data, parameters, map)` (#{{B1}}); new-engine objects carry the development contract label from #{{S0}}.
* `.opal_adapter()` no longer feeds any engine (its builders move into the 0.2.0 view); `cfg$legacy` is removed (CONFIG-SPEC §8.4); `opal_from_legacy()` writes tables only; the `setup_legacy_recomputed` path goes.
* Table-keyed `init_from()`: a data-frame method keyed by quantity, parameter, version, target, group and index (#242 review D1), alongside the list method for 0.2.0 names.
* `opal_globals()` covers the new engine for MCMC workers.
* Benchmark harness (`tests/testthat/helper-*.R`, `dev/run-benchmark-ab.R`) builds configurations through `opal_setup()` and the new engine, with the 0.2.0 path kept as a reference, so `benchmark.yaml`'s timing A/B measures the new engine.
* Keep the 0.2.1-0.2.2 behaviours (milestone 1 hand-off): the random-effect start check only for unfitted objects; refits start from the configured random effects; `makeadfun_args` restrictions; the bounded runtime cache (`opal_clear_cache()`, #270).

## Acceptance

* Every exported function that takes a fitted object runs on a new-engine object of each bundled model, with results equal to the 0.2.0 object's (one test per function; tolerances as #{{E4}}).
* Saved v6 fits read and refit on the 0.2.0 engine, unchanged.
* No engine input comes from the adapter; no reference to `cfg$legacy` in the package.

## Dependencies

#{{E4}}; after #281 merges (both touch `R/opal-phases.R`).

## Design note

Invariants 4, 5 (v6 fits never reinterpreted); principle 1 (setup output stays internal). Stages 2 and 3 retire the 0.2.0 view.
