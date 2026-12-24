# After a fit: one complete parameter table, and a one-page report

Asked for by the project lead, 2026-12-24.

## Today

Two functions cover parts of it, and neither has everything:

| | `get_par_table()` | `opal_estimates()` (#348) |
| --- | --- | --- |
| start value, bounds, gradient | yes | no (only `at_bound`) |
| standard error | no | yes |
| fixed parameters | `include = "all"` | no |
| names | engine names | readable names, fleet, year, age, index, engine name |

* The same element is `par_sel4` in one (its place among all elements) and `par_sel[2]` in the other (its place among the estimated ones).
* `get_par_table()` checks the gradient against 1e-4 and bounds by its own 2.5% rule; `opal_check()` uses 1e-3 and another rule. It takes the RTMB object, parameters, map and bounds one by one.
* `summary()` of a fit gives a few lines only. There is no report.

## 1. The table

`opal_estimates()` gets the missing columns:

* **what it is**: label, parameter, version or fleet, slot, **index**, year, age, unit, and both engine positions;
* **status**: estimated, random effect, shared (with which), or fixed; and for all, who set it (`origin`: user, default, data, preset);
* **values**: start, estimate, standard error, lower and upper bound, in the table's units;
* **fit**: gradient and its check, at a bound or not, by `opal_check()`'s rules.

An option, working name `fixed = TRUE`, adds the parameters that are not estimated; their standard error, gradient and check are empty. Estimated only stays the default. Long series (deviations, natural mortality at age) are shortened when printed, never in the data.

Standard errors follow #388: none when they are not valid, and the message says why.

`get_par_table()` stays for now and points to the new table; its removal is decided with the other old functions (#309).

## 2. The one-page report

A separate function, name to be decided (`opal_report()` and `opal_fit_report()` exist and return the model's quantities). It prints one page and returns its parts as a list:

1. the model: name, years, fleets, version of opal, number of estimated, random and fixed parameters;
2. did it converge: the results of `opal_check()`, with the reason when it fails;
3. the objective by data type, fleet, prior and penalty;
4. main results: B0, current depletion and fishing mortality, with standard errors where valid;
5. **parameters that need attention first**: at a bound, large gradient, no valid standard error, very uncertain, selectivity off the length grid (#390);
6. the table of part 1, with the same option for fixed parameters.

It computes nothing that is not already there without saying so (standard errors can take time; an option leaves them out).

## When

Stage 1b, with the outputs and plots (#311), so that it is built once, on the new engine.

## Acceptance

* Shown on Opakapaka and a multi-fleet model in the help.
* Every row of the model's parameters appears once with `fixed = TRUE`; values, bounds and gradient equal the engine's, by tests with shared, mirrored, fixed and random elements.
* Legacy fits without a configuration work, with engine names.
