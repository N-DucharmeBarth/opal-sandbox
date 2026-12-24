# `opal_mcmc()` starts the chains in the wrong place when the object has bounds

Found in #340 on `dev` abd9c282 (SparseNUTS 1.0.2, StanEstimators 0.4.0). Related: #365, which proposes sampling without bounds.

## What happens

With its defaults (`metric = "stan"`, `init = "auto"`) `opal_mcmc()` passes the object's finite bounds to the sampler. With bounds, SparseNUTS and StanEstimators read the starting values on the unbounded (logit) scale. `opal_mcmc()` passes them on the parameter's own scale.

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

The size of the error depends on the bounds and the value. Starting values given with `init` are read the same way.

Runs that converged are not affected: the start only matters until the chain finds the posterior. A small model did so within 200 warm-up iterations and gave the right mean and SD. Other runs can fail or need a longer warm-up, so check the convergence diagnostics.

## Stored posteriors in the package

`assessment_example.rds` was made with these defaults; it converged and passes its checks. `mcmc_fit.rds` and `opaka_mcmc_fit.rds` used the dense metric and start correctly.

## What does not fix it

Converting the starts with `qlogis((p - lower) / (upper - lower))` works in the small model, but not in the yellowfin model: StanEstimators also evaluates the model at the values as they are, which gives NaN there, and the run stops.

## Proposal

1. `opal_mcmc()` samples without bounds (#365), which needs a proper prior on every free parameter; or it refuses finite bounds until the packages are fixed.
2. A test that the first draw of a short chain is near the start.
3. Find out whether the MCMC check of `opal_check()` always notices a run in which every chain starts at the same bound and never reaches the posterior.
4. Report it to SparseNUTS (starting values with bounds).

## Acceptance

* The first draws of a model with bounds are near its fitted values.
* So are the first draws for starting values given with `init`.

Known problem in the release notes of 0.2.4.
