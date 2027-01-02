# See the fit to the data on the new engine: compositions, indices and mean sizes (part of #311, closes #389)

## What this changes

On the new engine nothing showed what a model expects beside what was observed. Now three tables do, and three plots draw them.

```r
fit <- opal_fit(opal_obj(opal_setup(cfg, engine = "event_walk")))
plot_composition(fit)      # lengths, the samples of each fleet added
plot_mean_size(fit)        # mean length of each sample over time
plot_cpue(fit)             # indices
get_composition_fit(fit)   # the numbers: one row for each bin
get_mean_size_fit(fit)     #              one row for each sample
get_index_fit(fit)         #              one row for each observation
```

**The tables** give observed and expected values as the likelihood compares them, the standard deviation that the likelihood gives to an observation, its sample size, `theta` and weight, and when and of which fish it is. They take the expected values from the functions that the objective uses.

**The plots** work on both engines.

* `plot_composition()` now adds the samples of a fleet, weighted by what they count for in the fit (their effective sample size). `by = "sample"` gives a panel for each sample as before, and `years =` chooses some. The plot says that a misfit that changes over time does not show in a sum.
* `plot_mean_size()` is new and shows that misfit: the mean length or weight of each sample with a 95% interval, and the expected mean as a line. `show = "quantiles"` compares the 10, 50 and 90% quantiles.
* `plot_cpue()` gives each index a scale of its own, which its seasons share. `scales = "fixed"` is the plot of before. Models of both engines can be in one plot.

The comparison of mean sizes is method TA1.8 of Francis (2011), with the variance of the Dirichlet likelihoods for samples that have one.

### NEWS entries

Go under `# opal 0.2.9002 (development version)`:

> - `get_composition_fit()` and `get_index_fit()` give the observed and expected compositions and indices of a model of the new engine, with their standard deviation and weight in the likelihood. `plot_composition()` and `plot_cpue()` work on the new engine (#311).
> - New `plot_mean_size()` and `get_mean_size_fit()`: the mean length or weight of each composition sample over time, observed against expected, after Francis (2011). `get_mean_size_fit(x, by = "fleet")` gives the variance of the differences by fleet and the multiplier of the sample size that follows from it (#311).
> - `plot_composition()` adds the samples of each fleet by default. Use `by = "sample"` for a panel for each sample; `years` chooses samples (#389).
> - `plot_cpue()` gives each index its own y scale; `scales` changes that (#389). Its bars are 95% intervals (they were one standard deviation), an index with an extra standard deviation has a thick inner bar for the one given with the data, and an index with a weight of 0 has open points (#311).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* Code that reads `plot_composition(x)$data` gets one row for each bin of a fleet, not of a sample. `by = "sample"` gives the old data.
* `sd` is that of the observation around the expected value, without the uncertainty of the estimates. A Dirichlet likelihood with a weight other than 1 has none, so no bar.
* `plot_cpue()` drew bars of one standard deviation; they are 95% intervals now, as in `plot_mean_size()`.
* Several observations of an index in one step are told apart by their month in the data when models are compared. A data list of 0.2.0 without months goes by their order.
* Fish that the likelihood pools into an end bin count with the size of that bin in the mean, observed and expected alike.
* In models imported from 0.2.0, samples in steps without catch are compared with equal proportions in all bins (that engine's rule, #368). The sum leaves them out and says how many, and `plot_mean_size()` draws them as crosses.

Two articles name `by = "sample"` where they show single samples; their figures stay, but for one in "Assessment tools", which now shows the sum.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without tests and vignettes: no error or warning, 2 notes that this branch does not cause; tests run apart)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Kekmvr2TxAtC1ESCk
