# One-step-ahead residuals on the new engine (#312, first part; #415)

## What this changes

`opal_osa()`, `plot_osa_residuals()` and `plot_osa_sdnr()` work on fits of models set up with `engine = "event_walk"`. The calculations came with #300; this is the function for users, with its table, messages, expected time and help. Residuals of the 0.2.0 engine do not change, and no fit changes.

* **Table.** A row for every index value and composition bin of the data, also those that the fit does not use, with the reason where there is no residual.
* **Choice.** `fleets` and `years` calculate a part. Each residual is still given all observations before it, so the numbers are the same.
* **Time.** For a model with random effects opal says how long it will take before it starts, and then once a minute how far it is. *(proposed)* Above `max_hours`, 24 by default, it stops before the calculation.
* **Averaged catchability (#415, #444).** The first value of a catchability that is a random effect without an informative prior only informs that catchability. It is left out with this reason and given to all the others. Before, it took 40,000 steps and was called an extreme outlier, and values of other indices before it could not be calculated. *(proposed)* opal's own wide default prior counts as none here; a prior of the user gives the value a residual.
* **Memory (#411).** Every tape made for residuals uses opal's memory saving and leaves the settings of TMB as they were.

## What is different from the 0.2.0 engine

* Observations are in order of time, the values of all indices together; 0.2.0 takes the rows as they stand. With random effects and several indices the residuals of an index differ for that reason (by up to 0.53 in a small model). With the rows in order of time the engines agree within 5e-6 (test).
* `observed` and `predicted` of compositions are proportions, as in the likelihood; `fish` has the whole fish of the residual.
* Rounding, weights and samples below one fish: as decided for #300.

## How it was checked

CHECKS

## Not in this pull request

Mean size, `opal_msy()`, `plot_prior_posterior()` and the selectivity messages (#390): the rest of #312.

## NEWS

* `opal_osa()`, `plot_osa_residuals()` and `plot_osa_sdnr()` work on models set up with `engine = "event_walk"`. The table of residuals has a row for every observation in the data, with the reason where there is no residual. New arguments `fleets` and `years` calculate a part, and for models with random effects the expected time is shown first; above `max_hours` nothing is started (#312, #415).
