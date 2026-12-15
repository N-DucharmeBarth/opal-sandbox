# #246 experiment: Dirichlet-multinomial compositions by default

Requested by the orchestrator (open question 1 of `notes.md`). This is an experiment only: nothing was pushed to `246-data-driven-defaults` (c5fe40b).

## Set-up

* Code: a local, unpushed merge of `246-data-driven-defaults` (c5fe40b) with `242-legacy-preset` (ae6861b). The merge conflicts only in `R/opal-config.R` (as before) and one `dev/CONFIG-SPEC.md` row: `verb_form_values` text against #242's new `verb_phase_table` row; keep both.
* Runs: the acceptance runs of `notes.md` (A defaults; B plus the bundled selectivity forms; C plus seasonal catchability for io_yft), unchanged, except for the composition likelihood:
  * every composition component (`length_composition`, `weight_composition`) set with `weights(cfg, comp, distribution = "dirichlet_multinomial")`, which writes each fleet's dispersion row;
  * the dispersion rows (`length_comp_theta`, `weight_comp_theta`) started at theta 1 and estimated with `parameter_values(estimate = TRUE)`;
  * prior lognormal(median 1, SD 2) with `priors()`, which is 0.2.0's normal(0, 2) on log theta.
* Fit recipe as in `notes.md`: `opal_fit(newton_steps = 5)` plus up to three refinement passes.
* opal's DM uses `alpha = pred * theta`, so a sample of size n has effective sample size `n (1 + theta) / (n + theta)`. At the start (theta 1) that is about 2; theta's bounds are log 9 either side (0.2.0).
* The multinomial runs were re-checked on the new base for Opakapaka A and B: identical objectives (1839.632, 1778.928). The multinomial numbers below are those of `notes.md`.
* "passes" is `opal_fit()`'s check, which uses the raw gradient. "passes (KKT)" is the same check with the KKT gradient (parameters held at a bound masked), the other conditions unchanged: convergence 0, positive Hessian, inside bounds, valid population and the biology checks.

## Results: DM

| model | run | start_finite | passes | passes_kkt | objective | max_gr | max_gr_kkt | at_bound | positive_hessian | valid_pop | B0 | depletion_end | depletion_min | lp_cpue | lp_lf | lp_wf | lp_rec | lp_prior | seconds | note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| opakapaka | A: defaults, DM | TRUE | TRUE | TRUE | 1782.22 | 1.3e-11 | 1.3e-11 |  | TRUE | TRUE | 4119 | 0.773 | 0.358 | -108.4 | 1806.3 | 0.0 | 43.8 | 40.6 | 4 |  |
| opakapaka | B: A + bundled selectivity forms, DM | TRUE | TRUE | TRUE | 1755.75 | 1.6e-12 | 1.6e-12 |  | TRUE | TRUE | 4197 | 0.717 | 0.362 | -111.8 | 1783.7 | 0.0 | 42.3 | 41.6 | 3 |  |
| io_yft | A: defaults, DM | TRUE | TRUE | TRUE | 12379.86 | 1.4e-10 | 1.4e-10 |  | TRUE | TRUE | 1875000 | 0.126 | 0.100 | -229.7 | 12223.5 | 0.0 | 151.0 | 235.1 | 100 |  |
| io_yft | B: A + bundled selectivity forms, DM | TRUE | TRUE | TRUE | 12181.72 | 2.1e-10 | 2.1e-10 |  | TRUE | TRUE | 2731000 | 0.287 | 0.278 | -228.3 | 12012.9 | 0.0 | 136.5 | 260.6 | 91 |  |
| io_yft | C: B + seasonal catchability, DM | TRUE | TRUE | TRUE | 12176.85 | 4.9e-10 | 4.9e-10 |  | TRUE | TRUE | 2793000 | 0.292 | 0.284 | -237.3 | 12013.3 | 0.0 | 136.3 | 264.4 | 83 |  |
| opal_baseline | A: defaults, DM | TRUE | TRUE | TRUE | 108968.28 | 2.9e-07 | 2.9e-07 |  | TRUE | TRUE | 405300 | 0.076 | 0.068 | 118.5 | 35171.3 | 73320.5 | 196.7 | 161.3 | 181 |  |
| opal_baseline | B: A + bundled selectivity forms, DM | TRUE | FALSE | FALSE | 105244.88 | 4.0e+00 | 4.2e-10 | par_sel[38] par_sel[39] | TRUE | TRUE | 494400 | 0.122 | 0.119 | 68.7 | 33209.3 | 71592.2 | 194.5 | 179.8 | 248 |  |

## Multinomial against DM

The objectives are not on one scale: different composition likelihoods, plus the DM rows' priors.

| model | run | multinomial: passes / passes (KKT) | multinomial objective | DM: passes / passes (KKT) | DM objective | B0 mult. -> DM | final depletion mult. -> DM |
|---|---|---|---|---|---|---|---|
| opakapaka | A | TRUE / TRUE | 1839.63 | TRUE / TRUE | 1782.22 | 4062 -> 4119 | 0.864 -> 0.773 |
| opakapaka | B | TRUE / TRUE | 1778.93 | TRUE / TRUE | 1755.75 | 4212 -> 4197 | 0.720 -> 0.717 |
| io_yft | A | TRUE / TRUE | 12240.72 | TRUE / TRUE | 12379.86 | 3.25e6 -> 1.88e6 | 0.247 -> 0.126 |
| io_yft | B | FALSE / TRUE (one slot at bound) | 12002.37 | TRUE / TRUE | 12181.72 | 6.93e6 -> 2.73e6 | 0.460 -> 0.287 |
| io_yft | C | FALSE / TRUE (one slot at bound) | 11995.56 | TRUE / TRUE | 12176.85 | 7.26e6 -> 2.79e6 | 0.467 -> 0.292 |
| opal_baseline (WCPO bigeye) | A | FALSE / FALSE (false convergence, max gradient 8.8e4) | 691773.07 | TRUE / TRUE | 108968.28 | 6.53e5 -> 4.05e5 | 1.877 -> 0.076 |
| opal_baseline (WCPO bigeye) | B | FALSE / FALSE (invalid population, harvest > 1) | 574967.46 | FALSE / FALSE (harvest penalty 0.41; KKT gradient 4e-10) | 105244.88 | 4.62e5 -> 4.94e5 | 0.094 -> 0.122 |

For reference, the bundled C2 fit of io_yft has B0 4.10e6 and final depletion 0.329; the bundled WCPO bigeye lists do not converge (`notes.md`).

## Estimated theta and effective sample size per composition fleet

`fleet` is the 0.2.0 fishery number. `median_n` is the median input sample size of the fleet's samples, `median_n_eff` the median effective n at the estimated theta, and `ratio` the median of n_eff / n. No theta is at a bound (log theta within +-9).

| model | run | type | fleet | theta | at_bound | median_n | median_n_eff | ratio |
|---|---|---|---|---|---|---|---|---|
| opakapaka | A: defaults, DM | lf | 1 | 798.00 | FALSE | 115 | 101.00 | 0.8750 |
| opakapaka | A: defaults, DM | lf | 3 | 17.70 | FALSE | 60 | 14.40 | 0.2400 |
| opakapaka | B: A + bundled selectivity forms, DM | lf | 1 | 780.00 | FALSE | 115 | 101.00 | 0.8720 |
| opakapaka | B: A + bundled selectivity forms, DM | lf | 3 | 51.20 | FALSE | 60 | 28.20 | 0.4690 |
| io_yft | A: defaults, DM | lf | 1 | 24.30 | FALSE | 5 | 4.32 | 0.8640 |
| io_yft | A: defaults, DM | lf | 2 | 53.30 | FALSE | 5 | 4.66 | 0.9310 |
| io_yft | A: defaults, DM | lf | 3 | 86.70 | FALSE | 5 | 4.78 | 0.9560 |
| io_yft | A: defaults, DM | lf | 4 | 268.00 | FALSE | 3 | 2.98 | 0.9930 |
| io_yft | A: defaults, DM | lf | 5 | 17.70 | FALSE | 2 | 1.90 | 0.9490 |
| io_yft | A: defaults, DM | lf | 6 | 10.10 | FALSE | 2 | 1.84 | 0.9180 |
| io_yft | A: defaults, DM | lf | 7 | 271.00 | FALSE | 3 | 2.98 | 0.9930 |
| io_yft | A: defaults, DM | lf | 8 | 26.70 | FALSE | 5 | 4.37 | 0.8740 |
| io_yft | A: defaults, DM | lf | 9 | 14.50 | FALSE | 5 | 3.97 | 0.7950 |
| io_yft | A: defaults, DM | lf | 10 | 17.30 | FALSE | 5 | 4.10 | 0.8210 |
| io_yft | A: defaults, DM | lf | 11 | 741.00 | FALSE | 6 | 5.96 | 0.9930 |
| io_yft | A: defaults, DM | lf | 12 | 1140.00 | FALSE | 6 | 5.97 | 0.9960 |
| io_yft | A: defaults, DM | lf | 13 | 1840.00 | FALSE | 7 | 6.98 | 0.9970 |
| io_yft | A: defaults, DM | lf | 14 | 6.61 | FALSE | 5 | 3.28 | 0.6560 |
| io_yft | A: defaults, DM | lf | 16 | 25.10 | FALSE | 5 | 4.33 | 0.8670 |
| io_yft | A: defaults, DM | lf | 17 | 22.40 | FALSE | 15 | 9.39 | 0.6260 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 1 | 30.10 | FALSE | 5 | 4.43 | 0.8860 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 2 | 61.50 | FALSE | 5 | 4.70 | 0.9400 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 3 | 105.00 | FALSE | 5 | 4.82 | 0.9640 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 4 | 270.00 | FALSE | 3 | 2.98 | 0.9930 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 5 | 20.00 | FALSE | 2 | 1.91 | 0.9550 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 6 | 10.20 | FALSE | 2 | 1.84 | 0.9180 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 7 | 271.00 | FALSE | 3 | 2.98 | 0.9930 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 8 | 27.40 | FALSE | 5 | 4.38 | 0.8760 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 9 | 14.70 | FALSE | 5 | 3.98 | 0.7970 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 10 | 29.00 | FALSE | 5 | 4.41 | 0.8820 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 11 | 742.00 | FALSE | 6 | 5.96 | 0.9930 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 12 | 1180.00 | FALSE | 6 | 5.97 | 0.9960 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 13 | 1830.00 | FALSE | 7 | 6.98 | 0.9970 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 14 | 6.49 | FALSE | 5 | 3.26 | 0.6520 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 16 | 33.00 | FALSE | 5 | 4.47 | 0.8950 |
| io_yft | B: A + bundled selectivity forms, DM | lf | 17 | 24.30 | FALSE | 15 | 9.66 | 0.6440 |
| io_yft | C: B + seasonal catchability, DM | lf | 1 | 30.10 | FALSE | 5 | 4.43 | 0.8860 |
| io_yft | C: B + seasonal catchability, DM | lf | 2 | 61.60 | FALSE | 5 | 4.70 | 0.9400 |
| io_yft | C: B + seasonal catchability, DM | lf | 3 | 105.00 | FALSE | 5 | 4.82 | 0.9640 |
| io_yft | C: B + seasonal catchability, DM | lf | 4 | 270.00 | FALSE | 3 | 2.98 | 0.9930 |
| io_yft | C: B + seasonal catchability, DM | lf | 5 | 20.10 | FALSE | 2 | 1.91 | 0.9550 |
| io_yft | C: B + seasonal catchability, DM | lf | 6 | 10.20 | FALSE | 2 | 1.84 | 0.9180 |
| io_yft | C: B + seasonal catchability, DM | lf | 7 | 271.00 | FALSE | 3 | 2.98 | 0.9930 |
| io_yft | C: B + seasonal catchability, DM | lf | 8 | 27.40 | FALSE | 5 | 4.38 | 0.8760 |
| io_yft | C: B + seasonal catchability, DM | lf | 9 | 14.70 | FALSE | 5 | 3.98 | 0.7970 |
| io_yft | C: B + seasonal catchability, DM | lf | 10 | 29.00 | FALSE | 5 | 4.41 | 0.8820 |
| io_yft | C: B + seasonal catchability, DM | lf | 11 | 742.00 | FALSE | 6 | 5.96 | 0.9930 |
| io_yft | C: B + seasonal catchability, DM | lf | 12 | 1180.00 | FALSE | 6 | 5.97 | 0.9960 |
| io_yft | C: B + seasonal catchability, DM | lf | 13 | 1830.00 | FALSE | 7 | 6.98 | 0.9970 |
| io_yft | C: B + seasonal catchability, DM | lf | 14 | 6.48 | FALSE | 5 | 3.26 | 0.6520 |
| io_yft | C: B + seasonal catchability, DM | lf | 16 | 33.00 | FALSE | 5 | 4.47 | 0.8950 |
| io_yft | C: B + seasonal catchability, DM | lf | 17 | 24.30 | FALSE | 15 | 9.66 | 0.6440 |
| opal_baseline | A: defaults, DM | lf | 8 | 23.30 | FALSE | 2210 | 24.00 | 0.0109 |
| opal_baseline | A: defaults, DM | lf | 9 | 29.30 | FALSE | 252 | 27.20 | 0.1080 |
| opal_baseline | A: defaults, DM | wf | 2 | 294.00 | FALSE | 19300 | 291.00 | 0.0151 |
| opal_baseline | B: A + bundled selectivity forms, DM | lf | 8 | 58.00 | FALSE | 2210 | 57.50 | 0.0260 |
| opal_baseline | B: A + bundled selectivity forms, DM | lf | 9 | 53.90 | FALSE | 252 | 45.20 | 0.1790 |
| opal_baseline | B: A + bundled selectivity forms, DM | wf | 2 | 285.00 | FALSE | 19300 | 282.00 | 0.0146 |

## What the runs show

* **WCPO bigeye** is the case the multinomial cannot fit. Its input sample sizes are large: median 2210 and 252 for the two length fleets, 19,300 for the weight fleet. Under DM the estimated thetas reduce them to effective n of 24-58 and 27-45 for length and about 290 for weight, 1-18% of the input n. With that weighting the defaults (A) pass every check, including the raw gradient. With the bundled forms (B), the fit converges by KKT (4e-10) with two selectivity slots at their bounds but fails the harvest-penalty check: catch is constrained in some step, a real fit problem rather than a numerical one. B's pre-DM failure, by contrast, was an invalid population with harvest above 1.
* **io_yft** input n is already small (SS3's sample sizes, median 2-15 per sample). DM keeps 63-100% of it (theta 6-1800), so the weighting changes little. Still, B and C now pass outright: the double-normal width slot that sat at its bound under the multinomial no longer does. Depletion falls (0.25-0.47 under the multinomial to 0.13-0.29), closer to C2's 0.33 for B and C.
* **Opakapaka:** one length fleet keeps 87% of its n (theta about 800), the other 24-47% (theta 18-51). Every run still passes, and B0 and depletion barely move.
* **Cost:** one estimated parameter per composition fleet, each with a prior. Fit times are similar or shorter (io_yft B: 178 s to 91 s; baseline A: 359 s to 181 s). No theta reached a bound, starting from theta 1 (effective n about 2).

## Recommendation

Make the Dirichlet-multinomial the default composition likelihood of the default preset: theta estimated per fleet and composition type, started at 1, with 0.2.0's normal(0, 2) prior on log theta added to the default priors. Keep the multinomial for the legacy preset, which must reproduce 0.2.0. Add a setup diagnostic that reports each fleet's effective sample size and flags a theta at a bound; the latter means the data are no more dispersed than the multinomial assumes, or are far more dispersed. In these runs the DM's self-weighting is what makes WCPO bigeye fit from the defaults: its multinomial failure comes from input n in the thousands, and DM is the only change tried that fixes it without choosing a cap by hand. It also removes the bound problem of io_yft's double-normal fit and costs nothing where the input n is already realistic (io_yft, Opakapaka). The multinomial plus a setup diagnostic would flag WCPO bigeye but leave the user to choose an `n_cap` or `var_adjust`, the hand-tuning the acceptance excludes. If accepted, the change lands in #246:
* `.opal_config_likelihood()`'s default distribution, under the default preset only;
* the dispersion rows estimated with the prior, in `opal_config()` and in `weights(distribution = )` under the default preset;
* spec sections 5.9 and 5.10.

The effective-n diagnostic belongs to #243's setup messages. WCPO bigeye B's remaining harvest-penalty failure is a model-structure question (bundled selectivity with the defaults' weighting), not one of the defaults.
