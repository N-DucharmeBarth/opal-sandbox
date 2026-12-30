# #301 B3: estimates by name, data weights, comparisons, start values

Base: opal `dev` c8b95748. Branch `301-names`, pushed to the fork as `tmp-301-names`.

## Plan

1. Names. `R/opal-names-v7.R` turns the rows of the configuration's `parameters` table that the
   model uses into the table of elements that `R/opal-names.R` already works with. All that
   follows (one row per estimate, table values, standard errors, labels at bounds, messages) is
   the code of both engines.
2. `opal_estimates()` and `opal_data_weights()` refuse a `cfg` that is not the fit's
   (`opal_config_mismatch`), by the hash of the configuration that identifies the object.
3. `opal_data_weights()`: one table of terms, filled by a reader per engine.
4. `opal_compare()`: engine, rules and forms that differ; estimates matched by their table keys.
5. `init_from()`: from the elements of a fit of the new engine to the rows of `cfg`.
6. Tests, mistakes on purpose, documentation, `_test-times.csv`, the two slow tests.

## Proposals *(proposed; the orchestrator rules)*

**1. Fits whose data or rules differ.** Each of the seven terms of the objective is compared on
its own. A term of two fits can be compared when what it is made of besides the estimates is the
same: its observations, their SD or sample size, distribution, weight and the form of its
constants; for the priors, the priors. The totals can be compared (`delta`) only when all seven
can. Otherwise `delta` is `NA` and a message names the terms. `what = "objective"` shows the
seven terms. Fits of 0.2.0's engine alone are tabulated as today.

**2. Names of `opal_report()`.** Only `objective_terms` and its seven names, which one table in
the code lists beside 0.2.0's (`lp_*_w`). No other name of the report is read.

**3. One name for an estimate at a bound.** The label (`B0`, `cpue:catchability`) is the name on
both engines, in `opal_check()` (`metrics$at_bounds$label`), `summary()`, the warnings and
`opal_estimates()`. The engine's name stays beside it (`parameter`, `engine_name`), as on 0.2.0's
engine. `get_bounds()` takes a runtime, which has no configuration: its rows are in the order of
`opt$par` and keep the engine's names.
