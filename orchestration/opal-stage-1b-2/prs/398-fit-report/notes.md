# Parameter table and fit report (#398): notes

Code: `tmp-311-fit-report` in the fork, on the recruitment trend (`tmp-311-recruitment-trend`), so on parts 1 and 2 of #311.
`R/estimates-table.R` (columns, rows, printing), `R/fit-summary.R` (the page), CONFIG-SPEC 5.12a.

**For the project lead, *(proposed)*:**
1. The name `opal_fit_summary()` (`opal_report()` and `opal_fit_report()` exist).
2. The size of the stock: **decided 2027-01-02, not on the page.** Commit a48045ae is taken back; the last line names `get_ssb(fit)`, and for a
   fit of 0.2.0's engine, which `get_ssb()` refuses, `plot_biomass_spawning(fit)`.
3. Fishing mortality, which the issue asks for too, is not there either.
4. The limits for "very uncertain", below.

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

## After the review (`review.md`, `triage.md`)

* `start` is where the optimiser began: `opal_fit(start = )`, or for a fitted object its estimate before. The fit keeps the latter as
  `diagnostics$optimisation$continued_from` (new, only for a refit).
* A Hessian that is not positive definite: the parameters that `opal_check()` stored, by name. "None" is printed only after a check that passed.
* Very uncertain: above the estimate (positive values), 0.3 (shares), a quarter of the grid (`l50`, `peak`). Named on Opakapaka: nothing.
  Refined yellowfin model on both engines: nothing. Default yellowfin model: five, theta of a fleet with one sample and four
  widths `l95_minus_l50` whose error is above the value. The reviewer's `fleet_09:plateau_fraction` is of another yellowfin fit.
* Fit to the data: SD of the standardised residuals and estimated extra SD by index; variance of the standardised mean sizes and theta by
  fleet. On both engines. The two differ on yellowfin by the 69 samples without catch, which 0.2.0's engine compares with equal proportions.
* Steepness, natural mortality and sigma_r where fixed; selectivity off the page with its number; no shares of the objective; the first
  sentence of a message on standard errors; numbers as in the table; years for 0.2.0's engine; unused places of `par_sel` not counted.
* 18 deliberate errors, the reviewer's six among them: all noticed.
* The yellowfin page is that of the refined model of `io-yft-new-interface`, fitted on the new engine.

## Final head: 30ad1c9d, 2027-01-02

Whole suite on this head: 233 files, 58,121 checks, 0 failures, 1 error in `test-mcmc-processes-v7.R`, which needs an installed opal and
passes against one. `R CMD check` without tests and vignettes: no error or warning, the 2 older notes. `io-yft-new-interface` rendered on
8d09b1ea, one commit before. The suite on that commit found an error of the table for a model without a fixed effect, fixed in 30ad1c9d with
a test. `dev/vignettes/opakapaka.qmd` and `bet.qmd`, changed from `get_par_table()` to `opal_estimates()`, were not rendered.

**After that:** two lines under the heading of the fit to the data and a paragraph in the help say what a value above or below 1 means, and that
`opal_osa()` is the test. Text only, so the tests of the report and the gate were run again and not the whole suite.

## Second look of the reviewer: A and B

* **A:** `at_bound` of `opal_estimates()` comes from the gradient that `opal_fit()` stored when there is neither a check nor an `sdreport`, so an
  unchecked fit marks an estimate on its bound. "None found" stands only where bounds and gradients were looked at.
* **B:** without standard errors the page says that uncertain estimates cannot be named and, when an estimate at its bound is the reason, how to
  get them (fix it at the bound and fit again). The test does just that.
* A test of the line of an index with an estimated extra SD. Five deliberate errors, all noticed.

**Head b129c427, 2027-01-02:** whole suite 233 files, 58,137 checks, 0 failures, the known error in `test-mcmc-processes-v7.R` (needs an installed
opal; passed against one on 30ad1c9d). `R CMD check` without tests and vignettes: the 2 older notes.

**After taking out the size of the stock:** the tests of the report, the table and the gate, and `R CMD check` (the 2 older notes), not the whole suite.

**Parts 1, 2 and the trend merged in** after Gemini's reviews, with #452 to #454: head 55858506.

## Final head: 14fd1406, 2027-01-02

Whole suite on 55858506: 244 files, 59,834 checks, the two failures in `test-selectivity-units.R` described in `../311-tables-plots/notes-2.md`
and the known error in `test-mcmc-processes-v7.R`. 14fd1406 differs from it in those two expectations only; the file passes there (143 checks).
On 14fd1406: `test-mcmc-processes-v7.R` passes against an installed opal, and `R CMD check` without tests and vignettes gives no error or
warning, the 2 older notes. Opakapaka and yellowfin fitted again for the two pages in `pr-draft.md`: only the unit of `B0` of Opakapaka is new.
`dev/vignettes/opakapaka.qmd` and `bet.qmd` were still not rendered here; the reviewer ran their chunks without an error.

## Final heads with the chain before them, 2027-01-02

312-osa 32078bb4 (#452, #453 with its fix, #454, part 1, residuals of #312) merged in: part 2 **33efb72b**, trend **8b63daa0**, #398 **818bf5d9**.
Conflicts in the gate's table and `test-spec-301-gate.R` only. On 818bf5d9, which contains all:

* whole suite: 246 files, 60,084 checks, 0 failures; the known error in `test-mcmc-processes-v7.R`, which passes against an installed opal;
  `test-osa-v7.R` passed in the suite, so its test that depends on the load of the machine did not fail;
* `R CMD check` without tests and vignettes: no error or warning, the 2 older notes.

The reviewer has nothing left to fix (reviews on `claude/opal-311-review`, acd95ff3). The three texts are in their final form. Not rendered here:
`dev/vignettes/opakapaka.qmd` and `bet.qmd`. Open: the plots in the `new-engine` article, in whichever pull request is merged second.
