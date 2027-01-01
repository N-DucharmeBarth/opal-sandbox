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

* **By hand:** with the stock known and catchability averaged, the residuals of an index are those of a normal distribution whose mean is the weighted mean of the values before; also with a prior, and with two catchabilities of which the second starts later.
* **Against the 0.2.0 engine:** index residuals and predicted proportions of Opakapaka at the same estimates (1e-8); with random recruitment index and composition residuals of a small model (test: 1e-4; the largest index difference was 5e-6).
* **On simulated data where the model is true** (8 years, one index, two fleets, random recruitment, averaged catchability; true fixed effects), 245 data sets:

| Residuals | Number | Mean | SD | Beyond 1.96 |
|---|---|---|---|---|
| Index, catchability averaged | 1,715 | 0.03 | 1.01 | 5.7% |
| Index, catchability known | 1,960 | 0.01 | 1.01 | 4.9% |
| Multinomial, 20 fish | 23,680 | 0.01 | 1.00 | 4.9% |
| Dirichlet-multinomial, 20 fish | 7,675 | 0.01 | 0.99 | 4.6% |

  A standard normal has 0, 1 and 5.0%.
* **Several recruitment deviations** (two or three, against exact integration, with strong outliers and weak year classes): none of about 5,800 composition residuals was off by more than 0.14. Starting the calculation from other values, tried as a check, does not find wrong residuals, so there is no such check; the help says what is known.
* Whole suite: 217 files, 55,526 checks, 0 failures, plus the 48 of `test-mcmc-processes-v7.R` with this version installed. The three tests added after that run pass. `R CMD check` (without the tests): 2 NOTEs, neither about this code. 14 deliberate mistakes: 3 were not noticed at first and have a test now.

## Not in this pull request

Mean size, `opal_msy()`, `plot_prior_posterior()` and the selectivity messages (#390): the rest of #312.

## NEWS

* `opal_osa()`, `plot_osa_residuals()` and `plot_osa_sdnr()` work on models set up with `engine = "event_walk"`. The table of residuals has a row for every observation in the data, with the reason where there is no residual. New arguments `fleets` and `years` calculate a part, and for models with random effects the expected time is shown first; above `max_hours` nothing is started (#312, #415).
