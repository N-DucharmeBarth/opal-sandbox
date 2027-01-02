# Final review and revision: South Atlantic albacore report

Independent review of `case-studies/satl-alb/vignettes/satl-alb-ss3-to-opal.qmd`, 2026-12-26 (UTC), after the
final draft. Only the `.qmd` was edited (and rendered: HTML and PDF, no errors). No script, cache, test,
model file or README was changed, and no model was run. Checked against: the six caches in
`vignettes/data/`, scripts 02-04 and `ss3-model-functions.r`, the README, the reference tables, SS3's
`Report.sso` of step 07, the SS3 3.30.23.1 source (`SS_popdyn.tpl`; also `SS_selex.tpl`, `SS_expval.tpl`
and `SS_objfunc.tpl` of tag v3.30.23.1 and ADMB's `posfunc.cpp`, read from their public repositories), opal
v0.2.9001 (`R/dynamics.R`, `R/selectivity.R`, `R/likelihoods.R`, `R/model.R`, `R/functions.R`,
`R/opal-reference-points.R`, `NEWS.md`, `dev/DESIGN.md`), `shared/ss3-to-opal/opal-test-variants.R` and
`shared/benchmark/`. `opal_estimates()` and `opal_msy()` were called on the stored fits O1, O3 and O4.

All numbers that come from caches are still inline R code.

## 1. Factual errors (corrected)

| # | What the draft said | Evidence | Change |
|---|---|---|---|
| 1 | "opal gives none [standard errors] for O1 ... and O3"; caption of the fits table the same | `opal_estimates()` on the stored O4 fit also returns `NA` for all 94 ("Hessian ... not positive definite") | Text and caption now say that opal gives none for any of the fits, with the reason for each |
| 2 | "Parameters on a bound: 9 in O1 ... O3 and O4 have 10 and 2 more that the data do not determine" | The cache has two counts: on a bound (O1 9, O3 5, O4 6) and without curvature (0, 10, 2). The sentence mixed them | Both counts given for each model |
| 3 | SS3 "43 s, most of it for the standard errors, which SS3 calculates for more quantities" (summary); "Different numbers of derived quantities" | `settings$n_se`: SS3 461, opal 369. The counts do not explain 38 s against 0.9 s | Causal clause removed. The bullet now says the counts are similar and do not explain the difference in time |
| 4 | At SS3's estimates of step 07 "96% is taken at most, which is at SS3's own limit" | The limit is 95%; 96.3% is what opal takes because it does not cap. SS3 caps these two age classes (1990, 1994) | Reworded: just above SS3's limit, which SS3 applies there |
| 5 | "If opal is changed": a limit by age "needs a decision on whether opal should cap ... opal issue 351 already covers a cap" | `dev/DESIGN.md` of v0.2.9001 (decisions of 2026-12-22, lines 398-411, 1005, 1024) already has a cap on the largest harvest rate at age summed over fleets, a penalty on the same quantity, and a report of catch not taken, for stage 1b. It also describes catch weight derived from each fishery's catch on the age-by-length grid (line 443) | Both bullets rewritten to say what the design document already plans, and that this stock can serve as a test case |
| 6 | "Both programs take the same numbers at age" | Same formula, but F_f differs because the vulnerable biomass uses the fleet's weight at age in SS3 (`sel_bio`) and the population's in opal | Reworded; rows for the harvest rate and the index in weight added to the equations table |
| 7 | "`opal_msy()` refuses O1" | It refuses O1 and O3 ("Biologically invalid source"), and accepts O4 | Corrected; the reason is given as apparent, since the message does not name the penalty |
| 8 | "Each step makes one change"; "The reason for each change is opal" (implied) | Step 01 corrects data; step 07 also bounds the widths and drops the plateau; the penalty weight of step 06 is a choice | Said so at steps 06 and 07 ("our choice") |
| 9 | "All 68 yearly values of status" | 68 years (1957-2024) for each of two series, all inside (recomputed: 68 and 68) | Reworded to say which years and series |
| 10 | NEWS "lists them under Known problems" | It lists catch and observation timing and analytic catchability; an initial catch is not named there | "most of them" |

### Equations of the two differences, checked term by term

* **Selectivity by length.** opal: `get_selectivity()` returns `t(pla) %*% sel_at_length` only; `get_length_like()`
  uses `catch_ya %*% t(pla)`; `weight_fya_mod` is one vector for all fleets and is used by `do_dynamics()` and
  `get_cpue_like()`. SS3: `Make_FishSelex()` gives `sel_num(a) = ALK(a) . sel_l` and `sel_bio(a) = ALK(a) . (sel_l * wt_len)`,
  so the fleet's weight at age is their ratio; `Get_expected_values()` uses `N_a * sel_a * ALK(a,l) * sel_l(l)`. The table
  in the report is right. The test code does what the table's right column says.
* **Harvest limit.** opal: `F_f = catch / sum(N * sel * weight)`, penalty `posfun(1 - sum(F_f), eps = 0.001)`, about
  1000 x^2 above the limit, numbers `N * (1 - hrate)` not capped. It reproduces the 70 units at O0 (sums 1.157, 1.135,
  1.124, 1.104). SS3: fleet rate capped at `max_harvest_rate` through ADMB's `posfun` (penalty 0.01 x^2), then the share of
  each age summed over fleets capped the same way; the objective uses `(1 + 1000 P / (1000 + P))^2 - 1`, about 2 P, times the
  weight. The table is right; a row with the size of the penalties was added, because it explains why SS3's default weight
  lets catch go untaken (an excess of 0.5 costs about 0.005 units).
* **New, from the source:** in SS3 each fleet's expected catch (`catch_fleet`) is calculated before the cap on an age changes
  `catage_tot`. So expected against observed catch shows the cap on a fleet only. At step 07 the age cap acts in 1990 and 1994
  (uncapped 96.2-96.3%), while expected catch equals observed (`least_taken` 0.999995). The report now says this, as our
  reading of the source.
* **New:** opal's sum binds early for a second reason. With selectivity by length no age is fully selected (largest
  selectivity at age in SS3 step 06: 0.70, 0.65, 0.55, 0.68, 0.83; in O3 0.27-0.46 for fleets 2-5), so a full rate of 1 is far
  from taking all fish of an age. Added with inline code.

## 2. Claims that were stronger or weaker than the evidence

* **SSB0 agreement of the rebuilt model.** The README (A2) says the maximum bias adjustment was tuned to SSB0. The report
  presented 119.4 against 119.1 kt as a result. Now said in the summary and in the comparison section.
* **Likelihood level of the rebuilt model.** "because it depends on constants that are not printed" is an inference;
  now "probably", with the size (22.6 units) and a pointer to what still differs.
* **Fits of the opal models.** All starts begin at SS3's estimates and differ only in B0. This was not said. The report
  now says so in the fits section and again for O3L and O3La, whose closeness to SS3 it qualifies.
* **Convergence of the test fits.** The gradients of O1a (0.005), O3L (0.06) and O3La (3e-4) were not reported; O3L is
  above the script's own check of 0.05, which does not cover it. Added; O3L is described as not fully converged.
* **O4** has a second solution 26 units worse with 16 kt less SSB0; the draft gave the units only.
* **Jitter of steps 06 and 07.** "No run is better" now carries the limit of 24 and 8 starts close to the initial values.
  The solutions near 13 kt are marked as earlier runs that are not kept (source: the first review).
* **Step 07.** Added the split that the numbers already support: about 7 of the 20 kt depend on taking the whole catch.
  The explanation of the small SE of SSB0 is now "probably".
* **Standard errors.** "somewhat too small ... The true uncertainty is larger" is kept in substance ("too small, but
  probably not by much").
* **Benchmark.** "because of opal's harvest limit" is now "which we attribute mainly to"; added that this is one small
  model and no general ranking, and that 0.36 of opal's 0.47 GB is R with its packages.
* **Limitations list.** Effects are differences between two fits; those of points 3 and 4 are below a standard error.
* **Tests section.** Added that there may be differences we did not find, and that the comparison at SS3's estimates
  (0.6%, 0.11 units) is the main evidence for the equations.

## 3. Style

Citations that rendered badly in the PDF ("in ICCAT [1]", "[3.30.23.1; R. D. Methot ...]") rewritten. "Full harvest
rate" and the labels O0, O1 and O3 are explained where they first appear. Loose paragraphs after the fits table are now
four labelled ones (starts, bounds, convergence, standard errors). A sentence that began with a number, a duplicated
statement about O1's starts and a few fragments were rewritten. Length: the PDF's text has about 8,100 words against
7,400 in the draft (16 pages against 15), after a round of cuts. The increase is the added caveats, the source references
and three table rows; the structure is unchanged.

## 4. Not verified

* Printed values (SCRS/2026/156 Table 3, SCRS/2026/010 Table 2, DP tables): compared with the extracted tables in
  `model-files/reference/`, not with the PDFs, which are not in the repository. No such value was altered.
* The solutions of step 06 near 13 kt and "about 40% of a fleet's catch": only in the first review (17,122 of 29,173 t
  in 1987); those runs are not in a cache.
* The sensitivity of the conditional standard errors (factor 2.7, less than a tenth of a standard error): from STATUS.md;
  the script exists but was not rerun, and it covers O1, O3 and O4 only, not the test fits.
* "0.4%" lower recruitment in opal's initial equilibrium: from the first review (0.9957).
* That the age cap in SS3 leaves the fleets' expected catch unchanged is read from the source and agrees with the stored
  runs; it was not tested with a run made for the purpose.
* The reason why `opal_msy()` refuses O1 and O3.

## 5. For the orchestrator or user

1. `scripts/04`: the final `stopifnot()` checks the gradients of O3, O4, O1a and O3a (< 0.05) but not O3L (0.062) and
   O3La. Either refit O3L to a smaller gradient or accept it; the report states the value.
2. Step 07's NLL: `Report.sso` has 316.778 (table), `ss3.par` 316.736 (jitter comparison). The difference is the crash
   penalty of the report phase. It does not affect a statement, but the table's 316.8 and the jitter's `nll_step` differ.
3. `03-build-ss3-bridge.r` passes `seed = i` (25-32 for step 07) and stores `g$seed[i]` (1-8). Harmless, since SS3
   ignores the seed.
4. `length-comp-weights.csv` has 45 years for fleet 3 (the assessment's count), the corrected data 44. The "on average"
   sizes in the O4 bullet use 45, which is right for "the assessment uses".
5. The points under "If opal is changed" now refer to opal's design document. If an issue is written from this report,
   check it against `dev/DESIGN.md` of the current `dev` (the review used the copy in v0.2.9001).
6. README: nothing found that states a fact wrongly; not edited.
