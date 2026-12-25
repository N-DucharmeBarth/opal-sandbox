# #300 likelihoods: tests from the specification (2026-12-24)

Branch `tmp-300-spec-tests` of the fork, head `6f3796d7` (from 6985d453):
`tests/testthat/test-spec-300-likelihoods.R` (85 tests) and `helper-spec-300.R`.

## How to connect the code

Each `s300_*()` in the helper stands for the code and runs a plain-R stand-in; replace its
body, keep arguments and value. Its header lists what each takes. The tests pass on the
stand-in. With opal's #298 data functions (`.opal_engine_scheme()`,
`.opal_engine_observed()`, `.opal_integerize_composition()`) in place of `s300_sample()` and
`s300_whole()`, all pass too. The configuration wrappers call `.opal_engine_inputs()`; the
R57 rule there is the stand-in's, so two R57 tests fail on opal as it is (each element counts).

## Independence

`design.md` was not read. Beyond column names, I did read the bodies of the record functions
in `R/engine-records.R`, of `.opal_engine_priors()` in `R/engine-inputs.R` and 0.2.0's
`R/priors.R` (the brief asked for names only, and no 0.2.0 likelihood code). No expected value
comes from them; `R/likelihoods.R` was not read. The wrapper signatures of the data side are
close to #298's.

## Tests

* section 6, index: prediction, sigma and term by hand
* R37: centred catchability (legacy) takes log mean exp off before q
* section 6: lambda multiplies an index term, 0 and 0.5 too
* section 6: key per partition, summed, rebinned; R32 both presets
* #352: default preset independent of the number unit; legacy is not
* R32: an all-zero prediction is uniform, also without a constant
* #300: an all-zero prediction gives a finite objective and gradient
* multinomial: unrounded counts, all constants
* Dirichlet-multinomial: the saturating form, on unrounded data as SS3
* Dirichlet-multinomial on whole counts equals RTMBdist::ddirmult
* Dirichlet: proportions, concentration n theta p
* R31: empty bins contribute exactly 0, also where p is 0
* a sample in one bin, and n below 0.5, are fitted as given
* 1, 2 and 3 fish in 3 bins: probabilities sum to 1, means and variances
* n_cap is applied first, then var_adjust
* R54: add_to_comp on the observed side, per likelihood and preset
* R56: default keeps the counts unrounded, legacy rounds by largest remainders
* R56: whole counts for residuals keep floor(n + 0.5) fish
* tails "accumulate": fish outside go to the end bins, both sides
* tails "truncate": dropped on both sides, n of the fish inside
* legacy "truncate": observed fish pooled, predicted ones dropped
* weight compositions: the length grid in weight, overlap within a model bin
* use = FALSE leaves data out; lambda is carried by each record and weight
* R33: recruitment and initial deviations are N(0, sigma_r), with constants
* R35: the bias adjustment does not enter the density
* priors: each form on the estimation scale, without a Jacobian
* priors: prior_lambda, use and the component's lambda
* penalty: the walk's penalties times lambda
* CONFIG-SPEC 5.9: a lognormal prior is a normal one on the log
* R57: a shared value counts once under the default preset
* R57: setup stops and names both rows when one label has two priors
* R57: a mirror by by_mirror() has one version and one term, both presets
* R57: the legacy preset keeps a term per element of an imported shared value
* the objective is the sum of its seven weighted terms
* each term alone: the others' weights 0
* R4: R options change neither the objective nor simulated data
* gradient of the Dirichlet-multinomial and multinomial, unrounded data
* R56/R54: draws of each discrete likelihood, both presets, mixed over sizes
* fractional n: 0.3 gives one fish in 3 of 10, 7.4 gives 7 or 8
* a whole n is never changed
* the mean total over a set of samples is the sum of the sizes
* simulation: the same seed gives the same data, another seed other data
* the fit's value and gradient draw no random number
* residuals keep the nearest whole number of fish, at every seed
* R54: the Dirichlet is drawn from the density as fitted, values above 0
* R32/R18: a prediction of 0 everywhere is drawn from the uniform one
* simulation of deviations and index values
* #403: a fleet with use = FALSE leaves the other fleets their samples
* #403: a sample of 0 fish has counts of 0, its neighbours their own cells
* #403: both, length and weight samples and two distributions in one vector
* residuals: every count of small samples, multinomial
* residuals: every count of small samples, Dirichlet-multinomial
* residuals: a large sample with every fish in one bin is finite
* residuals: the Dirichlet, exact beta conditionals
* index residuals against the exact normal answer, small and large errors
* residuals need one fish: 0.3 and 0.99 none, 1 and 1.4 one fish
* the one fish is counted after n_cap and var_adjust
* one message per call: counts by type and the share of the sample size
* no sample left: no residual, the message, no error
* no message when every n is 1 or more
* a small sample between two others leaves their residuals as they are
* a Dirichlet sample keeps its residuals below one fish, and is not told of
* setup names a Dirichlet fleet with empty bins and counts them
* empty bins are counted after tails and pooling
* no empty-bin message for the multinomial and Dirichlet-multinomial
* Dirichlet residuals are blank below a concentration of 1e-4, exact above
* Dirichlet density with an empty bin: unchanged, at a = 1e-3 and 1e-8
* weights, normal terms: the simulation of SD / sqrt(lambda)
* weights, index residuals: those of SD / sqrt(lambda)
* weights, multinomial: n x lambda fish
* weights come before rounding and before the limit of one fish
* weights: Dirichlet and Dirichlet-multinomial stay unweighted, with a warning
* weight 0: no residual, an unweighted draw with a warning
* index residuals of a chosen fleet or year are those of the full calculation
* composition residuals of a chosen fleet or year are those of the full one
* scalar weights above 1
* sample bins in mm, inches and lb on a model in cm and kg
* an edge tolerance away from its default
* lambda comes after n_cap and var_adjust
* residual counts carry a large add_to_comp where the data do
* priors on rates at a quarter and a month: per step on the estimation scale
* a prior on a length, with the model in mm
* prior_mapped_only leaves out the prior of a fixed value
* theta's prior and bounds away from the defaults
* unsorted rows, an October start: each record has its own sample and fields

## Decisions of 2026-12-24 added after the first report

Fractional n rounded at random in simulation; no residual below one fish (multinomial and
Dirichlet-multinomial); Dirichlet empty bins (setup message, blank residuals below a
concentration of 1e-4); weights in simulation and residuals; choice of fleets and years.

Expected values that changed with random rounding:

* draws of the small case: n = 2.6 gave 3 fish; now n = 2.4, the outcomes of 2 fish with
  weight 0.6 and of 3 with 0.4;
* whole fish: sizes 3, 35 and 4 (n = 2.5, 34.99997, 4.4999) are now 0 or 1 (n = 0.3), 7 or 8
  (7.4), 34 or 35 (34.99997), with their shares; the cases 2.5 and 4.4999 are gone;
* #403 (a): totals 14 and 15 (n = 13.5, 15.4) are now 13 or 14 and 15 or 16;
* #403 (b), (c): the empty sample is n = 1e-9 instead of 0.3 (still 0 fish); in (c) it is
  multinomial, since the legacy preset has no record for such a Dirichlet-multinomial sample.

## Wrappers added

`s300_simulate_set()` (a whole set in one simulation), `s300_residual_table()` (one call of the
composition residuals, with fleets and years), `s300_index_osa()`, `s300_dirichlet_setup()`,
`s300_records()`; `lambda` on the draw and index-residual wrappers.

## Settings and record fields away from their defaults (after the Gemini review of #298)

"Before" says whether a hand-worked value already used a non-default one. New tests are
marked with their break.

| Setting or field | Before | Now | Break |
|---|---|---|---|
| Sample bins in mm, inches, lb (`bin_units`, `length_units`, `mass_units`) | no | wrapper | `units_ignored` |
| A length prior with the model in mm | no | opal's setup | `prior_length_in_cm` |
| `count_units` (single fish) | yes, the constant at 1000 x the numbers | | `pred_numbers_always` |
| `add_to_comp` in the prediction and the data | yes | | |
| `add_to_comp` in residual counts, both presets | no | wrapper | `resid_without_constant` |
| `n_cap`, `var_adjust` | yes | | |
| `lambda` after `n_cap` and `var_adjust` | no | wrapper | `lambda_before_cap` |
| `tails`, `min_size`, `max_size`, legacy rule | yes | | |
| `length_edge_tol`, `weight_edge_tol` (one code path in the wrapper) | no | wrapper | `tol_ignored` |
| Index `lambda`, `sd_log`, creep, omega, tau, q, centred | yes | | |
| Composition `lambda`, distributions, theta | yes | | |
| `lambda_recruitment`, `_initial`, `_prior`, `_penalty` above 1 | no | wrapper | `lambda_capped_at_one` |
| `prior_lambda`, prior forms and parameters | yes | | |
| `prior_mapped_only` | no | opal's setup | `prior_mapped_only_ignored` |
| theta's prior, per fleet | no | opal's setup | `prior_theta_default` |
| theta's bounds, per fleet | no | opal's setup | `theta_bounds_default` |
| `dt` of a quarter and a month (rate priors) | no | opal's setup | `prior_dt_ignored` |
| Start month October, rows backwards, fleets in another order: each record's `obs`, `n`, `lambda`, theta, index `sd_log` | no | opal's setup | `records_in_row_order`, `index_in_row_order`, `records_theta_by_appearance` |
| `cap_eps`, `catch_penalty_eps`, `penalty_reads` | #299's spec tests (0.05, 0.2, `sum_of_rates`) | not repeated | |
| `catchability_unit`, preset | yes | | |

Left at defaults: `composition_require_aligned` and `biology_timing` (setup only, no likelihood
value); logit-normal and selectivity priors in natural units (#337's tests); `growth_t50` and
other age-valued priors at `dt` other than 1; `n` of a sample with monthly steps. A break of a
setup test edits what `.opal_engine_inputs()` returns, not opal's code.

## Not covered

Golden Opakapaka test, timing, recovery studies, rounded against unrounded on a real model,
`simulate()` and `opal_osa()` through the engine, two samples per step on import, the help's
warning on `add_to_comp`, the message on a theta at its bound, optimised against plain forms
inside the engine, a method of the residuals. A simulated multinomial sample written with
n = fish / lambda: no wrapper writes n. `ddirmult()` is compared for the value only; the
gradient against finite differences.

## Questions (spec and decisions silent), with my reading

1. Residual of the last cell, and of cells after all fish are placed: any value.
2. Order of the cells in residuals: bin order.
3. A `share` label edited by hand under the legacy preset (R57): as imported. Not tested.
4. "The same prior" for one label: distribution, par1, par2, lambda on the estimation scale.
5. SD of the initial-age deviations: `sigma_r`. Fixed and tied deviations before #361: left to it.
6. Names of the report components: recruitment, initial_recruitment, prior, penalty, index,
   length_composition, weight_composition.
7. Ties in largest remainders: not asserted. Centred catchability: tested as part of #300.
8. `constant_added` (#363): not tested.
9. "An empty table" when no sample is left: no row with `include = TRUE` (zero rows also pass).
10. The percentage in the message: of the summed n of multinomial and Dirichlet-multinomial
    samples; whether under weights it uses n x lambda, and whether lambda 0 samples count, not
    tested.
11. A warning "that names them" names the fleets.
12. The legacy Dirichlet-multinomial record has a rounded n: does simulation round the unrounded
    n at random? Tested at the draw function only.
13. Chosen fleets or years give equal randomized multinomial residuals: asserted, so the random
    numbers of a sample must not depend on the choice.
14. Whether the empty-bin message applies under the legacy preset: not tested.

## Deliberate breaks

`S300_BREAK=<name>` sets one error; 94 names, each noticed; 688 expectations pass without a
break, from a clean checkout. Not noticed at first: `sim_legacy_dm_fitted` (fixed by drawing
the legacy cases with y summing to 1) and `records_theta_by_appearance` (the shuffled rows
happened to start with the first fleet by name; now they are backwards).

Break, number of failing tests, first of them:

```
data_cap_after_adjust         1  n_cap is applied first, then var_adjust
data_dir_once                 1  R54: add_to_comp on the observed side, per li
data_dir_twice_always         2  R54: add_to_comp on the observed side, per li | Dirichlet density with an empty bin: unchange
data_dm_adds_constant         1  R54: add_to_comp on the observed side, per li
data_dm_rounds_always         1  R56: default keeps the counts unrounded, lega
data_legacy_dm_no_constant    1  R54: add_to_comp on the observed side, per li
data_legacy_drop_n            1  legacy "truncate": observed fish pooled, pred
data_mult_no_constant         1  R54: add_to_comp on the observed side, per li
data_n_before_truncate        1  tails "truncate": dropped on both sides, n of
data_pred_truncated           1  tails "accumulate": fish outside go to the en
data_round_half_even          1  R56: default keeps the counts unrounded, lega
data_truncate_pools           1  tails "truncate": dropped on both sides, n of
dens_all_cells_log            1  R31: empty bins contribute exactly 0, also wh
dens_dir_no_n                 5  Dirichlet: proportions, concentration n theta | the objective is the sum of its seven weighte
dens_dm_linear                8  Dirichlet-multinomial: the saturating form, o | Dirichlet-multinomial on whole counts equals
dens_no_norm                  9  multinomial: unrounded counts, all constants | Dirichlet-multinomial: the saturating form, o
dens_round_counts             6  multinomial: unrounded counts, all constants | Dirichlet-multinomial: the saturating form, o
dir_blank_on_p                1  Dirichlet residuals are blank below a concent
dir_blank_shifts              1  Dirichlet residuals are blank below a concent
empty_before_pooling          1  empty bins are counted after tails and poolin
fit_random_draw               8  multinomial: unrounded counts, all constants | Dirichlet-multinomial: the saturating form, o
idx_centre_of_logs            1  R37: centred catchability (legacy) takes log
idx_creep_compound            1  section 6, index: prediction, sigma and term
idx_jacobian                  4  section 6, index: prediction, sigma and term  | section 6: lambda multiplies an index term, 0
idx_no_centre                 1  R37: centred catchability (legacy) takes log
idx_no_lambda                 3  section 6: lambda multiplies an index term, 0 | the objective is the sum of its seven weighte
idx_omega_on_creep            1  section 6, index: prediction, sigma and term
idx_sd_added                  1  section 6, index: prediction, sigma and term
index_in_row_order            1  unsorted rows, an October start: each record
init_omitted                  5  R33: recruitment and initial deviations are N | R35: the bias adjustment does not enter the d
init_sd_one                   5  R33: recruitment and initial deviations are N | R35: the bias adjustment does not enter the d
lambda_after_rounding         5  residuals need one fish: 0.3 and 0.99 none, 1 | the one fish is counted after n_cap and var_a
lambda_before_cap             1  lambda comes after n_cap and var_adjust
lambda_capped_at_one          1  scalar weights above 1
lambda_limit_without          1  weights come before rounding and before the l
lambda_on_dm                  1  weights: Dirichlet and Dirichlet-multinomial
lambda_sd_times               2  weights, normal terms: the simulation of SD / | weights, index residuals: those of SD / sqrt(
obj_no_penalty                2  the objective is the sum of its seven weighte | each term alone: the others' weights 0
obj_weight_as_length          2  the objective is the sum of its seven weighte | each term alone: the others' weights 0
osa_dirichlet_too             2  one message per call: counts by type and the  | a Dirichlet sample keeps its residuals below
osa_limit_before_adjust       3  the one fish is counted after n_cap and var_a | one message per call: counts by type and the
osa_limit_half                5  residuals need one fish: 0.3 and 0.99 none, 1 | the one fish is counted after n_cap and var_a
osa_no_tolerance              2  residuals need one fish: 0.3 and 0.99 none, 1 | no message when every n is 1 or more
osa_percent_of_samples        1  one message per call: counts by type and the
osa_small_takes_a_draw        1  a small sample between two others leaves thei
osa_unchosen_left_out         1  index residuals of a chosen fleet or year are
penalty_no_lambda             3  penalty: the walk's penalties times lambda | each term alone: the others' weights 0
pred_first_partition          3  section 6: key per partition, summed, rebinne | #352: default preset independent of the numbe
pred_no_guard                 2  R32: an all-zero prediction is uniform, also  | #300: an all-zero prediction gives a finite o
pred_numbers_always           6  section 6: key per partition, summed, rebinne | #352: default preset independent of the numbe
pred_proportions_always       4  section 6: key per partition, summed, rebinne | #352: default preset independent of the numbe
prior_beta_shapes             1  priors: each form on the estimation scale, wi
prior_dt_ignored              1  priors on rates at a quarter and a month: per
prior_ignores_use             2  priors: prior_lambda, use and the component's | prior_mapped_only leaves out the prior of a f
prior_jacobian               11  priors: each form on the estimation scale, wi | priors: prior_lambda, use and the component's
prior_length_in_cm            1  a prior on a length, with the model in mm
prior_mapped_only_ignored     1  prior_mapped_only leaves out the prior of a f
prior_no_lambda               2  priors: prior_lambda, use and the component's | CONFIG-SPEC 5.9: a lognormal prior is a norma
prior_student_df              1  priors: each form on the estimation scale, wi
prior_theta_default           1  theta's prior and bounds away from the defaul
r57_default_per_element       2  R57: a shared value counts once under the def | R57: setup stops and names both rows when one
r57_legacy_once               1  R57: the legacy preset keeps a term per eleme
r57_no_check                  1  R57: setup stops and names both rows when one
rec_b_scales_sd               1  R35: the bias adjustment does not enter the d
rec_bias_in_density           5  R33: recruitment and initial deviations are N | R35: the bias adjustment does not enter the d
rec_no_constant               5  R33: recruitment and initial deviations are N | R35: the bias adjustment does not enter the d
rec_no_lambda                 3  R33: recruitment and initial deviations are N | each term alone: the others' weights 0
records_in_row_order          1  unsorted rows, an October start: each record
records_theta_by_appearance   1  unsorted rows, an October start: each record
resid_dir_marginal            3  residuals: the Dirichlet, exact beta conditio | a Dirichlet sample keeps its residuals below
resid_dm_as_mult              1  residuals: every count of small samples, Diri
resid_index_unconditional     3  index residuals against the exact normal answ | weights, index residuals: those of SD / sqrt(
resid_index_wrong_sd          3  index residuals against the exact normal answ | weights, index residuals: those of SD / sqrt(
resid_marginal                3  residuals: every count of small samples, mult | residuals: every count of small samples, Diri
resid_upper_end               7  residuals: every count of small samples, mult | residuals: every count of small samples, Diri
resid_without_constant        1  residual counts carry a large add_to_comp whe
sim_constant_again            1  R56/R54: draws of each discrete likelihood, b
sim_dev_bias                  1  simulation of deviations and index values
sim_dir_no_constant           1  R54: the Dirichlet is drawn from the density
sim_dir_zeros                 1  R54: the Dirichlet is drawn from the density
sim_dm_as_mult                1  R56/R54: draws of each discrete likelihood, b
sim_dm_no_constant            1  R56/R54: draws of each discrete likelihood, b
sim_index_no_tau              2  simulation of deviations and index values | weights, normal terms: the simulation of SD /
sim_legacy_dm_fitted          1  R56/R54: draws of each discrete likelihood, b
sim_round_nearest             3  R56/R54: draws of each discrete likelihood, b | fractional n: 0.3 gives one fish in 3 of 10,
sim_round_reversed            6  R56/R54: draws of each discrete likelihood, b | fractional n: 0.3 gives one fish in 3 of 10,
sim_round_up                  6  R56/R54: draws of each discrete likelihood, b | fractional n: 0.3 gives one fish in 3 of 10,
sim_set_all_lost              4  the mean total over a set of samples is the s | #403: a fleet with use = FALSE leaves the oth
sim_set_shifted               3  #403: a fleet with use = FALSE leaves the oth | #403: a sample of 0 fish has counts of 0, its
theta_bounds_default          1  theta's prior and bounds away from the defaul
tol_ignored                   1  an edge tolerance away from its default
units_ignored                 1  sample bins in mm, inches and lb on a model i
whole_cellwise                5  R56: whole counts for residuals keep floor(n  | residuals keep the nearest whole number of fi
whole_random                  3  R56: whole counts for residuals keep floor(n  | residuals keep the nearest whole number of fi
```

## On the real code: the variance check and the 18 errors (2026-12-25)

Fork branch `tmp-300-spec-tests-2` (c63f2497, from 1a270aa3). From a clean clone of it:
99 tests, 737 expectations, 0 failed. The engine needed no change and no connected wrapper
was changed; new wrappers are under "Parts that a user does not call" in the helper.

**The check that could not fail** (variances of the drawn Dirichlet, tolerance above them)
is now relative, each variance within 8%. With the Dirichlet drawn without n it fails for
both presets. Other comparisons that testthat makes on absolute differences were logged by
wrapping `expect_equal()` (expected values of mean size up to 20 tolerances, or loose
tolerances with much smaller elements): only expected values of exactly 0, where absolute
is meant. The `expect_true()` conditions were read, none is always true. One is weak but
not vacuous: the residual ranges are compared on the probability scale within 1e-6, so
outcomes rarer than that are not told apart there (other outcomes of the same cases are).

**The 18.** All can be tested by hand. Each was put into the real code, one at a time, in
memory, and the named test run: every one fails, and passes without the error.

| Error | Test, short |
|---|---|
| DM bin: a and b swapped in the end | a bin given those before it is beta-binomial |
| Dirichlet draw: no n | the repaired variance check |
| concentration message at 0.1 | below 0.01 is said, 0.01 is not |
| counts for a refit: not divided by lambda; Dirichlet without n | written for a refit carry the weight once |
| deviations: fixed ones drawn; from the configuration | a fixed one keeps the object's value |
| index: centred over all rows; tau from another row | two indices, each centred by its own rows |
| index residuals: lambda_sd_times; wrong SD | residuals without random effects |
| penalty of the initial state twice | counted once |
| prior on random deviations drawn | simulate() stops at it |
| prior_jacobian | lognormal is the density of the value |
| records_theta_by_appearance | theta is that of the record's fleet |
| resid_without_constant | residuals take the fitted proportions |
| theta of weight samples from lengths | each from its own parameter |
| weight 0: composition not 0 | 0 also for an infinite term |

**`dir_blank_shifts`: not quite harmless.** It lets Dirichlet bins take random numbers. The
Dirichlet values stay valid, and every uniform is still a uniform, but the residuals of the
multinomial and Dirichlet-multinomial samples that follow change for the same seed,
depending on which Dirichlet samples are in the call. A new test fails on it (3 of 3
seeds). That counts should take numbers only for counts is a convention of
reproducibility that the code states in a comment (the specification does not), not a matter of correctness.

Smaller points: `s300_written()`, `s300_walk_penalty()` and the other new wrappers rest on
the internal signatures, `walk$initial_penalty` among them. The DM bin's error does not
change residuals (the factor cancels in the normalised tails); it would only reach a
model with random effects, which refuses the DM today.

## After the independent review (2026-12-25)

`tmp-300-spec-tests-2`, 161699a7. From a clean clone, against 1a270aa3's code: 115 tests,
857 expectations, 17 failures and 4 errors, all listed here. The rest pass.

| Fails on 1a270aa3 | Why |
|---|---|
| R37, two indices on one version; one index with two versions, the late one shared | M1. Both pass with the rows grouped by index and version (tried in memory) |
| Dirichlet, empty bin, constant 0 | setup goes on (S1). The message must name `add_to_comp` and `min_size`, `max_size`, `accumulate` or pooling |
| residuals without compositions | S4. Passes with `rep(NA_real_, sum(bins))` |
| random effects: Dirichlet-multinomial, Dirichlet (2 tests) | "multinomial only" |
| random effects: a failed evaluation | see below |

**M2 and the three R57 comparisons** pass, and each fails with its error in the code: point
always in the middle (6 expectations of 18), near one end (10), square rebinning taken for
the identity, priors in the form of the first, a label shared by two parameters, form, SD
or weight not compared, gammas not drawn as logs.

**Residual normality.** 20,000 samples of 2 fish, multinomial and Dirichlet-multinomial,
drawn by the test. Ten two-sided checks at 5.5 normal SDs (mean and variance, bins 1 and
2, and their correlation, for both), 3.8e-8 each: below 4e-7 that a right code fails.
The mean is exactly N(0, 1/N) and the variance exactly chi-square; the correlation is
normal only approximately. 40 s.

**Random effects, to be connected:** `s300_re_residuals(samples, sd_u, nan)` in the
helper; its comment is the contract. It now runs `.opal_engine_composition_residuals()`
on a model of its own (one u behind all samples), with `.opal_engine_one_biology()` and
`.opal_engine_youngest_spawning()` mocked away. Expected ranges are integrals over u on a
grid. The multinomial ranges hold on 1a270aa3 within 0.1 on the normal scale (the
Laplace approximation); DM and Dirichlet have not been run against any code, only the
expected values' own checks (no random effect, `integrate()`). Index residuals use the
earlier stand-in.

* **On 1a270aa3 a NaN beside the observed count or in a tail changes the residual without a
  word** (0.41 becomes -0.80, 0.54 or 0.32 for NaN at 2, 4 or 0). RTMB evidently counts a
  NaN there as no probability. The worker's code has to notice it itself.
* NaN at the observed count blanks every later cell too, as it must, since they are given
  it. That case is put at the last cell with a residual.
* The tail cases put the NaN at counts 0 and 10 of 10. A sum that stops before the far
  end would never see it; then the test, not the code, would need a nearer count.
* R57's "form" is tested on `.opal_priors_counted_once()` itself: setup allows one form
  per kind of parameter, so no configuration reaches it.

## On the worker's code for random effects (2026-12-25)

Fork branch `tmp-300-joined` (d0f77be0, from 5ec2c350). From a clean clone: 117 tests, 990
expectations, 0 failed.

**The worker's changes to the spec files** since 161699a7 are all in the helper; the test
file is unchanged, so no expected value moved. One is more than a call: `s300_setup()` also
runs `.opal_engine_inputs()`, because `opal_setup()` holds back the error of R57 until
#301. Those tests now check the engine's tables, not `opal_setup()`.

**n = 10 for 30 fish.** A slip of mine: `s300_three()` gave n = 10 to count samples too,
where it is meant as the size of a Dirichlet sample. The expected values take the counts'
own sum (30), so they were for the right model. Fixed in the test.

**Limits.** Compositions 0.01 on the normal scale (their largest here: 0.0018, Dirichlet);
indices 1e-4 (mine: at most 8e-6). 0.01 on the ranges alone would have said little: a
count's range is wide and its point random. The same counts without a random effect give
each cell's point u, so the value itself is now compared. New: a count of 100 of 100 where
20 are expected, and the residuals of a chosen fleet against the full call.

**Errors put into the random-effect code, one at a time; each is noticed:** a failed walk
not noticed (the 0.41 / -0.80 case, 24 expectations); u taken at the fitted value instead
of integrated; cells not conditioned on the past; the observed count kept in the sum below;
the sum stopping early, or one short of the largest sample; no longer walk for outliers;
Dirichlet shares without the logit, or by a spline; index residuals scaled by sqrt(lambda)
again; index values not conditioned; no longer walks for index outliers.
Conditioning matters only where cells are asked for in more than one call, so only the
chosen-fleet tests see that error.

## Index residuals where the mean bends (2026-12-25)

Fork branch `tmp-300-spec-tests-3` (from d0f77be0). Mean log(0.2 + 0.8 exp(1.4 u)), SD 0.02
and 0.05, exact residuals -4, -1, 0, 1, 4; pairs, the second given the first; and a stock
(youngest fish weigh 32, sigma_R 1.4, one free recruitment deviation, floor at 0.26 of the
middle). Each value within 0.05 + |Laplace - exact| of exact and within 0.01 of Laplace.
Laplace and exact differ by at most about 0.006 here, so the limits separate little, and
both hold for a right walk: RTMB with `ystep = 0.03` and its spline gives my Laplace
values within 1e-5 (six cases, one value), with 0.1 within 0.002.

On d0f77be0: 27 expectations fail (one value 11 of 21, pairs 7 of 41, all in the first
value, stock 9 of 25), e.g. 2.57 for 0, 4.97 for 1 and 6.51 for 4 at SD 0.02. The
repair was not looked at. The ordinary suite has one value (0 and 1) and the stock (0) at SD
0.02, about 10 s; the rest is behind `OPAL_EXTENDED_TESTS`, 40 s with everything.
