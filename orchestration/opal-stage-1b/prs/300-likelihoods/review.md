# Pre-PR review: #300, likelihoods

Reviewed: `git diff 50122a44..1a270aa3`. Lines are those of 1a270aa3. "Ran" is used only for what I ran myself; "derived" is arithmetic. Residuals of models with random effects were out of scope.

**Verdict: the likelihoods, the simulation and the exact residuals are right, with one exception: an index that shares its catchability with another (M1).** My own implementation, written from the specification before I read the code, agrees with it on 160 random mixed models. M1 changes results under the legacy preset, and is a change of a few lines. M2 is about tests: errors that no test notices.

Counts: 2 must-fix, 4 should-fix, 5 nits, 2 design questions.

## Must-fix

**M1. Two indices that share a catchability version are centred together.** `R/engine-objective.R:47` groups the rows by catchability version only. R37 says "over the rows *of the index* that use the same catchability version", 0.2.0 centres each index (`get_cpue_like()`), and setup tells the user the same (`setup_catchability_centred`: "this engine centres each index's predictions").

Ran, on `engine_data()` with a second index "survey" of fleet b (values: the first index cubed x 50), a double normal for b, start values:

```r
m <- vary(m, "catchability", "survey", by_mirror("cpue"))   # opal_setup(m) accepts it
```

| Legacy preset, index term | 0.2.0 | new engine |
|---|---|---|
| each index its own q | 0.1081438 | 0.1081438 |
| survey mirrors cpue | 949.0934 | **1146.317** |
| the same, rows grouped by index and version | 949.0934 | 949.0934 |

* *Suggest:* group by `.opal_key(r$index, r$catchability)`; the version is that of the group's first row. I ran this: last row of the table.
* No test has two indices on one version. The table is a test; so is a hand value with V = (1, 3) for one index and (10, 30) for the other, q = 1, no creep: the four predictions are (0.5, 1.5, 0.5, 1.5) by index, and (1, 3, 10, 30) / 11 now (derived).
* It matters under both presets until #302, because `catchability_unit` is "centred" in the tables of both.

**M2. Four kinds of error that I put into the code are noticed by no test**, neither the hand-worked file nor `test-engine-likelihood.R`, `test-engine-objective.R` and `test-engine-inputs.R` (ran, extended tests off). The code is right in each case, so these are missing checks.

| Error put in | Where | Check that would find it |
|---|---|---|
| The random point of a count's residual is always the middle of its range (or always near one end) | `R/engine-likelihood.R:452-453`, `u[draws]` | Residuals of simulated data are standard normal. 4,000 samples of 2 fish, p = (0.2, 0.5, 0.3), first bin: SD 1.01 with the code, 0.74 with the middle, mean 0.97 with 0.001. The tests check only that the residual lies in its range, and every point does |
| A square rebinning matrix is taken for the identity | `R/engine-likelihood.R:80`, only when growth is on the tape | numbers (10, 20), key columns (.6, .3, .1) and (.2, .5, .3), rebinning rows (1,1,0), (0,0,.4), (0,0,.6): 23, 2.8, 4.2. The case arises when a sample has as many weight bins as the model has length bins |
| Elements of one parameter with different prior forms all get the form of the first | `R/engine-objective.R:134` | values 2 (normal(0, 1)) and 3 (lognormal(0, 1)) in one parameter: 5.539964 |
| One `share` label on two different parameters is taken for one value | `R/engine-inputs.R`, `.opal_priors_counted_once()`, `label` | the label "x" on two `length_comp_theta` rows and on two selectivity rows with another prior: no error, two rows dropped (derived) |

The first one matters most: it is the property for which residuals are used.

## Should-fix

**S1. A Dirichlet with an empty bin and `add_to_comp = 0` has an infinite objective, and the new message says otherwise.** Ran: `engine_config()`, lengths Dirichlet, `add_to_comp = 0`, one bin empty: objective `Inf`, gradient `NaN`. `opal_setup()` accepts it. The message (`R/engine-records.R:263`) says that the empty bins "get the constant add_to_comp", which is 0 here. 0.2.0 gives `Inf` too, so the likelihood need not change. *Suggest:* when the constant is 0 and there are empty bins, an error, or at least another text: "the likelihood is infinite: set add_to_comp above 0 or pool the bins".

**S2. `opal_setup()` now stops for models that worked, on the 0.2.0 engine.** The PR text says "Nothing uses it before #301", but `opal_setup()` makes the new tables for every model, so the new error of R57 reaches users with this PR.

```r
k <- which(cfg$parameters$parameter == "selectivity" & cfg$parameters$index == 1)
cfg$parameters$share[k] <- "l50"      # default preset; the default priors of a and b are 33.5 and 35.9 cm
opal_setup(cfg)
```

Ran: with 50122a44's `R/engine-inputs.R` setup and `opal_obj()` work; now it is the error `setup_share_conflict`. The default prior is centred on a value taken from each fleet's data, so anyone who ties two fleets by hand and leaves the priors alone meets it. The rule is decided; its date for 0.2.0 models is not (D2). At least the PR text and a NEWS entry must say it. The message could also give the values of the priors that differ, since the user did not write them.

**S3. The example in the help of `weights()` is not true for the engine that users run.** `R/opal-verbs.R:814`: 315, 81 and 37. I get 315.0, 80.9, 37.3, and 1,453.6 pooled, with the constant added once to the data. The 0.2.0 engine adds it twice for the Dirichlet (ran: an empty bin at 1e-3 is 0.00197 in its data). Then the numbers are 605 and 92 for 1e-3 and 1e-5. The other help texts for the new engine wait for #301 for this reason. *Suggest:* wait with the numbers too, or add "with the constant added once, as from #301". The advice itself holds on both.

**S4. Composition residuals of a model without compositions stop with R's own error.** Ran: `.opal_engine_composition_residuals()` on `engine_config(data = engine_data(compositions = FALSE))` gives "arguments imply differing number of rows: 0, 1" (`R/engine-likelihood.R:382`, `NA_real_` in a table of 0 rows). `opal_osa()` will call it for every model. *Suggest:* `rep(NA_real_, sum(bins))`, and a test. The index function returns 0 rows in the same situation.

## Nits

* **N1.** `R/engine-objective.R`, `.opal_index_terms()` and `.opal_index_residuals()` read `index_obs` in row order, not through `index_records$obs`. The two are equal by construction today; the specification says that the records hold positions.
* **N2.** `.opal_simulated_counts()` is used by tests only until #363. Say so in its comment.
* **N3.** "1 of 1 length samples count as less than one fish": reads oddly for one sample.
* **N4.** `simulate()` repeats its warnings and message at every call. `opal_simulate(n = 100)` (#363) should give them once.
* **N5.** `pr-draft.md` should list what `notes.md` says is left out: the sentences on Stock Synthesis's `addtocomp` (R54 gives them to #300), and the tests of the #300 row of section 12 that need fits.

## Design questions

* **D1. Weighted deviations and the bias adjustment.** With `lambda_recruitment` other than 1, random deviations are drawn with SD `sigma_r / sqrt(lambda)`, as decided, but the walk still corrects by `b sigma_r^2 / 2`. At lambda 0.25 and `sigma_r` 0.6 the simulated mean recruitment is 1.72 times the curve (derived: `exp(0.72 - 0.18)`). That is what the fitted model says, so I do not call it an error; the help of `opal_simulate()` should mention it, or #361 settle it.
* **D2. Should the error of S2 wait for #301?** The messages about snapshots, fish outside the range and empty Dirichlet bins are held back while a model runs on 0.2.0, which still counts such priors one by one.

## The worker's choices

* *Gammas on the log scale:* right, documented (R54). With draws set to the smallest number instead, no hand-worked test fails, but the worker's does.
* *`simulate()` stops when random deviations share a value, or have a prior:* right (each element would be drawn alone); documented; tested by the worker.
* *Changes in the files of #298 and #299:* `cells` and `log_norm` from one function: right, same values. R57: right by my reading, apart from S2. The message on empty bins counts after pooling, as decided.
* *Simplicity:* one density per distribution, and short functions. I found nothing to remove.

## What I checked

| Check | Result (all ran) |
|---|---|
| Objective, my plain implementation against the seven terms: 160 random models, 80 of each preset; 3 fleets, length and weight samples, rows shuffled, 2 indices, each of the three distributions, theta e^N(0, 3), `n_cap`, `var_adjust` 0.5 to 7, constants 1e-8 to 0.05, lambdas 0 to 3, centred and uncentred | largest relative difference 2.7e-13; of the taped sum 3.7e-14 |
| Data side (`n`, observations, lambda), from the raw table | 2.8e-14. On average 3.5 samples with n below 1 and 12 empty cells per model |
| Prior forms (normal, student, lognormal, beta), with `use` and lambda | 9e-16; gradient against differences 5e-10 |
| Prediction with a key per partition and two schemes | 4e-15 |
| Gradients against finite differences of my own densities, 1,080 cases: log theta -9 to 9, shares down to 1e-20, constant 0 to 0.01, n 0.3 to 1e6 | all finite; relative difference at most 2.3e-5 for the counts. For the Dirichlet at most 6e-8 with ordinary shares, with extreme ones up to 0.11; the twelve largest are all at n = 1e6, where the terms are about 1e10 and the finite differences themselves are that inexact |
| Simulation, 4 models x 4,000 draws, mean and variance of every bin with my exact ones | standardised differences have SD 0.87 to 1.13 and at most 4.0. The variances of the legacy multinomial are not judged: that set has bins with 0.3 to 2.7 fish expected in all 4,000 draws. Totals are always one of the two whole numbers |
| Residual probabilities, all outcomes of 1 to 4 fish in 4 bins, multinomial and Dirichlet-multinomial (theta 0.01, 1, 8,000), 2,268 bins | largest difference from enumeration 2e-11 |
| Residuals of 400 simulated data sets per distribution, through the engine; the multinomial with lambda 0.5 | uniform in each of 8 bins (Kolmogorov-Smirnov p from 0.07 to 0.97, 24 tests); bins 1 and 2 uncorrelated (at most 0.024) |
| Large and extreme samples | 1e6 and 4e6 fish: finite, 0.2 s for the first; 100 fish where 1e-30 is expected: 117 |
| Against 0.2.0, two indices and a double normal (not a model of the worker) | index term equal without the mirror, not with it (M1). Only this term |
| No compositions; no index; all samples below one fish | objective and `simulate()` run; residuals: S4 |

**Deliberate errors.** 26, one at a time. One had no effect that could be wrong. Of the other 25, the hand-worked tests notice 11, only the worker's tests 9 (weight compositions with the theta of lengths; simulated counts not divided by lambda; tiny gammas raised; all indices centred together; index residuals without lambda; fixed deviations drawn; three of R57's comparisons), and no test 5 (the four rows of M2; the first row is two errors). The hand-worked file ran with 1,500 draws in place of 20,000, to save time.

The hand-worked tests of index residuals run on the helper's stand-in, not on `.opal_index_residuals()`, so none of them can find an error in it.

## What I did not check

* Residuals and simulation of models with random effects, beyond reading the code.
* The four bundled models against 0.2.0 with the extended tests, the timings, and the full suite: I did not run them.
* Compositions, priors and gradients of a further model against 0.2.0: I compared those with my own implementation instead.
* `tails = "truncate"`, size ranges and bins off the grid (tables of #298).
* A complete refit of simulated data, and recovery of theta.

# Second check: 5ec2c350 against 1a270aa3 (2026-12-25)

The findings of the first review are repaired, and no failed evaluation passed as a number in any of my attempts. One new must-fix: RTMB's index residual can be finite and wrong without any failure, because its steps are too wide.

## Must-fix

**M2. An ordinary index value can get the residual of an outlier.** RTMB walks away from the value in steps of limited size and puts a spline through the points. Where the density of the log index bends sharply, the spline misses the bend. That happens when the random effect cannot push the index below a floor (old fish are still there when recruitment is 0) and the index error is small next to the effect. Nothing fails, so nothing is printed, and the longer walks for residuals above 2 agree with each other.

One value y with mean log(0.2 + 0.8 exp(1.4 u)), u ~ N(0, 1):

| Index SD | Exact | `.opal_predict_index()` | 0.2.4 | RTMB's defaults, no opal code | RTMB with `ystep = 0.1` |
|---|---|---|---|---|---|
| 0.02 | 1.00 | 4.97 | 4.97 | 5.11 | 1.00 |
| 0.02 | 0.00 | 2.57 | 2.57 | 7.54 | -0.00 |
| 0.05 | 0.00 | 1.57 | 1.56 | 1.57 | -0.00 |

* *How often.* Mean log(1 - s + s exp(u)), 400 cases: s 0.5 to 0.9, SD of u 0.4 to 1.4, index SD 0.02 to 0.2, y at -1 to 1 SD of u. Off by more than 0.1 in 16 cases, by more than 0.5 in 7; none with an SD of u of 0.8 or less (at most 0.02). So it needs a large `sigma_R` and a precise index.
* *It is not the Laplace approximation.* My own Laplace integral on a fine grid is right to 0.09 in 72 cases with the mean above (floor 0.1 to 0.5), and RTMB with the smaller step equals it to 0.01.
* *Repair that I tried:* `ystep = 0.1` in the first walk and in the repeats, with a larger `maxit`. In 108 cases, outliers included, the largest error falls from 3.97 to 0.04, and none is blank. With 0.05 it is 0.02. The comment in 0.2.4 says that a smaller step was worse in some opal models with a `sigma_R` of 1 (0.06 against 0.3), so check it on those. I did not measure the time.
* The help of `opal_osa()` in 0.2.4 puts errors "up to 1 with a `sigma_R` of 1" down to the Laplace approximation. Part of that may be this. The defect is in 0.2.4 too.

## Should-fix

* **S5. No test notices when Dirichlet residuals of a chosen fleet or year ignore the bins between them.** With `setdiff(drawn, cells)` replaced by `integer()` in the call of `.opal_predict_shares()`, all tests I ran pass. Three samples of three bins, residuals 1, 4 and 6 asked for: the last is 3.00 and not 2.17. The code is right (equal to 1.5e-14); the counts have such a test.
* **S6. No test notices when a blank index residual loses its reason on the way to the table.** Without `reason[k] <- q$reason` in `.opal_index_residuals()` the row has residual NA, `include = TRUE` and no reason. The code is right: a value 12 log units off comes out as "extreme outlier ... far above", `include = FALSE`.
* **S7. The PR text leaves out what a user or reviewer must know:** the warning `osa_steps_unreadable`, after which there are no index and count residuals with random effects; that these residuals have the error of the Laplace approximation (the specification says "exactly" and does not name it either); that indices are centred by index and catchability version; and a NEWS line for the new error `setup_dirichlet_zero`, as in the drafts of #298. "Nothing uses it before #301" and "the one change for users of the 0.2.0 engine" contradict each other: say "apart from one new error of `opal_setup()`". The title still says "draft; steps 1 and 2".

## Nits

* `.opal_predict_runs()` needs ascending `cells`. In any other order it gives residuals to the wrong observation (`c(3, 1, 5)`: off by up to 1.4) or stops. No caller does that (0 of 120 cases with shuffled rows), but a `stopifnot(!is.unsorted(cells))` would cost nothing.
* "A failed evaluation is a blank, never a number" holds for values that are not finite. An inner optimisation that ends in a wrong but finite minimum prints nothing. The specification could say so.
* Three deliberate errors pass unnoticed and did no harm where I tried them: the default `ystep` in the longer walks, an agreement of 0.1 instead of 1e-3 (14 curved cases each: same to 0.003), and all warnings muffled instead of those of `qnorm()` (not tried further).
* A sentence for scientists is missing in the PR text for "saturating form", "R7" and "R57".

## The first findings

| Finding | Result (all ran) |
|---|---|
| M1 | 949.0934, equal to 0.2.0. 60 random models against my implementation, 40 of them with two indices on one version: 1.3e-14 |
| S1 | Error under both presets with an empty bin and a constant of 0; none with lambda 0, `use = FALSE`, no empty bin, or bins pooled by `min_size` under both `tails`. I found no model with a finite objective that it stops |
| S2 | `opal_setup()` accepts the model again; the new tables still stop |
| S3 | The numbers are out of the help |
| S4 | An empty table, with and without random effects |

## `R/engine-predict.R`

| Attack | Result (all ran) |
|---|---|
| NaN at every count 0 to 21 of each of 6 bins, multinomial and Dirichlet-multinomial, 264 cases | 170 blank, 94 unchanged (the count cannot occur or was not needed), 0 wrong; the other bins never changed |
| +Inf and -Inf below the observed value, three likelihoods | all blank |
| Index: failure beyond a gap of 0.01 to 4, in a narrow band or everywhere beyond, both sides, 3 values, 120 cases | 87 blank, 33 unchanged, 0 wrong |
| `scipen`, `OutDec`, `digits`, `width`, `warn = 2`, `max.print`, `mc.cores`, `LANGUAGE = de`, active `sink()` and `capture.output()`, inside `mclapply()`, an object that traces | same values, nothing leaks |
| TMB changed by a mocked `tmbprofile()`: 13 variants (texts, level of `trace`, no text, `message()`, an error or a warning at NA) | never a number for the failing cell. Self-check FALSE in 9. In 2 the text of the change differs and the call itself is blank. In 2 (error, warning) the cell is blank, its neighbours right |
| Chosen fleets and years, mixed kinds, shuffled rows | equal to the full table to 1.2e-10 |

**Against my integration.** Full engine, 6 models with one free recruitment deviation, all kinds, weights, outliers to 14: counts to 0.04, Dirichlet 0.02, index 0.002. Small models, 16 cases for each likelihood: at most 0.004 in probability for compositions; index values up to 0.2 off (0.40 where 0.20 is exact, by M2). Dirichlet: 7 of 140 blank, one of them at an exact 3.4, with the reason.

**Against 0.2.4.** The same small models: equal to 2e-11 (counts), 6e-13 (Dirichlet) and 5e-13 (index), M2 included. Its tests of #393 each have a counterpart here, except a Dirichlet-multinomial with a lambda other than 1, which does not arise (residuals do not carry that weight), and the extended loop over every place of empty bins, of which there are examples.

**Deliberate errors.** 39, one at a time: 34 noticed, 5 not (S5, S6 and the three nits). For most of them I ran `test-engine-predict.R` or the residual, index and empty-bin tests of the other files, not every file.

## What I did not check

* The bundled models, the timings, the full suite and `R CMD check`.
* M2 in a full stock assessment: only in models with one random effect.
* More than one free random effect through the full engine against integration.

## M2 mapped (opal 0.2.4, 2026-12-25)

`checks/index-steps.R` and `.txt`; all ran. "Steps": opal minus the Laplace density on a fine grid. "Approximation": that minus the exact value.

* **One value, one random effect** (540 cases, and a dense grid of 4,250). Largest step error, with the share above 0.1, on the dense grid:

  | Index SD | effect SD 0.6 | 0.8 | 1.0 | 1.2 | 1.4 |
  |---|---|---|---|---|---|
  | 0.02 | 0.00 | 0.07 | 1.26 (5%) | 2.56 (19%) | 6.05 (36%) |
  | 0.05 | 0.00 | 0.04 | 0.10 (0%) | 1.37 (5%) | 1.57 (12%) |
  | 0.10 | 0.00 | 0.01 | 0.01 | 0.12 (1%) | 0.15 (2%) |
  | 0.15 to 0.2 | 0.00 | 0.00 | 0.00 | 0.03 | 0.05 |

  At 0.4, and with an index SD of 0.3: at most 0.01 (coarse grid). 129 of the 137 errors are upwards. The approximation is off by at most 0.03. An exact residual within 1 came out above 2 only at index SD 0.02 and effect SD 1.2 or more (13 cases).
* **The help of 0.2.4 is right in substance: its "1 with a `sigma_R` of 1" is the approximation, not the steps.** Its numbers come from opal models with 12 deviations and a centred index (`osa-random-effects/review.md` F3, `notes.md` F3, on the 0.2.4 orchestrator's branch). In a model of that kind, first three residuals of 3 data sets, index of all ages: steps at most 0.09, approximation up to 0.83. This corrects my remark under M2. At a `sigma_R` of 0.6 I find 0.19, and 0.30 for an index of recruits, where the help says 0.1.
* **An index of recruits with `sigma_R` 1 has step errors too**, up to 0.50 at index SD 0.1 and 0.12 at 0.3 (none at 0.6). The Laplace density itself jumps there, and its own error is up to 1.6.
* **Several effects on one value:** the steps matter less (two effects: 0.52 at index SD 0.02 and effect SD 1.4, else 0.01; four: 0.00), the approximation more (0.24 and 0.42 at 1.4; 0.13 and 0.20 at 0.8). An added effect on the mean itself, SD 0.1, brings 3.97 down to 0.14.
* **A value given up to 11 before it** (12 years, exact by a grid filter, 432 residuals): no worse. Steps above 0.1 in 3, all at index SD 0.05 and effect SD 1.4, at most 0.50; approximation at most 0.09.
* Not checked: a real assessment, compositions beside the index, and more than three data sets per setting of the opal model.

## Last check: bc1b9b16 against 5ec2c350 (2026-12-25)

M2 and S5 to S7 are repaired. No must-fix. One should-fix (S8), and its sentences in the PR text and the specification are not true as they stand.

* **S8. A far Dirichlet outlier can be shown as 2.4, not 4.3 or more.** One sample of two bins, theta 449,600, p 0.082, share exp(-44.6), an effect of SD 1.5 on the logit: exact -8.66, shown -2.38. Of 674 cases aimed at this, 87 were wrong and shown below 6, the smallest 2.38. In another 596, 94 were wrong, the smallest shown 3.67 (exact 12.3). `integrate()` misses the bulk when it lies thousands of steps from the observation. Exact values below 8.5 were never wrong (810 residuals within 7, and 320 up to 10 with strong effects); the sign was right in all 94.
  *A remedy that I tried:* a second call at 0.6 times the scale. In 28 of 28 wrong cases it is blank or differs by more than 0.01. It also does so for 39 of 131 right residuals beyond about 8, which would become blank. Needed only for residuals above 2, it would make "a wrong residual never looks normal" true. Otherwise correct "4.3" and "4.4" to "2.4" and name the strong random effect.
* **Index, can two step sizes agree on a wrong value?** In no model like a stock: my 400 cases at most 0.03 off, the 108 at most 0.02, none blank; 160 outliers of 3 to 60 SDs at most 0.09, 45 blank (43 as extreme outliers, 2 "non-finite"); 12 series of 10 years, each value given those before, with an outlier, at most 0.11 (Laplace), none blank. A failure beside the value: 162 cases, 0 wrong.
  They can where the mean levels off *above and below*, mean tanh(k(u - 2)): 29 of 225 wrong by more than 0.5, nearly all shown as outliers. In one (k 2, SD 0.2) 0.24 is shown for 1.99, because the walk of 10 ends in the valley; that of 30 gives 2.19. The others are the inner optimum that the text already names. No action.
* **What a user sees with recruits.** A blank with "no finite value at a possible observation", also for ordinary values. How often depends on the length of the series: in a toy index of recruits, centred, first 4 values, `sigma_R` 1: 3 of 32 blank with 12 years, but 20 of 28 with 3 or 6 years and no carry-over. With 0.6: 5 of 28 there, so "none with 0.6" holds for the 12-year models only. Say so in the PR text and in the help (#312).
* **Scale of the Dirichlet logit.** Right for every position (3 to 7 bins, theta 0.5 to 1e8, 810 residuals within 7). Half and 1.7 times the scale change none by more than 2e-5; 7 are blank with one scale and not with another. The largest differences from my integration, at theta above 1e7, were my grid: with a finer one at most 0.014.
* **Blank ordinary Dirichlet residuals** are more frequent with a strong effect: 32 of 215 with an exact value within 5 (theta 100 to 1e8, SD of the logit 0.25 to 3). The PR text's 10 of 700 is for weaker ones.
* **Deliberate errors:** 17, one at a time, two test files. 12 noticed, S5 and S6 among them. Not noticed: the index SD without lambda, or in another order; the finer walk not lengthened; the scale in another order; a failed integration not tried again. The first three are caught by the halving in most cases, the order of the scale is always the natural one, and the last only gives blanks. One line would cover the first two: test the SDs that `.opal_index_residuals()` passes on.
* **PR text, read as a scientist:** clear, and honest about the limits. "Saturating", R7 and R57 are explained. Nits: "a floor of old fish" needs half a sentence (old fish keep the index up when recruitment fails); "Exact one-step-ahead residuals without random effects" is a fragment.
* *Not checked:* bundled models, full suite, timings, a full assessment. The machine restarted at about 10:14 UTC, so runs of others from before that are lost.

## Does opal 0.2.4 show S8? (2026-12-25)

Tag `v0.2.4`, its own `.opal_osa_composition()` and `.opal_ddirichlet()`. It integrates over the plain logit of a bin's share, without the new engine's scale. **S8's case is right there (exact -8.66, shown -8.66), but 0.2.4 has a related error that also hits ordinary residuals, at a concentration (theta) of about 1e6 and more.** `integrate()` then steps over the narrow peak.

| Set | Residuals | Blank | Wrong by > 0.1 | Smallest shown | Smallest exact that is wrong | Smallest theta |
|---|---|---|---|---|---|---|
| aimed, the 674 of S8 | 674 | 55 | 4 | 6.71 | 12.5 | 5.7e6 |
| ordinary, 3 bins, theta 2 to 1e8 | 699 | 24 | 1 | 10.3 | 10.0 | 4.9 |
| random effect known, up to 9 SDs off, theta 2 to 1e8 | 1499 | 4 | 307 | 0.47 | 0.07 | 3.3e5 |

* **None of the wrong ones is marked**; 0.2.4 warns of blanks only. All are too large, with the right sign, except that far ones (beyond 12) can be too small. So the danger is a false outlier, not a hidden one as in S8.
* **Exact size below 5, random effect known:** 0 of 698 wrong at theta up to 1e6; 36 of 101 at 1e6 to 1e7 (4 more blank); 97 of 108 above 1e7. With an expected share of 0.5 (the narrowest), the first errors are at 1e6: 4 SDs shown as 4.5. At 1e7, 1 SD is shown as 3.4. At 5.6e5 only 7 SDs is wrong (by 0.44).
* **With a real random effect on the bin (SD of the logit 0.017 and more) ordinary residuals were never wrong:** 0 of 693 within 5, 24 of them blank. It widens the peak.
* **Whole path, `opal_osa()` of the small opal fit in 0.2.4's tests** (recruitment SD 1e-4, 92 ordinary residuals each): all right at theta 1e3, 1e5 and 1e6; 2 blank at 3e6; at 1e7 26 blank and 10 wrong (1.23 shown as 2.36, 2.24 as 3.49).
* **Who meets it:** theta is the sample size times `exp(log_lf_tau)` (or `log_wf_tau`). At a tau of 0 it needs a sample size of a million. The bound of `log_lf_tau` (9) allows 8,100 times the sample size, so a tau that runs to its bound is enough with 125 fish.
* **Example with RTMB alone:** `checks/dirichlet-024-example.R`, run in a fresh session: theta 1e6, exact -5.00, shown -5.50; theta 1e7, exact -3.00, shown -5.43; theta 1e4, both 3.02.
* Script and output: `checks/dirichlet-024.R`, `.txt`. The output is put together from runs of the script's parts; the script as a whole (over 30 minutes) was not run in one go.
* *Not checked:* a real assessment, whether fits do reach such a theta, a lambda other than 1, bins after the first in the sweeps (the opal fit has all bins), and a remedy for 0.2.4.

## S8 repaired: 24648b86 against 2567bb9c (2026-12-25)

**Ready for Gemini.** S8 is repaired: no wrong value is shown any more. No must-fix, no should-fix, two nits.

1. **Wrong and shown: 0 of 2,101 residuals** (more than 0.1 off; the largest error shown is 0.032). The first calculation alone gave 434 wrong ones, and the second blanked them all. The smallest of these was 2.38, none below 2, so I found none in the gap below 1. It gets smaller with the effect: 10.0, 4.7, 3.5, 3.0 and 2.4 at an SD on the logit of 0.25, 0.5, 0.75, 1 and 1.5 (aimed and far sets; stronger effects gave no smaller one, but few cases). That is no proof for below 1.

| Set | Residuals | Wrong at first | Wrong, shown | Blank at first | Right, now blank |
|---|---|---|---|---|---|
| aimed, the 674 | 674 | 332 | 0 | 53 | 89, all beyond 5 |
| harsh, first 514 of the 596 | 514 | 80 | 0 | 37 | 30, all beyond 6.5 |
| far, new: both sides, SD on the logit 0.5 to 5, theta 1e3 to 1e9 | 194 | 19 | 0 | 71 | 21 (2.4, 3.1, 3.7, 4.2, 4.3, others beyond 5) |
| ordinary, simulated, SD of u 0.05 to 6 | 179 | 0 | 0 | 13 | 3 (1.4, 1.8, 1.9) |
| 3 to 7 bins, every position, half with an outlier | 540 | 3 | 0 | 25 | 4 (4.1, others beyond 9) |

2. **Right values lost.** The 3 of 179 ordinary ones have a strong effect (SD of u 2 or 6) and theta of 1e6 or more; none of 93 with an SD of 1 or less. This agrees with the worker's 1 of 700 for weaker effects. The first calculation already loses more (13). Acceptable: blank, with a reason.
3. **The second calculation.**
   * The new scale reaches RTMB's tape: the second integrals equal those of an object built with 0.6 times `by` to 3e-10, and differ from the first by up to 0.5.
   * After an error in the second calculation `times$value` is 1 again, and the same residuals follow.
   * Four samples of four bins: each value was given all cells before it in every call (recorded). 25 random choices of rows gave the same values (3e-14) and reasons as all rows together.
4. **Deliberate errors: all six noticed**, one at a time, two test files: no second calculation; scale 1 in the second; the index SD without lambda; the SD in another order; the second not given the values between; no reset.
5. **Text against numbers: right.** 2.38 for 8.66, the 119 and 63 of 524, 1 of 700, and the index of recruits (8 of 144, 20 of 28, 5 of 28) agree with my runs or the worker's notes.
   * *Nit:* "Of 700 ordinary values it blanked one" is for an SD of u up to 2; with 2 to 6 more are blank. The notes' extreme grid also has one wrong value still shown (25.1 for 16.8), which the specification does not say. Half a sentence each.
   * *Nit, code:* if an integral is exactly 0, the size is NaN, and `!(abs(z) <= 1)` and `!(abs(...) <= 0.01)` are then NA. With such integrals put in by hand, the first gives an NA without a reason, and the second shows the unchecked first value. It never came up in the 2,101, nor in 172 cases with steep tails. `is.na()` beside each comparison would close it.

Scripts: `checks/dirichlet-second-scale.R`, `.txt`. The sets were cut by time, so a repeat on another machine gives other counts. For a few minutes two or three of my processes ran beside the suite, against the instruction; timings from about 13:58 to 14:08 UTC are not reliable.

*Not checked:* the whole path with an opal fit, timings, the full suite, and the worker's own grid.

**9d9b7f6e (the code nit closed):** right. My hand-made zero integrals are blank with the reason in all four combinations; 90 ordinary residuals are unchanged (3e-9, same blanks); test file 32 of 32. One wording: in the specification "SD up to 2 on the logit" is the SD of u; on the logit of the first bin that is about 0.9.

## After Gemini: 8f2cbed5 against 08210012 (2026-12-27)

**No blocking finding.** SF-1 and SF-2 are repaired. One question that the diff did not cause (S9), three nits.

* **S9 (not from this diff, needs a ruling). If two values of the random effects fit what a residual is given, an ordinary residual can be wrong and shown.** Two ways:
  * The sum over counts ends in the valley between two peaks. A multinomial of 300 fish: shown -1.44, exact -0.41; with exp(650) instead of exp(25) -0.41 (`checks/gemini-fixes-two-modes.R`). "The multinomial needs none" in R7 is not true then: its predicted counts can have two peaks as well.
  * The inner optimisation ends at one solution: -11.0 for -1.18 (multinomial), -2.26 for -0.53 (Dirichlet-multinomial), -0.60 for 0.43 (Dirichlet; the second scale does not notice, both runs make the same error). A longer sum does not help.

  This is common only in my artificial models, where a bin follows exp(a + b u) with its own b: 44 of 2,976 residuals off by more than 0.3. Of the 12 that I looked into, 10 had two modes of u given the past, the other two had two peaks in the predicted counts. **Where a bin is A + B exp(u), as for one recruitment deviation, none of 1,341 was: at most 0.16, at an SD of 3.** With several deviations two solutions are possible; not examined. I would extend "What is not seen" in R7 by the two peaks, and leave the code: of the 30 largest errors a longer sum repaired one.
* **SF-1, conditioning: that of RTMB.** Whole engine, index series, 15 samples of the three distributions, `rdev_y` and `log_lf_tau` random: the random effects before each of 60 bins equal those of RTMB's own `oneStepPredict()` object with the same indicators, to 4e-9 (`checks/gemini-fixes-conditioning.R`).
* **SF-1, numbers** (`checks/gemini-fixes-sweep.R`; samples of the three distributions mixed, later ones sharp and in conflict, own integration):

| Set | Models | Shown | Off by > 0.1 | Off by > 0.3 |
|---|---|---|---|---|
| exp(a + b u), theta fixed | 286 | 2,242 | 80 | 29 |
| the same, log theta random (SD 1) | 89 | 734 | 30 | 15 |
| A + B exp(u) | 151 | 1,341 | 4 | 0 |

  I repeated the 30 largest errors of seed 2 and the 30 of the second row with a sum to exp(650): no Dirichlet-multinomial changed. In 105 more models aimed at the length of the sum (171 bins, sharp conflicting later sample) all were within 0.1 and none changed with exp(650). Bins blank by the 1e-4 rule had at most 9e-5 at my own mode, those shown at least 2.7e-4.
* **State:** another start of the inner optimisations changes nothing (4e-15); asking for one fleet only changes no residual by more than 1e-10. A mode that is not found prints nothing and gives a blank with its reason.
* **RTMB's class:** another class name or slot stops with an error. A changed meaning of the same slots would not be noticed by the code; the test of `.opal_given_before()` against `optimize()` would notice.
* **Unchanged:** composition residuals without random effects and index residuals with and without, default and legacy, are identical to those of 08210012; with random effects to 7e-9.
* **SF-2:** 2,155 random models with Dirichlet samples and a constant of 0 (min_size, max_size, tails, weights, preset, empty bins). Setup went through for 418. In 26 the error was held back, and in all of them the objective and gradient are finite.
  *Nit:* in 4 the new engine sees no empty bin but the 0.2.0 engine has one, so setup says nothing: `tails = "truncate"`, a sample without fish inside its size range. `opal_obj()` then stops with "Not finite at the start: lp_lf". 08210012 does the same. `.opal_adapter_dirichlet_zero()` could raise the error there too. Goes with #301.
* **Index guards:** read, not run beyond the comparison above. Both are right. The walk before has ended within 10, and the longer one repeats its points, so agreement to 1e-3 is enough without the removed condition.
* *Nit:* R7 says "one inner optimisation per bin"; there is also one evaluation of the whole walk per bin, which `opal_osa()`'s expected time (#312) should count.
* **Specifications and comments** agree with the code, but for S9.

*Not checked:* several random effects with two solutions, a real assessment, timings, the full suite, the tests themselves by deliberate errors, and the smaller of the errors above 0.1 one by one.
