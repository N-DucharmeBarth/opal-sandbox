# The new engine: likelihoods, simulated data and residuals

## What this changes

This adds the objective of the new engine: seven weighted terms (recruitment, initial recruitment, prior, penalty, index, length compositions, weight compositions). Under the legacy preset their sum equals that of the 0.2.0 engine for the four bundled models, apart from rounding. **Nothing uses it yet:** `opal_obj()` stays on the 0.2.0 engine until #301, so no result changes, apart from one new error of `opal_setup()` (see "Setup").

R7 and R57 below are rules of `dev/ENGINE-SPEC.md`: R7 says that one function per likelihood fits, simulates and gives residuals, R57 how the prior of a shared parameter counts.

**Likelihoods** (`R/engine-likelihood.R`, `R/engine-objective.R`)

* Multinomial, Dirichlet-multinomial and Dirichlet for compositions, lognormal for indices, each as one function (R7).
* The Dirichlet-multinomial is the *saturating* form: its concentration theta does not depend on the number of fish n, so the effective sample size approaches 1 + theta as n grows. In the other ("linear") form the concentration is theta times n. It takes unrounded data under the default preset.
* With `catchability_unit = "centred"` the expected index is divided by its mean over the rows of the same index and the same version of catchability, as in 0.2.0.
* The prior of a parameter that several elements share counts once under the default preset (R57). The legacy preset counts it once per element, as 0.2.0 does. This changes tables of #298, which was reviewed without it.

**Simulated data**

* Samples have n fish; a fractional n is rounded up or down at random, with n as the mean.
* They follow the weights (lambda) of indices, deviations and the multinomial, and warn where they cannot.
* `simulate()` keeps deviations that the map fixes at their values, and stops when random deviations share a value or have a prior.

**Residuals**

* Without random effects, one-step-ahead residuals are exact. Samples below one fish have none, and one message says how many.
* With random effects (`R/engine-predict.R`): RTMB's `oneStepPredict()`, as in opal 0.2.4, for indices and the three composition likelihoods. **These have the error of the Laplace approximation**, as the fit has. In small models with 12 recruitment deviations an index residual was off by up to 0.2 (all ages) or 0.3 (recruits) with a `sigma_R` of 0.6, and 0.8 or 1.6 with 1.
* **An index residual could be finite and wrong without a warning**, in RTMB with its default steps and in opal 0.2.4: 2.57 where 0 is exact, for a precise index (SD 0.02) of a stock whose old fish keep the index up when recruitment fails, with large recruitment deviations (SD 1.4). RTMB draws a spline through points that lay too far apart. The points now lie at fixed parts of the index SD, and a residual is given only if halving the distance changes it by at most 0.01.
* **A failed evaluation gives a blank residual with a reason, never a number.** TMB 1.9.25 can end an integral early where the model has no finite value, without a warning (reported to TMB: https://github.com/kaskr/adcomp/issues/428). opal reads what `tmbprofile()` prints and blanks the residual. This is a workaround until TMB warns. If an installed TMB prints something else, the warning `osa_steps_unreadable` says so, and there are then no index and count residuals with random effects.
* **Not seen:** an inner optimisation that ends in a wrong but finite minimum, and two different values of the random effects that fit the data about equally well. An ordinary composition residual can then be wrong and shown (-11.0 where -1.18 is exact). In artificial models with a separate strong effect on each bin 44 of 2,976 residuals were off by more than 0.3; with the effect of one recruitment deviation none of 1,341 (at most 0.16). Several deviations with two solutions were not examined. `dev/ENGINE-SPEC.md` (R7) says so.
* What a Dirichlet or Dirichlet-multinomial residual needs beforehand (whether the bin is expected to be all but empty, how far to sum, on which scale to integrate) is taken at the random effects given the observations before that bin. 0.2.4 took it at those fitted to all data, so a later sample could blank an ordinary residual or, in an extreme case, make one wrong. If those random effects are not found, the residual is blank with a reason. This costs one inner optimisation per bin: for 60 residuals of Opakapaka as a Dirichlet-multinomial 857 s instead of 767 s, on a shared machine.
* With a `sigma_R` of 1 the Laplace density of an index of recruits can jump. The residual then depends on the steps, or an evaluation fails, and it is blank, also for ordinary values. In small models with 12 years this was 8 of 144, and none for an index of all ages or with a `sigma_R` of 0.6. In very short series (3 or 6 years, no recruitment carried over) it was 20 of 28, and 5 of 28 with 0.6.
* A Dirichlet residual of a far outlier can also be finite and wrong, with a high concentration and a strong random effect: 2.4 where 8.7 is exact. Every Dirichlet residual above 1 in size is therefore calculated a second time on another scale, and is blank with a reason if the two differ by more than 0.01. The price: some right values are blank too, nearly all of them beyond 4, and the Dirichlet residuals take about half as long again.

**Setup**

* An empty bin in a Dirichlet sample with `add_to_comp = 0` is now an error of `opal_setup()` (`setup_dirichlet_zero`), under both presets: the objective was infinite. Until #301 a model is stopped only if the data of the 0.2.0 engine have the empty bin too: with `tails = "truncate"` that engine still puts the observed fish outside the size range into the end bins, so such a model can run, and goes on as before.
* Of a model that only the new engine can run, `opal_setup()` already gives that engine's messages about compositions, because there is no 0.2.0 engine to give its own.
* From #301 on, a message says which Dirichlet samples have empty bins (`setup_dirichlet_empty`); until then `opal_setup()` holds it back.
* Rows that share a label must have the same prior under the default preset (R57). The error is in the new engine's tables; `opal_setup()` raises it from #301 on, because the 0.2.0 engine still counts every prior.

**Package:** `methods`, which is part of R, is now in `Imports`.

## Checks

* Objective of the four bundled models against 0.2.0 under the legacy preset; values worked by hand; tests by a separate author from the specification (`test-spec-300-likelihoods.R`).
* Index residuals against integration: 400 values with a curved mean, error at most 0.03, all of it the Laplace approximation (before: above 0.5 in 7); 500 random values with outliers up to 60 SDs, at most 0.11, none blank below 30.
* Index residuals of small opal models with a `sigma_R` of 0.6 and 1, 576 values: within 0.08 of the Laplace density integrated on a finer grid.
* Dirichlet residuals, 700 random values with concentrations from 2 to 1e7 and exact values between -4 and 7: within 0.015 of integration, 11 blank. In 1,474 extreme cases one wrong value is still shown (25.1 where 16.8 is exact), 155 before the second calculation; 89 right ones are newly blank, one of them below 3.
* Opakapaka with random effects, all 1,202 composition residuals: none failed and no walk ended early; 1.9 hours beside other runs. In the first 100 the check changes no value, needs the same 1,340 evaluations of the model and takes the same time (288 s, 293 s without).
* Opakapaka, 20 index values: 1,290 evaluations of the model, 1,443 before; the same values to 3e-6.

* Full extended suite: 47,691 checks, no failure, 4 skips (the four of `dev`: two fit self-tests, the benchmark baseline and the installed-package check). R CMD check without vignettes: no error or warning, 2 notes that `dev` has too (hidden files, undefined globals).
* 9,966 outputs of the 0.2.0 engine and the setup are identical to those of `dev` (ca85ff29).
* Memory that `opal_setup()` allocates for Opakapaka: 12.7 MB, 0.873 of the baseline (0.864 in #299).

* An outside review ran the ten test files of this area on Windows 11 on the head before its findings were repaired: 22,519 checks, no failure. Its two findings (residuals with random effects; a `tails = "truncate"` model that was stopped) are repaired here, each with hand-worked tests that failed before.

**Not run:** the timing cases, the repaired head on Windows, macOS, and all index residuals of a full assessment.

**Left out, because it needs #301 or fits:** the sentences of the help on Stock Synthesis's `addtocomp` (R54) and the numbers on the Dirichlet's constant; and of the tests in ENGINE-SPEC section 12 those that need fits: rounded against unrounded data on a real model, recovery with fish outside the size range (#380), and the message when theta runs to its bound.

**Sources.** The pipeline of compositions, the index and the priors come from opal 0.2.0, which was built on Darcy Webber's `sbt`; constants added to compositions are as in Stock Synthesis (Methot and Wetzel 2013). The Dirichlet-multinomial is the saturating form of Thorson et al. (2017). One-step-ahead residuals follow Thygesen et al. (2017) and, for compositions, Trijoulet et al. (2023); the split of a multinomial into binomials is that of RTMB. Residuals with random effects use TMB (Kristensen et al. 2016) and RTMB; the ends of the sums, the repeats for outliers and the logits of the shares come from opal 0.2.4 (#393).

NEWS (for the release that has it):

> * `opal_setup()` stops for a Dirichlet sample with an empty bin when `add_to_comp` is 0 (`opal_setup_dirichlet_zero`): its likelihood is infinite. Set a small constant, or pool the bins with `min_size` and `max_size` (#300).

Closes #300. The engine side of #352 and #364 is in here (rules R32 and R31 of `dev/ENGINE-SPEC.md`); they stay open until #301 makes the new engine the one that `opal_obj()` uses.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HxAj7oAisPXT19tb8
