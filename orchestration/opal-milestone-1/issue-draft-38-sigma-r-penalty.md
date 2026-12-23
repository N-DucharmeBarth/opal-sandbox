## Problem

A penalised fit that **estimates** `sigma_r` as a parameter gives a value far too low, or none at all. A fit with `sigma_r` fixed, the default of a new configuration, is not affected.

The recruitment penalty is, up to a constant, the sum over the deviations of `dev^2 / (2 sigma_r^2) + log(sigma_r)`. A penalised fit pulls poorly informed deviations towards 0, so the estimates vary less than recruitment does. The second term then drags `sigma_r` down with them, often to its lower limit. What is missing is the uncertainty of the deviations: about, `sigma_r^2 = var(dev) + mean(SE^2)`.

`opal_bias_adjust()` (#359) corrects mean recruitment, not this.

## Evidence

Data simulated from fitted models with a known `sigma_r`, then refitted: 600 Opakapaka data sets (100 for each of `sigma_r` 0.3, 0.6 and 0.9, with the full composition data and with a tenth of it) and 40 Indian Ocean yellowfin data sets (`sigma_r` 0.6). The bias is the mean over the usable answers of a case (range over the cases).

| Method | Opakapaka: usable of 600 | Bias of `sigma_r` | Yellowfin: usable of 40 | Bias |
| --- | --- | --- | --- | --- |
| estimated in the penalised fit (opal today) | 251 | -74 to -38% | 14 | -73% |
| `log(sigma_r)` weighted by the sum of b (Stock Synthesis) | 317 | -9 to +13% | 29 | -15% |
| updated between refits | 560 | -5 to 0%; +13% at 0.3 with a tenth of the data | 40 | -1% |
| random effects (Laplace) | 554 | -5 to 0% | not run | |

* The positive values mostly mean that low answers were lost.
* The Stock Synthesis weighting has an answer close to that of the update in each of the 12 data sets that were profiled over `sigma_r`, but the refits missed it in 11.
* Typical time on Opakapaka: 7 s for the update, 6 s for the weighting, 61 s for Laplace.
* Limits: the data came from the model that was fitted, so there is no misspecification; two models.

Scripts, tables and figures: `orchestration/opal-milestone-1/prs/sigma-r-penalty/results.md` in the sandbox.

## Decision

One function that the user calls, next to `opal_bias_adjust()`, with **both methods** as a documented choice. The objective of opal does not change. Working name `opal_estimate_sigma_r(fit, method = )`:

* **`"update"`, the default.** Fit with `sigma_r` fixed, set it to `sqrt(var(dev) + mean(SE^2))`, compute the bias adjustment b again, refit, until both settle. It gives no standard error of `sigma_r`.
* **`"ss3"`.** `sigma_r` is estimated with `log(sigma_r)` multiplied by the sum of b, as Stock Synthesis does (`sd_offset_rec = sum(biasadj) * sd_offset`, `SS_popdyn.tpl` line 62; `recr_like = sd_offset_rec * log(sigmaR)`, `SS_objfunc.tpl` line 759; source at b2b0b03), b recomputed between refits. For comparison with an SS3 model that estimates `sigma_r`. It can report a standard error.

Both return an ordinary fit with `sigma_r` **fixed** at the answer and its b. With `sigma_r` fixed the weighted term is a constant, so the other estimates are those of the weighted fit, and the weight stays inside the function.

* **No false answer.** When `sigma_r` collapses, reaches a limit or does not settle, the function says so and does not return the value as an estimate.
* **A message** when a penalised fit estimates `sigma_r` directly, naming this function and random effects.
* The help compares the methods with the table above, and recommends random effects where the model can afford them.

## To settle in the pull request

1. **Can `"ss3"` find its answer more often?** Search over fixed values of `sigma_r`, with b settled at each, instead of plain refits. Not tried yet. Tried on the study's data sets first; the help promises only what they show.
2. **Number of refits.** The update took a median of 7 to 41 on Opakapaka and 8 on yellowfin, so a limit of 1, as in `opal_bias_adjust()`, is not enough. Can the step be accelerated without losing reliability?
3. **Which deviations count.** The study used recruitment and initial-age deviations together. Deviations fixed at 0 or at a bound do not count; one that several steps share counts once (#361).
4. **Uncertainty.** With `sigma_r` fixed at its answer, the intervals of B0 and depletion treat it as known. In the study the 95% intervals of the update held the truth in 90 to 96% of the Opakapaka data sets, and in 85% for B0 on yellowfin (88% with the true `sigma_r`). The help says so.
5. **Starting values.** A refit can start where the stock cannot support the catches; the study shifted the deviations so that recruitment stayed the same.

## Acceptance

* On a subset of the study's data sets, both methods reproduce its results, or better ones, reported in the pull request.
* The term of `"ss3"` equals SS3's formula on a small example. With b = 1 everywhere it is opal's own penalty.
* A collapsed case and one that does not settle return no estimate and say why.
* Fits that do not call the function are unchanged: objective, gradient, results and time.
* The returned fit's configuration can be kept with `init_from()` (with #373).
* Help, NEWS, DESIGN and ENGINE-SPEC credit Methot and Taylor (2011, doi:10.1139/f2011-092) for b and the relation behind the update, Stock Synthesis (Methot and Wetzel 2013, doi:10.1016/j.fishres.2012.10.012) for the weighting, and r4ss, which reports the same quantity as the update.

Goes with #361 and #373.
