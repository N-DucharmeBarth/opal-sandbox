# Profiles, jitter and several starts on the new engine (part of #301)

## What this changes

First step of part C of #301. For a model set up with `opal_setup(cfg, engine = "event_walk")`, four more functions work: `opal_profile()`, `plot_opal_profile()`, `opal_jitter()` and `opal_multistart()`. The default stays `engine = "0.2.0"`, and nothing changes there.

* **`opal_profile()`** gives the same objective at each value as 0.2.0's engine for the same model. The elements that are held keep their prior, their density and their bias adjustment, so the difference from the fit is 0 at the estimate.
* The conditional fits are stored without the configuration, which is that of the fit. For `opal_baseline` and 20 values the object is 39 MB in memory in place of 793 MB (0.2.0's engine: 223 MB). The profile took 11 minutes, on 0.2.0's engine 33. `opal_derived(x, "profile")$fits` gives whole objects as before. Each says in `pinned$at` which elements it holds, and `print()` shows them.
* The components of a profile are the terms of `opal_report(x)$objective_terms` (`prior`, `index`, ...), not 0.2.0's `lp_prior_w` and so on.
* **`opal_jitter()`** and **`opal_multistart()`** work as on 0.2.0's engine. The two engines have the parameters in another order, so the same `seed` gives other starts.

`dev/ENGINE-SPEC.md` R6 describes the stored point, marked *(proposed)*.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - `opal_profile()`, `plot_opal_profile()`, `opal_jitter()` and `opal_multistart()` work on models of the new engine (`opal_setup(engine = "event_walk")`). The conditional fits of a profile are stored without a copy of the configuration there; `opal_derived()` gives them whole (#301).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* A script that reads `x$derived$profile$result$fits` of the new engine directly finds points without their configuration (class `opal_point`), which no function of opal takes. `opal_derived()` is the way to them.
* A script that picks components of a profile by `lp_*_w` finds none on the new engine.
* A point is a model that its configuration alone does not describe: `opal_setup(point$config)` gives the model without the elements that are held.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (below)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

The whole suite with `NOT_CRAN=true`: 202 files, 53,530 expectations passed, none failed, 44 tests skipped (extended tests, or no library of opal 0.2.1). The extended tests of ten files that this change touches or affects, and the comparison with opal 0.2.1, were run too: none failed or skipped.

New: `test-profile-v7.R` (about 25 s): profiles, starts and their fits against 0.2.0's engine, also with shared, fixed and random deviations; stored points; a changed engine; points that fail or have nothing to estimate. The two tests on profiles of the specification (`test-spec-301-phases-profile.R`) are added and pass. In `test-opal-gate.R` and `test-object-v7.R` the example of a refused function is now `plot_cpue()`, with the same expectations. Of 20 mistakes made on purpose, 18 were noticed at first and 2 after additions to the tests.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Gqj1Egw1SmvZ8DR8H
