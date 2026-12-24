# #300 likelihoods: tests from the specification (2026-12-24)

Branch `tmp-300-spec-tests` of the fork, head `007dead3` (from 6985d453):
`tests/testthat/test-spec-300-likelihoods.R` (50 tests) and `helper-spec-300.R`.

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
* R56/R54: draws of each discrete likelihood, both presets
* R56: floor(n + 0.5) whole fish
* R54: the Dirichlet is drawn from the density as fitted, values above 0
* R32/R18: a prediction of 0 everywhere is drawn from the uniform one
* simulation of deviations and index values
* residuals: every count of small samples, multinomial
* residuals: every count of small samples, Dirichlet-multinomial
* residuals: a large sample with every fish in one bin is finite
* residuals: the Dirichlet, exact beta conditionals
* index residuals against the exact normal answer, small and large errors
* #403: a fleet with use = FALSE leaves the other fleets their samples
* #403: a sample of 0 fish has counts of 0, its neighbours their own cells
* #403: both, length and weight samples and two distributions in one vector

The #403 tests use `s300_simulate_set()`: the whole set in one simulation, returning the
records' positions and the flat vector. A sample of 0 fish is taken as n = 0.3 with a record
and counts of 0 (the reading for the open question on n below 0.5, simulation only). Breaks
`sim_set_all_lost` and `sim_set_shifted` each fail all three (63 names in all).

## Not covered

Golden Opakapaka test, timing, recovery studies, rounded against unrounded on a real model,
`simulate()` and `opal_osa()` through the engine (only the function-level draws and residuals,
and an index model with one random effect), two samples per step on import, the help's warning
on `add_to_comp`, the message on a theta at its bound, optimised against plain forms inside the
engine (the density wrapper is the fitting form and is compared with the full formula). The
gradient is checked against finite differences; `ddirmult()` for the value only.

## Questions (spec silent or open), with my reading

1. Residual of the last cell, and of cells after all fish are placed: determined. No value asked.
2. Order of the cells in residuals: bin order (assumed by the range tests).
3. A `share` label edited into the tables under the legacy preset is neither "imported" nor a
   verb's (R57), and how setup tells the two apart is not said. Reading: as imported. Not tested.
4. "The same prior" for one label (R57): distribution, par1, par2 and lambda on the estimation
   scale. Only a different par1 is tested.
5. SD of the initial-age deviations: `sigma_r`.
6. Fixed and tied deviations before #361 (identity map): left to #361, not tested.
7. Names of the seven report components and of per-record terms are not given; the tests use
   recruitment, initial_recruitment, prior, penalty, index, length_composition, weight_composition.
8. Ties in largest-remainder rounding: not said; only the total and the untied cell are tested.
9. Is centred catchability (R37) part of #300 or #302? Tested here.
10. The `constant_added` column (R54 table): #363, not tested.
11. Open in 13.2, not tested: Dirichlet with empty observed bins and no constant; simulation and
    residuals at n below 0.5; simulation under weights.

## Deliberate breaks

`S300_BREAK=<name>` sets one error in the stand-in; 61 names, each noticed. One was not at
first: `sim_legacy_dm_fitted` (legacy Dirichlet-multinomial drawn with the constant), because
with y summing to 10 the constant in numbers moved p too little; the legacy draws now use y
summing to 1. The record and weight test calls opal's setup, which no break touches.

Break, number of failing tests, first of them:

```
data_cap_after_adjust         1  n_cap is applied first, then var_adjust
data_dir_once                 1  R54: add_to_comp on the observed side, per li
data_dir_twice_always         1  R54: add_to_comp on the observed side, per li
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
dens_dir_no_n                 4  Dirichlet: proportions, concentration n theta | the objective is the sum of its seven weighte
dens_dm_linear                8  Dirichlet-multinomial: the saturating form, o | Dirichlet-multinomial on whole counts equals 
dens_no_norm                  9  multinomial: unrounded counts, all constants | Dirichlet-multinomial: the saturating form, o
dens_round_counts             6  multinomial: unrounded counts, all constants | Dirichlet-multinomial: the saturating form, o
idx_centre_of_logs            1  R37: centred catchability (legacy) takes log 
idx_creep_compound            1  section 6, index: prediction, sigma and term 
idx_jacobian                  4  section 6, index: prediction, sigma and term  | section 6: lambda multiplies an index term, 0
idx_no_centre                 1  R37: centred catchability (legacy) takes log 
idx_no_lambda                 3  section 6: lambda multiplies an index term, 0 | the objective is the sum of its seven weighte
idx_omega_on_creep            1  section 6, index: prediction, sigma and term 
idx_sd_added                  1  section 6, index: prediction, sigma and term 
init_omitted                  4  R33: recruitment and initial deviations are N | R35: the bias adjustment does not enter the d
init_sd_one                   4  R33: recruitment and initial deviations are N | R35: the bias adjustment does not enter the d
obj_no_penalty                2  the objective is the sum of its seven weighte | each term alone: the others' weights 0
obj_weight_as_length          2  the objective is the sum of its seven weighte | each term alone: the others' weights 0
penalty_no_lambda             2  penalty: the walk's penalties times lambda | each term alone: the others' weights 0
pred_first_partition          3  section 6: key per partition, summed, rebinne | #352: default preset independent of the numbe
pred_no_guard                 2  R32: an all-zero prediction is uniform, also  | #300: an all-zero prediction gives a finite o
pred_numbers_always           5  section 6: key per partition, summed, rebinne | #352: default preset independent of the numbe
pred_proportions_always       4  section 6: key per partition, summed, rebinne | #352: default preset independent of the numbe
prior_beta_shapes             1  priors: each form on the estimation scale, wi
prior_ignores_use             1  priors: prior_lambda, use and the component's
prior_jacobian                6  priors: each form on the estimation scale, wi | priors: prior_lambda, use and the component's
prior_no_lambda               2  priors: prior_lambda, use and the component's | CONFIG-SPEC 5.9: a lognormal prior is a norma
prior_student_df              1  priors: each form on the estimation scale, wi
r57_default_per_element       2  R57: a shared value counts once under the def | R57: setup stops and names both rows when one
r57_legacy_once               1  R57: the legacy preset keeps a term per eleme
r57_no_check                  1  R57: setup stops and names both rows when one
rec_b_scales_sd               1  R35: the bias adjustment does not enter the d
rec_bias_in_density           4  R33: recruitment and initial deviations are N | R35: the bias adjustment does not enter the d
rec_no_constant               4  R33: recruitment and initial deviations are N | R35: the bias adjustment does not enter the d
rec_no_lambda                 2  R33: recruitment and initial deviations are N | each term alone: the others' weights 0
resid_dir_marginal            1  residuals: the Dirichlet, exact beta conditio
resid_dm_as_mult              1  residuals: every count of small samples, Diri
resid_index_unconditional     1  index residuals against the exact normal answ
resid_index_wrong_sd          1  index residuals against the exact normal answ
resid_marginal                2  residuals: every count of small samples, mult | residuals: every count of small samples, Diri
resid_upper_end               3  residuals: every count of small samples, mult | residuals: every count of small samples, Diri
sim_constant_again            1  R56/R54: draws of each discrete likelihood, b
sim_dev_bias                  1  simulation of deviations and index values
sim_dir_no_constant           1  R54: the Dirichlet is drawn from the density 
sim_dir_zeros                 1  R54: the Dirichlet is drawn from the density 
sim_dm_as_mult                1  R56/R54: draws of each discrete likelihood, b
sim_dm_no_constant            1  R56/R54: draws of each discrete likelihood, b
sim_floor_n                   2  R56/R54: draws of each discrete likelihood, b | R56: floor(n + 0.5) whole fish
sim_index_no_tau              1  simulation of deviations and index values
sim_legacy_dm_fitted          1  R56/R54: draws of each discrete likelihood, b
whole_cellwise                1  R56: whole counts for residuals keep floor(n 
```
