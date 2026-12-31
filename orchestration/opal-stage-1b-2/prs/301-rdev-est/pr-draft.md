# Recruitment deviations are `rdev_est` on the new engine (part of #301)

## What this changes

On the new engine (`opal_setup(cfg, engine = "event_walk")`) the vector of recruitment deviations is now called `rdev_est`, as decided by the project lead on 2026-12-30: in the parameter list, the map, the random effects, the phases, the bounds and the estimates. The engine of opal 0.2.0, which stays the default, keeps `rdev_y` and is unchanged.

* A fit of the new engine that was saved before this change gets the new name from `opal_read()`. Its report, estimates, comparison and start values are the same as before.
* `rdev_y` in phases on the new engine (`opal_phases()` or `opal_update(phases = )`) is an error that says: "On the new engine `rdev_y` is `rdev_est`."
* `opal_from_legacy(random = "rdev_y")` works as before, and the model has `rdev_est` on the new engine. A name in `random`, `map` or `phases` that is no parameter of opal 0.2.0 is now an error. Before, it was left out without a message: a map that should fix a vector under a wrong name left it estimated. For `rdev_est` the error says: "On the engine of opal 0.2.0 `rdev_est` is `rdev_y`."
* Names from the configuration (`recruitment_deviation[2003]`) do not change.

`dev/ENGINE-SPEC.md` R33 has the name as decided, and `dev/CONFIG-SPEC.md` names both.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - On the new engine (`opal_setup(engine = "event_walk")`) the recruitment deviations are `rdev_est` in the parameter list, the map, the phases and the estimates. On the default engine they stay `rdev_y`. Saved fits of the new engine get the new name from `opal_read()` (#301).
> - `opal_from_legacy()` stops at a name in `random`, `map` or `phases` that is no parameter. Before, it left the name out without a message, so that, for example, a vector that `map` should fix under a wrong name was estimated (#301).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

Objective and gradient at the starting values of six models, and the estimates, standard errors and terms of the objective of three fits, are identical to the last bit.

## What could go wrong

* A script for the new engine that uses `rdev_y` in phases stops, and the message names `rdev_est`. A script that reads `fit$fit$parameters$rdev_y` of such a fit gets `NULL` without a message.
* A saved fit has to be read with `opal_read()`. An object taken from a file with `readRDS()` stops in every function that checks its object, also `summary()` and `print()`; the message says that saving it with `opal_save()` and reading it with `opal_read()` mends that.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (below)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

The whole suite with `NOT_CRAN=true`: 202 files, 53,662 expectations passed, none failed, 44 tests skipped (extended tests, or no library of opal 0.2.1). The extended tests of ten files that this change touches or affects, and the comparison with opal 0.2.1, were run too: none failed or skipped. After that #303 was merged in, with the new name in its tests; eight test files that both concern were run on the result (1,294 checks, none failed).

New: `test-rdev-est.R` (about 14 s): the name of each engine in every place, the import, the errors, a stored fit, and the messages that read the deviations on both engines. In the existing tests, also the specification tests of the new engine, only the name changes; no expected value does. Of 40 mistakes made on purpose, 34 were noticed at first and 5 after additions to the tests; one changed nothing, and that code was removed.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Gqj1Egw1SmvZ8DR8H
