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

## Random effects, as built (2026-12-25; branch `tmp-300-osa-random`)

`R/engine-predict.R`. TMB's own walks as in 0.2.4, with `trace = TRUE, tra = 2`: RTMB prints the
position of each observation, then `tmbprofile()` its steps, and `.opal_read_walks()` reads them.

* Unknown lines, another number of walks, or a number for an incomplete walk: every residual of
  the call is blank. A failure at a point, or at the observed value (`profile up` and nothing
  more): that one is blank. `delta y=Inf` counts as a failure.
* Self-check (`.opal_try_walks()`): 0.13 to 0.20 s, once per session. It has a failure in the
  tail, none, and one at the observed value of the last observation.
* A walk that ends without any line has made its largest number of steps. For counts it has then
  seen them all. An index walk is then repeated as an outlier is; it did not occur.
* An index walk that fails ends the matter: blank, no longer walk. In 0.2.4 a first walk without a
  value was followed by longer ones.
* The log indices are shifted by 100 in the first walk too, 0.2.4 only in the longer ones. The
  residuals agree to 1.5e-8 (below), so one object serves both.
* Dirichlet: `splineApprox = FALSE`, nothing to read. The marker for logits is a column of the
  residual copy's records (`logit`), not a global switch.
* In a model with counts and Dirichlet samples, those of the other kind lie between and split a
  call; each call costs one Laplace approximation of the whole model (about 10 s on Opakapaka).

| Check | Result |
|---|---|
| Against 0.2.4's own functions on random toy models, same data and random numbers | largest difference: multinomial 8e-12 (242 residuals), Dirichlet 1.4e-14 (285), Dirichlet-multinomial 7e-12 (233), index 1.5e-8 (240); none blank |
| Against integration, the ends of the ranges on the normal scale, models of the spec tests | multinomial 0.0005 (ordinary and outlier, up to 4.3); Dirichlet-multinomial 0.0009 and 0.0010; Dirichlet 0.0018 and 0.0018 (up to 6.2); index 7e-6 and 2e-13 (5.2) |
| Forced failures: observed value, beside it, both tails, several observations, first and last; the index also above, below and around | blank with the reason; neighbours equal to 1e-10 (the start of the inner search differs) |
| Normal end one past the largest count | no NA line, for exhausted samples, different sizes, theta 0.01 to 200 |
| Counts 0 and 10 of 10 in the author's failure tests | the walk reaches both (ytol 25), and the residual is blank |
| Opakapaka, 60 composition and 20 index residuals, with and without the check | identical values; 772 and 1,443 evaluations in both |
| Printed text | 7 lines and 186 bytes per composition residual (1,202: about 0.2 MB), 28 lines and 0.9 kB per index value; read in under 1 ms |

Times on the shared machine (load about 3): 93 s without and 97 s with the check for the 60, 261 and
243 s for the 20. Final times are open. All 1,202 residuals have not been run: about 1.7 h.

Deliberate errors: 32 in the new code, one at a time; 21 noticed at first, all after more tests
(the others were gaps in the tests, not errors in the code).

Test times: `test-engine-predict.R` about 2 minutes; its test on simulated data runs with
`OPAL_EXTENDED_TESTS` only.

## After the review (2026-12-25)

M1 (the author's hand-worked tests pass; the case of 949.0934 against 0.2.0 was run by the reviewer
with the same change, not again here), S1, S3, S4, N1 to N3 and N5 done, D1 in ENGINE-SPEC section 6 (weights). The same grouping by
version occurs nowhere else in the engine: fits, simulation and residuals all use
`.opal_index_expected()`. The wrappers of the spec tests that changed: `s300_re_residuals()` (connected; count samples have
the size sum(x), as its comment says: it took n = 10 for a sample of 30 fish), `s300_setup()`,
`s300_dirichlet_setup()`, `s300_index_tables()` (positions). The start value of q (`.opal_index_scale()`) is one per version by
design.

**For #301**

* *S2.* `opal_setup()` holds back the error for different priors on one label (R57):
  the handler `opal_setup_share_conflict` in `R/opal-setup.R`, with the restart
  `opal_every_prior` of `.opal_priors_counted_once()`; until then the tables have every prior. Remove
  both, the sentence in R57, the 13.1 row and the one in CONFIG-SPEC, and the last lines of
  `s300_setup()`. It is held back also for a model that only the new engine can run, since
  50122a44 accepted that too.
* *S3.* Help of `weights()`: the example for the Dirichlet's constant. Expected shares of
  five bins 0.10, 0.33, 0.41, 0.155 and 0.005, observed 0.10, 0.35, 0.40, 0.15 and 0: the sample
  supports a sample size of 315 with `add_to_comp` 1e-3, 81 with 1e-5 and 37 with 1e-8, and 1,454
  with the last two bins pooled. True when the constant is added once, as the new engine does.
* *S1 on 0.2.0.* The error `setup_dirichlet_zero` is raised by `opal_setup()` already now, under both
  presets.
* *SF-2.* It is held back if the model runs on the 0.2.0 engine and that engine's data have no empty bin:
  the handler `opal_setup_dirichlet_zero` and `.opal_adapter_dirichlet_zero()` in `R/opal-setup.R`, with
  the restart `opal_empty_dirichlet` of `.opal_engine_message_empty()`. Remove the three, the last
  sentence of R57's paragraph and in the 13.1 row (2026-12-25), and "Until #301" in CONFIG-SPEC.

**For #363**

* *N4.* `simulate()` repeats its warnings and its message at every call;
  `opal_simulate(n = 100)` should give them once.
* D1: the help of `opal_simulate()` on weighted deviations, unless #361 settles it.

## M2: the steps of index residuals (2026-12-25)

* **Why 0.06 was worse than 0.3 in 0.2.4:** not `maxit`. In the opal example with a `sigma_R` of 1 the
  inner optimum changes from one minimum to another along the walk (a random effect moves by 1 to 3),
  and beside such a jump the objective can be NaN. Short steps meet such a point more often, and the
  walk then ends there unseen: 0.84 with 0.06 and one failed point, 0.19 with 0.3, 0.25 with fine
  fixed steps; -1.21 for -1.42. None of the walks ended at `maxit`. The case of -7.83 itself
  was not run again. Now such a failure is a blank.
* **Compared** (115 curved cases, evaluations of the model with the first walk and those for outliers):
  as before 103,000 (8 off by more than 0.5); RTMB's steps with `ystep` 0.1 292,000; fixed steps of
  SD / 2 327,000 of which 231,000 in one case that is now stopped. All but "as before" agree to about
  0.001. Fixed steps need no luck: the density is that of the mean blurred by the index error.
  In opal models they need far fewer evaluations than 0.1 (about 40 to 130 a walk).
  `splineApprox = FALSE` was not tried for the index: `integrate()` misses narrow peaks (below).
* **Rule:** SD / 2 against SD / 4, within 0.01, else halved up to SD / 64.
* **A trap of fixed steps:** for an outlier of 50 SDs walks of different length ended at the same point
  and agreed on 9.6. The steps are halved until no walk passes its end by more than 10.
* **Cost, Opakapaka, 20 of 82:** 1,290 evaluations (451 with SD / 2, 839 with SD / 4); before 1,443.
  370 s on the busy machine; before 243 to 261 s at another load.
* **More than 10,000 steps** is a blank: a mean of exp(0.6 u) at u = 8, where the log index
  is 121 and may lie anywhere within hundreds of SDs.
* **Counts are safe:** the walk has steps of 1 and is not adaptive, so every count is evaluated.
* **Dirichlet:** finite and wrong was possible for a narrow peak: 5.5 for 5.0 with a concentration of
  1e6. `integrate()` starts with fixed distances from the observation. RTMB now varies the logit on the
  scale of its SD. 700 random values from 2 to 1e7: at most 0.014 off, 10 blank. In a harsh grid
  (950 values, concentrations to 1e8, observations up to 25 SDs off) 40 are wrong, all with an exact value beyond 10, and
  none is given as less than 4.3.
* **For #312** (help of `opal_osa()`): Laplace error of an index residual with a `sigma_R` of 0.6 up to 0.2
  (all ages) and 0.3 (recruits), with 1 up to 0.8 and 1.6; 0.2.4 says 0.1 and 1.

## S8: Dirichlet residuals above 1 on two scales (2026-12-25)

This replaces "none is given as less than 4.3" above, which was wrong: 2.38 for 8.66 occurs.

| Cases | Wrong shown, before / now | Blank, before / now | Right ones now blank, by exact size | Time |
|---|---|---|---|---|
| 700 ordinary | 0 / 0 | 10 / 11 | one of 1.09 | +44% |
| 524 aimed at it (two bins, strong effect, 4 to 25 SDs off) | 119 / 0 (smallest 2.77) | 101 / 283 | 63: 2 within 5, 11 within 7, 12 within 9, 38 beyond | +81% |
| 950 extreme (grid) | 36 / 1 (25.1 for 16.8) | 59 / 120 | 26: 2.35, 4.99, 6.52, 9.53 and 22 beyond 10 | +60% |

The reason is that of any failed integral, since an ordinary value can get it too. The runs were made
with an earlier text of the reason, which is all that changed after them. Both calculations are given
the same values before (a test with a residual below 1 between two above 1). The scale is a value in an
environment of the object, so that no second object is built; each repeat is a new call of RTMB.

## Gemini's review: SF-1, SF-2, two guards, N-4 (2026-12-27, `tmp-300-gemini` from 08210012)

* **SF-1.** `.opal_given_before()`: one tape in which the indicators of the observations are the parameters, as in
  `oneStepPredict()`, and one inner optimisation per bin given all cells of `comp_obs` before it, whatever
  their distribution; indices and the other terms are held. All four uses take theta x p from it, the scale
  of the logits too: it matters only while RTMB varies that bin, so it can differ by bin on one tape.
  The multinomial uses none of the four and gets no optimisation. No mode: blank, `.opal_reason$mode`.
  Each optimisation starts at the random effects in `parameters`, so a choice of fleets changes nothing.
* **theta is not always fixed:** setup accepts `random = TRUE` on `length_comp_theta` (`log_lf_tau`) and
  `sigma_r`. So theta is taken at the same mode. The SD of an index with a random extra SD is still that at the
  given values; it only sets the first steps, which are checked by halving.
* **Results.** 540 Dirichlet and 689 Dirichlet-multinomial residuals of random models (3 samples of 4 bins, SD of u 0.3
  to 6, theta 0.1 to 1e4): no reason changed, largest change of a probability 2e-6 (Dirichlet).
  Opakapaka is multinomial, so nothing changes there. As a Dirichlet-multinomial (theta 50), 60 residuals in
  four calls: no reason changed, largest change 1.5e-11, 3,152 and 3,158 evaluations in the walks, 767 and 857 s:
  about 13 s once per call and 0.6 s a bin. As a Dirichlet (theta 5) 32 residuals took over 15 minutes
  before the change already and were stopped; not compared.
  The two sets of random models: `checks/shapes-before-random.{R,txt}`.
* **One blank more in a test:** a Dirichlet residual of 1.58 (`large samples with a strong random effect`) is now blank, because the
  second calculation, on 0.6 times a slightly other scale, fails. It is one of the rare ordinary values
  that S8's check blanks.
* **0.2.4** can give a finite wrong number by the same fault, for the Dirichlet-multinomial only
  (`checks/shapes-before-0.2.4.R`): 0.31 to 1.48 in 7 of 10 draws where the exact value is at most 0. Its margin of 25 has
  to be used up: shapes exp(25) times smaller before the bin than at the fitted effects. With recruitment
  deviations, on which the log numbers depend with a slope of 1, that is a shift of 25. Its Dirichlet
  uses the fitted shapes only for the wording of a blank, and has no rule of 1e-4.
* **Guards of `.opal_predict_index()`.** `if (a$i == 1L) b <- settle(...)` stays: without it an outlier that only the
  shorter steps show came out as 3.5 for 8 (test with a stand-in for RTMB). `a$past <= 10` tested the wrong walk: a
  walk goes further than the last one if the *last* was not more than 10 past its end. A walk that is still more than
  10 past its end with the shortest steps is now blank, and the condition is gone.
* `checks/gemini-sf1-smoothed-p.R` calls functions that changed (`.opal_logits()`); both its cases are tests now.
* **The author's tests** (c5444346, merged unchanged): one of the 14 new ones fails, "an empty Dirichlet bin that the
  0.2.0 engine fills does not stop a truncate model". The model runs (372.4115), but the test expects the objective of
  "accumulate" (350.9717) and of the 5 fish counted at 20 (351.4690). The same three numbers come out at
  38afc87e, before #300. 0.2.0 pools the observations under "truncate" but not the predictions: the
  first bin is expected 0.0132, with "accumulate" 0.0257, and observed 0.0658 in both. The moved fish change the start values of
  selectivity (`par_sel` -0.717, -0.333 against -0.803, -0.219) and the centres of its priors, which come from the raw data.
