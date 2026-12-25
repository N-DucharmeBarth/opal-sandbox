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
