# Fact-check F: engine-study-final.md against its sources

Document checked: `orchestration/opal-engine-study/engine-study-final.md` on `claude/opal-engine-study-final` (b06ea54). Sources: `sources-index.md`, `factual-notes.md` on `claude/opal-engine-study` (0ae9f6e) and the files they list, read with `git show`. No fits were re-run. Recomputation from stored outputs (P1's `.rds` and `fit-table.csv`) is in `snippets/f01-*.R` and `f01-output.txt`. Sections 2.1-2.4, 2.5, 3.4 and 4 were checked by three read-only helper passes; their full notes, with source quotes, are in `notes/`. F spot-checked their main findings (MSY gap, k = 2000 extrapolation, P4 pace, WCPO's 40 ages) before including them below.

**Result: 40 corrections (6 wrong numbers, 20 missing labels or conditions, 14 wording). None is an error that changes a conclusion, and none reverses a recommendation.** The most serious:

* The summary (§1 item 3, §5.1) states WCPO "converges with sigma_R fixed at 0.6" without the condition from §2.5: strict convergence holds only with 8 deviations and 2 selectivity parameters also held.
* §1 item 7 states the io-yft MCMC result (R-hat 1.042, 0.95% divergences) without its conditions: fisheries 14-15 fixed, adapt_delta 0.9, sigma_R 0.6.
* §3.1 says penalised and random polynomial coefficients give B0 "within 0-6%". On WCPO it is -10%, and the two fits differ in sigma_R (estimated against fixed 0.6).
* §1 item 2 gives MSY "within 1-2%" across modes. The Laplace-to-NUTS gap in the document's own table is 2.4%.

Severity scale: **C** error that changes a conclusion (none found); **N** wrong number; **L** missing label or condition; **W** wording.

## 1. Corrections

Each entry gives the document's section and text, what the source says, the corrected text and a severity. Branches: "study" = `claude/opal-engine-study`. Short source names follow `sources-index.md`.

### 1a. Summary and recommendation (sections 1 and 5)

1. **§1 item 3; §5.1 bullet 2; "What changed", WCPO-fix row.**
   * **Text:** "It converges with sigma_R fixed at 0.6"; "a cheap structural fix with direct evidence: tie quarters within a year ... or fix sigma_R"; "sigma_R is the fix".
   * **Source:** P3 `results.md` ("Two fits to separate the fixes") and study `factual-notes.md` (P3 follow-up).
     * Stage 4 (sigma_R 0.6, all deviations free): nlminb code 0, but the projected gradient is 3.6e-3 and the Schur Hessian is indefinite (-0.74), with `par_sel[6]` at a bound.
     * Stage 5 (sigma_R held alone): capped at 45 min with gradient 0.36.
     * Only stage 3 meets the strict criteria, and it also holds 8 deviations and 2 selectivity parameters.
     * §2.5 states all this; the summary and §5.1 leave it out.
   * **Corrected (§1):** "With sigma_R fixed at 0.6 the optimiser reaches the same point whether or not other parameters are held. Stage 4 meets nlminb's criterion but its Hessian is indefinite; the strict criteria are met only with 8 deviations and 2 selectivity parameters also held."
   * **Corrected (§5.1):** "... or fix sigma_R (same optimum with and without the other holds; strict convergence shown only with them)."
   * **Corrected (What-changed row):** "sigma_R is the fix (same objective; not strict convergence)."
   * **Severity:** L. The per-year tie, which does meet the criteria, carries the recommendation, so the conclusion stands.

2. **§1 item 3, the convexity limit.**
   * **Text:** "the inner problem is convex only below a sigma_R of about 0.75-0.8".
   * **Source:** P3 `results.md` (P3a, `41-sigma-scan`). This limit comes from one scan, at the penalised fixed effects. P3 notes that it depends on the fixed effects, and W's (d) reached sigma_R 0.804 at another point.
   * **Corrected:** "... below about 0.75-0.8 at the penalised fixed effects".
   * **Severity:** L.

3. **§1 item 7, io-yft MCMC.**
   * **Text:** "4 chains x 1500 iterations in 87 min, max R-hat 1.042, 0.95% divergences, with a dense metric from the fitted Hessian and no optimiser bounds."
   * **Source:** V `results.md` Task 3. The run had the selectivity of fisheries 14 and 15 fixed (304 parameters), adapt_delta 0.9 and sigma_R fixed at 0.6. With all selectivity estimated, the first run had R-hat 1.476 and 5.2% divergences (RUN).
   * **Corrected:** add "(fisheries 14 and 15 fixed, adapt_delta 0.9, sigma_R 0.6)".
   * **Severity:** L. This is the most consequential omission in the summary.

4. **§1 item 2, agreement across modes.**
   * **Text:** "B0 and MSY are within 1-2% across the ramped penalised fit, the Laplace fit and NUTS".
   * **Source:** A `results.md` Task 3 and the document's own §2.2 table. MSY is 91,258 (Laplace, sigma_R estimated) against 89,105 (NUTS mean), a gap of +2.4%. The largest B0 gap is 1.2%.
   * **Corrected:** "B0 within about 1% and MSY within 2.5%".
   * **Severity:** N.

5. **§1 item 1, cause of the default fit's failure.**
   * **Text:** "The failure was two engine bugs, not the Laplace approximation."
   * **Source:** R `review.md` claim 5 ("for the actual 3.8 h end point it is likely, not demonstrated"). §2.1 has this qualification; the summary does not.
   * **Corrected:** add "(reproduced at the Laplace optimum; the 3.8 h run's own end point was not saved)".
   * **Severity:** L.

6. **§1 item 4, cost per outer iteration.**
   * **Text:** "about 1-2 min per outer iteration (e)".
   * **Source:** S `output/table.csv`. Interpolating between 34.5 s (k = 256) and 185 s (k = 512) gives 51 s and 102 s; §2.4 itself says 50-100 s.
   * **Corrected:** "about 1-1.5 min (50-100 s, ±30%) (e)". §5.1 has the same "1-2 min".
   * **Severity:** W.

7. **§1 "Recommendation in brief", stage 1b bullet.**
   * **Text:** "the recruitment deviation map ... (per step, per year, tied or fixed windows), which is the WCPO fix".
   * **Source:** study `factual-notes.md` (P3, last bullet): "A window option addresses poor information, not WCPO's convergence"; P3 `results.md` "Deviation window evidence". §5.3 item 3 has it right.
   * **Corrected:** "...; its per-year form is the WCPO fix".
   * **Severity:** W. As written, the sentence can be read as the window being part of the fix.

8. **§5.1 bullet 2 and §3.2, "likelihood unchanged".**
   * **Text:** "converged with sigma_R estimated; likelihood unchanged"; "the within-year contrasts add almost nothing to the likelihood".
   * **Source:** P1 `results.md`. PY's objective, 4025.865, is compared with ar5 r = 20-40 (4023.1-4026.9). No converged free quarterly Laplace fit exists to compare against: W's runs stopped at 4022.8-4025.3, and those are not optima.
   * **Corrected:** "objective within the range of the reduced-rank fits (no converged quarterly fit exists to compare)".
   * **Severity:** W.

9. **§5.2 item 6, divergences.**
   * **Text:** "draws that reach infeasible catch give NaN and show up as divergences (0.95% on io-yft)".
   * **Source:** no source attributes any of io-yft's divergences to NaN catch (V Task 3, R `s09`). Draft 4 says only that unbounded draws "can reach the NaN region" (`issue-draft-4-...md`, lines 3 and 45).
   * **Corrected:** "... give NaN, which NUTS records as divergences; whether any of io-yft's 0.95% are of this kind was not checked".
   * **Severity:** W (unsupported attribution).

10. **§5.2 item 5 and §5.3 item 1, unlabelled estimates.**
    * **Text:** "would have named the WCPO problem in minutes"; "two to three months earlier".
    * **Source:** neither is measured. The first assumes a steady inner Hessian plus a 268 x 268 eigen-decomposition. The second comes from the stage 1b target of finishing by end of February (devlog 2026-12-15).
    * **Corrected:** mark both (e) and state the basis.
    * **Severity:** L.

11. **§5.5, row on `stage-1b-notes.md`.**
    * **Text:** "written before them".
    * **Source:** study `stage-1b-notes.md`. Item 1 already cites S (k^2), but item 5 still says k^1.5. The WCPO paragraph does predate P3.
    * **Corrected:** "its item 5 still says k^1.5 (item 1 already cites S); its WCPO paragraph predates P3".
    * **Severity:** W.

### 1b. Measured results on today's engine (section 2)

12. **§2.1, WCPO row of the driver table.**
    * **Source:** W `results.md`. This row was run on b69f483b with the zero-cell skip on; the other rows are V's, on 361e3e9. Its "(a)" entry is W's default driver with a planned 12-iteration cap.
    * **Corrected:** footnote the row "W; b69f483b, zero-cell skip on; (a) = default driver, 12-iteration cap".
    * **Severity:** L.

13. **§2.1, driver (a) against (d) on io-yft.**
    * **Source:** V Task 1 and R claim 7. Both runs started from the same warm start, so the 133 -> 13 gain is from the scaling and bounds, not the start.
    * **Corrected:** add "both from the same warm start".
    * **Severity:** W.

14. **§2.1, NPO swordfish row.**
    * **Text:** "154 | no gain; flat objective, sigma_R at its lower bound".
    * **Source:** V Task 1 and R `s07.log`. (d) took 49 s and ended 0.13 below (a) (2455.860 against 2455.989). V reports 4-5 parameters at bounds. sigma_R at its bound comes from A's and R's fits, not V's.
    * **Corrected:** "154, 49 s | no gain in iterations; ends 0.13 lower; 4-5 parameters at bounds".
    * **Severity:** W.

15. **§2.1, scope of the 25-fit check.**
    * **Text:** "Neither fix changes any of 25 stored fits".
    * **Source:** B `results.md` and `05-effect-comparison.csv`. The 25-fit comparison evaluates the joint objective, which exercises the cap. For the attach retry, B argues bit-identity for successful attaches by construction.
    * **Corrected:** "The cap fix changes none of 25 stored fits (objective difference 0); the attach retry is identical by construction whenever the attach succeeds (B)."
    * **Severity:** W.

16. **§2.1 "Data fits", OSA sentence.**
    * **Text:** "OSA residuals were checked ... on two composition rows in the random-effect branch".
    * **Source:** Z `results.md` §3. The two rows went through `oneStepPredict(opal_rtmb(x, fresh = TRUE))` on a fixed-effect model: the building block of opal's random-effect branch, not a random-effect fit.
    * **Corrected:** "... through the building block of the random-effect branch (`oneStepPredict`) on a fixed-effect model".
    * **Severity:** W.

17. **§2.1 "Data fits", citation.**
    * **Text:** "RMSE 0.066 and composition RMSE 0.0778 (m; P1 `fit-table.csv`)".
    * **Source:** these values are not in `fit-table.csv`, which has no full-rank rows. They are in P1 `output/ref-fullrank-yft.rds`, `$fixed$resid` (0.0659 and 0.0778; snippet `f01`), for the sigma_R 0.6 reference. With sigma_R estimated the values are 0.0655 and 0.0777.
    * **Corrected:** "(m; P1 `ref-fullrank-yft.rds`, sigma_R fixed 0.6)".
    * **Severity:** L.

18. **§2.1, §3.1 and §6, final-gradient range.**
    * **Text:** "0.001-0.03"; and §3.1 "All io-yft fits converged (... max gradient 0.004-0.025 ...)".
    * **Source:** P1 `fit-table.csv`. `yft-spl-020-fixed-sc` ended with max gradient 0.0998 (P1's text notes it). The io-yft pty r = 20 fit failed to start.
    * **Corrected:** "0.001-0.03 (one fit 0.10)"; §3.1: "All io-yft fits that started converged (..., one B-spline r = 20 fit 0.10)".
    * **Severity:** N.

19. **§2.3, the B0 gap.**
    * **Text:** "The split of the penalised-to-Laplace B0 gap (8.1%)".
    * **Source:** R `review.md` claim 2. The 8.1% is measured against the Laplace fit with sigma_R **estimated** (0.456). The first bullet of the same section uses the Laplace fit at sigma_R 0.6 (+6.7%).
    * **Corrected:** "(8.1%, penalised at sigma_R 0.6 with b = 1 against Laplace with sigma_R estimated)".
    * **Severity:** L.

20. **§2.4 "Levers" (m) table, Schur-SE row.**
    * **Text:** "about 2 min instead of about 50".
    * **Source:** R claim 8 and RUN: the sdreport time of "about 50 min" is an estimate. §2.1 labels it (e).
    * **Corrected:** "about 50 (e)".
    * **Severity:** L.

21. **§2.4, compression row.**
    * **Text:** "io-yft ... same objective; WCPO 2.77 GB instead of over 13 GB".
    * **Source:**
      * RUN `05d` checked the identity with only 40 random deviations, because the uncompressed build at 256 never completed.
      * W's Caveats: 13 GB is an address-space cap. Without compression the build failed at 9.2 GB resident, and without the cap it was killed at the 15 GB container limit.
    * **Corrected:** "same objective (checked with 40 random deviations); WCPO 2.77 GB, against a failed build without it (9.2 GB resident at the 13 GB address-space cap; killed at 15 GB without the cap)".
    * **Severity:** L.

22. **§2.4, harvest-cap row.**
    * **Text:** "+28% io-yft".
    * **Source:** B `06-timing-lib-*.csv`. The +28% is for the bundled io-yft models (`io_yft_c2`, `io_yft_age_sf`), not the study's Dirichlet-multinomial io-yft.
    * **Corrected:** "+28% bundled io-yft".
    * **Severity:** L.

23. **§2.4, zero-cell row against the tape-rewrite row.**
    * **Text:** "WCPO Laplace gradient 46.0 -> 35.0 s" next to "gradient 72.5 -> 44.0 s".
    * **Source:** W's and P3's containers differ in speed by a factor of two (P3 `results.md`; factual notes). §2.4 does not say so; only §5.5 does.
    * **Corrected:** add "(W's machine; P3's container is about 2x slower; compare ratios only)".
    * **Severity:** L.

24. **§2.4 scaling table, k = 2048 row.**
    * **Text:** "about 1,600 (e)" and "about 2,400 (e)".
    * **Source:** S `output/extrapolation.csv`. These are S's estimates at k = 2000 (gradient 1,626 s, outer iteration 2,444 s), not at 2048.
    * **Corrected:** add "(S's estimate at k = 2000)".
    * **Severity:** L.

25. **§2.4, the zero-cell skip's effect.**
    * **Text:** "multiplies the outer iteration by 0.76-0.84 at every size".
    * **Source:** S `output/zero-skip-ratios.csv`. It was measured at k = 256-1024 only.
    * **Corrected:** "at k = 256-1024".
    * **Severity:** W.

26. **§2.5, stage table.**
    * **Header:** says "reduced-tape engine", but stage 1 ran on W's engine (P3 `results.md`).
    * **Objective column:** stage 3 (4030.35) sits beside stages 4-5 (4027.33). These are different problems with 8 fewer free deviations, and P3 says they are not comparable.
    * **Corrected:** "reduced-tape engine except stage 1"; add a note under the table: "objectives of stage 3 and stages 4-5 are not comparable".
    * **Severity:** L.

27. **§2.5 "Why", bullets 3 and 4.**
    * **Bullet 3:** the 3e-3 step and the h <= 1e-5 checks were measured at stage-3 iterates with sigma_R fixed.
    * **Bullet 4:** cites stage 5, a capped run, as evidence about the selectivity directions.
    * **Corrected:** state where bullet 3 was measured, and in bullet 4 add "(stage 5 reached the same objective without them, at its cap)".
    * **Severity:** L.

28. **§2.5, data-curvature paragraph.**
    * **Source:** P3 Addendum and `output/45-window-*.csv`.
      * "(8-17)" are block medians. At the steps with the largest loadings the values are 22-48.
      * The one early ill-posed contrast (1954 Q3/Q4, data curvature about 0.5) does sit inside the poorly informed window.
      * On io-yft the count rule picks the last 7 steps, while curvature below 1 covers the last 4. "The same terminal window" is therefore loose.
    * **Corrected:** "(block medians 8-17; 22-48 at the largest loadings) ...; one early contrast (1954 Q3/Q4) is the exception"; "picks a terminal window of 6 quarters on WCPO and 7 on io-yft (curvature below 1: 6 and 4)".
    * **Severity:** W.

### 1c. Formulation prototypes (section 3)

29. **§3.1, penalised against random polynomial coefficients.**
    * **Text:** "Quantities are close to the random-coefficient fit of the same basis (B0 within 0-6%, depletion within 0.035)".
    * **Source:** P1 `output/fit-table.csv`, recomputed in `snippets/f01`.
      * WCPO r = 40: penalised B0 706,932 against random 786,821 (-10.2%).
      * WCPO r = 20: 739,044 against 782,627 (-5.6%).
      * The WCPO random fits estimated sigma_R (0.33, 0.35), while the penalised fits held it at 0.6, so the comparison is not "the same basis" under the same conditions.
      * io-yft (both at sigma_R 0.6): B0 +3.2% and -0.1%, depletion 0.006 and 0.001.
      * P1's text has the same "0-6%".
    * **Corrected:** "On io-yft, both at sigma_R 0.6, B0 is within 0-3% and depletion within 0.006 of the random-coefficient fit. On WCPO the random-coefficient fits estimated sigma_R (0.33-0.35), so their 6-10% higher B0 and 0.025-0.035 higher depletion mix the integration with sigma_R."
    * **Severity:** N and L.

30. **§3.1, residual RMSE.**
    * **Text:** "log-CPUE RMSE 0.065-0.075 ...; composition RMSE 0.0776-0.0777".
    * **Source:** P1 `fit-table.csv`, io-yft r >= 20: `cpue_rmse` is 0.065-0.081 (polynomial r = 20 0.079, pty r = 40 0.081); `lf_rmse` is 0.0776-0.0778. The 0.065-0.075 range is P1's text and covers the AR(1) and spline bases only.
    * **Corrected:** "0.065-0.081 (0.065-0.075 for the AR(1) and spline bases); composition 0.0776-0.0778".
    * **Severity:** N (minor).

31. **§3.3, depletion range.**
    * **Text:** "depletion from 0.164 to 0.233 across all converged reduced-rank fits".
    * **Source:** P1 `fit-table.csv`. 0.164 belongs to the penalised polynomial fit; the Laplace fits span 0.172-0.233. The B0 range is 670-906k either way.
    * **Corrected:** "0.172-0.233 across the Laplace reduced-rank fits (0.164 with the penalised polynomial)".
    * **Severity:** W.

32. **§3.3 table and §6, the WCPO ar5 r = 40 fixed-sigma fit.** See also item 4c in section 2.
    * **Text:** "max gradient 2.6e-4, PD"; §6 lists it with P3 stage 3 as better converged than the 0.001-0.03 norm.
    * **Source:** P1 `logs/fits-wcpo.log` lines 221-239 and `output/fit-wcpo-ar5-040-fixed-sc.rds` (snippet `f01`).
      * 2.6e-4 is one evaluation of the maximum *free* gradient after nlminb, with **no restart**. Every other P1 fit was restarted and reports the larger value: ar5 r = 40 estimated, for example, had 0.048 after the fit and 0.010 after the restart.
      * 3 of its 26 fixed parameters (`par_sel`) are at bounds.
      * The trace shows max gradient 0.14 at gradient call 56.
    * **Corrected (§3.3):** "converged (code 0, 57 iterations); max free gradient 2.6e-4 in one evaluation, no restart; 3 selectivity parameters at bounds; Hessian PD (0.24-1.4e4)". In §6, drop it from the exception.
    * **Severity:** L.

33. **§3.3 stage-3 row, b = 1 on deviations held at 0.**
    * **Source:** P3 `results.md` set-up (`bias_adj_y = 1`). By the document's own §2.3 inference (item 5 in section 2), the 8 recruitments held at 0 are predicted at exp(-0.18) = 0.835 of the curve. Stage 3's B0 and depletion carry this, by an amount not measured. §6 mentions b = 1; §3.3 does not.
    * **Corrected:** add under the table: "stage 3 used b = 1 for the 8 deviations held at 0 (16.5% below the curve; effect on B0 and depletion not measured)".
    * **Severity:** L.

34. **§3.1, P1's one-line summary.** See item 4a in section 2. Applies also to §5.5.
    * **Text:** "holds for the ar5 basis only".
    * **Source:** P1 `fit-table.csv` against B0 2,305,310 (sigma_R 0.6) and 2,260,518 (estimated).
      * The estimated half of P1's summary ("about 3% at r >= 40") also holds for ar9 r = 40 (-3.0%); only the B-spline breaks it (+26.6%).
      * The document's table leaves out the sigma_R-estimated r = 20 fits, which shift most: ar5 +24.0%, ar9 +2.9%, B-spline +147.7% (sigma_R 1.18).
    * **Corrected:** "... holds for the AR(1) bases; the B-spline breaks it (+27% at r = 40, +148% at r = 20, sigma_R estimated)". In the §5.5 "used" cell: "+9-32% with sigma_R 0.6 at r = 20-40; -3% to +27% with sigma_R estimated at r >= 40, up to +148% at r = 20".
    * **Severity:** W and L.

### 1d. State space and MCMC (sections 3.4 and 4)

35. **§4.3 "Extensions", size of the state-space latent vector.**
    * **Text:** "With a state-space formulation it is about 28 x T."
    * **Source:** the paragraph is about WCPO, which has 40 ages (P3 `results.md`: "268 steps, 15 fisheries, 40 ages"). The 28 ages are io-yft's (P2).
    * **Corrected:** "about 40 x 268, about 10,700 states (e)".
    * **Severity:** N.

36. **§4.2 and §4.3, WCPO warm-up pace.**
    * **Text:** "about 10-30 s per warm-up iteration"; "days at this pace (e)".
    * **Source:** P4 `results.md`: "~10-30 s per warm-up iteration early on (50 iterations in ~25 min; 150 in ~106 min)".
      * That is 42 s on average over 150 iterations, and about 49 s for iterations 50-150. The inferred number of gradients per iteration rises to about 1,000-1,200.
      * At 30-49 s, 1500 iterations take about 12-20 h per chain, with the chains running in parallel. That is not "days".
      * The post-warm-up pace was not measured.
    * **Corrected:** "about 30 s per iteration over the first 50, 42 s on average over 150"; §4.3: "about 12-20 h if the warm-up pace held (e); post-warm-up pace not measured".
    * **Severity:** N.

37. **§3.4, second table and the "20-30 times" sentence.**
    * **Source:** P2 `output/table.csv`.
      * The table's state-space column has log F random (k = 15T) and compression off. The "one random process" column has F fixed.
      * The ratios in the text, 0.065/1.5 s and 0.14/4.2 s, use state-space F-fixed values that are not in the table; the ratios themselves are right (23 and 30).
      * A reader comparing the table's own columns gets 13-18x.
    * **Corrected:** label the column "state-space, log F random, compression off" and add the F-fixed values to the table.
    * **Severity:** L.

38. **§3.4, first table, exponents.**
    * **Source:** P2 `output/exponents.csv`.
      * The current form's 2.03 covers F fixed over T = 256-1000 (3 sizes).
      * The current form's outer iteration was measured at 1.75 (0.35-3.16), not "about 2"; the objective and gradient exponents were 1.96 and 2.00.
    * **Corrected:** "about 2 (objective 1.96, gradient 2.00; outer 1.75, wide interval; T = 256-1000)".
    * **Severity:** L.

39. **§4.2, io-yft metric.**
    * **Text:** "(io-yft's metric: eigenvalues 0.59 to 1.0e5)".
    * **Source:** this is V's 304-parameter run (V Task 3). RUN's metric had eigenvalues 0.34 to 8.0e4.
    * **Corrected:** "(V's io-yft metric: ...)".
    * **Severity:** L.

40. **§4.3, adapt_delta.**
    * **Text:** "adapt_delta 0.8".
    * **Source:** RUN and V say only "SparseNUTS default"; no source states 0.8.
    * **Corrected:** "default adapt_delta".
    * **Severity:** W.

Further optional wording points (P4's in-chain gradient was 0.034-0.042 s; it sampled for about 106 min within the 2 h cap; S's fit times at k = 500 are also extrapolations) are in `notes/`.

## 2. The four specific items

**4a. P1 io-yft B0 shift: "+9-32% across bases" against P1's "+9-18% at sigma_R 0.6, about 3-5% at r >= 40 with sigma_R estimated".**

**Confirmed: the document is right; P1's summary covers the ar5 basis only.** Source: P1 `fit-table.csv` and `ref-fullrank-yft.rds` (snippet `f01`). Each shift is measured against the full-rank fit under the same sigma_R condition: B0 2,305,310 with sigma_R fixed 0.6, and 2,260,518 (sigma_R 0.456) with sigma_R estimated.

* **sigma_R fixed 0.6, r = 20 / 40:**

  | basis | r = 20 | r = 40 |
  |---|---|---|
  | ar5 | +18.4% | +8.6% |
  | ar9 | +31.7% | +17.2% |
  | B-spline | +25.6% | +16.3% |
  | polynomial, random | +27.8% | +12.5% |
  | polynomial, penalised | +31.9% | +12.4% |

  Range: +9 to +32%. The document's "+12%" for the random polynomial at r = 40 is 12.5% (rounding).
* **sigma_R estimated, r = 40:**

  | basis | B0 shift |
  |---|---|
  | ar5 | +2.5% (r = 80: -1.2%) |
  | ar9 | -3.0% |
  | B-spline | +26.6% (sigma_R 0.67) |

  P1's "about 3-5% at r >= 40" is wrong for the B-spline.
* **sigma_R estimated, r = 20** (not in the document's table; see correction 34):

  | basis | B0 shift |
  |---|---|
  | ar5 | +24.0% |
  | ar9 | +2.9% |
  | B-spline | +147.7% |

**4b. WCPO reduced-rank B0 range 670-906k.**

**Confirmed.** Source: P1 `fit-table.csv`.

* The minimum is the B-spline r = 40 fit (670,200; converged, PD, best AIC 8091.1); the maximum is ar5 r = 20 (905,791).
* P1's lower bound of 706k is the penalised polynomial r = 40 (706,932). P1's text omits the B-spline r = 40 fit because it wrote the WCPO paragraph and "Limits" before that fit finished.
* `logs/fits-wcpo.log` shows the B-spline r = 40 fit ran in the **second** queue (lines 181-219, after `FITS-WCPO-DONE` at line 123) and completed. `factual-notes.md` ("comes from the first queue") and P1's "Limits" ("not completed") are both wrong on this point; the number itself is sound.
* For the depletion range, see correction 31.

**4c. `fit-wcpo-ar5-040-fixed-sc`.**

**Contents:** WCPO, AR(1) rho 0.5 basis, r = 40, sigma_R fixed 0.6 (26 fixed parameters), scaled driver, warm start. Source: `.rds` and log, snippet `f01`.

**Convergence:**
* nlminb code 0 in 57 iterations, 858 s at load 3.3.
* Objective 4024.7666; AIC 8101.5.
* Max free gradient 2.6e-4 from a single evaluation, with no restart (unlike every other P1 fit).
* 3 `par_sel` parameters at bounds.
* Schur Hessian PD (0.244 to 1.38e4).
* Inner Hessian smallest eigenvalue 4.32 (condition 891).

**Quantities:** B0 875,526, depletion 0.1855.

**Use in the document:** the §3.3 numbers are correct and the row is labelled as outside P1's tables, so the use is correct. The overstatement of its gradient quality is correction 32.

**Not drawn in the document:** at the same sigma_R 0.6, this basis gives B0 876k against 751k for the quarterly all-free fit (P3 stage 4), about +17%. That matches the upward shift at fixed sigma_R on io-yft. It also has a well-conditioned inner Hessian at sigma_R 0.6, as PY does with sigma_R estimated.

**5. The b = 0 inference for a deviation fixed at 0.**

**Confirmed correct, including "in every mode".** opal at b69f483b (`R/recruitment.R`, `get_recruitment()`) computes `rec = alpha S / (beta + S) * exp(rdev - bias_adj * 0.5 * sigma_r^2)`.

* **The correction's purpose:** it makes recruitment mean-unbiased about the stock-recruit curve, E[exp(rdev - b sigma_R^2/2)] = 1. In R's linear-Gaussian derivation (`review.md`, line 51) this holds when b = Var(rdev-hat)/sigma_R^2 = 1 - SE^2/sigma_R^2.
* **Integrated or sampled deviations (Laplace, MCMC):** these vary with variance sigma_R^2, so b = 1.
* **A deviation fixed at 0 is not a random variable in any mode.** Its variance is 0, so b = 0/sigma_R^2 = 0, and only b = 0 puts its recruitment on the curve. With b = 1 it is exp(-sigma_R^2/2) = 0.835 of the curve at sigma_R 0.6.
* **Methot-Taylor route:** a deviation with no information has SE = sigma_R, so b = 1 - 1 = 0. This agrees with R's toy model (mean b 0.011 in uninformed years).
* **Under the map formula of §5.3:** a fixed deviation's row of B is zero, so sigma_R^2 diag(B B') = 0 gives the same answer.
* **Proviso:** the inference assumes opal's convention that the curve is mean recruitment, which is what b = 1 for integrated deviations implies.

The document's wording (§2.3: "needs b = 0 in every mode"; §5.3: "0 for a deviation fixed at 0"; §6: "an inference from theory") is right. Its consequence for P3 stage 3, which used b = 1 on its 8 held deviations, is correction 33.

## 3. The recommendation (check 6)

Each item in §5.2-5.4 cites evidence that exists. No item contradicts a measured result, after these corrections:

* **WCPO fix:** per year is the evidenced fix; fixing sigma_R is only conditionally converged (corrections 1 and 7).
* **Divergences:** the attribution of divergences to NaN catch is unsupported (correction 9).
* **Unlabelled estimates:** two are flagged (correction 10).

These points were checked and hold:

* **Compression:** on for the dense form, per-build and off for sparse (§5.2 item 5, §5.3 item 1). Consistent with P2 and factual notes.
* **Window option:** not claimed to fix convergence in §5.3.
* **State space:** stays optional, gated on a prototype with known-catch harvest rate and the cap (§5.4). Consistent with P2's unmeasured main risk.
* **Effort figures:** P1's 3-4 weeks and P2's several weeks are labelled as estimates (§6).
* **Multinomial rewrite:** -25% WCPO tape (P3 `lik` row: 2,160,055 lines, -25%).
* **Harvest-cap target:** "at most 5% tape" is the user's decision (`STATUS.md` 2026-12-19 00:30; `issue-draft-1b`).
* **Ramped models:** "move B0 by 2-9%" (§2.3: 1.9-9.2%).

## 4. Figures (check 7)

All 14 paths listed under "Figures to include" exist on the branches named: 10 on `claude/opal-engine-study`, 4 on `claude/opal-milestone-1-io-yft-re-mcmc` under `output/fig/`.

## 5. Superseded claims (check 3)

* No superseded claim is repeated: no k^1.5, no "1000 random effects workable", and V's MCMC conclusions appear only as overturned.
* Phase-2 changes to earlier conclusions are stated in the "What changed" table.
* One inaccuracy in how the document describes `stage-1b-notes.md` (correction 11).

## 6. Could not check

* **§5.2 item 2,** "`simulate()` errors for every such model on b69f483b": no study-branch file shows it. It rests on milestone-1 draft 35, which is not on any sandbox branch read here (`issue-draft-7` cites it).
* **§2.3,** "No current model is affected" (`init_bias_adj_a`): not opened (`init-bias-adj-check/`).
* **The 300-400 step horizon and the "15-70 iteration" range:** the project's horizon, not a study measurement. The arithmetic from them is consistent.
* **Post-warm-up NUTS pace on WCPO, and the effect of 4 chains on the in-chain gradient:** not measured by P4.
* **P4's NUTS log** has no timestamps, so its pace comes from P4's text only.
