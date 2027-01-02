# Review of #311, part 2: tables and plots of the stock (`tmp-311-stock-tables` f75f24de, on fd8fcae3)

**Verdict: right. Nothing blocks, one thing should be fixed (tests).**

## Should fix

**Three of my eight deliberate errors went unnoticed** by `test-stock-tables.R` and `test-stock-plots.R`:
* `get_catch()`: weight and count units swapped in the column `units` (the values are tested, the units are not).
* `get_recruitment()`: recruits of the first partition in place of the sum over all.
* `plot_natural_mortality()`: values from the start in place of the fit.

Noticed: an incomplete last year kept, the time of a removal, panels by partition, units in the strip of `plot_catch()`, the unit of R0.

## Nits

* `get_catch()` has no row for a step without catch of a fleet, `get_f()` has a fishing mortality of 0 there and no harvest rate. A mean over the
  rows of `get_catch()` is then one of the steps with catch. One sentence in the help.
* `opal_fit()` on an object with a band takes the standard errors away, so the band goes without a word. The help names the call that brings it back.

## Checked and right

* **Against 0.2.0's report after the aggregation of R44,** worked out apart from the code, `io_yft` (256 quarters, 28 classes, 16 fleets), largest
  relative difference: numbers by step 4e-14, by year and year of age 4e-14, spawning output by year 2e-14, recruitment by year 1e-15
  (the incomplete 65th year left out), catch by year 3e-16, fishing mortality by year and year of age 3e-13. The fleets' fishing mortality adds up
  to the total in every step and age.
* **By hand:** catch far above the stock (the cap acts: rate after the cap, catch taken and not that asked for); a year without catch: 0 and no NaN.
* **`min_age` 0 and 1, annual and quarterly:** ages 0 to 5 and 1 to 6, same values; quarterly classes grouped from 0.
* **Model years from October:** times and years of all tables.
* **Plots:** looked at on `io_yft` and Opakapaka. Band: there after `opal_update()`, gone when its quantity is no longer reported.
* **Checksum of `opal_model()`:** its text with the old name of the function has the recorded value (the branch's test).
* The two test files pass (170 checks). Each table takes 0.3 to 1 s on `io_yft`.

**Not checked:** the whole suite, R CMD check, the CRLF checksum on Windows, draws beyond the branch's tests.

# Check of the fixes (48c05187)

Fixed: a test for each of the three errors (read, not tried again), and the sentence on steps without catch. The two test files pass (175 checks).

# Francis multipliers by fleet (`get_mean_size_fit(x, by = "fleet")`, eb6e8643)

**Right.** Opakapaka at its fit, calculated apart from the code from the engine's observed and expected proportions: 1.2857 and 2.8617 for `fleet_1` (75 samples) and `fleet_3` (7), the same as the table. On 60
data sets simulated from the fitted model (`simulate()`, at the parameters that made them, nothing fitted again) the mean variance is 1.00 and 0.92. Direction of the advice: `n` is divided by `var_adjust`, so dividing
`var_adjust` by the multiplier multiplies `n` by it.

Nit: 7 samples give 2.86 without a remark in the table. The help says how imprecise few samples are; a column with the 95% interval would say it where it is read.

# Look at the fixes of Gemini's review (4940bccb)

**Right. Nothing to fix.** Run on 14fd1406, which contains this head.
* `get_selectivity()`: a survey whose index is out of use has its curve (1 at every age, as the model says). A fleet without catch and samples has the same 15 values, at length and at age, as
  in the model where it has both. The 0 in a partition without a row is read, not tried.
* Spawning step: annual models and the year totals agree with before; the case of recruits that settle later is read, with its test, not tried.
* `get_f()`: a fleet without any catch is left out, as the help says.
* Plots looked at: "Spawning output / B0" with its band, the largest harvest rate in the strip.
* The two test files pass (241 checks).

For information: `plot_biomass_spawning()` of a fit without stored standard errors now calculates them at every call: 0.8 s for Opakapaka, 5.4 s for `io_yft` (310 estimates). The message says so once in a session and how to
keep them.
