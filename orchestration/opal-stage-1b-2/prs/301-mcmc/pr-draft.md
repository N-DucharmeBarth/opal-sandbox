> Replaced by `../301-profiles-grid-mcmc/pr-draft.md`: profiles, grid and MCMC are one pull request.

# MCMC on the new engine (last step of part C of #301; closes #410)

## What this changes

`opal_mcmc()`, `opal_attach_mcmc()`, `opal_check(scope = "mcmc")`, `opal_posterior()`, `opal_grid_mcmc()` and `opal_grid_draws()` work for a model set up with `opal_setup(cfg, engine = "event_walk")`. The default stays `engine = "0.2.0"`.

```r
x <- opal_mcmc(fit, seed = 42, chains = 4, cores = 4)
x$validation$mcmc$metrics$parameters   # with the names of opal_estimates()
opal_derived(opal_posterior(x), "posterior")$reports
```

**On the new engine**

* The sampler gets the joint density of the model, with the bounds of the fixed effects and none for random deviations, as before.
* The draws keep the bias adjustment they were sampled with, and are evaluated with it. #361 needs that.
* Draws that opal stored for another model are refused. A plain matrix has only names, so there opal cannot tell.
* The check evaluates every draw on one tape of the population model: 12 ms a draw on IO yellowfin instead of 180.
* Parallel chains run the installed opal. If another one is loaded, as after `devtools::load_all()`, an error says so before anything is sampled.
* `opal_posterior()` summarises the rows of the table `outputs` (spawning biomass, the unfished one and both depletions by default), with the same columns as `opal_derived(x, "outputs")` has for a fit.

**On both engines**

* `opal_mcmc(x, laplace = TRUE, metric = "unit")`, the call in the help, kept no draws. It does now, without optimising first. Other metrics are refused before sampling, unless the model has no bounds and `skip_optimization = FALSE` is given.
* No warning about weights (lambdas) for a prior on something that is not estimated (#410).
* When a run fails and a sampled parameter has a bound on one side only, the warning names it and says what to do (#406 has the cause).
* When the process of a chain fails, a warning says so, names the known causes and advises `cores = 1`.
* `num_samples = 1e5` and `seed = 1e5` work. The first failed after sampling, and the second was read as 1.
* A failed check says how many draws fail and why. Draws without random effects (`laplace = TRUE`) are checked for convergence only, and the text says so.
* Sampling keeps what was made from the fit: a stored profile and, on the new engine, the reported quantities. Before, it dropped them. A posterior summary of older draws still goes.
* TMB's settings are as before after sampling.

**With the reported quantities of #303:** `opal_multistart()` calculates them for the fit that it returns, not for every start.

**Memory (#411).** On the new engine the processes of Laplace chains use TMB's compression of the Hessian: 0.5 GB each on Opakapaka instead of 1.9. The engine of 0.2.0 is not changed: with the option its results differ in the last digits (at most 8e-15).

`dev/CONFIG-SPEC.md` has the new messages and `dev/ENGINE-SPEC.md` the record of the draws, marked *(proposed)*.

### NEWS entries

Go under `# opal 0.2.9002 (development version)`:

> - MCMC works on models of the new engine (`opal_setup(engine = "event_walk")`): `opal_mcmc()`, `opal_attach_mcmc()`, `opal_check(scope = "mcmc")`, `opal_posterior()`, `opal_grid_mcmc()` and `opal_grid_draws()`. Tables of draws also have the names of `opal_estimates()`, and `opal_posterior()` summarises the rows of the table `outputs` (#301).
> - `opal_mcmc(laplace = TRUE, metric = "unit")` keeps its draws. Before, it always failed with SparseNUTS 1.0.2 (#301).
> - `opal_mcmc()` and `opal_attach_mcmc()` keep the stored analyses of the fit, such as a profile, which they dropped before (#301).
> - `opal_mcmc()` reads `seed = 1e5` and `num_samples = 1e5` as written. The seed was read as 1, without a message, so the draws of such a seed change; the number of samples made it fail (#301).
> - `opal_mcmc()` no longer warns about weights (lambdas) when only the prior of a parameter that is not estimated has one, such as the dispersion of a fleet without compositions (#410).

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above): only the draws of `opal_mcmc()` for a seed that R prints with an exponent, such as `1e5`. It was read as 1

## What could go wrong

* The check reads each draw from a tape. A draw that fails there is judged again in plain numbers, so a posterior with many failing draws is checked slowly.
* With bounds the chains still start away from the fit and need a long warm-up (#406, not part of this).
* `opal_posterior()` now has `quantities = NULL`. On 0.2.0's engine that means the same three quantities as before.
* Plots of a posterior do not work on the new engine yet (#311, #312).
* An interrupted `opal_grid_mcmc()` loses its draws. The help says so.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

The whole suite with `NOT_CRAN=true`: 213 files, 54,900 expectations passed, none failed, 42 tests skipped (extended tests, or no library of opal 0.2.1). The extended tests of nine files that this change can affect were run too (2,440 expectations, none failed). One of them compares the posterior of Opakapaka with that of 0.2.0's engine: same means and SDs within Monte Carlo error.

New, with times beside other work:

* `test-mcmc-v7.R` (48 s): the objective and bounds that the sampler gets, a posterior cut by a bound against an integration, the same first iterations as 0.2.0's engine, Laplace sampling, weights, bounds on one side, what is refused.
* `test-mcmc-draws-v7.R` (21 s): every draw of the check against the numeric pass, names, bias adjustment, draws of other models, summaries against the model by hand and the outputs of a fit.
* `test-mcmc-grid-v7.R` (56 to 64 s): grids, and draws beside a stored profile and outputs.
* `test-mcmc-processes-v7.R` (24 s): chains in processes of their own.
* `test-spec-301-mcmc.R` (47 s): the specification tests, with posteriors worked out by hand.

Of 39 mistakes made on purpose all are noticed; some, among them five that a reviewer made, only after additions to the tests.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HpcoiHBws3qZUnSRk
