# Profiles, several starts, grids and MCMC on the new engine (part C of #301; closes #410)

## What this changes

For a model set up with `opal_setup(cfg, engine = "event_walk")` these functions now work: `opal_profile()`, `plot_opal_profile()`, `opal_jitter()`, `opal_multistart()`, `opal_grid()`, `opal_mcmc()`, `opal_attach_mcmc()`, `opal_check(scope = "mcmc")`, `opal_posterior()`, `opal_grid_mcmc()` and `opal_grid_draws()`. The default stays `engine = "0.2.0"`. What changes there is in one list below. This pull request stands on the rename of `rdev_y` to `rdev_est` on the new engine and on the reported quantities (#303), which are merged first.

Objects saved by earlier versions read as they did, of both engines. One of the new engine says once that the checksum of the engine differs.

```r
fit  <- opal_profile(fit, "B0", c(500, 600, 700))          # names and units of opal_estimates()
low  <- parameter_values(fit$config, "steepness", init = 0.7)
grid <- opal_grid(fit, scenarios = list(base = fit$config, low = low))
fit  <- opal_mcmc(fit, seed = 42, chains = 4, cores = 4)
opal_derived(opal_posterior(fit), "posterior")$reports
```

### Profiles and several starts, new engine

* `opal_profile()` takes a name of `opal_estimates()` and values in its unit, as decided by the project lead on 2026-12-31. A name of the engine, such as `"log_B0"`, is an error that gives the readable one. When several rows share the estimate, all are held, and a message says so.
* The profile gives the same objective as 0.2.0's engine wherever that finds the optimum. At low values of B0 it often does not: the catches exceed the stock at the start, or it ends at a worse point. The new engine fits these values too. What is held keeps its prior, density and bias adjustment, so the difference from the fit is 0 at the estimate.
* A value beyond a bound is an error. Only a bound as it is printed, with 5 digits, is taken for the bound, and the results then show the bound itself.
* The conditional fits are stored without the configuration, which is that of the fit: 39 MB for `opal_baseline` with 20 values, in place of 793 MB. `opal_derived(x, "profile")$fits` gives whole objects. Each says in `pinned$at` what it holds, by name, value and unit.
* A message says when a point has a lower objective than the fit, or when no value could be fitted.
* `opal_multistart()` calculates the reported quantities (#303) for the fit that it returns, not for every start.

### Grids, new engine

* A scenario is a whole configuration, because a model is changed in its configuration only. A list of `opal_update()` arguments, the form for 0.2.0's engine, is an error before anything is fitted. It says what to write instead.
* Each scenario is fitted with the `control` of `x`, and with the phases and outputs of its own configuration. One line before each says which it is.
* A scenario in which nothing is estimated is evaluated and checked, not fitted. `opal_estimates()` and `opal_compare()` read such models.
* A checkpoint is found again without building the model, also when `x` was fitted in between. One written by an earlier version of the new engine is fitted again, because the engine's code is in its key.
* A `start` in `fit_args` that is for none of the scenarios is an error before the first fit.

### MCMC, new engine

* The sampler gets the joint density, with the bounds of the fixed effects and none for random deviations.
* The draws keep the bias adjustment they were sampled with, and are evaluated with it. #361 needs that.
* Draws that opal stored for another model or for the other engine are refused. A plain matrix has only names, so there opal cannot tell.
* The check evaluates every draw on one tape of the population model: 12 ms a draw on IO yellowfin instead of 180. A draw that fails, or is within 1% of a tolerance, is judged in plain numbers.
* Parallel chains run the installed opal. If another one is loaded, as after `devtools::load_all()`, an error says so before anything is sampled.
* `opal_posterior()` summarises rows of the table `outputs` (by default spawning biomass, the unfished one and both depletions), with the columns that `opal_derived(x, "outputs")` has for a fit. A value that is not finite in any draw is an error.
* The processes of Laplace chains use TMB's compression of the Hessian (#411): 0.5 GB each on Opakapaka instead of 1.9.

### Why the check failed on the first version, and what it showed

`R CMD check` failed in `test-mcmc-processes-v7.R` because the package future was not installed there. StanEstimators starts parallel chains with callr and future, but only suggests them, and opal did not name future in `DESCRIPTION` or `renv.lock`. So this was not a fault of the test. On any installation without future, every `opal_mcmc()` with `cores` above 1 failed, on both engines, and so did the default call with four chains. Users of 0.2.0's engine saw this before this pull request too: "MCMC failed; previous results retained", without the cause.

* opal now suggests future, and `renv.lock` has it with the three packages it needs (globals, listenv, parallelly).
* When callr or future is missing, `opal_mcmc()` stops before sampling. The error names the package, the command that installs it, and `cores = 1`, which needs neither.
* When the process of a chain fails, the warning gives the reason from that process: the first error of the density, that it is not finite at the start, or what the process wrote before it ended. Without any of these it says that the process gave no reason.

From the automatic review of the first version, each with a test:

* A model in which only random effects are estimated has standard errors for its reported quantities. Before, they were missing, with a message that nothing is estimated.
* `opal_grid_mcmc()` keeps the draws of the members before one that cannot be read, with a warning that names it. Before, they were lost.
* In `opal_grid_mcmc()` a member whose sampler failed no longer counts as sampled, so an error before any draws still stops.
* No change for a value rounded inwards from a bound (350.13 for a bound of 350.126): it is allowed, so it is held as given. The specification says so now.

### What changes on today's engine (0.2.0)

Fits, profiles and draws have the same numbers, except the draws of `opal_mcmc()` with a `seed` or `num_warmup` that R prints with an exponent, such as `1e5`.

* **`opal_mcmc()`**
  * **`num_warmup = 1e5` was read as 1, without a message.** The draws were kept, with no warm-up to speak of. It is read as written now, so such a run should be repeated. `seed = 1e5` was read as 1 too, and its draws change. `num_samples = 1e5` failed after sampling and works.
  * A seed or count that is no whole number, is negative or is text is an error. Some of these sampled before.
  * `laplace = TRUE, metric = "unit"`, the call in the help, kept no draws. It does now, without optimising first. With `skip_optimization = FALSE` it did sample. That is an error now for a model with bounds, because the optimisation does not know them.
  * With `laplace = TRUE`, other metrics are an error before sampling, unless the model has no bounds and `skip_optimization = FALSE` is given. So is a model without an estimated random effect. With the default metric that ran as if `laplace` were `FALSE`.
  * Without `cores` it follows `chains`, up to 4, so one chain needs no process of its own. The draws are the same.
  * A model whose random deviations are all fixed is checked and summarised after sampling. Before, the check ended in an error and `opal_posterior()` stopped.
  * No warning about weights (lambdas) for a prior on something that is not estimated (#410).
  * Parallel chains without the package callr or future are an error before sampling that says what to install. Before, the run failed without the cause.
  * When a run fails, the warning names a parameter with a bound on one side only (#406 has the cause), or says that the process of a chain failed, with its reason and the known causes.
  * Sampling and attaching draws keep a stored profile. They dropped it before.
  * TMB's settings are as before after sampling.
* **`opal_check(scope = "mcmc")`** says why it failed: divergences, tree depth, R-hat or effective sample size, and how many draws fail and for what reason. Draws without random effects are checked for convergence.
* **`opal_attach_mcmc()`** refuses draws of the new engine.
* **`opal_grid()`** and **`opal_grid_mcmc()`**
  * A `directory` in which no file can be written is an error before the first fit. Before, every fit was lost. A checkpoint that cannot be written later is a warning, and the fit is kept.
  * `verbose` in `fit_args` is no longer part of a checkpoint's key. A checkpoint that was written with it is fitted again once.
  * A damaged checkpoint is named, with the cause and what to do.
  * Configurations given as scenarios are refused, with the way to the new engine. So is an `x` made with another contract.
  * A grid prints a short table.
  * An error in one member no longer loses the draws of those before it.
* A name that is `NA` in a named list, such as `fit_args`, is an error everywhere.

`dev/CONFIG-SPEC.md` has the new messages. `dev/ENGINE-SPEC.md` has the stored point of a profile (R6) and the record of the draws (R35). New rules are marked *(proposed)*.

### NEWS entries

Go under `# opal 0.2.9002 (development version)`:

> - `opal_profile()`, `plot_opal_profile()`, `opal_jitter()` and `opal_multistart()` work on models of the new engine (`opal_setup(engine = "event_walk")`). There `opal_profile()` takes the names and units of `opal_estimates()`, for example `opal_profile(fit, "B0", c(500, 600, 700))`, and stores its conditional fits without a copy of the configuration; `opal_derived()` gives them whole (#301).
> - `opal_grid()` works on models of the new engine. There every scenario is a configuration, for example `list(base = x$config, low = parameter_values(x$config, "steepness", init = 0.7))` (#301).
> - `opal_grid()` stops before the first fit when no file can be written in `directory`, and keeps a fit whose checkpoint cannot be written. A grid prints a short table (#301).
> - MCMC works on models of the new engine: `opal_mcmc()`, `opal_attach_mcmc()`, `opal_check(scope = "mcmc")`, `opal_posterior()`, `opal_grid_mcmc()` and `opal_grid_draws()`. Tables of draws also have the names of `opal_estimates()`, and `opal_posterior()` summarises the rows of the table `outputs` (#301).
> - `opal_mcmc(laplace = TRUE, metric = "unit")` keeps its draws. Before, it failed with SparseNUTS 1.0.2 unless `skip_optimization = FALSE` was given, which is an error now for a model with bounds. `laplace = TRUE` is an error for a model without estimated random effects (#301).
> - `opal_mcmc()` and `opal_attach_mcmc()` keep the stored analyses of the fit, such as a profile, which they dropped before (#301).
> - `opal_mcmc()` reads numbers such as `1e5` as written. `num_warmup = 1e5` was read as 1, without a message, and the draws were kept with one iteration of warm-up: sample such a model again. `seed = 1e5` was read as 1 too, so its draws change, and `num_samples = 1e5` made it fail (#301).
> - A failed `opal_check(scope = "mcmc")` says why: divergences, tree depth, R-hat, effective sample size, or draws that fail the checks of biology (#301).
> - `opal_mcmc()` no longer warns about weights (lambdas) when only the prior of a parameter that is not estimated has one, such as the dispersion of a fleet without compositions (#410).
> - `opal_mcmc()` with parallel chains, as by default, needs the packages callr and future, and now says so before sampling when one is missing. Before, the run failed without the cause. When a chain fails in its process, the warning gives the reason (#301).

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above): only the draws of `opal_mcmc()` for a `seed` or `num_warmup` that R prints with an exponent, such as `1e5`. Both were read as 1

## What could go wrong

* A script for 0.2.0's engine that calls `opal_profile(fit, "log_B0", ...)`, or gives `opal_grid()` lists of arguments, stops on the new engine. The messages say what to write. The values of a profile have to be changed too, from the logarithm to the unit of B0.
* A script that reads `x$derived$profile$result$fits` of the new engine directly finds points without their configuration, which no function of opal takes. `opal_derived()` is the way to them. The components of a profile are named `prior`, `index` and so on there, not `lp_prior_w`.
* A point of a profile is a model that its configuration alone does not describe: `opal_setup(point$config)` gives the model without what is held.
* Phases or outputs that were given to `x` with `opal_update()` are not used for the scenarios of a grid. They have to be in the configurations.
* The two engines have the parameters in another order, so the same `seed` gives other starts and other chains.
* With bounds the chains still start away from the fit and need a long warm-up (#406, not part of this).
* An interrupted `opal_grid_mcmc()` loses its draws. The help says so.
* Plots of a posterior do not work on the new engine yet (#311, #312).

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

The whole suite with `NOT_CRAN=true`, with the packages outside R's own library as in CI: 215 files, 55,174 expectations passed, 42 tests skipped (extended tests, or no library of opal 0.2.1), and one error, in a test that emptied the libraries for too long. That test is corrected and its file was run again: 48 passed, none failed. The extended tests of ten files that this change can affect were run too (3,367 expectations, none failed). One of them compares the posterior of Opakapaka with that of 0.2.0's engine: same means and SDs within Monte Carlo error.

New:

* `test-profile-v7.R`, `test-profile-points-v7.R`: profiles, starts and their fits against 0.2.0's engine, also with shared, fixed and random deviations; stored points; names, units and bounds.
* `test-grid-v7.R`: a grid against 0.2.0's engine, settings and phases, refused and failing scenarios, models without estimates, checkpoints and messages.
* `test-mcmc-v7.R`, `test-mcmc-laplace-v7.R`, `test-mcmc-draws-v7.R`, `test-mcmc-grid-v7.R`, `test-mcmc-processes-v7.R`: the objective and bounds that the sampler gets, a posterior cut by a bound against an integration, the same first iterations as 0.2.0's engine, Laplace sampling, every draw of the check against the numeric pass, bias adjustment, summaries against the model by hand, chains in processes of their own.
* The specification tests on profiles, starts, grids and MCMC (`test-spec-301-*.R`), with posteriors worked out by hand.

Each file takes less than a minute, but those of the extended tests. Mistakes made on purpose: 69 for the profiles, 18 for the grid, 39 for MCMC, 20 for the last fixes and, by a reviewer, 13 for those after the failed check. All are noticed, some only after additions to the tests.

Test-time rationale: `test-compare-v7.R` (71 s in CI) is not slower through this pull request, which adds two expectations to it: 86 s before and after, side by side on one machine. The file is not in the baseline of the test times, so it counts as new.

Test-time rationale: `test-mcmc-processes-v7.R` (48 s in CI) is new. It starts R processes for eight runs of two parallel chains, each of which loads opal and tapes the model, because faults there cannot be seen in one process. The runs have 5 or 20 iterations of warm-up.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HpcoiHBws3qZUnSRk
