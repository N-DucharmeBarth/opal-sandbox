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
