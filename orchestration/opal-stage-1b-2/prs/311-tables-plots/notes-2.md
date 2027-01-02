# #311, part 2: notes

Code: `tmp-311-stock-tables` in the fork, fe6e3370: part 1 (1f7fc37d) + part 2, with the base `tmp-360-302` (44e78fd6) merged
without a conflict, and the line that #302 needs in `.opal_index_fit()`.

* `R/stock-tables.R`: the tables, a builder for each from one numeric pass, so that draws use the same code.
* `R/stock-plots.R`: a frame for each plot and engine; the drawing in `R/plots.R` is shared.
* Renamed, internal until #309: `.opal_v6_recruitment()`, `.opal_v6_selectivity()`.
* Specifications: R44 (details), `table_source`. Gate and its tests: the plots moved.

## Choices, all *(proposed)*

1. `get_selectivity()` has no `by`, and a curve is given once, at the first step for which it holds.
2. Fishing mortality of a fleet is 0 in steps in which it takes nothing, so that the mean of a year counts them.
3. With several removals in a step the harvest rate has a row for each, the catch is added.
4. The band: lognormal from the stored standard errors, never calculated by the plot; the help says how to get them.
5. Recruits of R0 are not drawn with `source = "mcmc"`.

## Checked

* Against 0.2.0's engine at the same parameters, every value: Opakapaka and `io_yft`, biomass, numbers, catch, recruitment, harvest
  rate, selectivity: largest relative difference 4e-14, fishing mortality 6e-12. The data of the six plots are the same.
* By hand: a model with 3 ages and 5 steps; fishing mortality of two fleets with two pulses in a quarter where the cap acts;
  annual summaries of a quarterly model; partitions; draws against a walk in plain numbers.
* 12 deliberate errors, each noticed. One, selectivity at length by partition, was missed at first and has a test now.

## Heads and the whole suite

Part 2: `tmp-311-stock-tables` f75f24de, on part 1 (fd8fcae3). Trend plot: `tmp-311-recruitment-trend` 2eb7eb88, on part 2.

One whole suite for both, on 2f0b42f8 (the trend plot before its last label): 231 files, 57,759 checks, 7 failures and 1 error.
* **7 failures in `test-model-signature.R`, a real finding:** the new name of `get_selectivity()` stands in the text of `opal_model()`, so
  its checksum changed, and stored fits of earlier versions would have given a warning when read. With the old name put back the text
  has exactly the old checksum, so nothing else differs. The new checksum is recorded and the old one kept as equivalent
  (f75f24de), with a test of just that.
* The error in `test-mcmc-processes-v7.R` needs an installed opal; against one it passes.

After the fix the files concerned were run again, not the whole suite. R CMD check on 2eb7eb88 without tests and vignettes: no error or
warning, the 2 older notes. `io-yft-ss3-comparison` rendered before the merges.

## After the review (`review-2.md`): 48c05187

* A test for each of the three errors that went unnoticed: unit of a catch, recruits over all partitions, natural mortality of the fit.
  Each error was put in again and is noticed. Natural mortality has no estimated part yet, so the last test uses a made form that reads
  length.
* The help of `get_catch()` says that a step without catch has no row.

## Final heads of part 2 and the trend, 2027-01-02

Part 2: `tmp-311-stock-tables` 48c05187 (on part 1, fd8fcae3). Trend: `tmp-311-recruitment-trend` 9c628ef0 (on part 2). The fixes on top of
part 1 (`tmp-311-data-fit-fixes` eb6e8643) are not in them: part 1 waits for Gemini.

One whole suite for both, on bdc78d91: 231 files, 57,783 checks, 0 failures, 1 error in `test-mcmc-processes-v7.R`, which needs an installed
opal and passes against one. The head has two commits more: a test of the line without deviations for draws, and the bug that it found
(draws of a model with a deviation fixed at another value than 0 stopped with an error). They touch the trend's file and its test only. The
tests of the trend, the stock tables and plots pass on the head, installed (242 checks). `R CMD check` without tests and vignettes ran on
the branch of #398, which contains both: no error or warning, the 2 older notes.

## Gemini's review of 48c05187 (`../recruitment-trend/gemini-review.md`, part A)

All reproduced. Every point has a test that fails on the code before, but for the two weak tests, which are stronger now.

| Point | Done |
|---|---|
| A1 curves that the walk does not use | made for the table when a pair of biology and selectivity is missing (`uses` of `.opal_engine_curves()`); 0 at length in a partition that the fleet does not fish |
| A2 no catch at all | columns keep their types; `plot_catch()` and `plot_hrate()` say so (`plot_no_catch`) |
| A3 spawning step | from `inputs$settlement`; by year where the recruits of a year have one spawning |
| A4 time of a flow | the start of the step. A `"harvest_rate"` is no flow of a step but of one removal, and keeps the time of that; the help says both |
| A5 fleets of `get_f()` | order of the data; fleets without any catch documented as left out |
| A6 | (1) a caption when the stored standard errors are all `NA`; (2) `colours` checked before the band; (3) a gap in the band; (4) a draw without a value gives a gap, as in `opal_posterior()`; (5) no biomass unit where spawning output is none: "model units", as `get_ssb()$units` is `NA` there. An import has the unit when the numbers of its fecundity are the weight, by the comparison of `setup_fecundity_not_weight` (09fd2b26): Opakapaka, `opal_baseline` and `wcpo_bet`. `io_yft` has a spawning potential, so none. This is `.opal_spawning_is_biomass()`, so `get_ssb()` and the unit of `B0` follow. Values that the user gives keep having no unit, a rule of #348 with its own test |
| Nits | all |
| Question 3 | axis "Spawning output / B0"; the largest harvest rate in the strip of `plot_hrate()`, on both engines |

**Bands** (738d664d): with #453 in dev `opal_derived(x, "outputs")` calculates what a fit does not store, so `plot_biomass_spawning()` and
`plot_recruitment()` ask it, with its message (once in a session). Only for a fit, and only for a quantity that the table `outputs` reports:
recruitment is not by default. Where it fails the plot comes without a band and says so.

With part 1 (4524c3ea) merged in: head d94bfaf0.

## Final head: 4940bccb, 2027-01-02

The whole suite on the head of the trend (94828ae4, which contains d94bfaf0): 242 files, 59,505 checks. Two failures, both in
`test-selectivity-units.R`: they expected `B0` of an import without a unit, and since 09fd2b26 it has one ("B0 4499 t"). The expectations are
changed in 4940bccb; the file passes (143 checks), and nothing else differs from the heads of the suites. Otherwise only the known error in
`test-mcmc-processes-v7.R`, which needs an installed opal. `R CMD check` and that test ran on the branch of #398 (see its notes).
`pr-draft-2.md` is in its final form.

## After that head: months in one model, seasons in the other

The reviewer's optional point on part 1, done here (b50f3701) as the orchestrator asked: in `plot_cpue()` the observations of a step pair one to one,
by value and then by order. So a revised value is not drawn beside the old one, and of two equal values none is missing. Three of the new checks fail on the code
before. `test-plots-data-fit.R` and the gate's tests pass on the branch of #398. Merged upwards: trend f9af784e, #398 d8dd4ae3.
Not run again: the whole suite and `R CMD check`. They wait for the merges of the fix for older R (#453) and of the residuals (312-osa), which come before part 2.

**Final head with the chain before it, and the checks on it:** see the end of `../398-fit-report/notes.md`.
