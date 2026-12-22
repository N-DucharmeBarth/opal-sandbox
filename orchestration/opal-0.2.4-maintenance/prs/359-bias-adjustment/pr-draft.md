# Recruitment bias adjustment by estimation mode, and a warning for compositions without catch

Closes #359 (the 0.2.x part; the reset to b = 1 stays with contract v7).
Closes #368.

## Changes

#359

* `methot_taylor_ramp(fit)`: `b_y = 1 - SE(rdev_y)^2 / sigma_R^2` from a penalised fit, and SS3's five-parameter ramp fitted to it.
* `opal_bias_adjust(fit, form = c("values", "ramp"), max_refits = 5L, tolerance = 1e-3, ...)`: puts the values (or the ramp) in the data and refits until they settle. Each refit takes up to 5 Newton steps (`newton_steps = 5`, unless `...` gives it) and is judged by the gradient tolerance of the first fit's check (unless `check_args` gives one): without the Newton steps, `nlminb()` tends to stop just above the tolerance and nothing settles. The fit check runs once, on the last refit, so a problem in an earlier refit that the next one resolves is not reported. `check_args` are validated before the first refit, with the rules of `opal_check()` and `opal_diagnose()`. Initial ages follow the same rule in `init_bias_adj_a`; here SS3 instead extends its ramp back over the initial ages, so users comparing with SS3 will see different values at those ages, under either `form`. The record is in `x$fit$diagnostics$bias_adjustment`.
* The rule for b, in both functions, for recruitment deviations and initial ages alike: an estimated deviation gets `1 - SE^2 / sigma_R^2` (0 at a bound; under `"ramp"`, the ramp for the recruitment steps); one the map fixes at 0 gets 0; one fixed at another value keeps the b the data give it, or the engine's default when the vector is absent. `opal_bias_adjust()` says how many deviations that are not estimated had their b changed (`bias_adjust_fixed`). On a small model with all recruitment deviations fixed at 0 and b = 1, this lowers B0 by 15%: the size of a wrong b on fixed deviations.
* `?opal_bias_adjust` shows how to carry the adjusted values into a configuration (`init_from()` copies only parameters; a verb for this is a separate issue).
* Parameters strongly active at a bound are left out of the Hessian, by the code `opal_check()` uses. A deviation at a bound gets SE `NA` and b = 0, listed in `at_bound`.
* A fit that has not converged, has random effects, or has a Hessian that is not positive definite is a classed error.
* The formula takes the prior of the deviations to be N(0, sigma_R^2). A `lambdas$rec` or `lambdas$init_rec` other than 1 on estimated deviations, or a prior on them in `data$priors`, is refused (`bias_adjust_prior`). With a lambda of 0.5 or 2 the uncorrected formula would be off by about 4-5% of B0 on opakapaka.
* A message when the last refit has no valid standard errors, also with `max_refits = 1`. A deviation that reaches and leaves its bound can keep the adjustment from settling (in the help).
* `opal_setup()` says once that penalised deviations with b = 1 overstate B0, when every estimated deviation of a block has b = 1. A ramp with a maximum of 1 is not reported, and nothing is said where `opal_bias_adjust()` would refuse the fit (any random effect, a recruitment lambda other than 1, a prior on the deviations).
* `opal_fit()`, `opal_multistart()` and `opal_mcmc()` warn once when integrated or sampled deviations have b below 1. An absent `init_bias_adj_a` counts as 0. No value is changed. The warnings of a fit come from the built model, after the argument checks.

#368

* `opal_setup()`, and a fit of an object not built from a setup, warn once about composition samples in steps where their fleet has no catch. A sample counts if the likelihood uses it (`lf_n_fi`, `lf_n_int_fi`, `lf_year_fi` and the `wf_` ones). Catch counts only in the model's `n_season` seasons; a step outside the catch array has none. A fleet with no catch at all is not listed. `io_yft_data` has 69 of 1,114 such length samples.

### Who is warned

| Condition | Raised by | How often |
| --- | --- | --- |
| `setup_bias_adjustment` (message) | `opal_setup()` | once |
| `bias_adjust_below_one` | `opal_fit()`, `opal_multistart()` (integrated deviations), `opal_mcmc()` (sampled deviations) | once per call |
| `composition_no_catch` | `opal_setup()`; `opal_fit()` and `opal_multistart()` for an object not built from a setup; `opal_bias_adjust()`, through its refits of such an object | once per call: `opal_bias_adjust()` warns once, however many refits it makes |

### Sources

* The adjustment `b = 1 - SE^2 / sigma_R^2`: Methot and Taylor (2011), Can. J. Fish. Aquat. Sci. 68: 1744-1760.
* The five-parameter ramp: Stock Synthesis (Methot and Wetzel 2013, Fish. Res. 142: 86-99). `r4ss::SS_fitbiasramp()` fits it to SS3 output; the least-squares fit here is opal's own code, not taken from r4ss.
* The rule for fixed deviations and the treatment of initial ages are opal's.

## Numerical impact

No objective, gradient or stored value changes unless `opal_bias_adjust()` is called.

`opal_bias_adjust()` is not exact. Sizes, measured from b = 1, with `newton_steps = 5` in the first fit and, for io-yft, in the refits (the default; the opakapaka rows were first measured with 3 and the review reproduced them with 5):

| B0 | opakapaka | io-yft (issue model, sigma_R 0.6) | `io_yft_data` C2 (sigma_R 0.6) |
| --- | --- | --- | --- |
| first fit | 4,740.5 | 2,459,750 | 4,418,609 |
| one refit | 4,460.5 | 2,276,658 | 4,049,631 |
| settled, `"values"` | 4,463.1 | 2,277,165 | 4,050,769 |
| settled, `"ramp"` | 4,459.1 | 2,273,400 | 4,043,333 |
| one refit against settled | -0.06% | -0.02% | -0.03% |
| `"ramp"` against `"values"` | -0.09% | -0.17% | -0.18% |
| largest change in b left after one refit | 0.061 | 0.022 | 0.062 |
| refits to reach 1e-3 | 3 | 3 | 4 |

The issue says b moves by at most 0.002 after one refit. That is not so from b = 1: it moves by up to 0.06 (and up to 0.14 for the C2 ramp, whose breakpoints move). This is why the default iterates. `max_refits = 1` gives the single refit. An io-yft refit takes about 3 minutes.

The ramp is a curve through `b_y` with a root mean square difference of 0.08 to 0.09 on these models.

Where the map shares one deviation between m steps, its prior counts m times and the formula is not exact. On opakapaka with the 75 steps sharing deviations in pairs, settled B0 is 4,682.7 from `opal_bias_adjust()` and 4,598.5 with b = (1 - 2s)(1 - s), s = SE^2/sigma_R^2, which allows for the two copies: 1.8% higher (b differs by up to 0.29). That formula is not implemented. The help page gives the size.

With the defaults, the stored opakapaka fit of the help example settles in 2 refits (B0 4,463.1) and passes its check.

The B0 of the io-yft penalised fit moves from 2.460e6 to 2.277e6, as the issue expects.

Three tests of `opal_mcmc()` in `test-converged-at-bounds.R` now raise the new warning, as they sample a model with a ramp. No vignette shows a new warning (all set `warning: false`). The `io-yft-new-interface` article will show the new `opal_setup()` message.

## Verification

R 4.6.2. Head: 43feb98a, on `dev` 0163d856; its last commit adds references to two help pages and one code comment. The results "at the head" are from its parent, 8f0ec052.

* Full test suite (`NOT_CRAN=true`) at 8f0ec052 merged with `dev` 0163d856 and the branches of #347, #356 and #357: 14,712 expectations pass, 0 fail, 20 skips. On `dev` alone, before the last review fixes (83a30aec): 14,204 pass, 0 fail, 21 skips. The files below ran on 8f0ec052 or, where the last edit (a helper's name) could not affect them, on the same code before it.

* `R CMD check --no-manual --ignore-vignettes` without tests at the head: 0 errors, 0 warnings, and the 2 NOTEs of `dev`.

| Test file | Expectations passing | Seconds |
| --- | --- | --- |
| `test-spec-359-ramp.R` | 56 | 25 |
| `test-spec-359-bias-adjust.R` | 68 | 44 |
| `test-spec-359-refits.R` | 34 | 45 |
| `test-spec-359-messages.R` | 37 | 51 |
| `test-bias-adjustment.R` | 49 | 23 |
| `test-bias-adjustment-defaults.R` | 43 | 40 |
| `test-bias-adjustment-config.R` (new) | 11 | 13 |
| `test-bias-adjustment-fixed.R` (new) | 63 | 12 |
| `test-fit-start-warnings.R` (new) | 9 | 5 |
| `test-spec-368-composition-no-catch.R` | 31 | 43 |
| `test-composition-no-catch.R` | 28 | 10 |
| `test-opal-setup-catalogue.R` | 12 | 1 |

* Also passing at the head: `test-attach-diagnostics.R`, `test-converged-at-bounds.R`, `test-diagnostic-utilities.R`, `test-fit-verbose.R`, `test-multistart.R`, `test-opal-fit.R`.
* Test-time rationale: the bias adjustment needs converged penalised fits and refits of them, so most tests use opakapaka, with one cached fit of each kind shared between the files (`helper-spec-359.R`); tests of rules and refusals use a small model (`helper-bias-small.R`). The `io_yft` warning test builds that model. Times are from a shared 4-core machine.
* The `test-spec-` files were written from the issues and the design, without seeing the code. Some of their tests changed with the rule for b (deviations fixed at 0 now get 0, fixed elsewhere they keep their b) and one assertion was tightened. The fixed-initial-deviations and multistart tests now compare values of b that are not 0, on opakapaka.
* `opal_bias_adjust()` with one check on the last refit gives the same estimates, `max_change`, record and validation as with a check on every refit (opakapaka, `"values"`, `"ramp"` and with phases; only the check's time stamp differs).
* `git merge-tree`: no conflicts with `356-recruitment-deviations` 1261c5fb and `357-raw-inputs-osa-include` 8d05d4b9. With `347-setup-start-messages` ad91297e, one conflict in `R/opal-validation.R`: both extract `.opal_diagnose_tolerances()` (identical here) and #347 adds `.opal_diagnose_start()` after it; take #347's side.
* An independent review reproduced b_y (to 1e-14), the opakapaka column, and for the io-yft issue model the first fit, one refit and the settled B0. The C2 column and the io-yft ramp were measured once.

## NEWS

* New `methot_taylor_ramp()` and `opal_bias_adjust()` for the Methot and Taylor (2011) recruitment bias adjustment of fits with penalised deviations. Deviations fixed at 0 get an adjustment of 0 and those fixed elsewhere keep theirs. They refuse a recruitment lambda other than 1, or a prior on the deviations, on estimated deviations (#359).
* `opal_setup()` says when all penalised deviations of a block have a bias adjustment of 1. `opal_fit()`, `opal_multistart()` and `opal_mcmc()` warn when integrated or sampled deviations have one below 1, for example the ramp of the bundled opakapaka and `io_yft_data` examples or of a model converted from SS3. No value is changed (#359).
* `opal_setup()` and the start of a fit from a data list warn about composition samples in steps where their fleet has no catch. No result changes (#368).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
