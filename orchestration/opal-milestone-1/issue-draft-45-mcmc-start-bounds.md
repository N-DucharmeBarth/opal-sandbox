# `opal_mcmc()` starts the chains in the wrong place when the object has bounds

Found in #340 on `dev` abd9c282 (SparseNUTS 1.0.2, StanEstimators 0.4.0). Related: #365, which proposes sampling without bounds.

## What happens

With its defaults (`metric = "stan"`, `init = "auto"`) `opal_mcmc()` passes the object's finite bounds to the sampler. With bounds, SparseNUTS and StanEstimators read the starting values on the unbounded (logit) scale. `opal_mcmc()` passes them on the parameter's own scale. Starting values that you give with `init` are read the same way.

In the Indian Ocean yellowfin model log B0 is 15.30 with bounds 0 and 22. The chains started at 22 × plogis(15.30) = 21.999995, a B0 of about 3.6 billion t. In a run of 4 chains with 300 iterations each, none reached the posterior. Without bounds, the same model and metric converge (R-hat at most 1.003 for the main quantities).

A two-parameter model without opal shows the same, so the cause is not in the model:

```r
library(RTMB); library(SparseNUTS)
f0 <- function(p) -sum(dnorm(p$a, 15, 0.1, log = TRUE)) - sum(dnorm(p$b, 15, 0.1, log = TRUE))
obj <- MakeADFun(f0, list(a = 15, b = 15), silent = TRUE)
obj$fn(obj$par)
first <- function(...) sample_snuts(obj, metric = "stan", init = "last.par.best",
  skip_optimization = TRUE, chains = 1, cores = 1, num_warmup = 20, num_samples = 20,
  seed = 1, globals = list(f0 = f0), control = list(adapt_delta = 0.8), ...)$samples[1, 1, 1:2]
first(lower = c(0, 0), upper = c(22, 22))  # both about 21.99999
```

## What it does to your results

* The chains start far from the fit, and all at the same place. How far depends on the value and its bounds.
* A long enough warm-up can recover: the small example does within 200 iterations. Until then the draws are not from the posterior.
* **`opal_check()` caught the run that never arrived.** On the yellowfin run (150 warm-up iterations, 150 draws per chain) its MCMC check fails: R-hat of log B0 is 2.7 and its effective sample size 5. The chains leave the bound at different times, which R-hat sees. This is one run. That run was made with `check = FALSE`, and the check was applied to it afterwards.
* Where a run passes the check, the start has probably only cost warm-up time. That was not tested in general, so use a long warm-up or the workaround.
* opal's stored posteriors were checked separately and are fine: `assessment_example.rds` was made with the default metric and bounds, and passes its checks; `mcmc_fit.rds` and `opaka_mcmc_fit.rds` used the dense metric, which is not affected.

## Workaround

Remove the bounds and give the fitted values as starting values, in one call:

```r
b <- x$bounds
b$lower[] <- -Inf
b$upper[] <- Inf
free <- opal_update(x, bounds = b, parameters = x$fit$parameters)
free <- opal_mcmc(free)
```

* `parameters` matters: changing the bounds drops the stored fit, and without it the chains start at the configured starting values. Keep `x`, which still has the fit.
* Every free parameter needs a proper prior. opal's defaults give one to all but sigma_R.
* Checked on the penalised yellowfin fit: two chains start at a log B0 of 15.20 and 15.22 (fitted 15.21), against 21.99999 with bounds and 15.96 when only the bounds are changed.

## Options for a repair

1. **`opal_mcmc()` samples without bounds** (#365) and keeps the fitted values as starts. Simplest, and the priors already limit the parameters. It must stop, or say so, when a free parameter has no prior. Draws can lie outside the optimiser's bounds. *Proposed.*
2. **Convert the starts to the logit scale.** Works in the small example but not in the yellowfin model: StanEstimators also evaluates the model at the values as they are, which gives NaN there, and the run stops. Needs a change in that package.
3. **Refuse finite bounds** with the metric `"stan"` until the packages are fixed. Safe, but the default call then fails.

In every case, report it to SparseNUTS.

## Acceptance

* The first draws of a model with bounds are near its fitted values, or near the values given with `init`, in a test that fails on today's code.
* The help of `opal_mcmc()` says what happens to bounds.

Listed as a known problem in the release notes of 0.2.4.
