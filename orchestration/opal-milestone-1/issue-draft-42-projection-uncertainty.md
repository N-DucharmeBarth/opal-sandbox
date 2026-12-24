# Projections and `get_cor_pairs()` use uncertainty that is not valid at a bound

Follows #388 (opal gives no standard errors that are not valid). Seen on `dev`
59bd47ab with the Opakapaka quickstart.

**At a bound.** `project_dynamics(uncertainty = "mvn")` and `get_cor_pairs()`
invert the whole Hessian, including parameters held at a bound:

* about half the draws of a held parameter lie beyond its bound;
* with `log_B0` held, the SD of projected biomass is 1.5 to 1.8 times that of
  the model refitted with `log_B0` fixed at the bound (median unchanged);
* `get_cor_pairs()` reports a correlation of -0.95 involving a held selectivity
  slope, which is not there once it is fixed;
* `opal_project()` says nothing, also on a fit that warned
  `opal_converged_at_bounds`.

**Not positive definite.** `project_dynamics()` can stop with "the leading minor
of order 4 is not positive"; `get_cor_pairs()` returns a data frame of `NA`
rows with a warning.

**Decided (2026-12-24).** As in #388: stop with a classed error naming the held parameters,
or the Hessian, and the ways out. `get_cor_pairs()` needs the bounds (an
argument, or an `opal_obj`).

Test: fit the quickstart with an upper bound on `log_B0` below its estimate and
expect the error from both; the same for an indefinite Hessian.

In 0.2.x the way out is the same as for standard errors: fix the parameter at its bound and refit, or use `uncertainty = "mcmc"`. The new engine takes over projections in #310, where this belongs at the latest.
