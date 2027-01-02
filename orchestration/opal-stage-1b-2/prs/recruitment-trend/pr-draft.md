# Plot of the trend in the recruitment deviations (part of #311)

Contains the pull requests before it, last the tables and plots of the stock (#311, part 2). Merge those first.

## What this changes

```r
plot_recruitment_trend(fit)
get_recruitment_trend(fit)$trend
```

Recruitment deviations that go up or down over the years are a sign that the model uses recruitment to explain something else, such as a catchability that changes (Merino et al. 2022). The residuals of the fit do not show it.

* **Above:** the deviations with 95% intervals and a straight line, red where its t-test gives p below 0.1. The slope, p, the autocorrelation of the residuals and the SD stand beside it. Deviations that the data hardly inform are pale and not in the line.
* **Below:** the spawning output without fishing relative to B0, from the same fit, and that of the same model with all deviations 0. The area between the two lines is what the deviations do to the stock. The second line is below B0 because of the bias adjustment.
* For a list of models or a grid: the upper panel of each. Failed scenarios of a grid are left out with a message, and a model without deviations keeps its panel.
* From the fit, or from MCMC draws with `source = "mcmc"`.

It is no verdict and no part of `opal_check()`. The help says what the test finds in simulations, that a real change in productivity looks the same, and what to look at next.

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - New `plot_recruitment_trend()` and `get_recruitment_trend()`: the trend in the recruitment deviations, a diagnostic after Merino et al. (2022) (#311).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* Where recruitment is correlated from year to year, the test finds a trend too often: in 27% of cases instead of 10% at an autocorrelation of 0.4. The help has the numbers, and the plot shows the autocorrelation of what the line leaves.
* With draws the test is that of their means, which was not simulated either.
* The lower panel of a fit has no interval: no standard error of that ratio is stored.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without tests and vignettes: no error or warning, 2 notes that this branch does not cause; tests run apart)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Kekmvr2TxAtC1ESCk
