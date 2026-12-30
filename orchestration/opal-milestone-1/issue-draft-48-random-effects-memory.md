# Models with many random effects need far too much memory unless a TMB option is set

**What happens.** `opal_build()` on the Indian Ocean yellowfin model with its 256 recruitment deviations as random effects needs more than 14 GB of memory. On a machine with less it stops with "Taping the Hessian of the random effects failed", or the system ends R.

**What helps.** With TMB's compression of the sparse Hessian the same model is built with about 1.5 GB in 2 to 3 minutes:

```r
library(opal)
TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")
```

The reference fits of #340 were made this way.

**What to do.** Find out whether opal should set the option itself when a model has random effects:

- Are objective, gradient, standard errors and residuals the same with it?
- What does it cost in time, for small models too (Opakapaka, 43 to 75 random deviations)?
- The option holds for the whole R session and for other RTMB models: opal would have to put it back, also after an error and in the parallel workers of `opal_multistart()`, `opal_grid()` and `opal_mcmc()`.

If opal does not set it, the error message should name it.

**Done when** the yellowfin model with random effects builds on a machine with 8 GB without a setting by the user, or stops with a message that says what to set; tests cover the option before and after a build.

Found in #340 and in the review of the pre-release 0.2.9001, whose NEWS names the option.
