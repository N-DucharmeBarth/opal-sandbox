# Awkward steps, for the orchestrator

## A fit of pure defaults stops at a bound

* **Which default:** compositions are Dirichlet-multinomial with `theta` estimated, upper bound 8103 (9 on the log scale). **Which data:** the 75 commercial length samples. They scatter like random samples of fish (Pearson dispersion 1.06 under 0.2.0's fit), so `theta` has no finite optimum.
* **What the user gets:** a passed check with a warning, and no standard error for any of the 86 estimates.
* **The advice does not fit this parameter.** The message says to widen the bound or fix the parameter. Widening does not help. It does not name the multinomial, which is the limit.
* **The multinomial for that fleet alone is refused:** "distribution take one value per composition component on this engine". So one fleet at the bound changes the likelihood of all.
* **The bound is not quite the limit:** a sample of 755 fish, the largest here, counts as about 691 at `theta` = 8103.
* Real data seldom do this, simulated data do, and simulation tests will meet it.
* *(proposed)* (1) For `theta` at its upper bound, a message of its own: "these samples scatter no more than random samples; fix it there with `parameter_values(...)`, or use the multinomial for all fleets with `weights(...)`". Small. (2) Later, a distribution per fleet on the new engine. I would not change the default itself.

## Gaps of the new engine that an article cannot hide

1. **No expected length compositions**, in `opal_report()` or elsewhere, so no one can look at the fit to lengths. The largest gap: I would put `plot_composition()` first in #311. The article shows the quickstart model's plot from 0.2.0's engine instead.
2. **No expected index either.** It took four lines in `cfg$outputs`, the estimates, and the knowledge that catchability is relative to the *arithmetic* mean of the vulnerable biomass, which I found by comparing likelihoods.
3. **Rows added to `outputs` are refused by 0.2.0's engine** ("not available until stage 1b"), while every function that does not run tells the user to set the model up with that engine.
4. That advice also does not say that it is **another model** under the default preset (B0 8% apart here).
5. **The set-up message recommends `opal_bias_adjust()`**, which then refuses the new engine. Settled by #361.

## Smaller ones

6. `opal_profile()` without `newton_steps`: all six points failed the gradient limit (0.0013 to 0.012 against 0.001) and would be crosses in the plot. A default of a few Newton steps for models without random effects would avoid it.
7. `opal_derived(fit, "outputs")` is missing after a fit with the default table, though the fit has all it needs. The error says what to run.
8. A fishery without compositions gets a selectivity that is estimated from its prior alone. `opal_config()` says where the start comes from, but not that no data inform it.
9. Random recruitment deviations: `parameter_values()` has no argument for it, one edits the column `random`. That fit took 50 s and missed the gradient limit (0.0024).
10. Draws made smaller by leaving out the warm-up are refused by `opal_attach_mcmc()`; they have to be given as a plain list. An argument to store without the warm-up would save two thirds of the file here.
11. Chains started in the folder of the repository each load its `.Rprofile`, and with it renv, which tried to download itself. It worked, slowly.
12. The printed messages are long lines; in a narrow window they scroll.

## The data

The Opakapaka indices have no observation error (they equal SS3's expectation to 0.01%; residual SD 0.018 against the 0.1 assumed). So the article cannot show what an ordinary good index fit looks like, and it says so. Indices with simulated error would make a better example.

`opaka_truth$em_no_platoon` is an empty list, although its help describes two tables and `dev/vignettes/opakapaka.qmd` names it as the best comparison for opal.

## `adapt_delta` as an argument of `opal_mcmc()` does nothing

Measured on `opal_example_inputs()`, two chains of 300 + 300, one seed: the mean step size is 0.801 by default and with `adapt_delta = 0.8`, `0.95` and `0.99`; with `control = list(adapt_delta = 0.99)` it is 0.273. So SparseNUTS ignores the argument without a message. The new article now has the `control` form. Two places in opal use the one without effect: `vignettes/assessment-tools.qmd` line 293 (shown to the reader) and `data-raw/generate-assessment-example.R` line 30 (its draws pass their check all the same). *(proposed)* `opal_mcmc()` refuses sampler settings that it does not know, or passes `adapt_delta` and `max_treedepth` on in `control`.
