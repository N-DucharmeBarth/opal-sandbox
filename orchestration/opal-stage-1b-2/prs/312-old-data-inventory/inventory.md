# What still reads the data list or the report of opal 0.2.0 (#312), 2027-01-02

The issue asks that nothing outside `opal_from_legacy()` reads them. This is the state with `dev` 250cbafb, #311 part 2, all parts of #312, #390 and the likelihood per fleet merged together (a throwaway merge, not pushed). No code was changed.

**In short: on objects of the new engine nothing reads them any more, except one place that #361 repairs. What is left is the old engine itself and the old half of functions that serve both, and goes with #309. It cannot pass before #309. Three things have no issue yet (below).**

## How it was looked for

* **In the code** (`reads.R`): every function that takes an element with a name of 0.2.0's data list (of Opakapaka) from something called `data`, or of its report from something called a report, or calls `.opal_data_of()`: 110 functions. A reading under another name is not found this way.
* **While running** (`reads-on-new-objects.R`): `.opal_data_of()` stops on an object of the new engine, but some messages swallow errors, so a stop can be hidden. All functions that work on new objects were run, with every such call recorded, on small models. The two reports have no name in common, so a field of the old one read from the new one would be `NULL`.

## What is left

| What | Where | Goes with |
|---|---|---|
| **The engine of 0.2.0:** `opal_model()`, `do_dynamics()`, selectivity, harvest rates, lambdas, priors, growth checks, length grid, starts, validation, its tape | `model.R`, `dynamics.R`, `selectivity.R`, `lambdas.R`, `priors.R`, `growth.R`, `length-grid.R`, `parameters.R`, `composition-no-catch.R`, parts of `opal-object.R` and `opal-validation.R` | #309 |
| **The adapter** that makes a data list of a configuration for `engine = "0.2.0"` | `.opal_adapter*()` in `opal-legacy.R` and `opal-setup.R` | #309 |
| **The old half of functions for both engines.** Each has its half for new objects; the old one is deleted | `opal_catchability()`, `opal_compare()` (terms, rules), `opal_data_weights()`, `opal_estimates()` and names, `init_from()`, `opal_msy()`, `opal_osa()`, `opal_profile()`, `plot_prior_posterior()`, `plot_composition()`, `plot_mean_size()`, all plots of the stock, `opal_check()`, `opal_diagnose()`, `opal_posterior()` | #309 |
| **Projections:** `opal_project()`, `project_dynamics()`, `project_rec_devs()`, `project_selectivity()`; `get_cor_pairs()`. Refused on new objects | `projections.R` | #310 |
| **Bias adjustment and `opal_tune_sigma_r()`.** Refused on new objects in `dev`, working on #361's branch | `bias-adjustment.R`, `tune-sigma-r.R` | #361, then #309 for the old half |
| `get_par_table()`. Refused on new objects | `opal-estimates.R` and others | #398: `opal_estimates()` replaces it, it goes with 0.3.0 |
| **The import** | `.opal_legacy_*()`, `opal_from_legacy()` | stays, as the issue says |

## Found

1. **One read on new objects, hidden.** `.opal_inform_sigma_r_estimated()` asks a new object for its data list at the start of every `opal_fit()`, `opal_profile()`, `opal_grid()` and `opal_multistart()`. The error is swallowed, so the message on an estimated `sigma_r` never comes on the new engine. On #361's branch (127db977) it is repaired: the same run there has no such read.
2. `.opal_bias_engine_inputs()` puts inputs of the new engine into the shape of the old data list, for the messages on the bias adjustment at `opal_setup()` and, in `dev`, at the start of a fit. On #361's branch only `opal_setup()` still uses it. It can go with #309.

## Without an issue

* **Exported functions that take a data list and no object:** `prep_lf_data()`, `prep_wf_data()`, `get_parameters()`, `get_priors()`, `evaluate_priors()`, `get_lambdas()`, `get_harvest_rate()`, `do_dynamics()`, `opal_model()`. They are not in the table of the gate, because they see no object. #309 should say for each whether it is removed, or becomes internal for the import (`prep_lf_data()` and `prep_wf_data()` are used by the adapter; `opal_from_legacy()` takes lists that users made with them).
* **`opal_par_index()`** is refused with the label #311, and the last part of #311 leaves it so. It needs a home: #398, or removal.
* **Bundled inputs in the old shape** (`opaka_quickstart_inputs()`, `opal_example_inputs()`), and five vignettes that read a data list or a report, or prepare one: `quickstart`, `assessment-tools`, `projections`, `seasonal-cpue-impact`, `io-yft-ss3-comparison`. Also `inst/scripts/run_model.R`, and articles and scripts under `dev/` and `data-raw/`.

## The test itself

There is already a test that no function reads `$data` of an object past `.opal_data_of()` (`test-opal-gate.R`). *(proposed)* With #309, when `.opal_data_of()` is removed, replace it by one that no function outside the import takes an element with a name of the old data list or report; `reads.R` does that in a few seconds. Until then a test that runs the functions on a new object with the calls of `.opal_data_of()` recorded, as here, would find a hidden read; it belongs to #361, whose branch passes it.
