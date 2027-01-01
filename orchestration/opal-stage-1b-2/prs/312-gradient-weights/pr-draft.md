# The gradient that decides, and data weights with random effects (#312)

* **`opal_compare()` and `opal_multistart()`**: `max_gradient` is now the largest gradient of the parameters that no bound holds, by which `opal_check()` judges a fit. Before, a parameter at its bound showed a gradient of 1.006 in a fit that had converged to 1e-14. The new column `at_bounds` counts the parameters that a bound holds; `summary()` names them. The raw gradient stays in `opal_compare(what = "diagnostics")` as `max_gradient_opt`. The names of `opal_multistart()`'s columns that `summarise` may not use now include `at_bounds`.
* **`opal_data_weights()`** works on fits with random effects, on both engines. Its terms are those of the joint objective at the fitted random effects, and the shares are of their sum *(proposed)*. The fit minimises another number, with the random effects integrated out; the printout gives both, and the help says not to compare the shares with those of a penalised fit.

No fit changes.

## How it was checked

`test-gradient-and-weights.R` (33 checks): the recruitment term by hand, the sum against the tape's joint objective, both engines alike. Two tests that stated the refusal, and two on the names of columns, now state the new behaviour. 2 deliberate mistakes, both noticed. CHECKS

## NEWS

* `opal_compare()` and `opal_multistart()` show as `max_gradient` the gradient that decides whether a fit converged, without the parameters held at a bound, which the new column `at_bounds` counts. `opal_data_weights()` works on fits with random effects, by the terms of the joint objective at their fitted values (#312).
