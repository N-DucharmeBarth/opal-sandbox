# Recruitment bias adjustment by estimation mode, and a warning for compositions without catch

Closes #359 (the 0.2.x part; the reset to b = 1 stays with contract v7).
Closes #368.

## Changes

#359

* `methot_taylor_ramp(fit)`: `b_y = 1 - SE(rdev_y)^2 / sigma_R^2` from a penalised fit, and SS3's five-parameter ramp fitted to it.
* `opal_bias_adjust(fit, form = c("values", "ramp"), max_refits = 5L, tolerance = 1e-3, ...)`: puts the values (or the ramp) in the data and refits until they settle. Estimated initial deviations get the same rule in `init_bias_adj_a`. The record is in `x$fit$diagnostics$bias_adjustment`.
* Parameters strongly active at a bound are left out of the Hessian, by the code `opal_check()` uses. A deviation at a bound gets SE `NA` and b = 0, listed in `at_bound`.
* A fit that has not converged, has random effects, or has a Hessian that is not positive definite is a classed error.
* `opal_setup()` says once that penalised deviations with b = 1 overstate B0.
* `opal_fit()`, `opal_multistart()` and `opal_mcmc()` warn once when integrated or sampled deviations have b below 1. An absent `init_bias_adj_a` counts as 0. No value is changed.

#368

* `opal_setup()`, and a fit of an object not built from a setup, warn once about composition samples in steps where their fleet has no catch. A sample counts if the likelihood uses it (`lf_n_fi`, `lf_n_int_fi`, `lf_year_fi` and the `wf_` ones). A fleet with no catch at all is not listed. `io_yft_data` has 69 of 1,114 such length samples.

### Who is warned

| Condition | Raised by | How often |
| --- | --- | --- |
| `setup_bias_adjustment` (message) | `opal_setup()` | once |
| `bias_adjust_below_one` | `opal_fit()`, `opal_multistart()` (integrated deviations), `opal_mcmc()` (sampled deviations) | once per call |
| `composition_no_catch` | `opal_setup()`; `opal_fit()` and `opal_multistart()` for an object not built from a setup; `opal_bias_adjust()`, through its refits of such an object | once per call: `opal_bias_adjust()` warns once, however many refits it makes |

## Numerical impact

No objective, gradient or stored value changes unless `opal_bias_adjust()` is called.

`opal_bias_adjust()` is not exact. Sizes, measured from b = 1:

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

Where the map shares one deviation between steps, the formula is not exact. The help page says so.

The B0 of the io-yft penalised fit moves from 2.460e6 to 2.277e6, as the issue expects.

Three tests of `opal_mcmc()` in `test-converged-at-bounds.R` now raise the new warning, as they sample a model with a ramp. No vignette shows a new warning (all set `warning: false`). The `io-yft-new-interface` article will show the new `opal_setup()` message.

## Verification

R 4.6.2. Head: aba5b31d.

At aba5b31d:

| Test file | Expectations | Fail | Skip |
| --- | --- | --- | --- |
| `test-spec-359-ramp.R` | 55 | 0 | 0 |
| `test-spec-359-bias-adjust.R` | 71 | 0 | 0 |
| `test-spec-359-refits.R` | 28 | 0 | 0 |
| `test-spec-359-messages.R` | 37 | 0 | 0 |
| `test-spec-368-composition-no-catch.R` | 31 | 0 | 0 |
| `test-bias-adjustment.R` | 51 | 0 | 0 |
| `test-composition-no-catch.R` | 22 | 0 | 0 |
| `test-opal-setup-catalogue.R` | 12 | 0 | 0 |

* The `spec-` files were written from the design, without the code. They replace seven weaker tests of the first version (six in `test-bias-adjustment.R`, one in `test-composition-no-catch.R`).
* Against `dev` b69f483b (the seven new files of aba5b31d with `helper-spec-359.R`) every file has failures or errors. The expectations that pass there are cases where nothing should be raised or changed.
* `R CMD check --no-manual --ignore-vignettes --no-tests` (`_R_CHECK_FORCE_SUGGESTS_=false`, tarball from `git archive`): 0 errors, 0 warnings, 2 notes (`.renvignore`; existing `head`/`tail` imports).
* `io_yft_data`: the warning counts 69 of 1,114.
* `git merge-tree`: no conflicts with `337-followup` 05256d34, `347-setup-start-messages` df3bee12, `350-attach-retry` f8adf92b, `356-recruitment-deviations` bc545787, `357-raw-inputs-osa-include` a4654576.

At the first version (the code of a5401d4a, before the spec tests and the fixes), and not repeated since:

* Full test suite: 13,808 expectations pass, 0 fail, 0 errors, 21 skips (tests gated by environment variables).
* `R CMD check` with tests: 13,725 pass, 0 fail, 24 skips.

## NEWS

* New `methot_taylor_ramp()` and `opal_bias_adjust()` for the Methot and Taylor (2011) recruitment bias adjustment of fits with penalised deviations (#359).
* `opal_setup()` says when penalised deviations have a bias adjustment of 1. `opal_fit()`, `opal_multistart()` and `opal_mcmc()` warn when integrated or sampled deviations have one below 1, for example the ramp of the bundled opakapaka and `io_yft_data` examples or of a model converted from SS3. No value is changed (#359).
* `opal_setup()` and the start of a fit from a data list warn about composition samples in steps where their fleet has no catch. No result changes (#368).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
