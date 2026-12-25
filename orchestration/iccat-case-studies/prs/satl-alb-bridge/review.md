# Review: South Atlantic albacore, bridge from SS3 to opal

Independent review, 2026-12-25 (UTC), of commit `3beba577`. Paths are relative to
`case-studies/satl-alb/`; "qmd" is `vignettes/satl-alb-ss3-to-opal.qmd`. Test runs were made in a
scratch copy; no committed file was changed.

**Result: 2 blocking, 7 should-fix, 9 minor.** The conversion itself is right: I rebuilt O0 and it
agrees with SS3. The two blocking findings are explanations in the report that test runs contradict.

## Blocking

### 1. O3's difference from SS3 step 06 is not only the treatment of length within an age

* **Where:** qmd 413-415 ("so the cause is the treatment of length within an age"), 456-460 ("Effect
  here: 69.7 instead of 29.1 kt"), executive summary (qmd 112-118), README "The bridge and the opal models".
* **Evidence:** O3 also sits on opal's penalty on the **sum** of the fleets' harvest rates (sum 1.00 in
  1987, 1992 and 2001), while no age class loses more than 54% (`max_age_taken` 0.537). SS3 has no limit
  on that sum: in step 06 it is 1.08 in 1987, with at most 69% of an age class taken.
  I refitted O3 with a copy of opal 0.2.9001 in which only the penalty is changed, to SS3's rule
  (summed harvest rate at each age at most 0.95):

  | Model | NLL | SSB0 (kt) | SSB2024 (kt) | Largest share of an age taken |
  |---|---|---|---|---|
  | SS3 06 | | 112.4 | 29.1 | 0.69 |
  | O3 as reported | 1805.2 | 163.8 | 69.7 | 0.54 |
  | O3, limit by age | 1791.0 | 147.6 | 53.5 | 0.96 |
  | O3, no penalty (not feasible) | 1781.5 | 138.3 | 42.8 | 8.96 |

  Two starts (B0 x 1.15 and 1.4) agree. So 16 of the 41 kt come from the form of the penalty and about
  24 kt from the rest. O1 with the same change gives 49.4 kt (reported 50.4, SS3 49.0), so the penalty
  is most of O1's small difference too.
* O0 cannot support the "so": its comparison leaves out the penalty, which is 70 units there.
* **Fix:** give both causes with their sizes, change the "effect" of gaps 1 and 2 in qmd 456-463, and
  correct the summary and the README. If the test with a changed opal is reported, label it as such.

### 2. The "second solution" of step 06 leaves out catch, so the conclusion drawn from it is wrong

* **Where:** qmd 264-271 ("Once the whole catch is taken in January, the data therefore hardly tell
  whether the stock in 2024 is at one level or at less than half of it"); qmd 464-465 ("a second solution
  almost as likely").
* **Evidence:** the cache has crash penalties of 0.07 to 0.19 for the three low runs and 0 for the others.
  I reached the same kind of solution (NLL 250.24, SSB0 98.4 kt, SSB2024 13.6 kt; the cached seed 11 has
  250.14, 98.3 and 13.5). In it SS3 takes 17,122 of fleet 1's 29,173 t in 1987, 18,471 of 27,913 t in 1986,
  and less than the catch in 13 years. Restarted with the penalty weight of step 07 (1,000), a run from
  the low region takes the whole catch and ends at 23.0 kt, 1.25 units worse than the main solution.
  With the whole catch taken, I found no solution at 12-14 kt.
* The best of the three low runs in the cache (NLL 249.79) has a larger penalty (0.19) than mine. I did
  not reproduce that run itself, because SS3 seeds its jitter from the clock.
* 16 new jitter runs gave 14 returns and two further minima that the report does not mention: 32.6 kt
  (NLL 249.75, 0.33 worse) and 27.2 kt (250.41). The surface has several minima, not two.
* **Fix:** say that the low solutions do not take the whole catch, which opal always does. Use the penalty
  weight of 1,000 from step 06 on (it changes nothing in the reported solution, where the penalty is 0),
  repeat the jitter, store the expected catch with each run, and rewrite both passages.

## Should-fix

### 3. SS3's harvest limit is described wrongly

* **Where:** qmd 411-412 ("SS3's limit, set per fleet"), qmd 357-360, `scripts/04-convert-fit-satl-alb-opal.r`
  18-19 ("it caps each fleet's rate").
* **Evidence:** with Pope's equation SS3 3.30.23.1 applies the limit twice: per fleet, and to the catch at
  age summed over fleets (`SS_popdyn.tpl`, sections 24.3.3.1.3 and 24.3.3.1.5). Step 07 is **on** the second
  limit: 96.2% of an age class is taken in 1990 (age 8) and 1994 (age 9), the limit is 95%, the penalty is
  not 0, and the largest rate of one fleet is only 0.67.
* "Although no age class loses more than 96%" therefore reads wrongly: 96% is above SS3's own limit.
* **Fix:** describe both limits; the difference to opal is sum over fleets (opal) against each age (SS3).
  Say that step 07 itself is held by SS3's limit in 1990 and 1994.

### 4. Step 07 is three changes, and its effect is given to one of them

* **Where:** qmd 103-107 (summary), 172-176, "Each step makes one change" (qmd 217), title of the step.
* **Evidence:** 07 changes selectivity, the bounds and the plateau, and the penalty weight (1 to 1,000).
  I ran 07 with the weight at 1: SSB0 142.1 kt, SSB2024 **41.8 kt**, against 148.4 and 49.0. So of the
  20 kt rise, 12.8 kt come with selectivity by age and 7.2 kt from making SS3 take the whole catch.
* Step 04 also holds three changes (population grid and its range, tail compression, added constant).
* **Fix:** split step 07 (penalty weight in 06, see finding 2, or as 07a/07b), or state the two parts.

### 5. The standard error of SSB0 in step 07 (3.6 kt) is an artefact

* **Where:** qmd `tbl-bridge` and `tbl-fits`; not commented on. O1, "the same model", has 10.0.
* **Evidence:** step 07 with the penalty weight at 1 has 10.1 kt. The steep penalty, active at the solution,
  fixes the scale. The SE of SSB2024 changes less (6.4 against 8.1).
* **Fix:** a note under both tables; do not present 3.6 as precision.

### 6. O3's fitted selectivity by length is a spike, not "a smooth curve in length"

* **Where:** qmd 416-417; qmd 426-430 ("such as plateau widths").
* **Evidence:** `opal_estimates()` of the stored fit gives half-widths of 0.4 to 1.4 cm for fleets 2-4
  (`ascending_width` 0.53, 0.93, 0.93; `descending_width` 0.39, 0.47, 1.41) on a 5 cm grid. Selectivity is 1
  in one or two length bins and 0 elsewhere; fleet 5 is a step at 120 cm. These widths are among the 10
  "not determined" parameters. SS3 step 06 has nothing like this for the ascending side.
* The reason for the worse length fit is the opposite of the one given: even one 5 cm bin spreads over many
  ages. Figure 5 hides this, because it shows ages only.
* **Fix:** correct the sentence, say that O3 is degenerate, and add O3's curves at length (or a sentence).

### 7. The account of parameters on bounds in O1 is wrong

* **Where:** qmd 426-427 ("all of them widths, final levels or plateaus of the narrow curves of fleets 1 to 4").
* **Evidence:** the nine are six widths (fleets 2-4), the final levels of fleets 1 and 2, and the **width of
  fleet 5's logistic** (0.1 years). No plateau: it is fixed. The six widths do match SS3 step 07.
* **Fix:** name them as above.

### 8. opal withholds the standard errors that the report gives

* **Where:** qmd 428-429, `tbl-fits`, `fig-fits`; `scripts/04-convert-fit-satl-alb-opal.r` 183-198.
* **Evidence:** `opal_estimates()` returns `NA` for every standard error of O1 (parameters at a bound) and O3
  (Hessian not positive definite), and says why. The script computes its own, with 9 (O1) and 15 (O3)
  parameters held. That they are conditional is said; that opal refuses them is not. For O3 they also
  depend on the penalty (finding 1).
* **Fix:** say so next to the table. For O3 consider leaving out the SE and the band.

### 9. The tests compare the cache with itself

* **Where:** `tests/testthat/test-satl-alb-bridge-opal.r` 32-41 ("opal reproduces the last SS3 step").
* **Evidence:** both sides, including the "SS3" series, are read from `satl-alb-opal-cache.rds`. The test
  would pass if step 07 were rerun with another result. Only the NLL ties the SS3 files to the cache.
* No test covers O3, O4 or the harvest limit, on which the main conclusions rest.
* **Fix:** read SSB and length likelihoods from the committed `07-age-selectivity/Report.sso`, and SSB from the
  report inside the stored O1 and O3 fits. No opal is needed for that.

## Minor

10. qmd `tbl-rebuild` against `tbl-bridge`: the rebuilt model has SSB2024 23.5 kt and status 0.96 in one,
    24.1 kt and 0.99 in the other (end and start of 2024). Say so in `tbl-bridge`. The SE beside the
    end-of-year value (7,590) is that of the start of the year.
11. qmd `tbl-fleets`: "length samples are those used by the assessment" gives 44 for fleet 3; the published
    set has 45. The sample of 1988 disappears with the duplicates. Also not mentioned at step 01.
12. qmd `tbl-o0` leaves out the indices, which agree (SS3 -150.10, opal -150.06 without its constant). Add them.
13. O3's MSY has a caveat, but SSB2024/SSBMSY 1.80 depends on the same calculation and has none; the
    README table has no caveat at all.
14. O2 has a gradient of 0.30 and is not converged; the report quotes it without saying so.
15. `scripts/03-build-ss3-bridge.r` 24-25: "up to half of fleet 5's catch" is 56% in 1990 (753 of 1,693 t).
16. Jitter counts cannot be reproduced, because SS3 seeds from the clock (known, `ss3-model-functions.r` 60-62).
    The report should say so where it gives the counts.
17. Test file line 19: "the report omits SS3's small bound penalties" does not hold for step 07, where the
    report's total (316.778) is above that of `ss3.par` (316.736).
18. The PDF has large white areas on pages 6 and 9. In Figure 7, O0 cannot be told from SS3 07 and O1.

## Checked and found right

* **SS3 steps.** I compared control, data, starter and forecast files of all consecutive steps. Each has the
  described changes and no others, apart from finding 4. Step 07 starts from a par file, as the script says.
  Without that start it reaches the same minimum (316.736).
* **Conversion.** O0 rebuilt from the SS3 report: SSB within 0.41% (1956-1969) and 0.08% (from 1970), numbers
  at age within 0.43% in 1956 and 0.08% in 1990, selectivity within 5e-6, length likelihoods within 0.08
  units per fleet, indices within 0.07 per series. 153 index values and 205 length samples in both. No priors.
  Natural mortality, weight, fecundity, bias adjustment, bounds and weights are as described.
* **1956.** The explanation holds: opal's recruits in the initial equilibrium are 0.9957 of SS3's (0.4%). For
  the oldest ages the ratio is 0.9968, because the two use initial F in slightly different ways.
* **opal's source.** Selectivity by length is reduced to one value per age (`get_selectivity()`,
  `R/selectivity.R`); lengths use one distribution per age (`get_length_like()`); catch uses one weight at age
  (`R/model.R`). The effect of the weight is large: SS3 step 06's own selectivity and recruitment, run forward
  with the fleets' weights, give SS3's SSB within 0.24%; with the population's weights SSB2024 is 20.4 kt, not
  29.1, and one age class would lose 121%.
* **The penalty.** It acts on the sum of the fleets' rates and the capped value is not used (`do_dynamics()`,
  `R/dynamics.R`), as the report says. opal's own `dev/DESIGN.md` describes the same problem (#351).
* **"Not available" list.** Agrees with opal's source and with "Known problems" in its NEWS.
* **Comparison with the printed status.** All 68 values of both series are inside the printed intervals.
* **Running it.** Script 04 runs in a clean copy of the committed files with the stored fits, and gives the
  committed cache (tolerance 1e-6). All 39 checks of the test file pass.
* **Notices.** "Not the ICCAT assessment" is clear in the report, README and scripts. I found no wording that
  reads as management advice.

## Not checked

* Full reruns of scripts 02 and 03, and opal refits of O1, O2 and O4 with the original opal.
* O4 beyond its stored numbers, the bibliography, and the HTML version's layout.
* Whether other minima exist for step 07 beyond the eight stored jitter runs, or for O3 beyond its starts.
* Running on Windows: `parallel::mclapply()` with more than one core fails there, although the scripts choose
  a Windows executable.
