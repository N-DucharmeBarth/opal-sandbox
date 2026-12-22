Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §8.1 "adapter removed"; §5.6 random effects; invariants 4, 5).

## Goal

Run the portable object workflow on the new engine for every configuration. The 0.2.0 engine, the adapter and the 0.2.0 call form are removed afterwards by #{{N3}}; downstream functions are ported by #{{N4}}-#{{N6}}.

## Scope

* `opal_obj(setup, ...)` dispatches on `setup$engine` (`"event_walk"`) and builds the new engine's tape; `opal_fit()`, `opal_mcmc()`, `opal_multistart()`, phases (`opal_phases()`, with #281's rule), `opal_profile()`, `opal_sensitivity()`, `opal_residuals()`, `opal_compare()`, `opal_data_weights()`, `opal_save()` / `opal_read()` work on new-engine objects.
* Until #{{N3}} merges, the 0.2.0 engine still serves v6 objects and the 0.2.0 call form; new-engine objects carry contract v7 from #{{S0}}. Projections, plots, sensitivity and validation work on new-engine objects once #{{N4}}-#{{N6}} merge (`dev` is unreleased meanwhile).
* `cfg$legacy` is removed (CONFIG-SPEC §8.4); `opal_from_legacy()` writes tables only; the `setup_legacy_recomputed` path goes; configurations no longer reach the adapter.
* Table-keyed `init_from()`: a data-frame method keyed by quantity, parameter, version, target, group and index (#242 review D1), alongside the list method for 0.2.0 names.
* `opal_globals()` covers the new engine for MCMC workers.
* Benchmark harness (`tests/testthat/helper-*.R`, `dev/run-benchmark-ab.R`) builds configurations through `opal_setup()` and the new engine, with the 0.2.0 path kept as a reference, so `benchmark.yaml`'s timing A/B measures the new engine.
* Keep the 0.2.1-0.2.2 behaviours (milestone 1 hand-off): the random-effect start check only for unfitted objects; refits start from the configured random effects; `makeadfun_args` restrictions; the bounded runtime cache (`opal_clear_cache()`, #270).

## Acceptance

* `opal_fit()`, `opal_mcmc()`, `opal_multistart()`, phases, profile, save/read, data weights and `init_from()` on a new-engine object of each bundled model give results equal to the 0.2.0 object's (tolerances as #{{E4}}).
* `opal_fit(newton_steps = )` polishes new-engine fits with the exact Hessian as it does on the 0.2.0 engine: same steps, same stopping reason and the same final maximum gradient on each bundled model (and on random-effect models once #{{R1}} merges).
* No configuration reaches the adapter; no reference to `cfg$legacy` in the package.

## Dependencies

#{{E4}}; after #281 merges (both touch `R/opal-phases.R`).

## Design note

Invariants 4, 5; principle 1 (setup output stays internal).
