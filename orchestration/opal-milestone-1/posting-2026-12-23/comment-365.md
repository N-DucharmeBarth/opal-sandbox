From the audit of recorded follow-ups (2026-12-23), three points for this issue:

* **`opal_check()` fails any draw outside the fit's bounds.** That conflicts with sampling without bounds and has to change with it.
* **Some parameters have no default prior when they are estimated**: steepness, `sigma_r`, initial fishing mortality and extra index SD among them. Decide whether opal proposes one or stops and names them.
* **Default priors are centred on values derived from the data**, which is not a prior for Bayesian inference (DESIGN section 11). `opal_mcmc()` should name the sampled parameters that still carry one.
