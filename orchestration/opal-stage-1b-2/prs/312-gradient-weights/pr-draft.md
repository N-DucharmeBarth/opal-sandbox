# The gradient that decides, and data weights with random effects (#312)

## What this changes

Part of #312.

* **`opal_compare()` and `opal_multistart()`**: `max_gradient` is now the largest gradient of the parameters that no bound holds, by which `opal_check()` judges a fit. Before, a parameter at its bound showed a gradient of 1.006 in a fit that had converged to 1e-14. The new column `at_bounds` counts the parameters that a bound holds; `summary()` names them. The raw gradient stays in `opal_compare(what = "diagnostics")` as `max_gradient_opt`. The names of `opal_multistart()`'s columns that `summarise` may not use now include `at_bounds`.
* **`opal_data_weights()`** works on fits with random effects, on both engines. Its terms are those of the joint objective at the fitted random effects, and the shares are of their sum *(proposed)*. The fit minimises another number, with the random effects integrated out; the printout gives both, and the help says not to compare the shares with those of a penalised fit.

No fit changes.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - `opal_compare()` and `opal_multistart()` show as `max_gradient` the gradient that decides whether a fit converged, without the parameters held at a bound, which the new column `at_bounds` counts. `opal_data_weights()` works on fits with random effects, by the terms of the joint objective at their fitted values (#312).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

No fit changes. `max_gradient` in the tables of `opal_compare()` and `opal_multistart()` is another number where a parameter is at its bound, as described above.

## How it was checked

`test-gradient-and-weights.R` (33 checks): the recruitment term by hand, the sum against the tape's joint objective, both engines alike. Two tests that stated the refusal, and two on the names of columns, now state the new behaviour. 2 deliberate mistakes, both noticed. Whole suite at 25e26dbf, with `dev` 250cbafb merged in: 225 files, 56,565 checks, no failure; one error in `test-mcmc-processes-v7.R`, which needs the installed package and comes on every branch when the tests run from source. `R CMD check` without tests, vignettes and manual: 2 NOTEs that were there before.

## What could go wrong

* A script that reads `max_gradient` for the raw gradient finds it as `max_gradient_opt` in `opal_compare(what = "diagnostics")`.
* `at_bounds` can no longer be the name of a column of `summarise` in `opal_multistart()`.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without tests, vignettes and manual, the tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (four tests stated the old behaviour and now state the new one, with the reason above)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GkGazF6ojDRRQzUqS
