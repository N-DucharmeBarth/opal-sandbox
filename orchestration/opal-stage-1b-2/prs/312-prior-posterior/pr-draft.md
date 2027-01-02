# `plot_prior_posterior()` on the new engine (#312)

## What this changes

Part of #312.

* **Natural units.** Each panel has the label and unit of `opal_estimates()`. The prior works on the scale on which a parameter is estimated, often the log; its density is carried over to the natural unit. `scale = "estimated"` *(proposed)* shows it as the engine has it.
* **A shared value has one panel**, with the names of all parameters that have it (`a:l50 and b:l50 (cm)`), and is found by each of them. Its prior counts as in the objective: once under the default preset, once for each parameter under the legacy one. 0.2.0's plot leaves shared values out.
* **A prior with a weight, and the product of several,** are divided by their integral over all values. A Student prior with a weight of 0.25 or less has none that is finite: its panel has the draws without a line, and the plot says so.
* **What has no panel is said:** estimated parameters without a prior are named. Recruitment deviations have a distribution, not a prior, and are not shown.
* For models of the 0.2.0 engine nothing changes.

Contains the pull requests before it: part 2 of #311 with the residuals, the trend of recruitment, and #398 (818bf5d9).

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - `plot_prior_posterior()` works on models set up with `engine = "event_walk"`, in natural units or, with `scale = "estimated"`, on the scale of the estimate (#312).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

A plot only.

## How it was checked

Densities of B0 and catchability against R's own `dlnorm()` and `dnorm()`; the probability between two values is the same on both scales; products of priors by hand; the integral of a weighted Student density against its formula, from weight 0.27 to 2 (1e-8); a quarterly model, whose growth rate is shown per year. The plot was drawn from a short run of Opakapaka. 62 checks; 8 deliberate mistakes: 7 noticed; the eighth, leaving out the match of names and draws, changes nothing today, because both have one order. One test of the residuals (the trial calls) no longer reads the clock. Whole suite at 4c05130b, before #398 and the trend were merged in: 244 files, 59,710 checks, no failure; with them (8226eb37) the tests of the parts concerned, and the whole suite on the branch of `opal_msy()`, which contains this one: 249 files, 60,391 checks, no failure. In both one error in `test-mcmc-processes-v7.R`, which needs the installed package and comes on every branch when the tests run from source (on the installed package its 48 checks pass). `R CMD check` without tests, vignettes and manual: 2 NOTEs that were there before.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without tests, vignettes and manual, the tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GkGazF6ojDRRQzUqS
