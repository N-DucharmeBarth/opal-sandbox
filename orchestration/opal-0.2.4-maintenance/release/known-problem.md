
## Known problem

With its default settings and finite bounds, `opal_mcmc()` does not start the
chains at the fitted values, but can start them near a bound: the sampler reads
the start values on another scale. This is not new in 0.2.4. Runs that converged
are not affected. Others can fail or need a longer warm-up, so check the
convergence diagnostics of every run. A repair follows.
