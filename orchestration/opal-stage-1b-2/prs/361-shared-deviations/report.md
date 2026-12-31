# Bias adjustment of shared and weighted recruitment deviations: study for #361

2026-12-31. opal `dev` a04317d4, read only. Scripts and results are in `study/`. Everything marked *(proposed)* waits for a decision.

## Answers

One formula covers questions 1 to 4. For `rdev = M z`:

    b = diag(M V0 M') - diag(M Cov(z) M') / sigma_r^2,    V0[k] = 1 / (lambda * copies[k]),    b kept within 0 and diag(M V0 M')

`V0 sigma_r^2` is the variance that the density gives z. `copies[k]` is 1 when the density counts a shared deviation once, and the number of steps that use it when it counts every step (legacy). `Cov(z)` is the block of the inverse Hessian over all estimated parameters.

| Question | Answer |
|---|---|
| **1. Shared recruitment deviations** | The formula of ENGINE-SPEC is right, with lambda 1 and one count each. It is exact for linear models. In simulations the mean recruitment multiplier is 0.995 to 1.004 with three tied steps at the end or pairs of steps, and 1.003 with one deviation per year in the quarterly yellowfin model. B0 is off by at most 3%, the same as without sharing. |
| **2. Initial ages** | The same formula works. The mean multiplier over the initial ages is 0.992 to 0.998, and 0.995 to 0.997 for the oldest age class. |
| **3. Legacy preset** | **There is a right b, so lift the refusal** *(proposed)*: `b = 1/m - SE^2 / sigma_r^2` for a deviation shared by m steps. The formula without the count, `1 - SE^2 / sigma_r^2`, puts B0 10% too high with pairs and 13% with four steps. The right b takes the true SD to be `sigma_r / sqrt(m)`, as R35 and R36 say, so opal should name that SD in a message. |
| **4. Weights** | Decision open, numbers sent earlier. My advice is that b follows the weight *(proposed)*: see "Weights". |
| **5. `opal_tune_sigma_r()`** | Count each distinct deviation once, in the sum and in the number. Sharing then adds no bias: `"update"` gives 0.583 with three tied steps and 0.582 with none (truth 0.6), `"ss3"` 0.567 and 0.566. Formulas are below. |
| **6. Deviations at a bound** | The formula alone does not help. The simplest rule that does *(proposed)*: **compute the SE of a deviation as if it were not at its bound**. All 240 test fits then settled, in 3.6 refits on average, against 180 of 240 with today's rule (b = 0 at a bound). |

**What the formula assumes**

* The true deviations follow the density of the fit. If the fit ties steps whose true deviations are independent, it does not hold: with four quarters sharing one deviation, B0 came out 9% too high and depletion 13% too low. With only the last three steps tied there was no measurable effect (B0 0.5% off either way).
* The data are close to linear in log recruitment. In one-deviation cases that are not, estimated recruits were 0% to 14% too high, and 1% to 6% at `sigma_r` 0.6.
* It puts the *estimated* recruits on the *estimated* curve. In theory the curve itself is then a little low when the data are poor, because the true recruits belong to the full variance. This comes from Methot and Taylor's method and not from sharing. With a tenth of the composition data, B0 is 2% to 3% low, also without sharing.

**Limits.** One annual model (Opakapaka) and one quarterly model (Indian Ocean yellowfin), both with steepness fixed. The quarterly model was run with penalised fits only, and its initial-age deviations are fixed. Question 6 was tested on Opakapaka without shared deviations.

## Derivation

Write the penalised fit near its optimum as a linear model with normal errors. The deviations z have variance `P = V0 sigma_r^2` under the density. The estimate `zhat` is then the posterior mean, and by the law of total variance

    Var(zhat) = P - Cov(z),

where `Cov(z)` is the posterior variance with the other parameters integrated out, that is, the inverse Hessian over all parameters. Hence `Var(M zhat) = M P M' - M Cov(z) M'`. For a normal deviation with variance v, `E exp(x) = exp(v / 2)`, so the estimated recruits average the curve when `b sigma_r^2 = diag(Var(M zhat))`. This is the formula. With M the identity and lambda 1 it is `1 - SE^2 / sigma_r^2` (Methot and Taylor 2011).

`study/exact.R` checks it in closed form:

* The largest error of the log mean multiplier is 1e-13 or less for four maps (identity, pairs, last three tied, four steps per year), lambda 0.25, 1 and 4, and both ways of counting. It is 3e-16 for a map with weights other than 0 and 1.
* `1 - SE^2 / sigma_r^2` is off by up to 0.54 in the log mean when the density has another variance.

**Tied in the fit, independent in truth** (m steps, `s = SE^2 / sigma_r^2`, equally informed): the b needed is `(1 - s) (s + (1 - s) / m)`; the formula gives `1 - s`. Mean multiplier with the formula at `sigma_r` 0.6:

| s | m = 2 | m = 3 | m = 4 |
|---|---|---|---|
| 0.05 (well informed) | 0.922 | 0.897 | 0.885 |
| 0.20 | 0.944 | 0.926 | 0.917 |
| 0.50 | 0.978 | 0.970 | 0.967 |
| 0.80 | 0.996 | 0.995 | 0.995 |
| 0.95 (hardly informed) | 1.000 | 1.000 | 1.000 |

So tying is harmless for b where one would do it, at a poorly informed end of a series.

**Not linear.** With data on the log of recruits plus other fish, the mean of estimated recruits is 1.00 to 1.14 times the curve. It is worst at `sigma_r` 0.9, error SD 0.3 and five times as many other fish.

## Simulations: shared deviations

Data come from opal's own engine with known deviations, `sigma_r` 0.6, true recruits on the curve on average. Only converged fits whose b had settled are used. A last step of 1.000 (0.000) means that the data say nothing about it, so b is near 0. Numbers are means over data sets with the Monte Carlo standard error in brackets. B0 and depletion (final spawning biomass / B0) are % differences from the truth. "Multiplier" is the mean over steps of `exp(rdev - b sigma_r^2 / 2)` and should be 1. "Few data" means a tenth of the composition sample sizes.

| Case | b | Fits used | B0, % | Depletion, % | Multiplier | Last step | Initial ages |
|---|---|---|---|---|---|---|---|
| Opakapaka, not shared | **formula** | 200 of 200 | +0.4 (0.6) | +0.3 (0.6) | 0.995 (0.003) | 1.000 (0.000) | 1.000 (0.004) |
| Opakapaka, not shared | prior variance in full | 200 of 200 | +8.0 (0.7) | -6.8 (0.5) | 0.931 (0.003) | 0.835 (0.000) | 0.877 (0.004) |
| same, few data | **formula** | 200 of 200 | -3.0 (0.8) | -0.7 (0.7) | 1.003 (0.003) | 1.000 (0.000) | 0.995 (0.004) |
| same, few data | prior variance in full | 200 of 200 | +9.2 (0.8) | -12.8 (0.6) | 0.898 (0.003) | 0.835 (0.000) | 0.849 (0.003) |
| last 3 steps and oldest 3 ages tied | **formula** | 400 of 400 | +0.5 (0.4) | +0.3 (0.4) | 0.995 (0.002) | 0.951 (0.024) | 0.998 (0.003) |
| last 3 steps and oldest 3 ages tied | prior variance in full | 400 of 400 | +8.0 (0.5) | -6.7 (0.4) | 0.934 (0.002) | 0.898 (0.023) | 0.876 (0.002) |
| same, few data | **formula** | 400 of 400 | -2.6 (0.6) | -0.6 (0.5) | 1.004 (0.002) | 0.959 (0.018) | 0.993 (0.003) |
| same, few data | prior variance in full | 399 of 400 | +9.6 (0.7) | -12.8 (0.4) | 0.900 (0.002) | 0.858 (0.016) | 0.847 (0.002) |
| same ties, true deviations independent | **formula** | 400 of 400 | +0.5 (0.4) | +0.2 (0.4) | 0.995 (0.002) | 0.956 (0.021) | 0.998 (0.003) |
| same, few data | **formula** | 399 of 400 | -2.6 (0.6) | -0.7 (0.5) | 1.004 (0.002) | 0.958 (0.017) | 0.993 (0.003) |
| pairs of steps and ages | **formula** | 199 of 200 | -0.2 (0.8) | +0.6 (0.7) | 1.001 (0.005) | 1.000 (0.000) | 0.993 (0.006) |
| pairs of steps and ages | prior variance in full | 200 of 200 | +4.8 (0.8) | -4.3 (0.7) | 0.958 (0.004) | 0.835 (0.000) | 0.885 (0.005) |
| same, few data | **formula** | 200 of 200 | -2.3 (0.9) | -1.3 (0.8) | 1.001 (0.004) | 1.000 (0.000) | 0.992 (0.006) |
| same, few data | prior variance in full | 200 of 200 | +5.3 (0.9) | -9.5 (0.8) | 0.931 (0.004) | 0.835 (0.000) | 0.864 (0.005) |
| pairs, legacy count | **formula** | 200 of 200 | -0.6 (0.6) | +0.5 (0.6) | 0.998 (0.003) | 1.000 (0.000) | 1.000 (0.004) |
| pairs, legacy count | 1 - SE^2/sigma_r^2 | 200 of 200 | +9.8 (0.6) | -9.0 (0.5) | 0.917 (0.003) | 1.000 (0.000) | 0.910 (0.004) |
| same, few data | **formula** | 200 of 200 | -2.8 (0.8) | -1.0 (0.7) | 1.002 (0.003) | 1.000 (0.000) | 0.996 (0.004) |
| same, few data | 1 - SE^2/sigma_r^2 | 200 of 200 | +7.5 (0.9) | -10.3 (0.6) | 0.920 (0.002) | 1.000 (0.000) | 0.907 (0.003) |
| yellowfin, one deviation per year | **formula** | 90 of 90 | -2.1 (1.1) | -1.3 (1.2) | 1.003 (0.004) | 1.037 (0.047) | fixed |
| yellowfin, one deviation per year | prior variance in full | 90 of 90 | -0.5 (1.1) | -2.9 (1.2) | 0.985 (0.004) | 0.960 (0.046) | fixed |
| same, true deviations by quarter | **formula** | 30 of 30 | +9.1 (2.2) | -12.7 (1.6) | 0.906 (0.003) | 0.895 (0.045) | fixed |
| one per year, legacy count | **formula** | 90 of 90 | -2.7 (0.9) | -1.3 (1.0) | 1.000 (0.001) | 1.012 (0.011) | fixed |
| one per year, legacy count | 1 - SE^2/sigma_r^2 | 90 of 90 | +13.2 (1.1) | -14.7 (0.9) | 0.876 (0.001) | 0.885 (0.009) | fixed |

"Prior variance in full" is b = 1 for a penalised fit with one count. The Laplace fits (60 data sets, b = the prior variance) give B0 within 2% for pairs and for legacy pairs. The checks of the wrapper against opal's own objective are in `study/checks.txt`: they agree to 2e-12.

**Legacy, if the user means `sigma_r` as the true SD.** The legacy density then does not describe the truth, and no simple formula is right. With pairs, the formula gives B0 -6.6 (0.7)% and `1 - SE^2 / sigma_r^2` gives +3.1 (0.8)%. The b needed in the linear case is `(1 - m s) (1 - (m - 1) s)`. The model itself says `sigma_r / sqrt(m)`, so the answer stays, with a message.

## Weights (question 4)

A weight lambda on the density is the same model as SD `sigma_r / sqrt(lambda)`. "Follow" is the formula above. "Today" is `1 - SE^2 / sigma_r^2` for penalised fits and b = 1 for Laplace and sampled ones. These tables hold a few more data sets than the message sent earlier, so some numbers differ by a point or two.

**Data simulated from the weighted density (SD `sigma_r / sqrt(lambda)`): B0 % / depletion %**

| lambda | Penalised, follow | Penalised, today | Laplace, follow | Laplace, today |
|---|---|---|---|---|
| 0.25 | +6.3 (1.5) / -3.4 (1.2) | -34.3 (0.9) / +55.8 (2.0) | +11.2 (3.6) / -8.6 (2.4) | -38.3 (1.9) / +63.9 (4.1) |
| 0.5 | +1.2 (1.1) / +0.4 (1.2) | -14.4 (1.0) / +18.5 (1.4) | +0.2 (1.8) / -1.1 (1.9) | -17.4 (1.5) / +19.9 (2.2) |
| 2 | -0.1 (0.7) / +0.2 (0.7) | +10.4 (0.8) / -9.2 (0.6) | -0.7 (0.9) / -1.7 (0.9) | +9.7 (1.0) / -11.0 (0.8) |
| 4 | -0.5 (0.5) / -0.1 (0.6) | +15.7 (0.6) / -14.0 (0.5) | -0.5 (0.6) / -1.8 (0.8) | +15.7 (0.7) / -15.5 (0.7) |

**Data simulated with SD `sigma_r`: B0 % / depletion %**

| lambda | Penalised, follow | Penalised, today | Laplace, follow | Laplace, today |
|---|---|---|---|---|
| 0.25 | +52.3 (1.3) / -33.7 (0.6) | -6.8 (0.8) / +8.3 (1.0) | +46.0 (2.1) / -32.8 (1.0) | -18.3 (1.3) / +20.0 (2.1) |
| 0.5 | +12.6 (1.1) / -10.6 (0.9) | -4.8 (0.9) / +5.7 (1.1) | +11.3 (1.3) / -12.1 (1.1) | -8.6 (1.1) / +7.0 (1.4) |
| 2 | -5.9 (1.1) / +5.5 (1.3) | +3.9 (1.2) / -4.4 (1.2) | -5.5 (1.1) / +3.2 (1.3) | +4.4 (1.2) / -6.6 (1.2) |
| 4 | -7.1 (1.1) / +6.0 (1.4) | +8.1 (1.3) / -8.7 (1.2) | -6.7 (1.1) / +4.0 (1.4) | +8.6 (1.3) / -10.5 (1.2) |

Sampled deviations, 12 data sets, data from the weighted density, posterior medians (selectivity held at its estimate; one of the 48 runs left out for poor mixing):

| lambda | b | B0 | Depletion | Multiplier |
|---|---|---|---|---|
| 0.25 | 1 (today) | -42.1 (1.3) | +77.6 (6.1) | 1.629 (0.048) |
| 0.25 | 4 (follow) | +5.2 (2.9) | -2.3 (3.8) | 1.001 (0.035) |
| 4 | 1 (today) | +16.3 (1.4) | -13.8 (1.7) | 0.873 (0.005) |
| 4 | 0.25 (follow) | +0.1 (1.2) | +0.1 (2.0) | 0.995 (0.006) |

* Following is right when the weight is meant as a statement about the SD. When the true SD is still `sigma_r`, following is worse than today at lambda 0.25 and 0.5, and about as good at 2 and 4.
* **Laplace fits at lambda 0.25 and 0.5 often fail.** Of 60 data sets, 14 to 22 failed at 0.25 and up to 10 at 0.5. Penalised fits that follow the weight failed or did not settle in 9 of 132 at 0.25. The rows use the fits that converged, so they may be selected.
* **Lambda towards 0** (one data set): following gives B0 4,765 at lambda 1, 7,332 at 0.25 and 64,159 at 0.05; at 0.01 b does not settle. With b = 0 it stays between 4,100 and 4,700 down to lambda 0.01. At lambda 0 there is no density, so nothing defines b.

**Advice *(proposed)*.** For lambda above 0, b follows the weight and a message names the implied SD. At lambda 0, refuse random or sampled deviations, and use b = 0 in penalised fits.

**Other packages** (read in their source; commits in "References"):

* *Stock Synthesis* multiplies the recruitment likelihood by its lambda (`SS_objfunc.tpl` line 1082) and takes the adjustment from the ramp of the control file, 1 under MCMC (`SS_popdyn.tpl` lines 13 to 62). The weight does not enter the adjustment. Its manual pairs a very low weight with the recruitment option that has no bias adjustment (`9control.tex` line 1129).
* *WHAM* and *Rceattle* use the full variance; I found no weight on this term in either.
* *AMAK* uses the full variance, with a lower weight only in early phases.

## `opal_tune_sigma_r()` (question 5)

For K distinct estimated deviations `z[k]` with standard errors `SE[k]` and density weight `w[k] = lambda * copies[k]` (1 under the default preset):

* `"update"`: `sigma_r^2 = var(z) + mean(SE^2)` over the K distinct values. With weights: `sum(w * ((z - mean(z))^2 + SE^2)) / K` (this divides the squares by K, where today's `var()` divides by K - 1).
* `"ss3"`: the weight on `log(sigma_r)` is `sum(w * b)` over the distinct values, with b from the formula above, and the squares are `sum(w * z^2)`. The change is `-g / (2 K)`. With w = 1 this is today's rule with one row for each distinct value.

Tuned `sigma_r`, truth 0.6 (for legacy pairs, true SD `0.6 / sqrt(2)`), 100 data sets, standard error in brackets, standard deviation between data sets after it:

| Case | update, once | update, every step | ss3, once | ss3, every step |
|---|---|---|---|---|
| not shared | 0.582 (0.006), 0.061 |  | 0.566 (0.006), 0.057 |  |
| last 3 steps, oldest 3 ages tied | 0.583 (0.006), 0.062 | 0.583 (0.006), 0.064 | 0.567 (0.006), 0.058 | 0.567 (0.006), 0.060 |
| last 20 steps, oldest 20 ages tied | 0.585 (0.007), 0.067 | 0.553 (0.014), 0.137 | 0.569 (0.006), 0.062 | 0.556 (0.015), 0.145 |
| pairs | 0.594 (0.008), 0.080 | 0.594 (0.008), 0.080 | 0.585 (0.008), 0.077 | 0.588 (0.008), 0.078 |
| pairs, legacy count | 0.596 (0.008), 0.083 | 0.596 (0.008), 0.083 | 0.590 (0.008), 0.082 | 0.592 (0.008), 0.082 |

The two ways of counting give the same mean for pairs and three tied steps. With 20 steps tied, counting every step doubles the spread and lowers `"update"` by 0.032 (0.011). `"ss3"` is about 0.015 below `"update"` whether deviations are shared or not. In three of the five cases one of the 100 data sets gave no answer.

## Deviations at a bound (question 6)

A bound was put 0.1 or 0.01 inside the free estimate of the largest (or smallest) deviation, or 0.003 or 0.03 outside it, in 30 data sets: 240 fits for each rule.

| b of a deviation at a bound | Settled | Mean refits | Largest error of b | Largest error of B0, % |
|---|---|---|---|---|
| 0 (today) | 180 of 240 | 6.4 | 0.83 | 4.9 |
| prior variance in full (SE = 0) | 205 of 240 | 5.3 | 0.47 | 5.7 |
| **SE as if not at the bound** | **240 of 240** | **3.6** | **0.06** | **5.1** |

Errors are against the fit without the bound. The B0 errors come mostly from the bound cutting the deviation short, at 0.1 inside; at 0.01 inside, the last rule is at most 0.5% off.

* **Why today's rule jumps:** b drops from about 0.7 or 0.9 to 0 when the deviation meets its bound. That moves the best value of the deviation away from an upper bound, b rises again, and so on: with an upper bound inside the free estimate, none of the 60 fits settled.
* **It can also stick:** with a *lower* bound 0.003 outside the free estimate, 27 of 30 fits stayed at the bound with b = 0, though the free estimate is allowed.
* **Rule:** when b is computed, keep the deviations that are at a bound in the Hessian. Other parameters at a bound stay out, as today. If that Hessian is not positive definite, use today's rule. b then changes smoothly as a deviation meets its bound.
* **For `opal_tune_sigma_r()`:** the same SE would let such a deviation count instead of dropping out. I have not tested that.

## Changes to ENGINE-SPEC *(all proposed)*

**1. R35, "Shared deviations in penalised fits"** (questions 1 to 3).

> *Present:* "Starting point for the derivation, for `rdev = M z`: the variance the density gives a deviation less the variance left after the fit, `b = diag(M M') - diag(M Cov(z) M') / sigma_r^2`. With M an indicator this is the formula above with the SE of the shared value. Under the legacy preset, which counts a shared deviation once per step, the refusal stays unless #361 derives that case too."

> *Proposed:* "For `rdev = r0 + M z`, b is the variance the density gives a deviation less the variance left after the fit, `b = diag(M C^-1 M') - diag(M Cov(z) M') / sigma_r^2`, kept within 0 and its first term. C is the identity under the default preset, and the diagonal matrix of the number of steps that use each column under the legacy one, as for random deviations. `Cov(z)` is the block of the inverse Hessian over all estimated parameters. A deviation shared by m steps then has `1 - SE^2 / sigma_r^2`, or `1/m - SE^2 / sigma_r^2` under the legacy preset, where a message says that its SD is `sigma_r / sqrt(m)`. The formula takes the true deviations to be shared as in the fit. Initial-age deviations follow the same rule. The refusal is lifted under both presets."

*Why:* exact for linear models, and the mean multiplier is within 1% of 1 in the simulations; the legacy case is the same derivation with another prior variance.

**2. End of section 6, "Open for #361"** (question 4, only if the project lead chooses that b follows the weight).

> *Present:* "deviations with a weight are drawn with SD `sigma_r / sqrt(lambda)`, but the walk still corrects their mean by `b sigma_r^2 / 2`, so that with a weight below 1 the simulated mean recruitment lies above the curve (1.72 times at lambda 0.25 and `sigma_r` 0.6), as the fitted model says."

> *Proposed:* "Deviations with a weight lambda above 0 have SD `sigma_r / sqrt(lambda)`, and b follows: C in R35 is multiplied by lambda, for random, sampled and penalised deviations with an adjustment from `opal_bias_adjust()`. An imported ramp is used as it is. Setup names the implied SD. With lambda 0 there is no density: random or sampled deviations are refused, and `opal_bias_adjust()` gives b = 0."

If the lead chooses the warning instead, C stays without lambda and the warning says how far the mean recruitment lies from the curve: `exp((1 / lambda - 1) sigma_r^2 / 2)`.

**3. R35, `sigma_r` of penalised fits** (question 5).

> *Present:* "Shared ones are refused, with `opal_bias_adjust()`, until #361; one then counts once."

> *Proposed:* "A shared one counts once, in the sums and in the number of deviations. Under the legacy preset its square, its SE^2 and its b are multiplied by the number of steps that use it, as in the density."

**4. R35, deviations at a bound** (question 6). New rule after the one on profiles:

> *Proposed:* "The SE of a deviation at a bound is the one it would have without the bound: deviations at a bound stay in the Hessian from which `opal_bias_adjust()` and `opal_tune_sigma_r()` compute b, other parameters at a bound do not. If that Hessian is not positive definite, b is 0 there, as in 0.2.4."

*Why:* with b = 0 at a bound, the adjustment jumps between refits or holds a deviation at a bound that it need not touch.

Tests that #361 could take from here: the closed-form cases of `study/exact.R`, one tied and one legacy fit against `study/lib.R`, and the upper bound 0.1 inside the free estimate.

## References

* Methot, R.D. and Taylor, I.G. (2011). Adjusting for bias due to variability of estimated recruitments in fishery assessment models. *Canadian Journal of Fisheries and Aquatic Sciences* 68: 1744-1760. doi:10.1139/f2011-092
* Methot, R.D. and Wetzel, C.R. (2013). Stock synthesis: a biological and statistical framework for fish stock assessment and fishery management. *Fisheries Research* 142: 86-99. doi:10.1016/j.fishres.2012.10.012
* Maunder, M.N. and Deriso, R.B. (2003). Estimation of recruitment in catch-at-age models. *Canadian Journal of Fisheries and Aquatic Sciences* 60: 1204-1216. doi:10.1139/f03-104
* Source read: Stock Synthesis b2b0b034 and its manual 6926cfce, WHAM 36e1c143, Rceattle 387d191b, AMAK 1c3b5ac1.
