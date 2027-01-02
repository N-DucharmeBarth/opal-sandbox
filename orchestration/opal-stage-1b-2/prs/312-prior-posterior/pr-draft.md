# `plot_prior_posterior()` on the new engine (#312)

## What this changes

Part of #312.

![Priors and draws in natural units](prior-posterior.png)

(The draws of this picture are made up, to show the plot.)

* **Natural units.** Each panel has the label and unit of `opal_estimates()`. The prior works on the scale on which a parameter is estimated, often the log; its density is carried over to the natural unit. `scale = "estimated"` *(proposed)* shows it as the engine has it.
* **A shared value has one panel.** Its prior counts as in the objective: once under the default preset, once for each parameter under the legacy one. 0.2.0's plot leaves shared values out.
* **What has no panel is said:** estimated parameters without a prior are named. Recruitment deviations have a distribution, not a prior, and are not shown.
* For models of the 0.2.0 engine nothing changes.

Based on part 2 of #311 (`tmp-311-stock-tables`, f75f24de).

### NEWS entry

Goes under `# opal 0.2.9002 (development version)`:

> - `plot_prior_posterior()` works on models set up with `engine = "event_walk"`, in natural units or, with `scale = "estimated"`, on the scale of the estimate (#312).

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

A plot only.

## How it was checked

Densities of B0 and catchability against R's own `dlnorm()` and `dnorm()`; the probability between two values is the same on both scales; products of priors by hand. 4 deliberate mistakes: 3 noticed; the fourth, leaving out the match of names and draws, changes nothing today, because both have one order. Whole suite at 23cc4399: 231 files, 57,737 checks, no failure; one error in `test-mcmc-processes-v7.R`, which needs the installed package and comes on every branch when the tests run from source. `R CMD check` without tests, vignettes and manual: 2 NOTEs that were there before.

No vignette changes.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without tests, vignettes and manual, the tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GkGazF6ojDRRQzUqS
