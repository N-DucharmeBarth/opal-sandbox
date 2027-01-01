# Decisions for #361

**User, 2026-12-31 (UTC): the bias adjustment follows a weight (lambda) on the recruitment and initial-age deviations. No extra option.**

* Default preset, lambda above 0: the deviations have SD `sigma_r / sqrt(lambda)`, and b follows for random, sampled and penalised deviations (`report.md`, "Weights" and change 2).
* Values of `recruitment_bias_adjustment` and `initial_bias_adjustment` given by the user, such as an imported ramp, are used as they are in penalised fits.
* The legacy preset stays as it is.
* A message names what the weight means ("the same as sigma_r = 1.2") and that `sigma_r` can be set instead.
* Lambda 0, told to the user with the recommendation: refused for random and sampled deviations, b = 0 in penalised fits.
* Why no option: for random and sampled deviations the other rule contradicts the model (B0 about 40% low, mean recruitment about 60% above the curve in the simulations); in penalised fits the values can be given by hand.

To build with it, told to the user on 2026-12-31 as my plan unless they object *(proposed)*: the refusal for shared deviations goes under the legacy preset too, with `b = 1/m - SE^2 / sigma_r^2` and a message; the SE of a deviation at a bound is taken as if it were not at the bound.

ENGINE-SPEC section 6 ("Open for #361") and R35 get this with the pull request of #361, marked "decided 2026-12-31".
