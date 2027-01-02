# Atlantic bigeye: independent review and revision of the report

Reviewed: `case-studies/atl-bet/vignettes/atl-bet-ss3-to-opal.qmd` against the caches in `vignettes/data/`, scripts 03 and 04,
`shared/benchmark/`, the stored opal fits, the SS3 control and starter files, `SS_popdyn.tpl`, opal 0.2.9001 (`R/dynamics.R`,
`R/likelihoods.R`, `NEWS.md`) and `shared/ss3-to-opal/opal-test-variants.R`. Edited: the `.qmd`, and one line of
`case-studies/atl-bet/README.md`. Nothing else was changed and no model was run. The report renders (HTML and PDF, exit 0);
the PDF pages were checked as images after the last edit.

## 1. Factual errors (corrected)

1. **Step 04, shares of the quarters.** The text said the assessment has "fixed shares of the quarters". They are estimated:
   `RecrDist_month_4/7/10` have phase 2 in `00-rebuild/control.ss` and standard errors in the printed table
   (`parameters-scrs151-table5.csv`). Section 8.1 item 4 already said "estimated". Now: "shares of the four quarters that are
   estimated but the same in every year".
2. **SS3's standard-error time was presented as "partly extrapolated".** From `atl-bet-benchmark.rds`: measured 665 s (38 of
   1,483 derived quantities); added 1,445 x 1.9 s = 2,745 s. The extrapolated part is 76% of SS3's total of 60 min. The
   summary also gave "which SS3 calculates for more quantities" as the reason for SS3's time, but the counts are 1,779 against
   1,484; the time comes from the cost per derived quantity. Now: the summary and section 7 give the measured total (14.4 min,
   new row in the table), the estimate (60 min, range 54 to 63 over the three runs) and the extrapolated share.
3. **The check of the extrapolation on albacore does not transfer.** "For albacore, the same extrapolation was 3% below the
   measured time" is kept, but albacore's temporary file is 1 MB (`satl-alb-benchmark.rds`) against 6.7 GB here, and 0.08 s
   against 1.9 s per quantity. The text now says so and that the estimate assumes an equal cost per quantity.
4. **"random starts (start values moved by 10%)"** (report, and README "Jitter: ... moved by 10%"). The scripts set SS3's
   jitter option to 0.1; that is not a 10% change of the values. Both now say "SS3's jitter option, set to 0.1". See 4 below.
5. **Lengths with several modes: "fleets 22 to 25".** In the figure fleet 25 has one mode and is fitted well. Now "22 to 24".
6. **"Much of opal's time goes into starting R and setting up the model, which happens once per model."** The share is 54%
   (now inline); "once per model" is not shown by the benchmark (part of it is a tape made inside `opal_fit()`) and is removed.
7. **Parameters paragraph.** "Besides these, the data do not determine 0 (O1), 2 (O3) and 0 (O4) parameters. In O1 all but
   one of them are the widths ..." read as if the widths were the undetermined parameters (of which O1 has none). Reordered.
8. **"The best of the 6 starts differ by less than 0.02 units"** (O1): all six starts are within 0.014 units. Reworded.
9. **Step 08.** "SS3 then has a limit" read as a fixed property of SS3. The 0.95 is `max harvest rate` in our control file
   (F method 1); the limit is on catch over selected biomass per fleet and on the total per age (`SS_popdyn.tpl`, 1312 and
   1347). Reworded accordingly.
10. **"opal itself is not changed"** stood next to "we changed opal in memory" (summary and section 6). Now: opal is used as
    released; the test replaces functions in memory and the installed package is not changed.

Checked and found right (no change): all inline numbers; the step-to-step and standard-error statements of section 3; "most
curves cover fewer ages" (19 of 25); the 14 widths of SS3 step 09 near their bound against O1's 14; the half-width formula
and prior conversion; opal's penalty (`posfun(1 - sum_F)`) and the test variants; the Dirichlet-multinomial cap `1 + theta`;
issues 305, 351 and 352 (titles read from upstream); the order of the items in 8.1; the two pairs of step-09 starts that
differ by exactly 1,000 t in SSB0 (real: one fleet's selectivity has two modes, seen in the par files).

## 2. Claims: understated or overstated

* **Local solutions against the differences interpreted (section 3.1, rewritten after the table).**
  - Step 04 is the weakest point and was only mentioned in brackets. Its best solution was reached only from the solution of
    step 05; the other three runs are 9.4 to 14.6 units worse and 7 to 9 kt higher. The changes at steps 04 (-11 kt) and 05
    (+26 kt) are both measured from it. Now stated.
  - In the other five steps a second run is within one unit and 1 kt of the best; stated, as it supports the solutions kept.
  - Changes at steps 04 and 06 to 08 (4 to 13 kt) are the size of the spread (up to 10 kt); the 4.2-unit difference in total
    likelihood between 07 and 08 is below the spread within either step (7 to 8 units). The 08 to 09 change (53 kt, 47
    units) is well beyond it. Stated; the summary bullet and section 8.1 (order of items 3 to 6 "not a firm ranking") follow.
* **Selectivity by age against by length in SS3 (47 units).** Added: 09 has 10 fewer parameters, the starts of either step
  differ by 7 units at most, and 09 reaches the fit with 14 widths at or near the lower bound.
* **O1 against SS3 09 ("This is close agreement").** Replaced by the comparison that supports it: 1.8 kt, no larger than the
  1.9 kt between SS3's own starts.
* **O3 and O3L starts.** The table (1 of 6 "at the best", worst 28 to 29 units) made these fits look less repeatable than
  they are: five of six starts are within one unit and 1 kt; the sixth, the same random start in both, is the outlier. Added.
* **O3 against O3L ("The fit does not decide between the two").** The cache says more: O3's objective is 26 units lower with
  the same parameters, bounds and priors, far beyond the spread of the close starts. The text now says that plainly, notes
  that O3 gets there with many curves narrower than a length bin and 14 parameters on a bound (O3L: 2), and that the case
  for keeping the curve rests on what it represents and on agreement with SS3, not on this likelihood.
* **O3 is not converged like the others.** Its largest gradient is 0.02 and its Newton steps stopped at the maximum of three
  (stored fit). It was only a number in a list; now a short "Convergence" paragraph.
* **Standard errors.** "For albacore the effect was minor" is now "seemed minor", as in that report.
* **Rebuild.** Added that SSB is 3.2% higher than printed on average (at most 6.5%), next to the 2.5% of SSB0.
* **Limitations.** Steps 05 (+26 kt, the largest change before step 09) and 06 (-8 kt) were missing from section 8.1. Added
  as a paragraph after the list. "The splines were chosen for fleets with several [peaks]" stated the authors' reason, which
  we do not know; now refers to the figure.
* **Benchmark.** Added: three runs, medians, ranges; "not a general ratio between the programs".

## 3. Style

Plain rewording of step 02 and 03 bullets, "differ widely", small numbers as words, the albacore report cited by subject
rather than by a section title that the other review may change, the harvest limit said once less. The rendered text is
about 9% longer (8,720 against 7,970 words; 19 pages against 17), nearly all of it in sections 3.1, 5 and 7.

## 4. Not verified

* Printed values (settings table, Tables 5 and 6, page numbers): the PDFs are not in the repository. Compared with the
  extracted csv files and the README only; not altered.
* What SS3's jitter value of 0.1 does exactly: the source file with the jitter code is not in the copy available here. The
  wording now only names the option and its value.
* That SS3 reads its temporary file once per derived quantity: from the benchmark's script comments and timings, not from
  ADMB's source.
* "3% below the measured time" for albacore: stated in `shared/benchmark/README.md`; the run behind it is not in a cache.
* "In the assessment ... changes three knots of a spline" (step 02): README A10 only.

## 5. For the orchestrator or user

* Section 7 now reads `../../satl-alb/vignettes/data/satl-alb-benchmark.rds` for the size of albacore's temporary file. If a
  dependency between the two case studies is unwanted, replace `alb_tmp` by the typed value (1 MB).
* `shared/benchmark/README.md` and the script's comments could say what the 3% check was and that its temporary file was
  1 MB. A measured SS3 run with all quarters for bigeye (about an hour) would remove the extrapolation altogether.
* Step 04 would deserve more starts (its best solution was found once, from a neighbour), and O3 more Newton steps or a
  refit; both need model runs, which this review did not make.
* `tests/` were not run; no test reads the report's text.
