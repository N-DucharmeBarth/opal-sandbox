# The Opakapaka example: growth at the right age, and indices with observation error (#433)

Closes #433.

## What this changes

The bundled Opakapaka example had three faults. No model changes, only the example's inputs.

* **Its fish were one year ahead in growth.** `opaka_quickstart_inputs()` set the reference ages to 0 and 43, but `opal_model()` counts the ages of growth from 1. They are those of the data now, 1 and 44, and the youngest class has a mean length of 6.0 cm, as in Stock Synthesis, not 19.2 cm. Unfished spawning biomass per recruit is that of Stock Synthesis within 0.1%.
* **Its bias adjustment of recruitment was one year off:** late for the recruitment deviations, early for the initial ones.
* **Its indices had no observation error.** They were the values that Stock Synthesis expects, so the residual SD was 0.02 where the model assumed 0.1, and no example showed an ordinary index fit. Each value is now multiplied by a lognormal error with SD 0.2 (commercial) or 0.15 (survey), by `data-raw/opaka-indices.R`, from a seed fixed beforehand. The model assumes the same two SDs (`log_cpue_tau`).

`opaka_truth` loses `em_no_platoon`, an empty list: both of its runs are without growth platoons already, and the help says so now.

| Fit of the example | before | now |
| --- | --- | --- |
| B0 | 4,499 | 4,548 |
| Spawning biomass 2023 / B0 | 0.674 | 0.714 |
| Unfished recruitment | 240 | 277 |
| Residual SD, commercial and survey index | 0.02, 0.02 | 0.22, 0.11 |
| Objective | 1,832.4 | 1,930.6 |

Growth and bias adjustment alone give 4,491, 0.675 and 274; the rest is the draw of the index error (over 24 other seeds 2023 / B0 was 0.59 to 0.74). The example still has two minima, 0.50 apart, and its default start still ends at the worse one, as the articles say.

**Comparisons that are about the model keep the earlier inputs,** as a fixed copy (`tests/testthat/_fixtures/opaka-inputs-fixed.rds`): with opal 0.2.1, the golden reference, between the two engines, and the benchmarks. So no reference, no baseline and no scientific version changes.

**For the benchmarks:** the Opakapaka cases no longer load tidyr. Their peak memory is 15 to 31% below the committed baseline, so the `memory` job's limit of +20% is that much looser for them until the next refresh. Allocation is 1.00 to 1.06 times the baseline.

**Articles.** The five that use the example were rendered. One sentence was no longer true and is changed: `assessment-tools` called the residual SDs of the indices small. The index figure of the fit review now looks like that of an assessment. The three under `dev/vignettes/` set the ages and the bias adjustment themselves and are corrected too; `opakapaka` and `projections_opakapaka` run through. The dynamics diagnostic of `opakapaka`, which fixes everything at the estimates of Stock Synthesis, used the bias adjustment of another run; with the right one opal's spawning biomass is 1.03 times that of the estimation model there (before: 1.09). `opakapaka-double-richards` stops with "Initial parameters are outside the bounds", as it does on `dev`. `opaka_mcmc_fit.rds` stays as it was, and the one article that reads it says that its draws are of the earlier example.

## NEWS

> * The Opakapaka example is corrected (`opaka_quickstart_inputs()`, `opaka_data`, the stored fit): its fish were one year ahead in growth (19.2 cm in the youngest class, now 6.0 cm), its bias adjustment of recruitment was a year off, and its two indices had no observation error, now simulated with SD 0.2 and 0.15. B0 of its fit is 4,548 (before: 4,499), unfished recruitment 277 (240). Results of other models do not change. `opaka_truth` no longer has the empty `em_no_platoon` (#433).

## Checked

* New tests (`test-opaka-example.R`): the example differs from the fixed copy in its corrections only; mean lengths are Stock Synthesis's curve, and its unfished spawning biomass per recruit; the bias adjustment goes by the year of the recruits; the indices are those that the seed gives, with residuals that the assumed SDs allow.
* One expected value in an older test changes: the residual SDs of the stored fit (#349), for the indices 0.21 and 0.16 before, 1.09 and 0.76 now.
* Whole suite: 57,463 checks in 229 files, 0 failures, 42 skipped. Extended tests of 16 files: 3,394 checks, 0 failures, 6 skipped. `R CMD check` without tests and vignettes: 2 notes, as `dev`.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

The results of the bundled example change, because its inputs do.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check`, tests run separately, vignettes rendered separately)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (the golden reference is unchanged, see above)
- [x] Backward compatibility considered, and any breaking change documented (`opaka_truth$em_no_platoon` is gone; it was empty)
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KTmyX1Y4STRsU4tFS
