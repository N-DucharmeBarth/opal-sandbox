# Notes: 433-opakapaka-example

Branch `433-opakapaka-example` in the fork, on `dev` a6ab1d57. Reviewed at 508fadec (`review.md` on `claude/opal-360-review`); head after the review: 59134179.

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

## Steps 3 and 4: indices, stored fit, articles, 508fadec

* **Indices:** SD 0.2 and 0.15, seed 1949, drawn once; the first draw is kept, and the fit passes its check. B0 4,548, 2023 / B0 0.714, residual SD 0.219 and 0.114 (chi-square within the 99% range).
* **Where the SD is given:** in `log_cpue_tau`, not in the `se` of the data. The example set its assumption there before, so one line changes; and a user who estimates it gets about 0.2, where with an SE of 0.2 in the data the extra SD would go to 0. The help of `opaka_data` says so at `se`, which stays 0.0001.
* **Two minima** as before: 1,930.61 from the default start and five jitters, 1,930.11 from two. With selectivity in phase 2 all eight end at the worse one. The sentences of both articles on the minima hold.
* **Changed expected value:** SDNR of the stored fit in `test-spec-349-osa-include.R`.
* `init_from()` on the stored fit (`test-opal-legacy.R`) reads the example's inputs.
* `opakapaka-double-richards.qmd` fails on `dev` a6ab1d57 in the same place (bounds); not repaired here.
* Not done: a new `opaka_mcmc_fit.rds` (no generator); the README was not rendered, its text is unaffected.

## Study of the gap to SS3

`study/gap/README.md`.

## After the review

* S1 and S2 taken, and all nits: SS3's own ramp in the diagnostic only, because the models fitted in that article use the example's; the two sentences on the ramps; the golden model's inputs in CONFIG-SPEC, CONTRIBUTING and the Copilot instructions; the fit review speaks of the bundled fit only; line ends of `test-golden-opaka.R` as before.
* I had said that the sentences of the five articles hold. One did not: the reviewer found it in `assessment-tools`.
* Three articles rendered again. The test files that read these documents, the golden test and the example's: 48 files, 32480 expectations, failed 0, skipped 26, warnings 8.

## Trial on the chain: `tmp-433-on-chain` a24c8102, tree b82054c51d9a

`312-osa` f07dfe6e with 59134179 merged in, no conflict, roxygen changes nothing. Whole suite: 59,518 checks in 242 files, one failure, repaired: `test-mean-size.R` (#311) compared a model from `setup_legacy_config()`, now the fixed copy, with one from the example; both are from the copy now, and the file passes (98 checks). The suite was not run again after this one line of a test. The five articles render, and their sentences on the example hold, `assessment-tools` included. When `dev` has the chain, this line goes into the pull request with the merge.

Then 312-osa 32078bb4 merged in, which changes one test file (`test-newton-last-steps-v7.R`, passes): head 622a6870, tree ae3df816cc57.
