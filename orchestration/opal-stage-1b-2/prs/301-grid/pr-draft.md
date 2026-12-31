> Replaced by `../301-profiles-grid-mcmc/pr-draft.md`: profiles, grid and MCMC are one pull request.

# `opal_grid()` on the new engine (part of #301)

## What this changes

Second step of part C of #301. `opal_grid()` works for a model set up with `opal_setup(cfg, engine = "event_walk")`. The default stays `engine = "0.2.0"`, and grids are the same as before there.

On the new engine a scenario is a whole configuration, because a model is changed in its configuration only:

```r
low <- parameter_values(x$config, "steepness", init = 0.7)
grid <- opal_grid(x, scenarios = list(base = x$config, low = low))
```

* Each scenario is set up with `opal_setup()` and fitted with the `control` of `x`. Its phases are those of its own configuration.
* A list of `opal_update()` arguments, the form for 0.2.0's engine, is an error before anything is fitted. It says what to write instead.
* A message of the set-up that several scenarios share is given once.
* A scenario in which nothing is estimated is evaluated and checked, not fitted. `opal_check()` of such a model no longer fails with an error of RTMB on the new engine.
* Each scenario is named before what it says: `opal_grid(): scenario 'low' (2 of 2)`.
* With `directory`, a scenario that was fitted before is found without building the model again. It is still set up, which takes seconds for a large model.
* A point of a profile cannot be `x`, because the scenarios would not have what it holds.

`opal_compare()` now also names a different `length_grid_tails` (what becomes of fish beyond the length grid) among the rules in which fits differ.

`dev/CONFIG-SPEC.md` has the new errors and messages, marked *(proposed)*.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - `opal_grid()` works on models of the new engine (`opal_setup(engine = "event_walk")`). There every scenario is a configuration, for example `list(base = x$config, low = parameter_values(x$config, "steepness", init = 0.7))` (#301).

On both engines:

* A `directory` in which no file can be written is an error before the first fit. Before, every scenario was fitted and then lost.
* When a checkpoint cannot be written later, the fit is kept, with a warning.
* A checkpoint that is damaged or belongs to another scenario names its file and what to do.
* Configurations given to a grid of 0.2.0's engine are refused before the first fit, with the way to the new engine.
* A grid prints a short table instead of the whole list.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* A script with scenarios for 0.2.0's engine stops on the new one, with the way out in the message.
* Phases that were given to `x` with `opal_update()` are not used for the scenarios. They have to be in the configurations.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (below)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

The whole suite with `NOT_CRAN=true`: 204 files, 53,722 expectations passed, none failed, 44 tests skipped (extended tests, or no library of opal 0.2.1). The extended tests of ten files that this change touches or affects, and the comparison with opal 0.2.1, were run too: none failed or skipped.

New: `test-grid-v7.R` (about 20 s): a grid against 0.2.0's engine, settings and phases, refused and failing scenarios, models without estimates, checkpoints, messages, and a directory that takes no file. The specification tests on grids (`test-spec-301-grid.R`) are added and pass. Of 32 mistakes made on purpose, 29 were noticed at first and 3 after additions to the tests.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Gqj1Egw1SmvZ8DR8H
