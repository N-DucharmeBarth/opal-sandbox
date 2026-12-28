# Estimating sigma_R: does the b-weighted penalty (#377) hold up in a full model?

2026-12-23. opal `dev` b2fa93c0, unchanged. Simulated data with known sigma_R, refitted with seven methods: 600 Opakapaka data sets (100 for each of six cases) and 40 Indian Ocean yellowfin data sets.

## Answer

**#377 (C) fixes most of the bias but not the reliability. Updating sigma_R from the deviations between refits (F) has less bias and nearly always gives an answer. I would advise F, or the Laplace approximation (E) where it is affordable, and not #377 as the way to estimate sigma_R.**

* **C is better than A (opal today) and B (opal today with b iterated).** Where they give an answer, A and B put sigma_R 38 to 74% too low; C is within 5 to 15%. In 348 of 600 Opakapaka data sets A and B have sigma_R at the lower limit, i.e. no answer at all.
* **C fails when sigma_R is low or the data are weak.** It gave a usable answer in 317 of 600 data sets: all or nearly all at sigma_R 0.6 and 0.9 with the full composition data, but 34, 12 and 0 of 100 in the three hardest cases. It collapsed in 220 and did not settle (or ran to the upper limit) in the other 63.
* **An answer for C exists in the collapsed cases; the refits miss it.** In all 12 data sets that were profiled over sigma_R, C has an answer close to F's (11 of these 12 had collapsed). A and B have none in any of them.
* **F is as good or better, and simpler.** It needs no change to the objective: fit with sigma_R fixed, set it to `sqrt(var(dev) + mean(SE^2))`, refit. It never collapsed, and 560 of 600 settled within 60 refits.
* **Distance from E (Laplace).** F's sigma_R is within 2.5% of E's on average (6% above it at 0.3 with a tenth of the data). C's is 1 to 6% below F's on Opakapaka and 16% below on yellowfin.

Usable answers out of 100, and mean bias of sigma_R (%) over those answers:

| Model | True sigma_R | Compositions | A opal today | B b iterated | C #377 | F update | E Laplace |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Opakapaka | 0.3 | full | 0 | 0 | 34: +13 | 100: 0 | 99: −2 |
| | 0.3 | a tenth | 0 | 0 | 0 | 74: +13 | 100: −5 |
| | 0.6 | full | 94: −48 | 94: −48 | 100: −5 | 99: −1 | 98: −1 |
| | 0.6 | a tenth | 3: −74 | 3: −74 | 12: +9 | 99: −3 | 98: −4 |
| | 0.9 | full | 100: −38 | 99: −39 | 98: −7 | 98: −2 | 78: 0 |
| | 0.9 | a tenth | 54: −67 | 54: −67 | 73: −9 | 90: −5 | 81: −2 |
| Yellowfin (of 40) | 0.6 | full | 14: −73 | 14: −73 | 29: −15 | 40: −1 | not run |

Monte Carlo standard errors are 1 to 2.5 points, 8 for A and B at sigma_R 0.6 with a tenth of the data (3 answers each).

![Estimated sigma_R](fig-sigma-r.png)

**A positive bias here mostly means "low answers were lost".** On the 33 data sets at sigma_R 0.3 (full) where C, E and F all have an answer, all three are 13 to 15% too high. F's +13 at 0.3 with a tenth of the data has the same cause: with the 26 unsettled fits taken where they stopped, it is +3.

### What to advise a user who wants to estimate sigma_R
1. Do not estimate it as a parameter of a penalised fit as opal does it today. The answer is far too low, or zero.
2. Use the Laplace approximation if the model allows; check the gradient and try a second starting value (see "uncertain").
3. Otherwise use F. **Repeat it until it settles**: the median was 7 to 41 refits on Opakapaka and 8 on yellowfin, and one update is not enough when sigma_R is far from the starting value (from 0.6, one update gives 0.50 where the truth is 0.3).
4. Do not iterate b while sigma_R is estimated with the penalty as it is now (B): sigma_R is no better, and B0 and depletion are worse than with A.
5. If sigma_R is fixed, #377 changes nothing: the term is then a constant. A wrong fixed value has a cost (0.6 where the truth is 0.9: B0 −13%, final depletion +18%; where the truth is 0.3: B0 +8%, depletion −8%).

### What is uncertain
* **Two models, one structure of error.** The data were simulated from the model that is fitted, with natural mortality and steepness as in the stored models. Misspecification may well show up as recruitment variation, in every method.
* **E is not a perfect reference.** 46 of 600 Laplace fits stopped without converging, 41 of them at sigma_R 0.9, and are left out. In one that I repeated, a start at 0.9 instead of 0.6 converged (0.97 instead of 0.76). E was not run on yellowfin.
* **C's refits were run plainly**, as one would by hand: fit, compute b, refit. A damped or bracketed search on sigma_R might find C's answer in the cases where it collapses; that was not tried, and it would cost as much as F.
* **The profile check is small**: 12 data sets, all from the three hardest cases.

---

## Part 1 in detail

### Methods
| | log(sigma_R) counted | b | sigma_R |
| --- | --- | --- | --- |
| A | per deviation (opal today) | 1 | estimated |
| B | per deviation | Methot-Taylor, iterated | estimated |
| C | sum of b (Stock Synthesis; #377) | the same | estimated |
| D | none | the same | fixed at the truth |
| E | Laplace, deviations random | 1 | estimated |
| F | none | the same | `sqrt(var(dev) + mean(SE^2))`, iterated |
| G (added) | none | the same | fixed at 0.6, whatever the truth |

b = 1 − SE²/sigma_R², kept within 0 and 1, also for the initial-age deviations. Deviations were simulated from N(0, sigma_R) with b = 1. All methods start from the same fit (sigma_R 0.6, deviations at 0), with the same seeds and the stored models' priors. "Settled" is a change below 0.001 in b and log(sigma_R), within 60 refits (40 on yellowfin). sigma_R may range over 0.02 to 3; below 0.05 counts as collapsed. "Usable" means converged, not collapsed, not at a limit and settled.

### B0 and final depletion, own answers
Mean bias, % (RMSE, %). Monte Carlo standard errors are in the csv files.

| True, compositions | | A | B | C | F | E | D (truth) | G (0.6) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 0.3, full | B0 | – | – | 0.1 (3.7) | −0.3 (4.9) | 0.1 (4.9) | −0.4 (4.8) | 8.2 (9.9) |
| | depletion | – | – | 0.5 (6.4) | 0.3 (5.8) | −1.6 (6.0) | 0.4 (5.7) | −7.5 (9.3) |
| 0.3, a tenth | B0 | – | – | – | −1.7 (7.9) | 1.3 (8.8) | −1.3 (8.5) | 2.9 (10.0) |
| | depletion | – | – | – | −0.3 (6.5) | −3.6 (7.7) | 0.0 (6.7) | −3.4 (7.4) |
| 0.6, full | B0 | −3.7 (8.6) | −6.4 (9.8) | −1.4 (8.2) | −0.6 (8.2) | −0.4 (8.3) | −0.6 (7.6) | = D |
| | depletion | 4.3 (9.9) | 7.2 (11.5) | 2.5 (9.3) | 1.8 (9.2) | −0.5 (9.1) | 1.5 (8.4) | = D |
| 0.6, a tenth | B0 | −15.3 (16.7) | −16.6 (17.6) | −2.2 (9.8) | −3.1 (9.8) | 0.7 (10.4) | −2.9 (9.6) | = D |
| | depletion | 3.1 (4.0) | 4.5 (5.8) | −1.5 (8.9) | 1.2 (10.5) | −7.8 (12.6) | 1.1 (10.4) | = D |
| 0.9, full | B0 | −8.5 (13.2) | −14.3 (17.1) | −3.2 (11.4) | −0.3 (11.4) | 0.8 (13.2) | 0.1 (11.0) | −13.2 (16.4) |
| | depletion | 11.7 (17.1) | 19.3 (23.6) | 6.0 (13.6) | 3.1 (12.5) | −0.4 (12.5) | 2.5 (11.8) | 17.9 (22.3) |
| 0.9, a tenth | B0 | −10.7 (28.9) | −14.4 (29.0) | −8.5 (15.9) | −5.2 (14.7) | 0.4 (15.5) | −4.1 (13.1) | −13.5 (17.2) |
| | depletion | 2.2 (16.8) | 6.4 (18.4) | 7.6 (16.5) | 3.4 (14.9) | −9.1 (17.5) | 2.0 (14.2) | 8.0 (16.8) |

MSY follows B0 closely. A collapsed sigma_R also makes B0 erratic: over all 100 fits, collapsed ones included, the RMSE of B0 with A is 116% at 0.6 and 226% at 0.9 with a tenth of the data, because a few fits run off to a very large stock.

### The same data sets for every method
Mean bias of sigma_R, % (Monte Carlo standard error), where C, E and F (and D, G) all have an answer. The set in which A and B have one too is in `opaka-summary-common.csv`; it exists only for sigma_R 0.6 (91 and 2 data sets) and 0.9 (75 and 36), and gives the same order.

| True, compositions | n | C | F | E |
| --- | --- | --- | --- | --- |
| 0.3, full | 33 | 13.0 (1.5) | 14.5 (1.6) | 12.8 (1.6) |
| 0.6, full | 97 | −4.7 (1.0) | −1.4 (1.0) | −0.9 (1.1) |
| 0.6, a tenth | 11 | 9.0 (2.1) | 14.0 (2.5) | 14.7 (2.7) |
| 0.9, full | 76 | −7.6 (0.9) | −2.3 (1.1) | 0.0 (1.1) |
| 0.9, a tenth | 57 | −9.1 (1.2) | −3.1 (1.4) | −0.1 (1.5) |

So on its own answers C at sigma_R 0.6 with a tenth of the data looks accurate (B0 −2%), but these are 12 favourable data sets of 100.

### Coverage of the 95% intervals, %, own answers
D, F and G have no interval for sigma_R, and their intervals for B0 and depletion ignore that it is uncertain.

| True, compositions | sigma_R: A, C, E | B0: A, C, F, E, D | Depletion: A, C, F, E, D |
| --- | --- | --- | --- |
| 0.3, full | –, 97, 93 | –, 100, 93, 93, 94 | –, 88, 91, 90, 91 |
| 0.3, a tenth | –, –, 100 | –, –, 96, 96, 95 | –, –, 96, 92, 95 |
| 0.6, full | 0, 98, 93 | 67, 92, 93, 95, 95 | 76, 95, 93, 95, 96 |
| 0.6, a tenth | 0, 100, 92 | 0, 100, 93, 98, 96 | 100, 100, 92, 85, 94 |
| 0.9, full | 0, 93, 96 | 69, 90, 93, 90, 95 | 73, 92, 96, 97, 93 |
| 0.9, a tenth | 0, 100, 99 | 28, 82, 90, 96, 95 | 61, 86, 91, 83, 92 |

### Refits, and why C collapses

| True, compositions | C: usable / collapsed / not settled | C: median refits (max) | F: usable / not settled | F: median refits (max) |
| --- | --- | --- | --- | --- |
| 0.3, full | 34 / 64 / 2 | 25 (59) | 100 / 0 | 18 (32) |
| 0.3, a tenth | 0 / 100 / 0 | – | 74 / 26 | 41 (60) |
| 0.6, full | 100 / 0 / 0 | 5 (9) | 99 / 1 | 7 (12) |
| 0.6, a tenth | 12 / 55 / 33 | 26.5 (56) | 99 / 1 | 15 (39) |
| 0.9, full | 98 / 0 / 2 | 6 (17) | 98 / 2 | 9 (12) |
| 0.9, a tenth | 73 / 1 / 26 | 18 (55) | 90 / 10 | 16 (24) |

F's "not settled" include three failed refits, C's two failed refits and eight runs that hit the upper limit.

* **Profile over sigma_R** (`profile-summary.csv`; b settled at each value): C has exactly one answer in each of the 12 data sets, near F's and E's. For A and B the objective falls all the way to sigma_R = 0.
* **Why the refits miss it.** With b held during a refit (at F's settled values), C's objective has no minimum near the answer in 5 of the 12 data sets. In the other 7 it has one, but the objective falls again at small sigma_R, in 2 of them below that minimum already at 0.05. A refit then slides to 0, or the refits jump back and forth.
* **Starting elsewhere does not help.** Of the 220 collapsed runs, 11 reached an answer when restarted from F's settled fit. A second start (sigma_R 0.2; 30 data sets per case) gave the same answer wherever both starts settled, and rescued none.
* **C and F have nearly the same solution.** Setting C's slope to zero gives n sigma_R² ≈ sum(dev²) + sum(SE²), which is F's update; they differ because sigma_R also enters the mean recruitment through b.

![Profile over sigma_R](fig-profile.png)

### Indian Ocean yellowfin
40 data sets, sigma_R 0.6, composition data as in the model, 40 refits at most; the Laplace fit and the restarts were left out for time. Mean bias, % (Monte Carlo standard error), own answers:

| | usable / collapsed / not settled | sigma_R | B0 | Final depletion | Coverage: B0, depletion | Median refits (max) |
| --- | --- | --- | --- | --- | --- | --- |
| A | 14 / 26 / 0 | −73.0 (1.6) | −8.9 (2.3) | 2.8 (4.8) | 50, 57 | – |
| B | 14 / 26 / 0 | −72.8 (1.6) | −10.0 (2.2) | 4.0 (4.8) | 50, 64 | 3 (4) |
| C | 29 / 3 / 8 | −14.9 (0.8) | −7.6 (1.1) | −2.8 (2.1) | 72, 93 | 20 (35) |
| F | 40 / 0 / 0 | −1.3 (1.0) | −5.1 (1.0) | −3.6 (2.0) | 85, 90 | 8 (15) |
| D (truth) | 40 / 0 / 0 | 0 | −4.9 (0.9) | −3.8 (2.0) | 88, 90 | 4 (8) |

On the 29 data sets where C settled, F's sigma_R bias is 0.8 (0.9), C's −14.9 (0.8). Even with sigma_R fixed at the truth B0 is 5% too low, so that part has nothing to do with estimating sigma_R; I did not look for its cause. F starts from sigma_R 0.6, which is the truth here, and so has an easy start; its answer does not depend on that if it has settled, but its number of refits does.

### Infeasible data sets
Catches stayed as observed. A simulated stock that could not support them was redrawn: 8 of 100 at sigma_R 0.9 (once each; the same 8 for both composition cases), none at 0.3, 0.6 or on yellowfin. This removes a few poor recruitment histories; the mean SD of the simulated deviations stayed at 0.90.

### Checks before the runs
With b = 1, C equals A exactly. C's extra term equals Stock Synthesis's formula computed by hand (1834.937 both). The gradient agrees with finite differences (4e-5). D agrees with `opal_bias_adjust()` (B0 4463.10 and 4463.13). With 50 times the composition data (8 data sets, true sigma_R 0.6, realised SD 0.56): A 0.43, B 0.43, C 0.54, E 0.55, F 0.54.

A refit of C can start with a sigma_R at which the stock cannot support the catches, which gives a NaN gradient. The starting deviations are then shifted so that recruitment is unchanged. An implementation of #377 would need something similar.

---

## Part 2: `tails = "truncate"` (#380)

**The bias is large and does not grow steadily with the fraction outside: B0 is 86% too high with 5% of the fish outside, 11% with 15% and 606% with 30%. `"accumulate"` and truncating data and prediction on both sides keep B0 within about 2%.**

100 Opakapaka data sets, sigma_R fixed at 0.52, no failed fits. Mean bias, % (median where it differs much):

| Outside | Tails | B0 | Final depletion | MSY | Fishery 1: length at 50% | Fishery 1: width | Fishery 3: peak |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | all bins | 0.5 | 0.5 | 0.5 | 0.0 | 0.0 | 3.0 |
| 5% | accumulate | 0.5 | 0.5 | 0.5 | 0.0 | −2.1 (−9.2) | 2.9 |
| 5% | **truncate, today** | **85.6 (67.8)** | 14.3 | 84.5 | −2.0 | 12.4 (7.1) | 2.4 |
| 5% | truncate both sides | 0.4 | 0.4 | 0.4 | 0.0 | 8.9 (−0.2) | 3.2 |
| 15% | accumulate | 2.0 | −0.4 | 1.9 | −0.1 | −2.7 | 3.0 |
| 15% | **truncate, today** | **10.9 (9.1)** | −0.9 | −2.0 | −55.8 | 122.7 | −30.1 |
| 15% | truncate both sides | 0.0 | −1.7 | −0.1 | −0.3 | 91.0 (38.5) | 2.1 |
| 30% | accumulate | 2.3 | −0.5 | 2.3 | −0.1 | −3.5 | 2.7 |
| 30% | **truncate, today** | **606 (323)** | 27.3 | 535 | −46.2 | 80.0 | 39.1 |
| 30% | truncate both sides | −0.4 | −2.4 | −0.6 | −0.2 | 93.8 (44.6) | −20.1 |

* At 15% the error sits in the selectivity (length at 50% selected 56% too low), so the smaller B0 bias is no sign of a better fit.
* Truncating both sides loses information on selectivity: the width is poorly estimated from 15% on, and one peak at 30%. `"accumulate"` keeps it.
* The bounds were set per fishery; the actual fractions outside were 6 and 8, 16 and 15, 26 and 32% (fisheries 1 and 3). The size of the bias will differ between models.

---

## Files
Scripts in `study/`: `lib.R`, `checks.R`, `run-opaka.R`, `run-io-yft.R`, `run-truncate.R`, `profile-collapse.R`, `summarise*.R`, `profile-summary.R`, `figures.R`; `run-all.sh` runs the queue and continues where it stopped. Tables: `*-replicates.csv` (every fit, failed ones too), `*-summary.csv` (own answers), `*-summary-common*.csv` (shared data sets).

### Remaking the runs
The per-replicate files are not committed (every fit is in `*-replicates.csv`); the seeds are fixed in the scripts. With R from `shared/setup/install-r-opal-fast.sh` and opal `dev` b2fa93c0 installed in a library of its own:

```bash
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
export R_LIBS=/home/user/lib-dev   # the library with opal b2fa93c0
cd orchestration/opal-milestone-1/prs/sigma-r-penalty/study
Rscript --no-init-file checks.R
bash run-all.sh                    # 4 cores; Opakapaka about 5 h, yellowfin about 1.5 h
Rscript --no-init-file summarise.R /home/user/runs/opaka opaka
Rscript --no-init-file summarise.R /home/user/runs/io-yft io-yft
Rscript --no-init-file summarise-truncate.R
Rscript --no-init-file profile-collapse.R 1 4 && Rscript --no-init-file profile-summary.R
Rscript --no-init-file figures.R
```

The scripts write one file per replicate under `/home/user/runs/` and skip those that exist.

## Sources
Methot, R.D. and Taylor, I.G. (2011), Adjusting for bias due to variability of estimated recruitments in fishery assessment models, *Can. J. Fish. Aquat. Sci.* 68: 1744-1760 (the bias adjustment b and the relation behind F). Methot, R.D. and Wetzel, C.R. (2013), Stock synthesis, *Fish. Res.* 142: 86-99; the b-weighted term is that of `SS_popdyn.tpl` and `SS_objfunc.tpl` (source b2b0b03). r4ss reports F's quantity in its sigma_R table.
