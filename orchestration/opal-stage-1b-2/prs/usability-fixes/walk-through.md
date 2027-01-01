# Walk-through: what a new user sees now

In plain words, in the order in which a user meets it. `cfg` is a configuration, `setup` what `opal_setup()` gave, `fit` a fit of the new engine.

**1. Setting parameters.** You type `h` for steepness:

> parameter_values(): no parameter 'h' in the parameters table. Use 'steepness'. opal_parameter_names() has all names.

`log_B0`, `rdev_est` and a typing error get the right name in the same way. For a selectivity, `target = "trawl"` answers: Use version = "trawl" in place of `target`.

**2. Random effects.** `parameter_values(cfg, "recruitment_deviation", random = TRUE)` is all it takes. The print of the set-up then says: 7 estimated (2 fixed effects, 5 random effects; ...). If the parameter is fixed, a message says that `estimate = TRUE` is needed too.

**3. Fitting too early.** `opal_fit(cfg)` answers: this is a configuration, not an object of opal_obj(). Run opal_fit(opal_obj(opal_setup(cfg))). opal does not do these steps itself, because each has messages that you should see.

**4. The fit finishes by itself.** The optimiser often stops a little short of the optimum. opal now takes the last steps itself and tells you:

> opal_fit(): the optimiser stopped with a largest gradient of 0.013, above 0.001, so opal took 2 Newton steps: now 3.6e-10. newton_steps = 0 switches this off.

`print(fit)` keeps a line about it, also after saving. With random effects opal has no such steps.

If the check still fails on the gradient, it gives the gradient and its limit, and either the call to try or why the steps did not work.

**A theta at its bound.** When the length samples scatter no more than random samples of fish, the theta of the Dirichlet-multinomial runs to its upper bound. The warning says this, and gives two calls: fix theta there, or use the multinomial.

**5. Biomass.** `opal_derived(fit, "outputs")` gives the table with standard errors. If the fit does not hold it, opal calculates it and says how to keep it.

**6. Comparing fits.** The printed table has seven columns: the fit, the objective, the difference, the number of estimates, whether the check passed, the largest gradient, and what differs. Where weights or data differ, a line under the table says that `delta` is not only a difference in fit. The rule for `delta` itself is as before.

**7. MCMC.** In `opal_derived(x, "posterior")$parameters` B0 is 4,500 t and not 8.4. Each draw is converted first, so the mean and SD are right too, not only the quantiles.

**8. What is not there yet.** `plot(fit)`, `fitted(fit)` and `residuals(fit)` say so, and name what there is. Where a message names the engine of 0.2.0 as the way out, it adds that this is another model with other results.
