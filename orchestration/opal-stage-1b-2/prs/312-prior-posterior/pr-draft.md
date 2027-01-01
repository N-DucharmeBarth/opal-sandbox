# `plot_prior_posterior()` on the new engine (#312)

![Priors and draws in natural units](prior-posterior.png)

(The draws of this picture are made up, to show the plot.)

* **Natural units.** Each panel has the label and unit of `opal_estimates()`. The prior works on the scale on which a parameter is estimated, often the log; its density is carried over to the natural unit. `scale = "estimated"` *(proposed)* shows it as the engine has it.
* **A shared value has one panel.** Its prior counts as in the objective: once under the default preset, once for each parameter under the legacy one. 0.2.0's plot leaves shared values out.
* **What has no panel is said:** estimated parameters without a prior are named. Recruitment deviations have a distribution, not a prior, and are not shown.
* For models of the 0.2.0 engine nothing changes.

Based on part 2 of #311 (`tmp-311-stock-tables`, f75f24de).

## How it was checked

Densities of B0 and catchability against R's own `dlnorm()` and `dnorm()`; the probability between two values is the same on both scales; products of priors by hand. 4 deliberate mistakes: 3 noticed; the fourth, leaving out the match of names and draws, changes nothing today, because both have one order. CHECKS

## NEWS

* `plot_prior_posterior()` works on models set up with `engine = "event_walk"`, in natural units or, with `scale = "estimated"`, on the scale of the estimate (#312).
