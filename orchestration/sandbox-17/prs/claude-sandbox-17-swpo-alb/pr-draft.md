# sandbox #17 (6/7): swpo-alb opal fits refitted under opal 0.2.0 (`02a0ad2`) and R 4.6.2

## Summary

* Ran `SWPO_ALB_REFIT=true` for `case-studies/swpo-alb/scripts/03`-`09` under
  R 4.6.2 and opal 0.2.0 (`02a0ad2ffcbdee4dafcd811474ed40319cb2b430`, contract
  v6). The MFCL bridge (01) and its comparison (02) are not re-run; only 01
  runs MFCL, so no narrower switch was needed (now said in the setup script
  and README).
* Every swpo-alb cache records its `session` (R, opal 0.2.0, `opal_sha`
  from `RemoteSha`, else `OPAL_SHA`; RTMB; time). Script 03 calls
  `check_opal_contract()` (PR 1) on the stored O1 / O1-mid fits it reuses
  and stores opal's `diagnostics$optimisation`. The vignette ends with a
  session line.
* **Fits with opal's own selectivity are now fitted from 25 starts**: the
  default and 24 `opal_jitter()` starts (uniform ±0.1, seed 17), keeping the
  lowest objective; every end point is stored (`$starts`). This is
  `fit_multistart()` in `scripts/swpo-alb-fit-helpers.r` (05 now sources the
  helpers instead of a duplicate copy). These fits are bare
  `MakeADFun` + bounded `nlminb` runs, not `opal_fit()` objects, so
  `opal_jitter()` draws the starts from an `opal_obj` built from the same
  data, start and map (checked to have the same `par` vector), and the
  script's own bounded fit is run from each; `opal_multistart()` itself is
  not used. A start that cannot be evaluated (3 of O3-all's: a
  Dirichlet-multinomial alpha ≤ 0) is recorded with an NA objective.
* **Result changes for O2-split, O3, O3-SD2, O3-all, O4, O4-fix and O4-all**
  (below): the jittered starts find lower minima than the single-start fits
  of the old caches. In particular **O4-fix, the vignette's best converged
  model, moves from 886 kt (depletion 0.76, near MFCL's 860 kt / 0.75) to
  487 kt (0.64)**, 24.7 lower in the objective. The vignette, its new
  section "Several starts" (with a table of every multistart fit) and the
  README are rewritten accordingly.
* Each fit records the largest harvest rate per time step
  (`hrate_max_y`), for the F column below.
* Vignette re-rendered (HTML + PDF/typst). The full `tests/testthat` suite
  passes (no swpo-alb-specific tests exist; the MFCL extractor tests skip at
  file level, as on the base branch).

## Old vs new

Old: opal 0.1.3, R 4.5.3 (2026-11-04/05). New: opal 0.2.0, R 4.6.2.
Objectives of the quarterly models (O1q, O2q, O4q, O4q-fix) include a
constant and are not comparable with the annual ones. "conv." is
`nlminb`'s code after three passes (1 is `nlminb`'s "false convergence"
or iteration-limit message, as in the old caches). F final: the largest
harvest rate at age in 2022 (quarterly models: in 2022's four steps); not
stored in the old caches. SB/SB0: dynamic depletion in 2022. MFCL M3:
860 kt, depletion 0.751. Elapsed: the best start's time; old was a single
start on another machine.

**opal fits (`opal_fit()`, script 03)**

| Fit | Objective old | Objective new | Rel. change | Max grad new (at old par) | `opal_check()` new | B0 new (rel. change) | SB/SB0 2022 old → new | SB 2022 kt | F final new (at old par) | Elapsed new (s) |
|---|---|---|---|---|---|---|---|---|---|---|
| O1 | 6,709.578987 | 6,709.578987 | -1.4e-12 | 4.7e-03 (4.7e-03) | fail (log(B0) at its upper bound, as before) | 3.58e9 (≈0) | 0.99989 → 0.99989 | 2.49e6 | 0.000027 (0.000027) | 2.2 |
| O1-mid | 5,902.537946 | 5,902.537946 | -1.3e-12 | 3.1e-04 (5.9e-04) | pass | 1,152,448 (-7e-6) | 0.59594 → 0.59594 | 425 → 425 | 0.359773 (0.359774) | 1.8 |

O0 (nothing estimated), the growth fit, conversion and O0 checks, the
catch-timing replays and the fisheries table are identical to the old cache
(`all.equal`, 1e-6). The old stored fits (opal 0.1.3, R 4.5.3) cannot be
reported by opal 0.2.0 ("Model state was modified directly", an R 4.5
checksum), so their gradient and F are evaluated with the new model at the
old estimates.

**Profiles.** The O1 B0 profile (11 points): objectives within 3.3e-11
relative, depletion within 1.6e-6. The length-composition profiles of 04
(annual, annual-mid, split, split-mid, quarterly; 9 points each): within
3.1e-11 relative (largest absolute 5e-6, quarterly), depletion within
3.6e-5; per-fishery likelihoods within 4e-4. Script 06's diagnostics
(O1i vs O2) agree to 1e-8.

**Fits with `fit_model()` / `fit_multistart()` (scripts 05, 07-09)**

| Fit | Objective old | Objective new | Rel. change | Max grad old → new | conv. old → new | at bound old → new | B0 new (rel. change) | SB/SB0 2022 old → new | SB 2022 kt old → new | F final new | Elapsed old → new (s) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| O1q | 238,008.623 | 238,008.623 | -8.4e-14 | 1.0e-03 → 1.1e-03 | 1 → 1 | 0 → 0 | 4,774,355 (-3.3e-08) | 0.6711 → 0.6711 | 695 → 695 | 0.2676 | 25.6 → 13.4 |
| O1i | 5,858.270 | 5,858.270 | -1.1e-15 | 1.1e-04 → 9.8e-04 | 1 → 1 | 0 → 0 | 1,259,146 (-1.3e-07) | 0.7204 → 0.7204 | 709 → 709 | 0.1847 | 2.7 → 1.8 |
| O2 | 5,784.822 | 5,784.822 | -1.3e-13 | 1.4e+00 → 1.4e+00 | 1 → 1 | 16 → 16 | 378,382 (-6.4e-07) | 0.4311 → 0.4311 | 210 → 210 | 0.4854 | 78.2 → 4.1 (best start; 25 starts 85 s) |
| O2-split | 9,131.927 | 8,410.641 | -7.9e-02 | 7.8e+06 → 1.6e+07 | 1 → 1 | 20 → 29 | 797,436,451 (5.6e+02) | 0.8184 → 0.9996 | 1,173 → 605,585 | 0.0000 | 10.3 → 4.8 (best start; 25 starts 110 s) |
| O2q | 238,048.175 | 238,048.175 | -1.7e-10 | 6.0e+00 → 6.0e+00 | 1 → 0 | 18 → 18 | 1,680,360 (4.3e-05) | 0.3655 → 0.3655 | 207 → 207 | 0.3649 | 338.8 → 19.5 (best start; 25 starts 494 s) |
| O2-pool | 5,592.251 | 5,592.251 | 3.2e-14 | 1.4e+00 → 1.4e+00 | 1 → 1 | 15 → 15 | 374,869 (6.0e-08) | 0.4291 → 0.4291 | 208 → 208 | 0.5179 | 9.4 → 2.5 (best start; 25 starts 57 s) |
| O2-DM | 5,438.525 | 5,438.525 | -1.1e-11 | 4.7e-01 → 4.7e-01 | 1 → 1 | 29 → 29 | 335,773 (8.9e-06) | 0.4107 → 0.4107 | 194 → 194 | 0.5393 | 32.8 → 4.1 (best start; 25 starts 110 s) |
| O2-SD2 | 5,525.517 | 5,525.511 | -1.1e-06 | 5.0e-01 → 5.0e-01 | 1 → 1 | 10 → 10 | 1,868,924 (-3.2e-03) | 0.8157 → 0.8152 | 1,203 → 1,199 | 0.0342 | 52.4 → 4.7 (best start; 25 starts 116 s) |
| O2-all | 4,988.806 | 4,988.806 | -1.8e-12 | 1.1e+00 → 1.1e+00 | 1 → 1 | 22 → 22 | 1,516,193 (2.1e-07) | 0.7823 → 0.7823 | 986 → 986 | 0.0453 | 52.1 → 4.7 (best start; 25 starts 108 s) |
| O1i-all | 5,159.795 | 5,159.795 | -1.3e-13 | 2.5e-01 → 2.5e-01 | 1 → 1 | 8 → 8 | 2,811,810 (-6.4e-08) | 0.8734 → 0.8734 | 1,874 → 1,874 | 0.0497 | 4.1 → 2.4 |
| O3 | 6,898.080 | 5,643.446 | -1.8e-01 | 5.0e+00 → 7.6e-02 | 1 → 1 | 8 → 8 | 719,628 (-1.8e-01) | 0.6430 → 0.6088 | 498 → 430 | 0.4213 | 29.7 → 2.9 (best start; 25 starts 97 s) |
| O3-SD2 | 6,818.013 | 5,512.898 | -1.9e-01 | 4.3e+00 → 9.0e-01 | 1 → 1 | 10 → 9 | 2,521,956 (2.9e+00) | 0.5512 → 0.8660 | 342 → 1,752 | 0.0456 | 35.6 → 2.8 (best start; 25 starts 95 s) |
| O3-all | 5,074.396 | 5,027.645 | -9.2e-03 | 5.4e-01 → 4.3e-01 | 1 → 1 | 14 → 18 | 935,338 (-2.7e-02) | 0.6917 → 0.6867 | 622 → 608 | 0.1784 | 88.6 → 4.2 (best start; 25 starts 79 s) |
| O4 | 5,637.745 | 5,613.086 | -4.4e-03 | 1.0e+00 → 2.1e-01 | 0 → 1 | 7 → 9 | 809,352 (-4.0e-01) | 0.7638 → 0.6381 | 886 → 487 | 0.3848 | 32.2 → 5.4 (best start; 25 starts 100 s) |
| O4-all | 4,962.629 | 4,959.666 | -6.0e-04 | 4.0e-01 → 4.0e-01 | 1 → 1 | 13 → 15 | 1,196,123 (2.7e-01) | 0.6803 → 0.7368 | 591 → 774 | 0.0851 | 41.6 → 3.5 (best start; 25 starts 92 s) |
| O4-fix | 5,637.745 | 5,613.086 | -4.4e-03 | 7.7e-04 → 2.1e-04 | 1 → 1 | 0 → 0 | 809,352 (-4.0e-01) | 0.7638 → 0.6381 | 886 → 487 | 0.3848 | 1.7 → 2.2 |
| O4q | 237,857.085 | 237,857.085 | -7.2e-14 | 6.3e+00 → 6.3e+00 | 1 → 1 | 9 → 9 | 2,731,306 (-3.1e-06) | 0.5049 → 0.5049 | 359 → 359 | 0.4890 | 30.3 → 15.6 (best start; 25 starts 427 s) |
| O4q-fix | 237,857.085 | 237,857.085 | -7.2e-14 | 1.9e-03 → 3.6e-03 | 1 → 1 | 0 → 0 | 2,731,306 (-3.1e-06) | 0.5049 → 0.5049 | 359 → 359 | 0.4890 | 12.5 → 15.2 |

## Explaining changes beyond 1e-6

* **No change (≤ 2e-10)**: O1, O1-mid, the profiles, O1i, O1q, O1i-all, O2,
  O2q, O2-pool, O2-DM, O2-all, O4q, O4q-fix. Their B0 and depletion agree
  to ≤ 4e-5. For O2 and O2q this is after multistart: the **single default
  start under R 4.6.2 / opal 0.2.0 stopped higher** (O2 5793.51, +8.7;
  O2q +6.9; O2-pool +7.8; O2-DM +6.6 and O2-SD2 +34 started from that O2),
  which is the R 4.6.2 `nlminb()` path (opal#170) and the atomic tape
  (opal#172) on flat, unconverged surfaces (widths pressing on bounds,
  gradients 0.5-6). The jittered starts return to the old points (O2: 13 of
  25 starts reach 5784.822, O2q 19); with that O2 as their start, O2-pool,
  O2-DM, O2-SD2 and O2-all are back on their old points from the default
  start too.
* **O2-SD2 (-1.1e-6)**: same point, slightly lower; B0 -0.3% on a flat ridge.
* **New lower minima (multistart)**: O2-split (-721), O3 (-1,255), O3-SD2
  (-1,305), O3-all (-47), O4 and O4-fix (-24.7), O4-all (-3.0). For O3 and
  O4 the default start reproduces the old objective exactly (6898.084,
  5637.745), so the old results were local minima of the single start,
  not an effect of the new versions. O2-split, O3, O3-SD2 and O3-all reach
  their best from 1 of 25 starts each, so a lower minimum cannot be ruled
  out for them; O4's and O4-all's best are reached from 5 starts (and O4-fix converges there, max gradient
  2e-4).
  * O4 / O4-fix: 886 → 487 kt in 2022, depletion 0.76 → 0.64 (MFCL 860,
    0.75); 1954 SB 2,861 against MFCL's 6,594 kt; peak 5.4 Mt (1958) against
    9.3 Mt (1960). 9 selectivity parameters fixed at bounds (was 7).
  * O3: at its best the troll fisheries fit better than with MFCL's
    selectivity (fishery 11: -62 against O1i, was +1005), so the vignette's
    "age-based curves fail for the troll fisheries" is now described as
    O3's second minimum. O4 still fits the compositions best (5578.4 vs
    O3's 5606.4 length likelihood).
  * O2-split: still unconverged (gradient 1.6e7); its scale runs far above
    MFCL's (B0 near its upper bound).
* **Elapsed** per start is up to 17x shorter (opal#172, RTMB 2.0; O2q
  339 → 20 s), except O4-fix and O4q-fix (1.7 → 2.2 s, 12.5 → 15.2 s; another
  machine, timings indicative); the 25 starts take 1-8 min per fit; 03-09 run in about 50 min.

## Vignette and README changes

* New section "Several starts" (`@sec-multistart`, `@tbl-multistart`).
* Overview, age-based/hybrid section, hybrid convergence, open issue,
  progression and gaps table: O4-fix no longer "close to MFCL"; it is the
  best-fitting converged model with 57% of MFCL's 2022 stock; O3's troll
  failure is its second minimum; O4q-fix is 26% below O4-fix (was "about
  half"). Hard-coded counts (widths at bounds, parameters fixed, 1954 gap,
  peak) are now computed from the caches.
* README: summary, running notes (refit switch, versions, run time), next
  steps.

## Verification

* 03-09 ran without errors under R 4.6.2 / opal 0.2.0 (logs kept in the
  worker session). The vignette renders (HTML and PDF).
* `check_opal_contract()` passes on both stored opal fits (contract v6,
  opal 0.2.0, R 4.6.2).
* `tests/testthat`: 658 expectations, 0 failures.

## NEWS text (for PR 7)

* swpo-alb: opal fits, profiles and the vignette rebuilt under R 4.6.2 and
  opal 0.2.0 (`02a0ad2`); caches record their versions and script 03
  checks stored fits are contract v6. Fits with opal's own selectivity are
  now fitted from 25 starts (`opal_jitter()`), which reproduces O2's
  family but finds lower minima for O2-split, O3 and O4: the converged
  hybrid O4-fix now has 487 kt in 2022 (depletion 0.64) against MFCL's
  860 kt (0.75), not 886 kt (0.76) as before; profiles and fits with MFCL's
  selectivity are unchanged (≤ 2e-10).

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2EuNiVU5JhbSBUJJqx
