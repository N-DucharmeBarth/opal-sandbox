
## Known problems

Neither is new in 0.2.4.

* With its default settings and finite bounds, `opal_mcmc()` does not start the
  chains at the fitted values, but can start them near a bound: the sampler reads
  the starting values on another scale. Runs that converged are not affected.
  Others can fail or need a longer warm-up, so check the convergence diagnostics
  of every run. A repair follows (#ISSUE).
* `opal_osa()` in models with random effects: if the inner search for the random
  effects fails while a residual is calculated, the residual can be wrong without
  a message. This was reached in small test models only, never in an opal model.
