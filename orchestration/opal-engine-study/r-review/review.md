# Reviewer R: independent review of the engine study (2026-12-18)

Opal 361e3e9 (and 8ee5dd9 for the posfun fix) installed from a clone into libraries of my own (`/home/user/rlib361`, `rlib8ee`, `rlibfix` = 8ee5dd9 + `patches/0001`, `rlibzc` = 361e3e9 + `dm-zero-cell.patch`). R 4.6.2, RTMB 2.0, TMB 1.9.25, SparseNUTS 1.0.2, posterior 1.8.1. 4 cores, 15 GB, up to four of my jobs at once, so the wall times below are loaded. The raw material was read from git worktrees of the five branches at their tips on 2026-12-18. Every number quoted here is printed by a snippet in `snippets/` (`00-common.R` holds the paths); its console output is in `output/<snippet>.log`. I did not read the excluded documents.

Verdict scale: **correct**, **correct with a qualification**, **wrong** (with the right version), **not checkable**.

## Verdicts that change a conclusion

1. **Claim 2 and 4, terminal depletion: the gap is not "mode against mean"** (wrong). The NUTS posterior of terminal depletion is nearly symmetric (skew 0.19-0.28): its mode, median and mean are within 0.002 of each other (RE model 0.2591 / 0.2600 / 0.2610). The penalised and Laplace depletions (0.247 and 0.244) are plug-ins at the joint mode or the conditional modes of the deviations, which is not any summary of the marginal posterior of depletion. The 3-7% gap is plug-in (joint mode) against marginal. A Laplace-world estimate of the marginal mean needs TMB's epsilon method (`sdreport(bias.correct = TRUE)`) or the draws.
2. **Claim 2, the benchmark: a penalised Methot-Taylor fit estimates the marginal (Laplace) mode, so it should be compared with a Laplace fit at the same sigma_R, which the study did not run at 0.6.** I ran it (`s02b`): Laplace, sigma_R fixed at 0.6, b = 1: B0 2.305e6. The Methot-Taylor penalised fit (2.277e6) is 1.2% below it, the same offset as at sigma_R 0.456 (-1.1% against the Laplace fit). "Within 0.5% of the NUTS mean" at 0.6 is a coincidence of two offsets (Laplace mode +0.7% above the NUTS mean, MT 1.2% below Laplace).
3. **Claim 2, the decomposition "4.0% is sigma_R, the rest the ramp" depends on the order** (correct with a qualification). Sigma first: 4.0% sigma, 5.1% ramp; ramp first: 7.4% ramp, 1.7% sigma (percent of the penalised B0; the ramp's effect scales with sigma_R^2, so the two interact). Neither split is "the" attribution.
4. **Claim 8: the full `sdreport` is not needed** (correct about the Schur complement, wrong about the remedy). The Schur-complement SE of log sigma_R is 30% too large (0.1055 against sdreport 0.0814, NUTS SD 0.0836); every other fixed effect is within 9% (log B0 2%). Replacing only the log sigma_R row and column of the Schur Hessian by a central difference of the Laplace gradient (2 gradient calls, 106 s here) gives 0.0806, and all 53 SEs within 0.89-1.06 of sdreport's. About 2 minutes instead of about 50.
5. **Claim 9: the 22.7% of draws outside opal's bounds do not change the quantities that matter** (the conclusion "not the posterior of the model opal fits, and the discrepancy is not small" is wrong for B0 and depletion). opal's priors on the out-of-box parameters are proper (normal, SD 2), so the unbounded run samples a proper posterior. If the bounds are part of the model, its posterior is the unbounded one conditioned on the box, and the in-box draws are an exact sample of it: B0 and terminal depletion move by 0.00-0.02 posterior SD (fixed and RE runs). The only cost is losing about 25% of the draws.
6. **Claim 10: the earlier run's B0 and depletion means are usable** (qualified). R-hat 1.48 is in one fishery's selectivity; B0 and depletion themselves have R-hat 1.001-1.002 and bulk ESS 2000-3100 (MCSE 0.1-0.2% of the mean), and the better-mixed validation run (a slightly different model, fisheries 14-15 fixed) differs in log B0 by 0.21 posterior SD. The 5.2% divergences are the real reason for caution, not the R-hat.
7. **Claim 12: "~1000 random effects remain workable on the current back end" is not supported.** On the same tape, the Laplace gradient grows as about k^1.5 in the number of random effects k (0.7, 1.7, 5.5, 15.2 s at k = 32, 64, 128, 256; first random-effect Hessian 2.7, 6.0, 13.4, 38.1 s). With the tape also growing with the series, about 1000 deviations means several minutes per gradient and hours to a day per fit, before any sdreport. The dense Hessian is a property of the log R formulation, not of RTMB; "stay on RTMB" and "state-space formulation" are separate decisions, and the measurements here do not test the back end.
8. **Claim 7: the io-yft comparison was not like-for-like on bounds, and (d) can stop early.** The io-yft run's (a) matched bounds by unexpanded names: 2 of 53 fixed effects were bounded, (d) had all 53. It reached the same optimum (objective difference 2e-7, parameters 5e-4), so the iteration counts still stand, but it is not the same problem. On EPO bigeye, (d) stopped 0.56 objective units above (b) with max gradient 0.018 and an objective change of 0.0009 over its last 20 gradients: a premature "relative convergence" in a flat valley. Diagonal scaling is a sound default only with a final gradient check (and a Newton polish or restart when it fails).

## All verdicts

| claim | verdict |
| --- | --- |
| 1 Methot-Taylor (penalised), b = 1 (Laplace, NUTS) | correct with qualifications (MT targets the marginal mode; approximate; needs sigma_R right; init deviations default to b = 0) |
| 2 io-yft numbers | numbers reproduced; benchmark should be Laplace at the same sigma_R (MT is 1.1-1.2% below it at both); split is order-dependent; depletion gap is not mode against mean |
| 3 ramps in RE fits | correct with qualifications (NPO swordfish at the sigma_R bound, unconverged; EPO fixed-sigma pair approximate) |
| 4 Laplace adequacy | correct for B0 and sigma_R (0.13-0.17 posterior SD, SE within 3%); depletion explanation wrong (plug-in) |
| 5 attach failure | correct at theta*; the 3.8 h run's end point was not saved |
| 6 posfun cap | correct (14 stored optima bit-identical here; tape +9% to +49%) |
| 7 fast Laplace driver | numbers correct; io-yft (a) nearly unbounded; (d) stops early on EPO; diagonal scaling needs a final gradient check |
| 8 SE of variance parameters | Schur wrong for log sigma_R (+30%); a 2-gradient correction replaces the 50-min sdreport |
| 9 MCMC | diagnostics correct; out-of-bounds draws move B0 and depletion by <= 0.02 SD |
| 10 earlier MCMC | not converged (correct); its B0 and depletion summaries are usable with a caveat |
| 11 zero cells | correct (exact identity given renormalised predictions); OSA evidence weak; flag defensive, not a present bug |
| 12 scaling | dense Hessian confirmed; Laplace gradient ~k^1.5; ~1000 deviations not shown workable; back end not tested |
| 13 WCPO | not checkable (no diagnostic script on any branch) |

## Claim 1. Methot-Taylor for penalised fits; b = 1 when integrated or sampled

**Correct with qualifications.**

*Where `bias_adj_y` enters (opal 361e3e9).* Only in the recruitment expression: `get_recruitment()` (`R/recruitment.R:32`), `rec = BH(S) * exp(rdev - bias_adj * 0.5 * sigma_r^2)`, for the fished and the unfished (`number0_ysa`) trajectories (`R/dynamics.R:314-315`). The prior on the deviations is `dnorm(rdev, 0, sigma_r)` (`get_recruitment_prior()`, `R/model.R:279`), centred at 0 whatever b is. So with b = 1 the Beverton-Holt curve is the **mean** recruitment: E[exp(r - sigma^2/2)] = 1 for r ~ N(0, sigma^2). The same term is used in all three modes; only its value should differ.

*Toy model with a known answer* (`s01-bias-adjustment-theory.R`, `output/s01.log`). 50 years, sigma 0.6, a log-scale recruitment index for the first 25 years and a natural-scale aggregate (sum of recruits, CV 5%) that also depends on the 25 uninformed years; 300 replicates; bias of log R0:

```
pen_b1      bias of log R0 +0.0672 (MC se 0.0055); RMSE 0.1169
pen_mt      bias of log R0 -0.0147 (MC se 0.0055); RMSE 0.0965
laplace_b1  bias of log R0 -0.0144 (MC se 0.0055); RMSE 0.0964
mean Methot-Taylor b: informed years 0.876, uninformed years 0.011 (theory: tau^2/(...) -> 0.900 and 0)
```

A penalised fit with b = 1 is biased (+6.7%) because the uninformed deviations sit at 0 and their recruits are predicted at exp(-sigma^2/2) of the mean, which R0 compensates. Methot-Taylor b_y = 1 - SE_y^2 / sigma^2 removes it and **reproduces the Laplace estimate (to 0.0003), not the posterior mean**: it is a correction towards the marginal (Laplace) mode. In the linear-Gaussian case it is exact: r-hat = sigma^2/(sigma^2+tau^2) y, so Var(r-hat)/sigma^2 = 1 - SE^2/sigma^2 = b, and E[exp(r-hat - b sigma^2/2)] = 1.

Qualifications:

* It is an approximation tied to how the data see recruitment. With only a log-scale recruitment index (`s01`, variant), the model is linear-Gaussian in (log R0, r), the joint mode equals the marginal MLE, and the ramp introduces a bias instead (pen b = 1 +0.0091, pen MT -0.0154, Laplace +0.0091; MC se 0.0087). In age-structured models the data mostly see recruitment through natural-scale sums (catch, biomass, compositions), which is the case Methot and Taylor derived it for.
* It needs sigma_R to be right: b depends on SE^2/sigma_R^2, and a penalised fit does not estimate sigma_R. Methot and Taylor pair the ramp with tuning sigma_R (sigma_R^2 ≈ var(r-hat) + mean SE^2). io-yft shows why: 0.6 against the Laplace 0.456.
* "b = 1 is correct" when integrating or sampling holds for the mean parameterisation that opal's equilibrium quantities (B0, MSY from the deterministic curve) assume. b = 0 would define a different, median-recruitment model, not a wrong estimator.
* Under Laplace, b = 1 is right for the fixed effects; the reported time series (recruitment, depletion) are still evaluated at the shrunk conditional modes and carry the same kind of plug-in bias as a penalised fit (see claim 4).
* Not covered: `init_bias_adj_a` defaults to **0** in `get_initial_numbers()` (`R/dynamics.R:145`) when absent, while `bias_adj_y` defaults to 1 (`R/model.R:113`) and the config writes 1 for both. A model with initial deviations random and no `init_bias_adj_a` in the data would mix the two parameterisations.

## Claim 2. io-yft: b = 1; penalised Methot-Taylor against Laplace and NUTS

**Numbers correct; benchmark and interpretation need changing** (see the list at the top).

`s02a-io-yft-methot-taylor.R` re-implements the procedure (penalised fit, SE from the joint inverse Hessian, b clipped to [0, 1], one refit; `output/s02a.log`):

```
sigma_R 0.600: b=1 obj 12396.8710 B0 2.4598e+06 depl 0.2286 | MT (mean b 0.527, 4 at 0) obj 12399.7822 B0 2.2767e+06 depl 0.2473 | max|b2-b| 0.0219
sigma_R 0.456: b=1 obj 12354.5199 B0 2.3615e+06 depl 0.2390 | MT (mean b 0.438, 4 at 0) obj 12356.0713 B0 2.2359e+06 depl 0.2528 | max|b2-b| 0.0101
MT 0.6 vs NUTS fixed mean: -0.56%   MT 0.456 vs Laplace: -1.09%
gap pen(0.6,b=1) -> Laplace: 8.10% of pen; sigma first: sigma 3.99%, ramp 5.11%; ramp first: ramp 7.44%, sigma 1.66%; residual MT(0.456) vs Laplace -1.09%
```

`s02b-laplace-sigma06.R` (the benchmark the study lacked; `output/s02b.log`):

```
Laplace sigma_R fixed 0.6, b = 1: objective 12434.947405  conv 'relative convergence (4)'  iter 14  gr calls 15  max|gr| 0.0121  765 s
B0 2.3053e+06  terminal static depletion 0.2384
```

* io-yft used b = 1 throughout: confirmed (worker A's inventory, `01-inventory.rds`: min = mean = max = 1).
* B0 2.460e6 -> 2.277e6 at 0.6 and 2.236e6 at 0.456: reproduced (2.2767e6, 2.2359e6). "Within 0.5% of the NUTS mean": -0.56%. "Within 1.1% of the Laplace fit": -1.09%.
* The 8.8% gap is 8.8% of the Laplace B0 (8.1% of the penalised B0). Its split is order-dependent (above).
* MT penalised against Laplace at the same sigma_R: -1.2% (0.6) and -1.1% (0.456) in B0; +3.7% in terminal depletion at both. So MT gets the penalised B0 to about 1% of the marginal mode, consistently, and leaves the depletion plug-in about 4% from the Laplace one in the opposite direction to its gap from NUTS.
* "The remaining 3-4% gap in terminal depletion is mode against mean": wrong, see claim 4 (`s04`).

## Claim 3. SS3 ramps carried into random-effect fits

**Correct with qualifications.**

`s03-ramp-models-laplace.R` (independent driver: plain `nlminb` with opal's bounds, no scaling; `output/s03.log`) and worker A's table (`08-task2-table.rds`):

```
opaka    sigma_R fixed     ramp (mean b 0.767): B0 4378.71 sigma 0.5200 | b = 1: B0 4494.09 | B0 change +2.64%
opaka    sigma_R estimated ramp (mean b 0.767): B0 4201.86 sigma 0.3038 | b = 1: B0 4241.84 sigma 0.3039 | B0 change +0.95%
npo-swo  sigma_R fixed     ramp (mean b 0.773): B0 79446.4 sigma 0.4200 | b = 1: B0 80947.9 | B0 change +1.89%
npo-swo  sigma_R estimated ramp (mean b 0.773): B0 78213.6 sigma 0.1000 maxgr 5.2e+00 | b = 1: B0 78540.6 sigma 0.1000 maxgr 5.2e+00 | B0 change +0.42%
```

* Mean b of the four ramped models 0.489-0.773 (inventory): correct.
* Sigma_R held at the model's value, +2.6% (opaka) and +1.9% (NPO swordfish) reproduced to the digit; C2 +7.8% and EPO +9.2% taken from worker A (not rerun: 4-60 min per fit). EPO's ramp fit stopped at its 60-min cap with max gradient 3.0, so +9.2% is approximate.
* Sigma_R estimated: "goes to 0.25-0.33" omits NPO swordfish, which goes to the lower bound 0.1. That pair is a boundary solution and is not converged with either driver (worker A max gradient 0.11 and -0.16%; mine 5.2 and +0.42%), so treat "-0.2%" as "about 0". Opaka +0.95% reproduced.
* Why it shrinks: the term is b sigma^2/2, so the effect of (1 - b) scales with sigma^2; at 0.25-0.33 it is a quarter of that at 0.6. The ramp does not move the sigma_R estimate (opaka 0.3038 against 0.3039).

## Claim 4. Laplace against penalised; is the Laplace approximation adequate?

**Correct for B0 and sigma_R; the depletion part is wrong** (top list, item 1).

The joint NUTS of the RE model samples the exact posterior whose theta-marginal the Laplace fit approximates (same priors, same flat prior on log sigma_R), so its marginal mode and SD are the right reference (`s04-laplace-vs-nuts.R`, `output/s04.log`):

```
log_B0      Laplace 14.6311 (SE 0.0474) | NUTS mean 14.6247 median 14.6245 KDE mode 14.6249 sd 0.0480 skew 0.01 | (Laplace - mode)/sd +0.13
log_sigma_r Laplace -0.7853 (SE 0.0814) | NUTS mean -0.7613 median -0.7632 KDE mode -0.7711 sd 0.0836 skew 0.03 | (Laplace - mode)/sd -0.17
NUTS random depl_term mean 0.26095 median 0.25998 KDE mode 0.25911 sd 0.0257 skew 0.19
NUTS fixed  depl_term mean 0.25553 median 0.25483 KDE mode 0.25671 sd 0.0275 skew 0.28
Laplace point: B0 2.2605e+06, terminal depletion 0.2437 (plug-in at the conditional modes)
```

* Location within 0.13-0.17 posterior SD, scale within 3%: the Laplace approximation is adequate for these fixed effects despite 256 deviations. The remaining B0 difference is mode against mean (Laplace +0.5% above the NUTS mean).
* The difference between the penalised fit and the Laplace fit is mainly sigma_R and bias adjustment: MT penalised at 0.456 is within 1.1% of Laplace (claim 2).
* Terminal depletion: the Laplace plug-in 0.2437 is 0.6-0.7 posterior SD below the posterior's mode, median and mean, which agree with each other. This is not a Laplace failure and not mode against mean; it is the plug-in of a nonlinear function of 256 shrunk deviations.
* Not done: `checkConsistency()` or a simulation test; the comparison above is the only check, for one data set.

## Claim 5. The 3.8 h failure was in the attach, not the optimiser

**Correct with a qualification.**

`s05-attach-at-optimum.R` (`output/s05.log`), at the stored Laplace optimum theta* (`02b-re-warm.rds`):

```
full joint objective at theta*, rdev = 0: NaN
theta*, rdev = 0 (dynamics only): joint objective 330725.9; max hrate_ysa 6.660; negative numbers 701; min spawning biomass -4.745e+06; lp_penalty 6.012e+04
theta*, penalised rdev (dynamics only): joint objective 351.3630; full 12376.7207; max hrate_ysa 0.257; negatives 0
Laplace objective at theta*, inner start zero: NaN (75 s incl. build)
Laplace objective at theta*, inner start penalised: 12429.2644727 (189 s incl. build)
```

* Mechanism confirmed: `opal_attach_fit()` builds a runtime with `.opal_refit_runtime()` whose inner start is the configured deviations (0) (`R/opal-lifecycle.R:127-131, 172-176`), and `opal_fit()` raises the stored error at `R/opal-fit.R:669-675`. At theta* with deviations 0 the harvest rate reaches 6.66 and 701 numbers are negative; the Laplace objective is NaN; from the penalised deviations it is 12429.26447.
* Qualification: the 3.8 h run's `opt$par` was not saved (`02-fit-random-error.rds` holds only the message), so it is not shown that the run had reached theta*. opal's default control is `iter.max = eval.max = 10000` with two passes (`R/opal-lifecycle.R:202`), so `nlminb` stopped on its own convergence test, and the validation run's cold path was still 20 SE from theta* after 60 min. "Not the optimiser" is shown for theta*; for the actual 3.8 h end point it is likely, not demonstrated. The underlying cause is claim 6's discarded cap; worker B shows that with the cap the cold start reaches 12429.26447 too (slowly).

## Claim 6. posfun's capped value discarded; the per-age cap

**Correct.**

Code: `do_dynamics()` and `get_harvest_rate()` compute `tmp <- posfun(x = 1 - sum_F, eps = 0.001)` and use only `tmp$penalty` (`R/dynamics.R:281-282`, `:397-399` at 361e3e9); `hrate_ysa`, the catch and the survivors use the uncapped rates. `s06-posfun-cap.R` evaluates stored optima under 8ee5dd9 and 8ee5dd9 + `0001`; `s06b-compare.R` compares them (`output/s06b.log`):

```
   model                           obj_8ee     diff identical_digits max_hrate  lp_penalty tape_8ee tape_fix tape_change
1  opaka quickstart fit             1832.41213 0    TRUE             9.746e-02  0.00e+00     74009   110311  +49.1%
2  opal_baseline (WCPO bet, start)  4087.16408 0    TRUE             4.186e-01  2.11e-39   3536562  3855874  +9.0%
3  io_yft_data C2 (start)          14920.56936 0    TRUE             1.282e-01  0.00e+00    911044  1165369  +27.9%
4-11 epo-bet O1, O2; npo-swo O1, O2, O2b, O1-noLF, O1-noS6, D            0    TRUE    0.18-0.37
12 npo-bsh O1                       1716.99309 0    TRUE             1.901e-05  0.00e+00
13 npo-bsh O2                       1444.59628 0    TRUE             1.196e-01  7.46e-03
14 io-yft run fit 1 (penalised)    12396.87099 0    TRUE             2.744e-01  0.00e+00
R/dynamics.R:281: tmp <- posfun(x = 1 - sum_F, eps = 0.001)
R/dynamics.R:282: lp_penalty <- lp_penalty + tmp$penalty
R/dynamics.R:397: tmp <- posfun(x = 1 - sum_F, eps = 0.001)
R/dynamics.R:399: return(list(h_rate_fa = h_rate_fa, h_rate_a = h_rate_a, penalty = tmp$penalty))
```

(objective printed with 17 significant digits in `output/s06-*.csv`; "identical_digits" compares those strings.)

* My subset (14 stored optima including the two nearest the limit, WCPO bigeye's start with sum F 0.958 and NPO blue shark O2 with sum F 1.001) reproduces "exactly 0 difference"; I did not rerun all 25 (worker B's `05-effect-comparison.csv` lists them).
* Tape cost: RTMB operation-stack size +49.1% (opaka), +27.9% (io_yft_data C2), +9.0% (WCPO bigeye start; worker B +9.6%, a slightly different count). Worker B's +10-49% is consistent.
* Statistical note: a penalty plus a cap is the usual ADMB/SS3 device; the per-age cap is the right choice because opal's selectivities are not normalised (NPO blue shark O2: sum F 1.001 with maximum per-age rate 0.12). The cap changes the model only where catch exceeds the stock, which no fitted model does.

## Claim 7. The fast Laplace driver

**Numbers correct; fairness and the default need qualifications** (top list, item 8).

`s07-laplace-driver.R` (`output/s07.log`):

```
io-yft a (run)   iter  133 gr  134  4764 s  objective 12429.264473
io-yft d         iter   13 gr   14   493 s  objective 12429.264473  load 2
opaka a          iter   60   29 s  1863.909788 | opaka d iter 14  6 s  1863.909788
npo-swo a        iter  153   58 s  2455.988651 | npo-swo d iter 154 49 s  2455.859584
epo-bet a        finished FALSE (cap) gr 131 5411 s 6172.676406 | epo-bet b iter 68 6172.649770 | epo-bet d iter 70 3128 s 6173.209338
EPO (d) - (b) objective 0.5596; (d) final max|gr| 0.0178; objective change over its last 20 gradient calls: 0.0009
io-yft run (a): 2 of 53 fixed parameters had a finite bound (matched by unexpanded names); (d): 53 of 53
io-yft (a) vs (d): max |par diff| 5.49e-04, objective diff -2.34e-07
```

* Start: both from the penalised fixed effects with the penalised deviations as inner start; same `nlminb` tolerances; same inner solver. Fair.
* Load: (a) on io-yft ran during the measurement run with up to four jobs, (d) at load 2. Iteration counts are load-free and are the comparison to use (133 against 13).
* Bounds: not the same problem on io-yft (above). On NPO swordfish (d) ends lower than (a) (2455.860 against 2455.989): no gain in iterations but a better end point.
* Diagonal `scale = 1/SE` from the penalised inverse Hessian is a sound conditioning default for `nlminb` when the penalised Hessian is positive definite and the Laplace curvature is close to it; where it is not (EPO, flat directions, sigma_R whose penalised SE does not exist), the scaled relative-convergence test can stop early. A default needs a final max-gradient test against the unscaled problem and a fallback.
* Hessian compression (12.8 GB to 1.4 GB, same objective) is from the io-yft run's `05d` identity check (40 deviations, objective difference 0, Hessian difference 0) and memory logs; my `s12` builds with compression reach 1.33 GB at 256 deviations, consistent. The uncompressed 12.8 GB is a lower bound from killed runs; not rerun.

## Claim 8. SEs of variance parameters

**Correct that the Schur complement is wrong for log sigma_R; wrong that sdreport is needed** (top list, item 4).

`s08-schur-vs-sdreport.R`, `s08b-hybrid-hessian.R` (`output/s08.log`, `s08b.log`):

```
ratio Schur/sdreport SE over 53 fixed effects: median 0.997, range 0.914-1.296
 log_sigma_r  0.10550     0.08137 0.08362 1.296      (Schur, sdreport, NUTS SD, ratio)
log_B0: Schur 0.0464 sdreport 0.0474 NUTS 0.0480
2 Laplace gradient calls 106 s; d2/dlogsigma2: Schur 114.03, Laplace (FD) 176.12, sdreport-implied 176.12
SE log_sigma_r: Schur 0.1055 | hybrid 0.0806 | sdreport 0.0814
hybrid/sdreport SE ratio over all fixed effects: median 0.995 range 0.893-1.058
```

The Schur complement omits the second derivative of 1/2 log det H_uu, which for a variance parameter is of the same order as the data term (here 114 against 176). "About 50 min" for sdreport is plausible (central differences: 2 x 53 gradient calls of about 29 s), but it is an estimate, not a measurement. For derived quantities (depletion SE) the delta method still needs the joint Hessian, which costs 7 s.

## Claim 9. MCMC with a dense metric and bounds

**Sampler facts correct; diagnostics computed correctly; the bounds conclusion is wrong for the quantities that matter** (top list, item 5).

* SparseNUTS 1.0.2 refusing bounds with a dense metric: quoted from the validation log; not rerun.
* Diagnostics (`s09-mcmc-diagnostics.R`, `output/s09.log`) recomputed with `posterior` from the stored draws of the io-yft run: identical to SparseNUTS's monitor (rank-normalised split R-hat, bulk and tail ESS, post-warm-up only; difference 0), divergences counted after warm-up:

```
[fixed] divergences post-warm-up 23,31,103 (total 157 = 5.23%), in warm-up 15,24,24
  posterior (post-warm-up): max rhat 1.476, min bulk ESS 6.0, min tail ESS 16.1, n rhat > 1.01: 5
[random] divergences post-warm-up 24,17,30,9 (total 80 = 2.00%)
  posterior (post-warm-up): max rhat 1.092, min bulk ESS 31.5, min tail ESS 50.7, n rhat > 1.01: 5
```

  The validation run's own draws (`t3`: 1.042, 113, 0.95%; 22.7% outside) were not saved, so those numbers are taken from its log; its script uses the same post-warm-up computation (`05-task3-mcmc.R`, `08-task3-analyse.R`). One error in the saved summary: `t3-mcmc-dense.rds` has `frac_outside_bounds = 1` because the first computation included warm-up and recycled the bounds against `lp__`; `08-task3-analyse.R` recomputed it correctly (22.7%).
* Bounds (`s09b-bounds-conditioning.R`, `output/s09b.log`), on the io-yft run's draws (24.5% and 24.8% outside):

```
priors: log_B0 ~ normal(sd 1); log_cpue_q ~ normal(sd 1.5); log_lf_tau ~ normal(sd 2); par_sel ~ normal(sd 2); log_L1 ...
[fixed] in-box draws 2264 of 3000 (75.5%)
  B0 shift -0.04% (-0.01 posterior SD); depletion shift 0.07% (0.01 SD)
[random] in-box draws 3007 of 4000 (75.2%)
  B0 shift -0.11% (-0.02 posterior SD); depletion shift 0.04% (0.00 SD)
  max |cor| of an out-of-box parameter with B0, depletion: 0.072 0.046
```

* "Fixing five more widths gave R-hat 1.090 and ESS 35 (one seed)": as logged; one seed, so it does not show that fixing made mixing worse.
* "8 h for the stan metric": an extrapolation from 100 warm-up iterations in 33 min; plausible, not measured.
* Statistical position. "No bounds in MCMC, proper priors on every sampled parameter" is right, and opal already has proper priors on everything the io-yft run samples except log sigma_R (flat on the log scale in the RE model; the posterior is proper with 256 deviations, but a proper prior should be stated). The bounds are then an optimiser device, not part of the model, and draws beyond them are legitimate. If a bound is meant as a constraint (e.g. a DM dispersion floor), put it in the model as a transformation with its Jacobian, which works with a dense metric. Rejection of out-of-box draws is an exact fallback at 25% loss. The draws beyond the box sit on weakly informed selectivity widths and the DM dispersion of fleets with little data: a model-specification signal (those fleets' composition data and the data weighting) rather than a sampler problem.

## Claim 10. The earlier MCMC

**Correct that it was not converged; too strong that its means should not be used** (top list, item 6). `s10-earlier-mcmc.R` (`output/s10.log`):

```
[fixed] B0        rhat 1.0008 ess_bulk 2100 ess_tail 1685 | chain means 2281000 2291000 2297000 | MCSE of mean 2.91e+03 (0.13% of mean)
[fixed] depletion rhat 1.0023 ess_bulk 2032 ess_tail 2274 | chain means 0.2566 0.2564 0.2536 | MCSE of mean 0.000613 (0.24% of mean)
log_B0, earlier run:   mean 14.64216 sd 0.05835 rhat 1.00081
log_B0, validation t3: mean 14.65421 sd 0.05718 rhat 1.00242
difference in log_B0 means: 0.0121 = 0.21 posterior SD (about 1.2% in B0)
```

Say instead: the run did not converge in the selectivity of fisheries 14-15 and had 5.2% divergences, so it should not be the reference; its B0 and depletion summaries agree with a better-mixed run of a nearly identical model to about 0.2 posterior SD.

## Claim 11. Zero-count cells

**Correct with qualifications.**

Algebra. DM: log p(x) = log n! - sum_k log x_k! + log Gamma(A) - log Gamma(n + A) + sum_k [log Gamma(x_k + A p_k) - log Gamma(A p_k)], A = sum_k A p_k. A cell with x_k = 0 contributes log 0! = 0 and log Gamma(A p_k) - log Gamma(A p_k) = 0: an identity, not an approximation. Its only link to the empty cells is A, which the patch takes as exp(log_tau) because opal renormalises the predictions (`pred / sum(pred)`, `R/likelihoods.R:204`), so A = exp(log_tau) up to rounding. Multinomial: the term x_k log p_k = 0, and p is normalised over all cells before the skip. `s11-zero-cells.R` (`output/s11.log`):

```
2000 random rows: max |skip - full| DM 2.56e-13, multinomial 2.27e-13
pred summing to 1.01: patch-style (A = tau) -7.109227 vs full (A = tau * sum p) -7.191664
io-yft DM: objective at optimum 12396.8709921854 vs 12396.8709921854 (rel 2.2e-15); perturbed rel 3.1e-15; gradient max rel 3.1e-12; tape 973082 -> 725065 (-25.5%); gradient 12 -> 7 ms
```

The second line is the qualification: the identity needs predictions summing to one. If a later change stops renormalising (e.g. a fishery-specific `addtocomp` without renormalisation), the patch must use A = sum(alpha) over all cells.

* Tape -7% to -25%, gradient to -39%: reproduced on io-yft (DM) only, -25.5% in RTMB's operation-stack size (the validation's -24.3% counts printed tape lines) and 12 -> 7 ms per gradient (noisy, loaded machine); the other models are taken from the validation table, not rerun.
* OSA and simulation unchanged: shown, but weakly. For the fixed-effect fits compared (worker Z), `opal_osa()` uses a closed-form PIT from the report and never evaluates the likelihood, so identical residuals there test nothing; the tape-based OSA was exercised only on 2 rows (78 cells) through `oneStepPredict`, and no random-effect fit end to end. Simulation was compared with `identical()` and holds.
* "The class guard does not cover the initial OSA build": factually right (`opal_osa()` builds with `opal_rtmb(x, fresh = TRUE)` at `R/opal-residuals.R:256` and `:324`, which take the shortcut), but at 361e3e9 this is harmless: those builds only supply the report and the parameters, and the re-tapes inside `oneStepPredict` carry the `osa` class. A build-purpose flag is a sound defensive design (the shortcut also detaches those rows from `OBS()`, which any future RTMB machinery that relies on `OBS()` would need), not a fix of a present bug.

## Claim 12. Cost model and back end

**Reasoning partly sound; "stay on RTMB" not supported or refuted by these measurements; the ~1000 extrapolation is optimistic** (top list, item 7).

`s12-laplace-scaling.R` (last k deviations random, the rest held, same tape, `output/s12.log`), and `s05` for density at the optimum:

```
k   32: build  16.7 s, first spHess    2.7 s, gr    0.7 s, Hessian density 94.1%, peak memory 0.99 GB
k   64: build  15.9 s, first spHess    6.0 s, gr    1.7 s, Hessian density 97.0%, peak memory 1.04 GB
k  128: build  17.9 s, first spHess   13.4 s, gr    5.5 s, Hessian density 98.5%, peak memory 1.18 GB
k  256: build  19.5 s, first spHess   38.1 s, gr   15.2 s, Hessian density 99.2%, peak memory 1.33 GB
random-effect Hessian at theta*, u-hat: n 256, non-zeros in lower triangle 32641 of 32896 (99.2%)
share of |correlation-scaled| entries above 1e-3: 85.2%, above 1e-2: 69.2%
```

* "Inner Hessian about one tape sweep per random effect": the first Hessian grows at about k^1.2-1.5, the Laplace gradient at about k^1.5 (32 -> 256: x22 for x8). Not linear; the gradient also differentiates log det H_uu, whose cost grows with the number of Hessian entries.
* Density: confirmed at the optimum, not just at the start (99.2%), and most entries are not negligible (69% of the correlation-scaled entries above 1e-2), so dropping small entries would not make it sparse.
* "NUTS cost grows as d^(1/4)": an asymptotic result for well-conditioned targets (Beskos et al. 2013), not measured here; in the runs here the step count was driven by adapt_delta (62 -> 126 leapfrog steps from 0.8 to 0.9), not by d.
* Extrapolation to 1000 deviations: with k^1.5 at a fixed tape and a tape that grows with the series, roughly 2-8 min per Laplace gradient and many hours per fit, before sdreport. "Workable" for a cached fit, not for routine use.
* What would test "stay on RTMB": (i) the same model in compiled TMB C++ with the same formulation (if its gradient is several times faster, the R-side tape is the limit); (ii) a state-space (log N or log F random walk) version in RTMB (if its Laplace cost then scales linearly with the series, the formulation, not the back end, was the limit); (iii) the k-scaling above at 512 deviations (a longer series), which the extrapolation rests on. The measurements here (20 ms gradient, 16-20 s taping, 57% of it in `[<-.advector`) show RTMB evaluates fast and tapes slowly; they say nothing about another back end.

## Claim 13. WCPO bigeye

**Not checkable as stated**: there is no `10-wcpo-diagnostic.R` on any sandbox branch (searched all remote branches), and the validation folder has only `logs/wcpo-c-paused.txt` (timestamps). The validation `results.md` itself says the WCPO failures were "budget and driver failures of this run, not evidence", attributing nothing. My own short diagnostic (`s13-wcpo-diagnostic.R`, `output/s13.log`):

it did not finish: killed after about 25 minutes (22 CPU-minutes, 1.6 GB) with nothing printed after the penalised `opal_fit()` (my output was not flushed, so I cannot say which step it was in; the snippet now flushes). From the validation's own measurements: the penalised gradient is 46 ms against 19 ms on io-yft (tape 3.7 million operations against 1.0 million), and 268 deviations against 256, so by the k^1.5 scaling of claim 12 a Laplace gradient should cost about 2.5-3 times io-yft's, i.e. 40-90 s, not the observed 4-10 minutes; WCPO's start has sum F 0.958 (`s06`: posfun penalty 2e-39, the cap nearly binding), and the inner solve ran 43 iterations by the third gradient call (validation log). That points at the start and conditioning of the inner problem rather than tape size alone, but this is an inference from logs, not a measurement.

## What the claims miss

1. **A Laplace fit at sigma_R 0.6** (the like-for-like benchmark for a penalised fit at 0.6): now `s02b`, B0 2.305e6.
2. **Point estimates of time series under Laplace are plug-ins.** Depletion, recruitment and B/B_MSY at the conditional modes are not posterior summaries; the epsilon method (`sdreport(bias.correct = TRUE)`) or the draws give the marginal mean. This, not "mode against mean", explains the depletion gaps.
3. **`init_bias_adj_a` defaults to 0 in the engine** (`R/dynamics.R:145`) and 1 in the config; harmonise before initial deviations are made random.
4. **Log sigma_R has no prior** in the RE model sampled by NUTS (flat on the log scale).
5. **A cheap Laplace Hessian** (Schur complement with finite-difference rows for the variance parameters, 2 gradient calls per variance parameter) instead of a 50-min sdreport.
6. **The io-yft warm Laplace fit (`02b-re-warm.R`) ran almost unbounded** (bounds matched by unexpanded names): harmless at this optimum, but the same pattern in a driver would silently drop bounds.
7. **The Laplace check is one data set.** A reduced simulation test (40 random deviations, as the io-yft run suggested) is still the missing piece for claim 4.
8. **What the 3.8 h run's `opt$par` was**: not stored; worth keeping `opt` in the error object of `opal_fit()`.

## Files

`snippets/00-common.R` (paths, libraries, io-yft model rebuild), `s01` ... `s13` as cited, `output/*.log` (console output), `output/s02a-io-yft-mt.rds`, `output/s02b-laplace-sigma06.rds`, `output/s06-*.csv`. The worktrees and libraries are not committed; `00-common.R` lists the branch for each path.
