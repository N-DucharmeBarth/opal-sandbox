# #312, first part: residuals on the new engine, review

Reviewer's session, 2027-01-02 (UTC). Fork branch `tmp-312-osa` 74c712fc on 1c0b6fcf. Report only. Everything below was run on the installed head unless it says "read".

**Verdict: the residuals are right. In every model that I worked out myself, with and without random effects, opal gives my numbers. Nothing blocking. Two should-fix, on what the user is told, and a few small points.**

## Should fix

**1. The expected time is 20 to 40 times too short for small and medium models.**

| Model | Expected | Took |
|---|---|---|
| 5 years, 5 deviations, multinomial, 50 fish: 85 residuals | 2.6 s | 75 s |
| the same, one fleet and two years | 0.6 s | 17 s |
| the same, Dirichlet | 27 to 39 s | 97 s |
| Opakapaka, random recruitment, the 14 residuals of 1960 | 41 s | 71 s |
| the same, the 16 residuals of 1990 | 111 s | 195 s |

(On a machine with three or four jobs; that explains a factor of up to two, not 30.)
One evaluation is timed as `runtime$fn()` (0.6 ms in the small model). A step of `tmbprofile()` also restores the variables of the model (`evalAlongLine`, `restore.oldvars`: 43% of the time in a profile), and each residual has its own set-up: together about a second for each residual, which the estimate does not have. For Opakapaka (0.16 s an evaluation) it hardly matters, so the quoted one to one and a half hours stand, within the factor of two that the notes give.
What the user sees: below 30 expected seconds nothing is said, so the first model runs for over a minute in silence; `max_hours` is off in the same way. Progress is right in kind, as it uses the speed so far.
Fix: time one real call of `.opal_predict()` for one observation beside `fn()`, or add a fixed cost for each residual and each step.

**2. An outlier in the first value of an averaged catchability shows up in the years after it, and nothing says so.**
The rule itself is right (below). But with the first value four times too high, a model with two random deviations gives:

```
year  residual  reason
2001        NA  informs catchability: the first value of one without an informative prior
2002     -5.92
2003     -2.35
2004     -1.91
2005     -1.43
```

A user reads that 2002 is the bad year. The help says that "all other values are compared with their prediction given this one", which is true and does not warn. Add a sentence: when the values just after the first are all far off on one side, look at the first one. The same belongs in the table of reasons.

## Small

3. `predicted` in a model with random effects is the value at the effects fitted to all data, not the prediction that the residual is measured against. The help does not say so. In the example above it hides the point: 2002 is 38% below `predicted`, and its residual is -5.9.
4. `predicted` and `observed` cannot be used to check a residual of an averaged q for the same reason. One sentence covers both.
5. Other random effects without a prior are not noticed. With B0 as a random effect and no prior the first residual is 3.9 and the others -3.3 to 2.9, shown as if they were right, although there is no predictive distribution either. Unusual, but the promise is that a residual that may be wrong is not shown. A refusal or a reason would keep it.
6. The summary calls `family` what the table calls `distribution`.
7. `years` in text (`"1990"`) is accepted for the choice and works; an index name given as `fleets` stops with a list of fleets, which is good, but does not say that an index is chosen by its fleet.
8. `plot_osa_residuals()` has one vertical scale for all panels. One bad index flattens all others. It was so before.
9. The message on samples below one fish counts all samples, also those that `fleets` and `years` leave out (read).

## Checked and right

**Without random effects, against my own binomial, beta and beta-binomial formulas.** For each bin the range from the probability of fewer to that of as many fish: 15 models, 50 to 80 residuals each, **none outside its range** (1e-6). Multinomial under both presets, Dirichlet-multinomial, Dirichlet; samples of 2 fish (`n_cap` 2.4) and below one; `var_adjust` 2 with lambda 0.1 (76 to 4 fish); theta 0.01 and 0.001; tails pooled and truncated; a fleet with lambda 0. Index: the residual is log(observed / predicted) over `sqrt(sd^2 + extra^2) / sqrt(lambda)`, with creep.

**Standard normal on data from the true model**, 40 data sets each, all effects fixed:

| | Number | Mean | SD | KS test, p |
|---|---|---|---|---|
| multinomial, 30 fish | 3,200 | -0.02 | 0.98 | 0.23 |
| Dirichlet-multinomial | 3,197 | 0.01 | 0.99 | 0.49 |
| Dirichlet | 3,200 | 0.02 | 1.00 | 0.21 |
| multinomial, 2 fish | 2,946 | -0.01 | 1.00 | 0.76 |
| Dirichlet-multinomial, theta 0.1 | 2,637 | 0.01 | 1.01 | 0.96 |
| lambda 0.3; index lambda 0.25 with extra SD | 3,196 | -0.02 | 0.98 | 0.65 |
| index | 200 | 0.05 | 1.03 | |

**With random effects, against integration on a grid** (one deviation 401 points, two 61 x 61; my own likelihoods and order of conditioning, and the same random points in the ranges of the counts). Largest difference:

| Model | Index | Compositions |
|---|---|---|
| one deviation, multinomial | 0.000 | 0.003 |
| Dirichlet | 0.000 | 0.003 |
| Dirichlet-multinomial, theta 0.05 | 0.001 | 0.000 |
| index value three times too high (residual 4.3) | 0.000 | 0.005 |
| a composition outlier (-7.1 to 11.2) | 0.000 | 0.005 |
| lambda 0.25 for the index, 0.5 for the samples | 0.000 | 0.002 |
| extra SD 0.3 and creep | 0.000 | 0.002 |
| averaged catchability with compositions | 0.000 | 0.003 |
| two indices, two deviations, sigma_R 0.6 / 1 / 1.5 | 0.015 / 0.032 / 0.057 | |
| index SD 0.01 | 0.011 | |
| averaged catchability, sigma_R 0.6 / 1 | 0.007 / 0.046 | |
| averaged catchability, first value 20 times too high (-12.5 to -2.7) | 0.001 | |

What is left grows with sigma_R, as the error of the Laplace approximation does. The help gives larger limits.

**The first value given to all others (your question 4).** It changes no other residual. Two averaged catchabilities, the second index starting in 2003, so that the value of the first index in 2002 comes before it. My integration does not use the second index's first value for 2002; opal does. 1.8892 against 1.8886, and for the rest at most 0.006 (sigma_R 1: 0.02). The reason is exact: with a flat q the integral over q of the density of its first value is the same whatever the stock is. With opal's own wide prior, which counts as none, it is not exact but the effect is of the order of sigma_R^2 over the variance of the prior.

**Blanks.** An index value 10,000 times too high is blank as an extreme outlier, above its prediction, with the warning. Reasons seen and true: lambda 0, below one fish, exhausted, last bin, not used, outside the model years, not calculated, informs catchability.

**A part gives the numbers of the whole**: Opakapaka without random effects identical (96 residuals); with them 16 of 85 within 1e-10, one year alone identical, averaged q 3e-12; the value that informs q stays the same one.

**As a user.** No fit, wrong years and fleets, an empty choice, `max_hours` in text or too small, `conf`: messages that say what to do. A point of a profile and a stored fit that is read again work as they should; a refit drops the residuals. The bundled models take 2 to 5 s without random effects. Plots draw with an empty dataset.

## Mistakes on purpose: 12, 8 noticed by `test-osa-v7.R`

Noticed: the first value not given to the others; the first by row instead of by time; the default prior of q counted; random points that change with the choice; edges of the bins swapped; the time of an interval at its start; `max_hours` in seconds; index residuals in the wrong rows.

**Not noticed** (other test files were not run on these):

* a prior with weight 0 on an averaged q counts as a prior, so its first value would get a residual;
* the warning on blank residuals never comes;
* `failures` in the summary is always 0;
* compositions are taped without `.opal_with_tape_settings()` (#411): the test looks at the index only.

## Not checked

The whole suite, `R CMD check`; a large model with random effects (Opakapaka: two years only, for the time); weight compositions, several sexes and quarterly models with random effects; residuals against 0.2.0 by myself (the tests of the branch do it, 1e-8 and 1e-4); the merge with #444; `alternatives.md` and the fast residuals, which come later.

# Second part: 494a7946 (`tmp-312-draw`), the fast residuals, 2027-01-02

**Verdict: the draw is right and the residuals are standard normal when the model is true. No wrong number for a usual model. Two should-fix.**

## Should fix

**1. A random effect without a prior gets fast residuals that mean nothing.** B0 as a random effect, no prior, index only.
`method = "one_step"` refuses it (`osa_no_prior`), as ruled. The default does not: `.opal_osa_v7()` sets `inputs$random <- character()` after the draw and only then calls `.opal_osa_check_priors(inputs)`, which finds nothing random.
What the user gets: five residuals between -0.9 and 0.9 and no sign of trouble. The drawn `log_B0` is 216, 267 and 325 for three seeds (B0 of 1e94 and more). The chains were called settled in 3 of 4 tries (R-hat 1.01, 74 effective draws): a check of two chains cannot see that a distribution has no end.
Fix: call the check before the draw. Averaged catchability stays allowed, as its distribution given all data is proper.

**2. The call for the last step fails for a survey with gaps.** The message prints `years = 2001:2010`. With an index in 2001, 2004, 2007 and 2010 and no compositions the copied call stops: "`years` must be among those with indices or compositions ... Not '2002', '2003', ...". Every survey that is not annual meets this unless compositions fill the years.
Fix: print the years that exist, or let `years` ignore years inside the range of the data. I would do the second: `years = 2004:2023` is what people type. The same line is in 127902e2.

## Small

3. Shared deviations: `random_effects` lists each copy, and `standard` divides by `sigma_r`. On this base the density counts a deviation that two steps share twice, so its SD is `sigma_r / sqrt(2)`. Use `deviation_terms` when #361 is in.
4. With `years = 1990:1995` the columns `mean_late` are those of 1990 to 1995. The help says "its last 20 years"; "the last 20 of the years calculated" is what it is.
5. Extreme outliers are blank and so not in the mean either. The help says it for the SDNR only.
6. `method = "exact"` gives R's own message on `arg`. The help calls these residuals "exact", so people will type it.

## Checked and right

**The draw against integration on a grid** (two free deviations, 45 x 45 or 61 x 61; my own likelihoods). Mean and SD of 3,000 draws of two chains:

| Model | Chains | Grid |
|---|---|---|
| multinomial | -0.632 (0.284), 0.042 (0.204) | -0.631 (0.285), 0.034 (0.211) |
| Dirichlet-multinomial, sigma_R 1.2 | -1.967 (0.748), -0.314 (0.454) | -1.953 (0.732), -0.315 (0.465) |
| averaged catchability, deviations | -0.265 (0.239), 0.093 (0.214) | -0.266 (0.241), 0.096 (0.210) |
| the same, log q | -6.967 (0.092) | -6.966 (0.092) |
| ramp, b = 0.3 | 0.333 (0.185), -0.359 (0.253) | 0.337 (0.182), -0.359 (0.250) |
| fitted with `sigma_r` estimated (0.204) | -0.089 (0.145), 0.412 (0.137) | -0.092 (0.149), 0.414 (0.136) |
| lambda 0.25 recruitment, 0.5 index and samples | 0.505 (0.348), -1.195 (0.674) | 0.505 (0.340), -1.193 (0.677) |
| weight 0 on recruitment | 1.373 (0.134), -0.486 (0.438) | 1.373 (0.138), -0.490 (0.444) |
| two steps share one | -0.251 (0.253), 0.252 (0.158) | -0.252 (0.256), 0.249 (0.156) |

**Standard normal on data from the true model** (five random deviations, one index, two fleets with 40 fish, fixed effects at the truth):

| | Data sets | Index | Compositions | Deviations |
|---|---|---|---|---|
| catchability fixed | 380 | 0.02, SD 1.03 (KS p 0.17) | 0.01, 1.00 (0.11) | -0.02, 0.99 (0.34) |
| catchability averaged | 200 | 0.01, SD 0.95 (0.31) | 0.02, 1.00 (0.29) | -0.03, 1.01 (0.74) |

Neighbouring index residuals are not correlated (0.03, 0.00).

**Seeds.** The same seed gives the same draw and residuals; the caller's random numbers and the settings of TMB are as before; `seed = NULL` gives another draw each time and is repeatable after `set.seed()`. A choice of types, fleets or years has the same draw and the same numbers.

**Not settled.** The longer run and the error work (tests, and three mistakes on purpose).

**Summary.** `mean_limit` is right for independent residuals. With one value the SDNR is NA and the limit is given; without any all are NA. Opakapaka, five seeds: index SDNR 0.35 to 0.39, second index (7 values) 0.14 to 0.48. So the help is right to ask for two or three seeds, above all for short series.

**Kind of residual.** Kept by save and read, by `opal_update(control = )`, and in both plots and the normal plot; fast and exact ones stay side by side under two names; a refit drops both. A model without random effects says "exact conditional CDF" whatever `method` is.

**The findings on the exact part (05aedcf7).** Time: expected 87, 14, 13 and 91 s, taken 78, 16, 12 and 89 s (it was 2.6 for 75); Opakapaka, 16 residuals of 1990: 275 for 333 s on a busy machine, 78 s of them to find out. The reason of a first value of q and the help on `predicted` are there. My four mistakes are noticed now. Opakapaka's fast residuals took 11 s.

**Mistakes on purpose**: 13, 12 noticed by `test-osa-v7.R`. Not noticed: taking the first step of the chain, in the warm-up, for the draw.

**Not checked.** Chains on IO yellowfin and WCPO bigeye; the whole suite; a distribution with two separate peaks, which two chains can both miss.

# Look at the head that is to open: 4e4ec2a5, 2027-01-02

**Right. Nothing to fix.** Looked at: the changes since 30bdc717 that concern the residuals. What came in with #361, #453 and #454 was not reviewed again here.

- **The draw with its new scale** (variance of the Laplace approximation as a dense matrix) against integration on a grid, 1,500 steps in each of two chains: mean and SD of the deviations within 0.013 in six models (sigma_R 0.6 and 1.2, averaged catchability, sigma_R estimated, weights of 0.25 and 0.5, two deviations shared), which is the error of sampling. With one random effect alone it works too.
- **On data simulated from the model** the fast residuals and the drawn deviations are standard normal:

  | model | data sets | index: mean, SD | compositions | deviations (`standard`) |
  | --- | --- | --- | --- | --- |
  | five free deviations | 180 | 0.03, 1.04 (KS p 0.38) | 0.00, 1.00 (0.96) | 0.06, 0.97 (0.20) |
  | two pairs shared, default preset | 200 | -0.03, 0.99 (0.61) | -0.01, 1.01 (0.37) | 0.01, 1.00 (0.88) |
  | two pairs shared, legacy preset | 120 | 0.03, 1.02 (0.41) | 0.00, 1.00 (0.91) | -0.03, 1.01 (0.41) |

  So `.opal_drawn_effects()` is right for shared deviations in both presets: one row for each, with the SD of the density.
- **Random numbers.** The caller's stream is kept with a `seed`; with `seed = NULL` two calls differ and the same start gives the same result. Chosen parts have the same draw and the same residuals as the whole.
- **Only value of a catchability:** no residual, fast or exact, with its reason.
- **Expected time:**

  | part | expected (s) | taken (s) |
  | --- | --- | --- |
  | multinomial, whole | 96 | 78 |
  | one fleet, two years | 19 | 18 |
  | index alone | 14 | 14 |
  | Dirichlet-multinomial, whole | 89 | 87 |

- Opakapaka's fast residuals: 9.5 s. The printed call has the years 2004 to 2023; for a survey with gap years the call runs.
- Tests: `osa-v7` 203, `osa-checkpoints` 55, `opal-gate` 342 checks, no failure.
- **Mistakes on purpose, 4, all noticed:** how often a shared deviation counts left out; the same starts in each try; the only value of a catchability not told apart in a draw; the mean of a prior on a deviation ignored.

**Not checked:** the whole suite and the package check; the fast residuals of the two quarterly models; killing a run and starting it again was not repeated at this head.
