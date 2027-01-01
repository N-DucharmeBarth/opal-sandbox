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
