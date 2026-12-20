# Recruitment bias adjustment by estimation mode, and a Methot-Taylor helper for penalised fits

Enhancement (statistical correctness). Found by the engine study for #340 Part A.

## Problem

`get_recruitment()` (`R/recruitment.R:32`) computes `rec = BH(S) * exp(rdev - bias_adj_y * 0.5 * sigma_R^2)`. `bias_adj_y` is data, defaults to 1 (`R/model.R:113`; setup writes 1, `R/config-parameters.R:249`, `R/opal-verbs.R:467`), and is used unchanged whatever the estimation mode. The right value depends on the mode (Methot and Taylor 2011):

* deviations integrated out (Laplace) or sampled (MCMC): b_y = 1 in every year;
* deviations estimated as penalised fixed effects: b_y = 1 - SE(rdev_y)^2 / sigma_R^2, usually approximated by SS3's five-parameter ramp, from a first fit.

opal gets both directions wrong today:

1. A penalised fit with the default b = 1 overstates B0 and MSY.
2. Models converted from SS3 carry SS3's ramp (b well below 1) into random-effect fits and MCMC, where b must be 1.

## Measured (sandbox, opal 361e3e9)

**Penalised io-yft** (Indian Ocean yellowfin, 256 deviations), B0:

| fit | sigma_R 0.6 | sigma_R 0.456 |
| --- | --- | --- |
| penalised, b = 1 | 2.460e6 | 2.362e6 |
| penalised, Methot-Taylor b_y (mean 0.53 / 0.44) | 2.277e6 | 2.236e6 |
| penalised, SS3 ramp fitted to b_y | 2.274e6 | 2.234e6 |
| benchmark: Laplace, b = 1, same sigma_R | 2.305e6 (sigma_R fixed) | 2.261e6 (sigma_R estimated) |

The ramp targets the Laplace (marginal) mode: it brings B0 to within 1.2% and 1.1% of a Laplace fit at the same sigma_R, and MSY within about 1%. In a toy model with known truth (300 replicates) the ramp removes the penalised fit's bias in log R0 (+0.067 -> -0.015) and reproduces the Laplace estimate. Terminal depletion from penalised and Laplace fits is a plug-in at the modes of the deviations and stays 3-7% below the NUTS posterior, which is nearly symmetric; a marginal estimate needs `sdreport(bias.correct = TRUE)` or draws. On opakapaka at sigma_R 0.52, against the NUTS mean (4433), penalised B0 is +4.2% with b = 1, +1.5% with the model's own ramp, +0.9% with Methot-Taylor.

**SS3 ramps carried into Laplace fits**:

| model | mean b in the model | B0 change, ramp -> b = 1 (sigma_R at the model's value) | B0 change, sigma_R estimated |
| --- | --- | --- | --- |
| opakapaka (bundled) | 0.77 | +2.6% | +1.0% |
| `io_yft_data` C2 (bundled) | 0.51 | +7.8% | +1.0% |
| NPO swordfish (case study) | 0.77 | +1.9% | -0.2% (sigma_R at its bound) |
| EPO bigeye (case study) | 0.49 | +9.2% (approximate, capped fit) | +2.3% |

With sigma_R estimated the Laplace fits shrink sigma_R to 0.25-0.33, so the error is small there; at the model's sigma_R it is 2-9% in B0 and 1-7% in terminal depletion.

## Proposal

Split (decided 2026-12-20). This issue is the part that comes now, in 0.2.x: the setup message, the Methot-Taylor helper and fit option for penalised fits, and a warning for random-effect and MCMC fits. The aligned default of `init_bias_adj_a` is {{D6}}. The reset to b = 1 for random-effect and MCMC fits changes what a contract-v6 model gives on refit, so it comes with contract v7, computed from the recruitment deviation map in {{N1}} (`sigma_R^2 diag(M M')`, 0 for a deviation fixed at 0).

1. **Setup**: the default stays 1 (correct for random and sampled deviations). When deviations are penalised (`recruitment_deviation` not random), `opal_setup()` says once that a penalised fit with b = 1 overstates B0 and points at item 2.
2. **Penalised fits**: a fit-time option, `opal_fit(..., bias_adjust = c("none", "methot_taylor"))` or a verb `opal_bias_adjust(fit)`: compute b_y = clip(1 - SE^2/sigma_R^2, 0, 1) from the first fit's inverse Hessian (optionally as the SS3 five-parameter ramp), refit once (b_y moves by at most 0.002 after one refit on io-yft and opaka), and store `bias_adj_y` with its provenance in the fit. Cost: one extra penalised fit (95 s on io-yft).
3. **Random-effect and MCMC fits**: if any `bias_adj_y` (or `init_bias_adj_a`) is below 1, warn once that integrated or sampled deviations need b = 1 and say how to set it. The values are not changed here: the reset is {{N1}}'s, with contract v7. The warning concerns the bundled `io_yft_data` and opakapaka examples and every SS3-converted model today. Until the reset lands, reference fits that need b = 1 (#340 Part A) set it by hand and say so.
4. A helper `methot_taylor_ramp(fit)` returning b_y, the SEs, sigma_R, the fitted five-parameter ramp and its values; it errors on a fit with random effects or a non-positive-definite Hessian. Deviations fixed by the map need a rule (interpolate, or 0); under {{N1}} a deviation fixed at 0 has b = 0.

Qualifications for the documentation: the ramp is an approximation that needs sigma_R to be right (Methot and Taylor tune sigma_R alongside it); with recruitment data only on the log scale it biases the estimate instead.

The initial-state analogue, `init_bias_adj_a`, defaults to 0 in `get_initial_numbers()` (`R/dynamics.R:145`) when absent, while `bias_adj_y` defaults to 1 (`R/model.R:113`); that is {{D6}}. To check in the PR: whether `opal_mcmc()` reuses a penalised fit's data (and so its ramp).

## Acceptance

* `methot_taylor_ramp()` reproduces b_y = 1 - SE^2/sigma_R^2 from the inverse Hessian of a penalised fit (test on opakapaka).
* The penalised option changes B0 of the io-yft penalised fit at sigma_R 0.6 from 2.460e6 to about 2.28e6 (within 1% of the sandbox value).
* Random-effect and MCMC fits of the bundled C2 and opakapaka data warn once that their bias adjustment is below 1; their values and results are unchanged (the reset is {{N1}}, with contract v7).
* NEWS entry. No stored fit or vignette number changes: the helper and the fit option are opt-in, and the warning changes no value.

Sources: independent review on `claude/opal-engine-study-review`, `orchestration/opal-engine-study/r-review/` (`review.md` claims 1-3; snippets `s01-bias-adjustment-theory.R`, `s02a-io-yft-methot-taylor.R`, `s02b-laplace-sigma06.R`); sandbox branch `claude/opal-engine-study-bias-adj`, `orchestration/opal-engine-study/a-bias-adjustment/` (`results.md`; scripts `01`-`08`, helper sketch `07-methot-taylor-ramp.R`; outputs `01-inventory.rds`, `02-*.rds`, `03-io-yft-mt.rds`, `04-compare-io-yft.rds`, `05*-opaka-*.rds`, `08-task2-table.rds`). Reference: Methot, R.D. and Taylor, I.G. 2011. Can. J. Fish. Aquat. Sci. 68: 1744-1760.
