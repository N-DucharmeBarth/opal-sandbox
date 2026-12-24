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

## Not done yet (step 2)

`opal_osa()` itself (expected time, progress, captions), the count of samples under five
fish, and everything listed for step 2.

Still stand-ins in `helper-spec-300.R`: `s300_index()`, `s300_recruitment()`,
`s300_initial()`, `s300_prior()`, `s300_penalty()`, `s300_objective()`,
`s300_draw_deviations()`, `s300_draw_index()`, `s300_weighted_sd()`, `s300_index_osa()`,
`s300_index_residuals()`, `s300_dirichlet_setup()`; the DM and Dirichlet cases of
`s300_logdens()`, `s300_comp_gradient()`, `s300_draw()` and `s300_residual()`; and
`s300_simulate_set()` and `s300_residual_table()` when a set has a DM or Dirichlet sample.
With `S300_BREAK` set, the breaks of the multinomial use the stand-in, not the engine.
