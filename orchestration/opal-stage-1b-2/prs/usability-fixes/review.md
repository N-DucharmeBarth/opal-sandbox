# Usability fixes: review

Head `tmp-usability-fixes` c109e983; its own six commits, compared with the merge 9d77e616 (`dev` 09672bb7 with 91d7a850). R 4.6.2, numbers from my own runs.
**No blocking finding, 2 should fix, 7 nits, 1 question of design.** The code of the last steps and of the posterior table withstood everything I tried.

## Should fix

**1. The time of the automatic steps is not stated, and on a large model it is large.** Each step makes a full Hessian of the objective: 4 s for IO yellowfin (310 parameters)
and 22 to 26 s for the bundled bigeye (294). One `opal_fit()` of one pass, `check = FALSE`, without and with the steps:

| | `newton_steps = 0` | default | in the steps |
|---|---|---|---|
| IO yellowfin | 9 s | 18 s | 2 steps, 8 s |
| `opal_baseline` (bigeye, at most 150 iterations) | 24 s | **80 s** | 3 steps, 56 s |

A profile of 20 values or 20 starts of such a bigeye fit would take some 19 minutes more, and nothing is said while the steps run. The help, R63 and the draft do not mention
time. `notes.md` says "no large cost", from two runs of the suite that it calls unfair itself. Add a sentence to the help of `opal_fit()` and to "What could go wrong": "Each step
needs the Hessian: seconds for a small model, up to half a minute for one with 300 parameters. `newton_steps = 0` in `fit_args` switches it off for a profile or a grid."
See also the question of design.

**2. No test sees a wrong time step in the posterior table.** With `ctx$dt` replaced by 1 in `.opal_posterior_readable()` both new test files pass, because all their models have
yearly steps. A rate or an age that is estimated in a quarterly model would then be wrong by a factor of 4. The code is right (it calls the function that `opal_estimates()` uses). One
estimated rate in a model with `dt = 0.25` closes the gap.

## Nits

3. "The largest gradient is 0.001, above 0.001." (Opakapaka on the engine of 0.2.0, two digits.) `.opal_format_apart()` of the import pull request does this right.
4. `opal_build(cfg)`, `opal_check(cfg)`, `opal_rtmb(cfg)` and `opal_mcmc(setup)` still say "Invalid or unsupported opal_obj schema." `.opal_stop_before_object()` could be called in
   `validate_opal_obj()`, where the saved file is recognised already. The brief names `opal_fit()` and `opal_obj()` only.
5. `check_args = list(gradient_tolerance = )` is not checked when `check = FALSE`, although it now decides about the steps: "a" and NA pass in silence, -1 takes a step
   and says "above -1".
6. `init_rdev_a` or `log_lf_tau` in a model without such rows gets a list of eight other names. "The engine's name of 'initial_deviation', which this model does not have" would help.
7. `l50` and `a50` get that list too. They are slots: `parameter_values(cfg, "selectivity", slot = "l50", ...)`.
8. "The objective is never higher": true to rounding. A step is accepted up to 64 machine epsilons above, about 2e-10 at an objective of 14,000. I saw no case.
9. A fit that is fitted again and needs no more steps has no record of the earlier ones. As for `newton_steps = 5` today; say so in the help.

## Question of design

* **Steps after an optimiser that did not converge.** The bigeye fit above stopped at its limit of iterations. The steps took 56 s and brought the gradient from 0.06 to 1e-11, and the
  check still fails, because "the optimiser did not report convergence". Either the steps are skipped there (they cannot make the check pass), or a fit that Newton
  steps brought to the optimum counts as converged. The ruling covers neither.

## 1. The last steps (R63)

* **186 random fits** of the small model: limits of 1 to 150 iterations, loose and tight tolerances, one or two passes, upper bounds on B0 that bind, deviations within ±0.1,
  shared deviations, limits of the check from 0.1 to 1e-8. In all: steps exactly when the gradient without held parameters is above the limit; objective never higher than without them;
  inside the bounds; the objective is that of the estimates; the gradient of the record is that of the fit, and never larger than before; the same point as `newton_steps = 5`. In 18 cases
  the Hessian was not positive definite at the first step, and the fit was the optimiser's, bit for bit.
* None on the engine of 0.2.0 and none with random effects. Phases, profile, grid, starts, `opal_compare()`, saving and reading: as the tests say, and the mistakes below are noticed.

## 2. The changed tests

None is weaker. `test-spec-338-docs.R` and `test-followups-v7.R` follow the change. `test-profile-v7.R` and `test-profile-points-v7.R` ask for no steps to keep the fit that stops short, which is
what they test. `test-mcmc-draws-v7.R` keeps its means by hand under `names = "internal"`. `test-outputs-v7-fits.R` now also asks that the table calculated for the call is the one that the object would keep.

## 3. The posterior table

Each draw attached as a fit, `opal_estimates()` of it, then mean, SD and quantiles of these: equal to the table for the small model (shared, held and random deviations), all 127 parameters of
Opakapaka and all 310 of IO yellowfin (quarterly; draws close to the start, because many lie at a bound). No double labels, no missing values. For random deviations the comparison covers the fixed effects only.
No function of the package and no article reads the table of a new-engine posterior; a posterior stored before keeps its old table.

## 4. Other results

`identical()` to the base: objective, gradient and report at the start for the four bundled models on the new engine. Opakapaka: the fits by default on the engine of 0.2.0 and with `newton_steps = 0` on the
new one end at the same objective and gradient, and the default fit of the new engine is lower by 1e-9 (gradient 0.0014 to 6e-12). `opal_baseline` on the engine of 0.2.0: the same objective.

## 5. Messages

* A theta that really ran to its bound (Opakapaka with samples equal to the model's prediction), on both engines: right text, and both calls run as printed.
* Names (`h`, `K`, `M`, `q`, `SB0`, `sigmaR`, `log_h`, `par_sel[3]`, `b0`, misspellings), `target` for `version`, a saved file, `opal_fit(cfg)`, outputs before a fit, without a check, with random effects and
  after a bad fit: each advice is right. `print()` of a comparison works for one row, no row, one fit and with `digits`.

## Mistakes on purpose and tests

18 mistakes, 16 noticed by the two new test files. The others: finding 2, and a polish that accepts a higher objective, which is older code with a test file of its own.
**Tests with `OPAL_EXTENDED_TESTS=true`** for the files concerned: 20 files, 4,071 checks, 0 failures (the four files of the worker's first list without the extended ones).

## Not checked

Whole suite, `R CMD check`, the articles, Windows and macOS, a default fit of IO yellowfin or bigeye from start to end with the package's own limits, `opal_grid_mcmc()`.
