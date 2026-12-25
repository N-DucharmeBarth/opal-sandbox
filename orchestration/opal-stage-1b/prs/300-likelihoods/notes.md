# #300: notes of the engine code

Branch `tmp-300-likelihoods` (fork), on #299's 50122a44: the 8 test commits of
`tmp-300-spec-tests` unchanged, then one commit for each step.

## Step 1a: shared priors (R57), b299e9f8

`.opal_engine_priors()` under the default preset writes one row for each estimated value;
rows of one `share` label with different priors stop setup (`setup_share_conflict`).
The legacy path is unchanged. PR text: #298 was reviewed without this rule.

## Step 1b: the multinomial, `R/engine-likelihood.R`

    .opal_multinomial(x, p, theta, sample, p_draw)

| Class of `x` | Use | Branch |
|---|---|---|
| numbers | fit | `log_norm + sum(x * log(p))` over the cells with fish |
| `simref` | `simulate()` | `rmultinom()` of `p_draw`, size n x lambda rounded at random |
| `osa` | residuals, random effects | `.opal_bins_in_turn()`: the sum over bins of `.opal_multinomial_bin()` |

* `sample` is a list of data: `n`, `cells`, `log_norm`, `lambda`.
* `p_draw` is a promise: the prediction without the constant is made only when it is read.
* `.opal_composition_likelihoods` has for each distribution the density, the distribution of
  one bin, and `weighted` (whether lambda is a sample size). DM and Dirichlet become entries.
* `.opal_composition_terms(comp_obs, walk, parameters, inputs)`: all records, weights
  included. The objective marks `comp_obs` and calls it; so do simulation and residuals.
* Residuals: `.opal_residual_data()` makes the copy in whole fish (n, `cells`, `log_norm`
  by the function that setup uses), the table with reasons, message and warning.
  Without random effects the probabilities of `.opal_multinomial_bin()` are summed; with
  them RTMB sums the same function through the `osa` branch.

## Checked

* `test-spec-300-likelihoods.R`: 85 tests, 688 expectations, all pass.
* `test-engine-likelihood.R` (new, through the walk): `io_yft`'s 1,114 terms equal 0.2.0's
  to 2e-15; batched against plain prediction; weights 0, 0.5 and 4; simulation; residuals
  with a random effect against integration (within 0.005 in probability); outliers; choice
  of fleets and years.
* 21 deliberate errors in the real code, one at a time: all are noticed by one of the two
  files, three of them only after tests were added (the sum one count past the largest
  sample, the constants of the whole-fish copy, samples that differ in `add_to_comp` only).
* `engine-inputs`, `engine-records`, `engine-walk` and `engine-equality` pass (one skip).

## Cost on `io_yft` (legacy preset, 310 parameters, 1,114 samples, 43,446 cells)

"New" is the walk, the compositions and the penalty, with plain normal terms for the index
and the recruitment deviations. Priors and the initial deviations are not in it.

| | nodes | build | value | gradient | growth of the process |
|---|---|---|---|---|---|
| 0.2.0, whole objective | 954,475 | 17-43 s | 3.9-6.1 ms | 12.0-15.3 ms | 168 MB |
| new, legacy constant | 913,997 | 2.2-3.5 s | 4.5-4.9 ms | 12.0 ms | 118 MB |
| new, default constant | 956,329 | 3.7 s | 5.3 ms | 13.0 ms | 122 MB |
| new, walk only | 585,930 | 0.8-0.9 s | 2.3-2.4 ms | 6.3-7.0 ms | |

Medians on a shared machine; ranges are over repeated runs, one run where a single number.

## What in the design did not survive

1. **`oneStepPredict()` cannot meet the rule "a failed point is never skipped silently"
   (design 4.3).** If the inner search fails at one count within the sum, RTMB's walk stops
   there, its spline drops the point, and the residual is finite and wrong. In a toy with
   20 fish: -0.46 instead of -0.09, no error, no warning. The caller cannot see it. The
   function also tapes the model again at every call, so progress and an expected time
   need extra builds. Proposal: our own sum outward from the observed count, on one tape
   with `comp_obs` and the indicators as parameters; it uses the same density branch.
   Not started: it changes the design (R7 names `oneStepPredict()`).
2. The signature has no `record` and `constants` arguments: one list `sample`.
   The scale of the Dirichlet (the logit) is left for step 2.
3. The matrix product does not use `.opal_matmul()`, which reads an R option (R4).

## Step 2 (2026-12-24)

### What there is

* `R/engine-likelihood.R`: Dirichlet-multinomial and Dirichlet (density, draw, bin functions
  with the `osa` branch for counts, exact tails), `.opal_simulated_counts()` for #363.
* `R/engine-objective.R` (new): index, deviations, priors, penalty, the sum.
* Without random effects: exact residuals of all four distributions, choice of fleets and years.
* With random effects: as in step 1, multinomial only. Dirichlet-multinomial, Dirichlet and
  index stop with an error. No code was written on it.
* On the stand-in: `s300_index_residuals()` and `s300_index_osa()` only (index residuals with
  random effects). `S300_BREAK` acts on these two and on the configuration wrappers only.

### Differences from the design

1. Gammas are drawn on the log scale. In the design a draw too small for the computer became
   the smallest positive number. For the Dirichlet-multinomial that would lose which bin has
   the fish: at theta x p of 1e-4 nearly every draw is 0. The Dirichlet still raises its values
   to the smallest positive number, because its density needs values above 0.
2. `simulate()` stops when random deviations share one value: each element would be drawn on
   its own. #361 replaces this.

### Changed files of #299 (and of #298 below it)

| File | Why |
|---|---|
| `R/engine-inputs.R` | prior of a shared value counts once (R57) |
| `R/engine-records.R` | `cells` and `log_norm` from one function; number of empty Dirichlet bins and its message |
| `R/opal-setup.R` | that message is kept from models that run on the 0.2.0 engine |
| `R/opal-verbs.R`, `man/weights.opal_config.Rd` | help of `weights()` |
| `dev/ENGINE-SPEC.md`, `dev/CONFIG-SPEC.md` | documentation commit; catalogue rows |
| `tests/testthat/test-engine-inputs.R`, `test-opal-setup-catalogue.R` | tests of the above |

### Against 0.2.0 (legacy preset; start values, and every parameter changed)

The sum, the gradient (every element, fixed ones too) and the seven parts. Largest differences:

| | sum, relative | a part: absolute | a part: relative | gradient: absolute, of a largest element |
|---|---|---|---|---|
| Opakapaka | 0 | 2.7e-12 (length) | 1.3e-15 | 5.8e-10 of 1.2e5 |
| `io_yft` | 1.2e-16 | 1.9e-12 (index) | 6.4e-15 | 6.5e-11 of 1.4e4 |
| `wcpo_bet` | 1.3e-16 | 5.8e-11 (length, of 342,018) | 8.9e-16 | 1.0e-10 of 1.3e5 |
| `opal_baseline` | 0 | 7.9e-13 (index) | 1.6e-14 (index) | 4.4e-11 of 3.6e3 |

All other parts are identical. Elements of the gradient that are nearly 0 differ by up to 5e-8
of themselves (`opal_baseline`, one recruitment deviation at the start values; at most 7e-12
absolute). At the changed values the creep was raised, not lowered: a creep of -0.03 or so gives
NaN in both engines after some 35 steps. In `test-engine-objective.R`; three of the models only
with OPAL_EXTENDED_TESTS.

### Cost, whole objective on both sides

Medians in ms; two runs each, one R process of mine at a time. The machine was shared: another
session's `R CMD check` ran on it throughout (load about 2). Runs differ by up to 1.9 times, so
only large differences mean something.

| | nodes 0.2.0 / new / new, default constant | build, s | value, ms | gradient, ms |
|---|---|---|---|---|
| Opakapaka | 75,401 / 82,179 / 83,491 | 0.7 / 0.6 / 0.6 | 0.30 / 0.30-0.35 / 0.30-0.35 | 0.65-0.70 / 0.70-0.80 / 0.70-0.75 |
| `io_yft` | 954,475 / 915,529 / 957,861 | 42-48 / 2.4-3.2 / 3.2-3.6 | 5.7-6.7 / 4.3-8.0 / 5.0-6.0 | 15-17 / 10-19 / 12.5-14 |
| `wcpo_bet` | 857,371 / 842,568 / 862,308 | 39-44 / 1.9 / 1.7-2.1 | 5.3-6.7 / 5.0-5.3 / 5.0-5.3 | 14-17 / 12 / 11-12 |
| `opal_baseline` | 3,703,938 / 3,519,468 / 3,810,462 | 37-39 / 4.2-5.1 / 4.3-5.9 | 21-23 / 18-29 / 20-26 | 54-58 / 48-78 / 53-68 |

Opakapaka's tape is 9% longer than 0.2.0's (11% with the default constant).

### Deliberate errors in the real code

129 errors, one at a time, in the real functions: 89 from the list of the separate author (82 of
its 94 names, some placed in two or three functions) and 40 of mine.

| | noticed by a hand-worked test (`test-spec-300-likelihoods.R`) | only by my tests | by none |
|---|---|---|---|
| the author's, 89 | 83 | 5 | 1 |
| mine, 40 | 27 | 13 | 0 |

* By none: `dir_blank_shifts`. It has no effect that could be wrong here: Dirichlet bins take no
  random number, and which bins are blank is decided after the others have drawn theirs.
* Seven of the 129 were noticed only after I added or changed a test: `resid_without_constant`,
  `resid_index_wrong_sd`, a Jacobian on a lognormal prior, the end of the beta-binomial, a
  Dirichlet drawn without n, the limit of the concentration message, tau of another row.
* **A hand-worked test that cannot fail:** line 746 of `test-spec-300-likelihoods.R`,
  `expect_equal(apply(d, 2, var), p * (1 - p) / 21, tolerance = 0.08)`. The variances are about
  0.01, below the tolerance, and testthat then compares absolute differences. A Dirichlet drawn
  without n has 7 times the variance, a difference of about 0.07, and passes. Suggested to its
  author: `abs(apply(d, 2, var) / (p * (1 - p) / 21) - 1) < 0.08`. I did not change it; my test
  covers it.
* Not placed, 12 names: `data_legacy_drop_n`, `index_in_row_order`, `records_in_row_order`,
  `prior_length_in_cm`, `prior_theta_default`, `theta_bounds_default`, `tol_ignored`,
  `units_ignored` (setup's tables, #298; they still act on the wrappers), `lambda_before_cap`,
  `osa_limit_before_adjust`, `sim_set_all_lost` (no counterpart in the code: n comes finished
  from the tables, and a sample that is not used has no record), and
  `resid_index_unconditional` (random effects).

### Documentation commit: left out, because it depends on the open question

* R7: which calls give residuals with random effects ("`opal_osa()` calls `oneStepPredict()`
  once ..."), the logit for the Dirichlet, repeats for outliers, expected time and progress.
* 13.1: the row on residuals of models with random effects.
* CONFIG-SPEC: reasons and messages of residuals with random effects.

Left out because what they describe does not run yet: the help of `opal_osa()` (#312) and the
sentences of `weights()` on simulated sizes, samples below one fish and the difference from
SS3's `addtocomp` (with #301), since the help describes the 0.2.0 engine until then.

### Not done, from the row of #300 in ENGINE-SPEC section 12

They need fits, which start with #301: rounded against unrounded data on a real model,
recovery with 5, 15 and 30% of the fish outside the range (#380), the message when theta runs
to its bound. The converter notes on `add_to_comp` are in opal-sandbox. Setup does not yet
refuse a prior on random deviations under the default preset (#363's row); `simulate()` stops.

## Random effects, counts: `discreteSupport` (2026-12-25; branch `tmp-300-osa-random`)

**Fails condition 4: an estimated 2.4 to 3.2 times slower than today on Opakapaka. Stopped there; no
engine code.** Scripts and output: `checks/support-*` (they use the directory
`/tmp/opaka-support`; run 1 to 4 in order). Model: Opakapaka with 75 random deviations at a
fit of its own, on the new engine; "today" is the walk of 0.2.4 with the same engine, not
`opal_osa()` of 0.2.4 itself. 1,202 residuals.

1. *Groups by support are not possible.* In one call a bin that is not asked for is given to
   every residual of the call or to none (`conditional`, `unconditional`). A residual must be
   given the bins before it and not those after it, so a call can hold only residuals that
   follow each other without another between them. Supports change from bin to bin within a
   sample. The best partition for Opakapaka, found by dynamic programming with the supports known beforehand,
   has 200 to 330 calls of about 10 s each, against 1 today.
2. *An evaluation costs more.* The walk starts each inner search at the neighbouring count
   (`random.start = last.par`); `discreteSupport` starts it at the best count so far.
   `reverse = TRUE` helps some. No argument changes the start.
3. *The ends* need another call per group, 3 evaluations per residual.

Seven runs of residuals (29 in all: small, middle and large counts, no far outlier), supports known
beforehand, load about 3:

| | seconds | evaluations | Newton steps |
|---|---|---|---|
| walk (7 calls; today it is 1) | 278 | 974 | 3,495 |
| `discreteSupport` | 406 | 881 | 5,261 |
| the same, `reverse = TRUE` | 374 | 881 | 4,649 |
| check of the ends | 108 | 87 | 433 |

Scaled to all 1,202 residuals, with 10 s per call and 0.21 s (walk), 0.35 s (support, reversed) and
0.43 s (ends) per evaluation beyond it: today 29,195 evaluations, 1.7 h. New, all counts within
exp(-25): 33,095 evaluations in 334 calls and 3,606 for the ends, 4.5 to 5.4 h; within exp(-16):
28,533 in 325 calls, 4.1 to 5.0 h. The lower numbers have all ends in one call, which would need the same ends
for every residual; the upper ones have a call per group. Supports that miss and are repeated come on top.

What holds: where nothing fails the two agree (largest difference in probability 1.3e-7, at a
sample of hundreds of fish). In a toy with 20 fish a failure at the observed count, beside it, in
either tail and at 0 or 20 gives NaN each time; the walk gives a finite number in 6 of the 7
cases, up to 0.26 off in probability.

Dirichlet-multinomial: with shapes a (the bin) and b (the bins after it) the probabilities have
no dip between 0 and n when a + b is 2 or more. The sign of the change from count k to k + 1 is
that of n (a - 1) - (b - 1) + k (2 - a - b), which then can only go from up to down. Checked on
720 combinations of a, b and n: a dip in 101, none with a + b above 2. Below 2 the support has
to be 0 to n. This is for given random effects; the mixture over them was not checked.
