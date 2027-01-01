# Parameter table and fit report (#398): notes

Code: `tmp-311-fit-report` in the fork, on the recruitment trend (`tmp-311-recruitment-trend`), so on parts 1 and 2 of #311.
`R/estimates-table.R` (columns, rows, printing), `R/fit-summary.R` (the page), CONFIG-SPEC 5.12a.

**For the project lead, *(proposed)*:**
1. The name `opal_fit_summary()` (`opal_report()` and `opal_fit_report()` exist).
2. The size of the stock is on the page, as the issue asks, but last. The decision of 2026-12-31 (summaries show diagnostics, not
   management quantities) would leave it out. Taking it out is one line.
3. The issue also asks for fishing mortality. It is left out, because there is no average F before stage 3.
4. "Very uncertain": a standard error above the estimate itself, for values that can only be positive and are no share between 0 and 1.
   Half the estimate was the first try: on the yellowfin model it named most `theta` and plateau fractions, 25 in all.

**Other choices:**
* Gradient and bounds by the rules of `opal_check()`, not those of `get_par_table()` (1e-4 and 2.5% of the range).
* The gradient is on the engine's scale. Nothing is evaluated for it: it comes from the `sdreport`, else from the fit.
* Without a configuration a fixed element is called `par_sel (place 2)`, because `par_sel[2]` is the second estimate.
* The first 20 columns of `opal_estimates()` are unchanged, and so are its default rows.
* An unchecked fit with `se = FALSE` has no gradient. The page then says that it does not know, and not "None".
* Fixed elements with the same label (a creep for each season of an index on 0.2.0's engine) get a number.
* `opal_par_index()` now works on the new engine too.

**Checked:** every element once, by the engine's map, with shared, fixed and random elements, on both engines and for a fit without a
configuration; bounds and gradient against the engine's; each option; printing; every old test of `get_par_table()` has a counterpart.
21 deliberate errors: 20 noticed, and the last (attention from the shown rows only) after a new test.
