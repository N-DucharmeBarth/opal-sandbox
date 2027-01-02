# Notes: 433-opakapaka-example

Branch `433-opakapaka-example` in the fork, on `dev` a6ab1d57. Not ready to open: steps 3 and 4 of the plan wait for the project lead.

## Step 1: the fixed copy, 456e838e

* `_fixtures/opaka-inputs-fixed.rds` (35 KB), made with `opaka_quickstart_inputs()` at a6ab1d57 and identical to it; read by `opaka_fixed_inputs()` in `helper-benchmark.R`, which the benchmarks source by itself.
* Read by: the comparison with 0.2.1, the golden reference and its generator, `setup_legacy_sources()` (the comparison of the engines and most tests of setup), the benchmarks.
* The Opakapaka benchmark cases need `opaka_quickstart_inputs()` of the library no more; their lists and tests say so.
* Whole suite: 57,450 checks in 229 files, 0 failures, 42 skipped.

## Step 2: growth and bias ramp, 4e45c470

* `A1` and `A2` stay those of the data (1 and 44); ramp at 1949 - age and at year + 1. Help of `opaka_data` changed.
* New tests (`test-opaka-example.R`): the example differs from the fixed copy in these four elements only; mean lengths are SS3's curve, 6.0 cm in the youngest class; unfished spawning biomass per recruit within 0.1% of SS3's; the ramp by year of the recruits. Four mistakes on purpose, all noticed.
* Moved to the fixed copy, because they are about a stored number or the two minima reached from given starts: `test-opal-compare.R`, `legacy_sources()` in `test-opal-legacy.R`, one test each in `test-opal-object.R`, `test-engine-inputs.R`, `test-spec-356-simulate-random-effects.R`, and the one on the message in `test-min-age-imports.R`. No number or tolerance in a test was changed.
* Whole suite: 57,460 checks in 229 files, 0 failures, 42 skipped (six files run again after the move). Extended tests of 16 files: 3,393 checks, 0 failures, 6 skipped.
* Memory benchmark of five Opakapaka cases: 0 failures. Peak RSS is now 0.69 to 0.85 of the baseline, because these cases no longer load tidyr: the check of +20% against the baseline is that much looser for them until the next refresh. Allocation 1.00 to 1.06.

## For step 4

* The stored fit is still of the old inputs, as are the articles. `init_from()` on it (`test-opal-legacy.R`) has to read the example's inputs once the fit is made again.
* `dev/vignettes/` (three articles) set the ages themselves; the two with a ramp have the same error of one year.

NEWS entry so far: *The Opakapaka example (`opaka_quickstart_inputs()`) grows at the right age: its fish were one year ahead, 19.2 cm in the youngest class for 6.0 cm. Its bias adjustment of recruitment was a year off. Unfished recruitment of the fit is 274 for 240; B0 and depletion change by 0.2% or less. No model changes (#433).*
