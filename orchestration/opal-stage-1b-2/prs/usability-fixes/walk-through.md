# Walk-through: what a new user sees now

In plain words, in the order in which a user meets it. `cfg` is a configuration, `setup` what `opal_setup()` gave, `fit` a fit of the new engine.

**1. Setting parameters.** You type `h` for steepness:

> parameter_values(): no parameter 'h' in the parameters table. Use 'steepness'. opal_parameter_names() has all names.

`log_B0`, `rdev_est` and a typing error get the right name in the same way. For a selectivity, `target = "trawl"` answers: Use version = "trawl" in place of `target`.

**2. Random effects.** `parameter_values(cfg, "recruitment_deviation", random = TRUE)` is all it takes. The print of the set-up then says: 7 estimated (2 fixed effects, 5 random effects; ...). If the parameter is fixed, a message says that `estimate = TRUE` is needed too.

**3. Fitting too early.** `opal_fit(cfg)` answers: this is a configuration, not an object of opal_obj(). Run opal_fit(opal_obj(opal_setup(cfg))). opal does not do these steps itself, because each has messages that you should see.

**4. The check fails.** Before: "The fit check failed; results are retained." Now it goes on, for example:

> The largest gradient is 0.0017, above 0.001. Try x <- opal_fit(x, newton_steps = 5), with `x` this fit.

The advice comes only when the gradient is the one thing that failed, when Newton steps were not tried yet, and when there are no random effects, for which opal has no Newton steps.

**5. Biomass.** `opal_derived(fit, "outputs")` gives the table with standard errors. If the fit does not hold it, opal calculates it and says how to keep it.

**6. Comparing fits.** The printed table has seven columns: the fit, the objective, the difference, the number of estimates, whether the check passed, the largest gradient, and what differs. Where weights or data differ, a line under the table says that `delta` is not only a difference in fit. The rule for `delta` itself is as before.

**7. MCMC.** In `opal_derived(x, "posterior")$parameters` B0 is 4,500 t and not 8.4. Each draw is converted first, so the mean and SD are right too, not only the quantiles.

**8. What is not there yet.** `plot(fit)`, `fitted(fit)` and `residuals(fit)` say so, and name what there is.
