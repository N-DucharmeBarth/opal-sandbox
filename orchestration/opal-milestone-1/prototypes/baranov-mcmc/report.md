# Baranov catch under MCMC: report

Prototype 3 of opal milestone 1 (`brief.md`, with the orchestrator's
section 5). Sandbox research only.

## Set-up

* **Engine:** `engine.R` and `common.R` are copied unchanged from
  `claude/opal-milestone-1-timing-prototype` at `f66a1132e52357c1160d6729a237623b2caf58f9`.
* **Model:** shark-like, with two sexes and one area. 31 ages, 50 annual
  steps, 6 fleets and M ≈ 0.1. Data are simulated once and cached in
  `cache/shark-data.rds`.
* **Estimated parameters (69):** log R0, 50 recruitment deviations
  (N(0, 0.6) penalty), selectivity a50 and log slope per fleet, and log q per
  fleet.
* **Catch methods:**
  * Baranov: k coupled Newton steps in log F, started from Pope's
    mid-step value (k = 2, 3, 6, 25).
  * Pope: 1 or 4 pulses per step, with the engine's smooth harvest-rate
    cap. `pope_1_nocap` removes the cap: H = C/VB and N(1 − H).
  * Estimated F (section 5 A): 300 log F parameters (fleet × step) plus
    log Fbar per fleet and log σF. Catch has a lognormal likelihood with
    CV 0.05 (`estf05`) or 0.01 (`estf01`). The hierarchical prior is
    N(log Fbar, σF), with σF ~ logN(log 0.5, 0.5). Centred (`_c`) or
    non-centred (`_nc`, log F = log Fbar + σF z). 376 parameters.
* **NUTS:** `SparseNUTS::sample_snuts()` with seed 20261210 and 4 chains
  of 500 warm-up + 500 draws. The metric is SNUTS's dense metric, from the
  Hessian at the mode.
  * Section 5 B uses Stan's diagonal adaptation (`metric = "stan"`). There
    parameter scale matters, and it needs no Hessian.
  * **Stan-metric runs:** cut to 4 × (150 + 150) for all four variants
    alike. A 4 × (500 + 500) run had not finished one chain after 3.7 h.
* **Timing:** the NUTS runs shared 4 cores with up to 12 processes, and a
  container restarts killed runs, which were rerun. Time per ESS is
  therefore gradient calls × a quiet single-process benchmark of ms per
  gradient (`bench-gradient.csv`), divided by ESS.
* **Ms per gradient (quiet benchmark):**

  | Method | ms per gradient |
  |---|---|
  | Baranov k = 2 | 7.6 |
  | Baranov k = 3 | 9.5 |
  | Baranov k = 6 | 17.8 |
  | Baranov k = 25 | 80 |
  | Pope 1 pulse | 5.0 |
  | Pope 4 pulses | 11.3 |
  | Pope 1 pulse, no cap | 3.7 |
  | Estimated F | 4.2 |

* **Files:**
  * Scripts: `test1-…R` to `test4-…R`, `check-estf-shift.R`,
    `bench-gradient.R`, `make-results.R`.
  * Results: per-test CSVs, `cache/nuts-*.{csv,rds}`, which hold the
    per-draw diagnostics, and `results.csv`, the long form of all of them.

## 1. Newton stress (`test1.csv`)

Stressed catches come from the true F path multiplied by m. They are
feasible by construction. Each catch method is evaluated at the true
parameters.

The table gives the maximum relative catch residual. The gradient's
relative difference from k = 25 is in brackets.

| Case (max total F at age; terminal depletion) | k = 2 | k = 3 | k = 6 | Pope 1 pulse | Pope 4 pulses |
|---|---|---|---|---|---|
| F ×1 (0.07; 0.45) | 3e-12 (2e-11) | 1e-15 (3e-15) | 1e-15 | 1.7e-5 | 7.6e-8 |
| F ×3 (0.20; 0.16) | 4e-9 (6e-9) | 9e-16 (4e-16) | 8e-16 | 7.8e-4 | 4.7e-6 |
| F ×6 (0.41; 0.049) | 2.2e-7 (9e-7) | 4e-15 (1e-14) | 7e-16 | 8.9e-3 | 7.3e-5 |
| F ×15 (1.0; 0.0024) | 2.0e-5 (7e-4) | 7e-11 (7e-10) | 7e-16 | 1.0 (depletion 2e-14) | 1.0 |
| F ×30 (2.0; 2e-5) | 9e-5 (0.54) | 2.6e-8 (2.4e-6) | 8e-16 (3e-10) | 1.0 | non-finite |
| F ×50 (3.4; 8e-8) | 1.2e-4 (1.0) | 6.6e-7 (9.2e-3) | 2e-15 (1.3e-7) | 1.0 | non-finite |
| catch ×2 (infeasible) | NaN | NaN | NaN | 0.91 | 1.0 |

* **Baranov k = 3** is exact to rounding up to a total F at age of about 1.
  It drifts only at F ≥ 2, with a residual below 1e-6 and a gradient error
  of 1% at F = 3.4.
* **Baranov k = 2** is usable to F ≈ 0.4. Its gradient is wrong at F ≥ 2.
* **Infeasible catch** gives NaN for every k, k = 25 included. That is not
  a truncation problem.
* **Pope 1 pulse** carries a catch error of about 1e-5 at F × 1 and 1% at
  F × 6.
  * At F × 6 it understates depletion: 0.040 against 0.049.
  * From F × 15 on, the smooth cap saturates and the catch is missed
    entirely.
* **Pope without the cap** takes the catch exactly by construction, but
  from F × 15 on N(1 − H) goes negative in some cells. Depletion is then
  wrong (0.037 against 0.0024), and with infeasible catch it is negative.
* **Estimated F** has no solve, so its catch fit is exact at the true F.

## 2. Residual map (`test2.csv`, `test2b.csv`; 500 points per set)

The points are drawn around the Baranov k = 3 mode (nll 68799.04, maximum
gradient 4e-12):

* `mvn_x1` and `mvn_x3`: multivariate normal from the inverse Hessian,
  scaled ×1 and ×3;
* `uniform`: uniform within wide prior-like bounds.

| Set | Method | Residual >1e-6 | Residual >1e-3 | Non-finite | Median residual |
|---|---|---|---|---|---|
| mvn ×1 and ×3 | Baranov k = 2, 3, 6, 25 | 0 | 0 | 0 | ≤ 3e-12 (k = 3: 1e-15) |
| mvn ×1 / ×3 | Pope 1 pulse | 100% / 54% | 0 | 0 | 1.5e-5 / 1.1e-6 |
| mvn ×1 and ×3 | Pope 1 pulse, no cap | 0 | 0 | 0 | 0 |
| uniform | Baranov k = 2 / 3 / 6 / 25 | 26.8 / 22.8 / 21.6 / 21.6% | 22.8 / 22.4 / 21.6 / 21.6% | 21.6% (all k) | 1e-15 |
| uniform | Pope 1 pulse | 53.8% | 30.8% | 0 | 1.9e-6 |
| uniform | Pope 1 pulse, no cap | 0 | 0 | 24% | 0 |
| uniform | Baranov k = 3 with smooth cap (test 4) | 28.2% | 27.2% | **0** | 2e-15 |

* **Baranov's only failure is infeasible catch.** It hits 21.6% of the
  uniform points whatever k is. Truncating at k = 3 adds 0.8% of points
  with a residual above 1e-3.
* **Pope stays finite**, but at those points it misses the catch silently:
  at 31% of points the residual is above 1e-3, and at 23% depletion is
  below 0.1.
* **Estimated F** (`test2b.csv`, around its own mode) is never
  non-finite. Its catch-fit residual is a likelihood term, not an error:
  the median of the per-point maximum over 300 catches is 0.21, 1.6 and
  529 for ×1, ×3 and uniform.

## 3. NUTS (`cache/nuts-*.csv`)

Dense metric, 4 × (500 + 500). ESS is bulk ESS. s/ESS uses the quiet ms
per gradient.

| Method | Divergences (sampling / warm-up) | Treedepth hits | Mean leapfrog | Max R-hat (all) | Min ESS (all) | R-hat / ESS SSB_T | ESS depletion / log R0 / sel a50[1] | Gradient calls | s/ESS depletion | s/ESS SSB_T | Depletion mean (5–95%) | SSB_T mean |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Baranov k = 3 | 69 / 53 | 0 | 17 | 1.38 | 9 | 1.002 / 1242 | 2019 / 729 / 727 | 94k | 0.44 | 0.72 | 0.434 (0.404–0.466) | 104 |
| Pope 1 pulse | 55 / 72 | 90 | 186 | 1.65 | 7 | 1.001 / 1195 | 1879 / 810 / 761 | 564k | 1.50 | 2.36 | 0.423 (0.393–0.453) | 100 |
| Pope 4 pulses | did not finish: see below | | | | | | | | | | | |
| Pope 1 pulse, no cap | 47 / 80 | 3 | 87 | 1.85 | 6 | 1.008 / 953 | 1882 / 540 / 865 | 369k | 0.73 | 1.43 | 0.421 (0.392–0.451) | 99 |
| Estimated F CV 0.05, centred | 100 / 105 | 0 | 38 | 1.72 | 6 | 1.009 / 419 | 1760 / 250 / 1104 | 167k | 0.40 | 1.68 | 0.521 (0.485–0.557) | 130 |
| Estimated F CV 0.01, centred | 279 / 233 | 0 | 117 | 1.40 | 9 | 1.023 / 148 | 1389 / 80 / 545 | 486k | 1.43 | 13.5 | 0.521 (0.484–0.561) | 129 |
| Estimated F CV 0.05, non-centred | failed: the joint mode has σF ≈ 4 and a Hessian that is not positive definite, so no dense metric | | | | | | | | | | | |

Truth: depletion 0.4535, SSB_T 108.9.

**Pope 4 pulses did not finish.** It was started three times with the same
seed, and a container restart ended each attempt. Each time, chains 1, 2
and 4 finished in 9-25 min, which is Baranov's pace or better. Chain 3 was
still running after 6.6 h, 6.3 h and 4.3 h. So it has no diagnostics or
posterior here. Its stuck chain is the same pattern as the slow chain in
each Pope 1 pulse run (below): warm-up adapting a tiny step on the
selectivity ridge.

**Catch residual at the draws (Baranov k = 3).** It is at most 1.3e-15 at
every saved draw, every warm-up draw and 3000 sampled leapfrog points
(warm-up included). No point is non-finite. The 99th percentile of total
F at age at the leapfrog points is 0.087.

**Other catch methods at the draws.**
* Pope 1 pulse: about 1e-5 everywhere, its normal level.
* Pope without the cap: 0.
* Estimated F: catch fit within ±0.8% at the mode.

The NUTS trajectories never left the feasible region, so Newton truncation
played no part in any NUTS result.

**Divergences and the worst R-hat come from the model, not the catch.**
* **The cause:** every method's worst parameter is `sel_log_slope[5]`
  (R-hat 1.4-2.0, ESS 6-9). Fleet 5's selectivity becomes knife-edged as
  the slope grows, and nothing bounds it. That leaves a flat, curved
  ridge.
* **Baranov k = 3 evidence:** all 69 sampling divergences fall at
  slope > 0.7, and the divergence rate rises with the slope (0 of 1024
  draws at ≤ 0, 25 of 140 in (3, 5]).
* **Other parameters mix acceptably:** apart from this slope and its a50,
  R-hat is ≤ 1.02.

**Why Pope is slower, chain by chain.** Each Pope run has one chain whose
warm-up adapted a tiny step size (Pope 1 pulse: a step of 0.007 with 691
leapfrog steps per iteration; Pope without the cap: 0.015 with 283
steps). The other chains run at Baranov's 15-20 steps.
* **Effect:** that one chain makes Pope's time per ESS 3 times
  Baranov's, although its gradient is half the cost.
* **Excluding it:** Pope 1 pulse is about 0.5× Baranov's cost per ESS.
* **Caveat:** with one seed, the stuck chain is evidence of a fragile
  warm-up on the ridge, not of a robust ranking.

**The posteriors agree between Baranov and Pope.** Depletion is 0.434
under Baranov and 0.423 under Pope, a 2.5% shift that is Pope's
mid-step catch bias. The spread is the same.

**Estimated F is a different model, not a different solver.**
* **The shift:** the posterior moves to depletion 0.52, with SSB 25%
  higher, at both CV 0.05 and CV 0.01.
* **The mode shows it too** (`check-estf-shift.txt`): depletion 0.520 at
  the estimated-F mode, with catches fitted within 0.8% (a +0.6% to −0.5%
  trend over the five decades).
* **What the data say:** Baranov evaluated at the estimated-F mode's
  population parameters gives depletion 0.519 at only +11 nll.
* **What the F prior says:** the hierarchical prior N(log Fbar, σF) scores
  that F path 23.5 units better than the path Baranov solves at its own
  mode (σF 0.65 against 0.70).
* **Conclusion:** the random-effect prior on F is informative about stock
  size, and with weak data it moves the answer by about 20%. Here it moved
  away from the truth (0.4535).

## 4. Mitigation (`test4.csv`)

Baranov's failure mode is infeasible catch, not truncation, so the
mitigation targets that. Each Newton iterate of log F is passed through a
smooth minimum with log Fcap:
x ← c − log(1 + exp(10 (c − x)))/10, with Fcap = 2 per fleet.
A lognormal penalty (CV 0.05) applies to any catch that cannot be met.

* **Near the mode the change is nil:** nll shifts by 5e-12 and the
  gradient at the mode is 4e-12, for both k = 3 and k = 6.
* **At the uniform points:** non-finite values go from 21.6% to 0, and the
  gradient is finite at every point.
* **Unmet catch:** at 27% of points the residual stays above 1e-3. These
  are the infeasible points, where the penalty now pulls the fit back to
  feasible values.
* **Not needed for NUTS here:** no trajectory came near the cap. The case
  for it is robustness: wide starting values, multistart, and warm-up
  excursions.
* **Not adopted:** more Newton steps (k = 6) cannot fix infeasibility; it
  only removes the small drift at F ≥ 2.

## 5. Section 5 B: NUTS mitigations

**B1, non-centred F.** It cannot run under SNUTS's dense metric.
* The non-centred joint mode sits at σF ≈ 4 (maximum gradient 294), and
  its Hessian is not positive definite. This is the usual problem of
  optimising a non-centred hierarchical model jointly.
* The centred form ran, with 100 divergences.
* With Stan's diagonal metric, 4 × (150 + 150):

| Variant | Divergences (sampling / warm-up) | Treedepth hits | Mean leapfrog | Max R-hat | Min ESS | ESS SSB_T / depletion | s/ESS depletion | Depletion mean (5–95%) |
|---|---|---|---|---|---|---|---|---|
| Estimated F CV 0.05, centred, stan metric | 0 / 96 | 1 | 126 | 2.10 | 6 | 7 / 19 | 52 | 0.525 (0.491–0.561) |
| Estimated F CV 0.05, non-centred, stan metric | 4 / 80 | 11 | 182 | 2.24 | 5 | 39 / 118 | 10.3 | 0.522 (0.484–0.560) |
| (reference) Estimated F CV 0.05, centred, dense metric, 4 × (500 + 500) | 100 / 105 | 0 | 38 | 1.72 | 6 | 419 / 1760 | 0.40 | 0.521 (0.485–0.557) |

* **Under the diagonal metric, non-centring helps:** ESS for depletion goes
  from 19 to 118 and for SSB_T from 7 to 39, and cost per ESS falls five
  times (52 to 10 s). Both are still far behind the centred form under the
  dense metric (0.40 s/ESS), and neither converged in 150 + 150 (max R-hat
  2.1-2.2, again at `sel_log_slope[5]`). The centred run's SSB_T R-hat is
  1.69.
* **The posterior does not move:** depletion 0.52 under both
  parameterisations and both metrics, so the shift from Baranov's 0.43 is
  the model, not a sampling artefact.

**Non-centred recruitment.** σR is fixed, so rdev = σR z is a fixed
linear rescaling. Under the dense metric, which is affine invariant, it
cannot change sampling. Under the diagonal metric it is part of B2.

**B2, parameters rescaled to order 1** (x = mode + sd × u, with the mode
and sd from the Baranov k = 3 fit). This only matters for Stan's diagonal
metric, since the dense metric is invariant to it. Stan metric, 4 × (150 +
150):

| Variant | Divergences (sampling / warm-up) | Treedepth hits | Mean leapfrog | Max R-hat | Min ESS | ESS SSB_T / depletion | s/ESS depletion | Depletion mean (5–95%) |
|---|---|---|---|---|---|---|---|---|
| Baranov k = 3, raw scale | 25 / 69 | 168 | 466 | 1.86 | 6 | 58 / 443 | 12.5 | 0.436 (0.407–0.465) |
| Baranov k = 3, rescaled | 9 / 45 | 173 | 489 | 1.98 | 6 | 127 / 370 | 11.3 | 0.435 (0.403–0.468) |
| (reference) Baranov k = 3, dense metric, 4 × (500 + 500) | 69 / 53 | 0 | 17 | 1.38 | 9 | 1242 / 2019 | 0.44 | 0.434 |

* **Rescaling helps little:** against the raw scale, treedepth hits are
  unchanged (173 against 168); it raises ESS for SSB_T from 58 to 127 but
  lowers it for depletion (443 to 370), and leaves cost per ESS about the
  same (12.5 against 11.3 s). Both are about 28 times the dense metric's
  cost and unconverged at `sel_log_slope[5]` (R-hat 1.9-2.0). The
  posteriors agree (depletion 0.436 / 0.435 / 0.434).
* **Why:** the poor mixing is the correlated slope ridge, which a diagonal
  metric cannot fix by rescaling; the dense metric's correlations do.

**B3, no hard caps.**
* **Baranov has no cap.** It returns NaN at infeasible catch (test 2).
* **Pope's smooth cap** keeps the objective finite but hides infeasible
  catch. Removing it makes the catch exact but negative abundance possible
  (24% non-finite at the uniform points).
* **Under NUTS, Pope with and without the cap** gave the same posterior
  (depletion 0.423 / 0.421) with similar diagnostics. The trajectories
  never reached the cap.
* **Test 4's soft cap** is the reverse of Pope's: it is inactive in the
  feasible region and catches only the infeasible one.

## Conclusions

All runs finished except Pope 4 pulses under the dense metric, whose
chain 3 did not finish on any of three attempts (4-7 h each, each ended by
a container restart).

1. **Baranov with k = 3 Newton steps is a sound default under MCMC.**
   * **Accuracy:** the catch is exact to rounding (≤ 1.3e-15) at every
     draw and every sampled leapfrog point. It stays exact up to a total F
     at age of about 1, with a gradient error ≤ 1% at F = 3.4.
   * **Speed:** it was the fastest per effective sample of the posterior
     quantities with the dense metric (0.44 s/ESS for depletion). It had
     no treedepth hits and 17 leapfrog steps per iteration.
   * **Other k:** k = 2 is too few at high F (gradient wrong at F ≥ 2).
     k = 6 costs about twice as much and gains only at F ≥ 2.
2. **Baranov's real failure is infeasible catch (NaN), whatever k is.**
   NUTS never came near it here. Test 4's smooth cap on the Newton
   iterates, with a catch penalty, removes it: finite objective and
   gradient everywhere, and an unchanged mode (5e-12). It is worth
   adopting for robustness (starting values, multistart, warm-up); more
   Newton steps do not help.
3. **Pope pulses give the same posterior spread.** The location is about
   2.5% lower in depletion: Pope's catch bias is about 1e-5 near the
   truth and 1% at F × 6. Pope also hides infeasible catch behind its
   smooth cap. Without the cap, abundance can go negative.
   * Pope's runs were slower in total, because one chain per run adapted
     a tiny step. Otherwise its cheaper gradient made it about twice as
     fast as Baranov per ESS.
   * **The stuck chain recurred in every Pope run:** 1 pulse, 1 pulse
     without the cap, and 4 pulses, where chain 3 never finished in three
     attempts. Baranov's chains (same seed) all adapted normally. That is
     one seed per method, so it suggests, but does not prove, that Pope's
     warm-up is more fragile here.
4. **Estimated F (F_method 2 style) is not a drop-in replacement.**
   * **The model changes:** the hierarchical prior on log F informs stock
     size. Depletion goes from 0.43 to 0.52, at catch CV 0.05 and 0.01
     alike.
   * **Sampling is worse:** 100 to 279 divergences, a smaller step and
     lower ESS for SSB.
   * **Non-centring:** the non-centred form has a degenerate joint mode,
     so it cannot use SNUTS's Hessian-based metric at all. Under Stan's
     diagonal metric it beats the centred form 5× per ESS, but both are
     25-130× slower than the centred form under the dense metric, and
     both give depletion 0.52.
   * **Recommendation:** if opal offers it, treat it as a separate model
     with its own priors, not as a solver option.
5. **MCMC guidance.**
   * **Divergences and the worst R-hat** came from a weakly identified
     selectivity slope, in every method. Bound or put a prior on
     logistic slopes before blaming the catch method.
   * **Metric:** SNUTS's dense metric is affine invariant, so rescaling
     (B2) and non-centring with fixed σ (σR) cannot help under it.
   * **Stan's diagonal metric** is the wrong tool for this model: raw or
     rescaled (B2), Baranov needed 466-489 leapfrog steps per iteration, at
     about 28× the dense metric's cost per ESS for depletion, and did not
     converge in 150 + 150. Non-centring F (B1) helps under it (5× cheaper
     per ESS) but stays 25× behind the centred form under the dense metric.
     The dense metric needs a positive-definite Hessian at the mode, which
     rules out the non-centred estimated-F form.
