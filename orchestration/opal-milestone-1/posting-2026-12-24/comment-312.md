**A plot of observed against expected mean size by year** (decided 2026-12-24)

Composition samples that count as less than one fish after `n_cap` and `var_adjust` get no one-step-ahead residual in the new engine (#300), because no set of proportions can vary as much as such a size claims. In `opal_baseline` that is 444 of 568 length samples and 885 of 1,194 weight samples. opal needs another check to point to. `plot(data, "mean_size")` shows the observed mean only.

**What it shows.** One panel per fleet, length and weight apart:

* points: the observed mean length (or weight) of each sample, in calendar time;
* bars: two standard errors, the SD of the *expected* composition divided by `sqrt(n)`, with n as the likelihood uses it; for the Dirichlet-multinomial and the Dirichlet, from that distribution's variance;
* line: the expected mean from the fit.

It uses the bins, the tails and the `add_to_comp` of the likelihood, for data and prediction alike. It works on proportions, so it needs no whole fish.

**How to read it.** Points that stay on one side of the line: the model misfits. Points that scatter more than their bars: the sample sizes are too large.

**With it:** a table with the same numbers and the standardised difference of each sample, and per fleet the variance of those differences. The inverse of that variance is the multiplier of the sample size in Francis (2011), method TA1.8, so the Francis weights named in this issue come from the same table. Cite the paper in the help.

**Acceptance**

* Mean, standard error and difference of a small sample equal values worked out by hand, for each likelihood.
* Data simulated from the model have standardised differences with mean 0 and variance 1.
* `opal_osa()`'s message about samples below one fish names the plot.

Francis, R.I.C.C. 2011. Data weighting in statistical fisheries stock assessment models. Can. J. Fish. Aquat. Sci. 68: 1124-1138.
