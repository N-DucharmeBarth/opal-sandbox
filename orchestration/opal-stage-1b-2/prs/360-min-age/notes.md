# #360, the first age class can be age 0: what was found (2026-12-30)

Issue read live (no comments): `opal_config(min_age = )` is 0 or `dt`, default `dt`; ages in years are then given and shown as they are; existing configurations stay identical.

**The setting works by halves on 0.2.0, and the bundled Opakapaka example shows it.** `opaka_quickstart_inputs()` sets `min_age = 0`, `A1 = 0`, `A2 = 43`. Labels, selectivity at age and the plots read `min_age`; growth never has: `opal_model()` counts its ages from 1 (`R/model.R:125`, so since the first version). The example's fish are therefore one year ahead in growth. The help of `opaka_data` states the right values: A1 = 1 stands for SS3 age 0.

| | as bundled (A1 0, A2 43) | as the help says (A1 1, A2 44) | Stock Synthesis |
|---|---|---|---|
| Mean length of the youngest class, cm | 19.2 | 6.0 | 6.0 |
| Unfished spawning biomass per recruit | 18.76 | 16.39 | 16.40 (4785.86 / exp(5.67638520257), `dev/vignettes/opakapaka.qmd:866`) |
| B0 | 4,499 | 4,490 | |
| R0 | 239.8 | 274.0 | 291.9 |
| Last-year spawning biomass / B0 | 0.682 | 0.682 | |
| Objective | 1832.41 | 1832.47 | |

Spawning biomass by year differs by less than 0.1%: the fit takes the shift up in recruitment (R0 12% low; recruits by year 0.3 to 3 times the others, as the series moves by about a year). Both fits converge (code 0) and both end with "The fit check failed", which was not looked into here. Library: opal at 9992dbe1; scripts in `study/`.

The converter of the sandbox gives positions instead of ages, so our case studies are not affected.

**User, 2026-12-30: build it.** The first age class can be age 0 or one step; the default stays one step.

For the brief: `opal_config(min_age = )`; ENGINE-SPEC R43; one place for the ages of growth on the new engine (`first_growth_age`), with the reference ages, `growth_t50`, `growth_age_offset`, the K multipliers, vectors at age, selectivity at age, names of estimates and tables. While today's engine is there, the adapter gives it reference ages as positions, or setup stops for `min_age = 0` on it: never the half rule. An import of a 0.2.0 list keeps growth from 1, and says so when its `min_age` is 0. Tests: 0, and one step with every age shifted by hand, give identical inputs; swordfish B7 without shifted ages; existing configurations bit for bit. After #427 (same setup code), before #308 and #311; 18 to 26 January.

**User, 2026-12-30:** the bundled example is corrected right after #360, in a pull request of its own (`../../issue-draft-04-opaka-growth.md`).

With #435 (default fecundity left behind by a change of growth or length-weight), 18 to 26 January: same code.

## Built (worker, 2026-12-31)

Branch `360-min-age` on `upstream/dev` 925b6f48, pushed as `tmp-360-min-age`: one commit for #360, one for #435.

**Where an age is used, and what was done**

| Place | Before | Now |
| --- | --- | --- |
| Age classes, `n_age` from M, vectors at age, selectivity at age (grid, natural units, start), index of K multipliers and initial deviations, names of estimates, `init_from()`, plots | `min_age` | unchanged |
| Growth of the new engine (`first_growth_age`): curve, SD at age, K multipliers, checks of growth ages | from 1 | `.opal_first_growth_age()` |
| Growth at setup: curve, SD with the reference ages, cessation start, reference lengths, start of `growth_t50`, weight at age of the default fecundity, B0 start | from 1 | the same function |
| Plus group, M, maturity, walk, deviations | by class | unchanged |
| `opal_model()`, `get_parameters()` (0.2.0) | from 1 | unchanged; `min_age = 0` of an own model is refused |
| `outputs` with `age_lower`, `age_upper` (`tmp-303-outputs`) | `first_age` | nothing to do |

**Choices** (all *(proposed)*)

1. The 0.2.0 engine does not run an own model with `min_age = 0` (one entry in `.opal_adapter_limits()`). Reference ages as positions would have left K multipliers, the offset, the plus group and every reader of a 0.2.0 fit to translate.
2. The first age of growth of an import is a setting, `growth_first_age`, written only by the import when its `min_age` is not 1. A first version read `cfg$legacy`; opal's own tests, which drop the record and build from the tables, then got another model. An import saved before the setting existed is told by its record. Not written in the frame of the model instead (reference ages one step less): that needs a translation back for the 0.2.0 engine, changes the inputs of the new engine (`A1`, `A2`), and is not exact with `ss3_approximation`, which reads the age of the oldest class.
3. The default fecundity has rows without a value (NA) and is calculated at setup. Not "always at length": that changes the inputs, does not follow length-weight, and the 0.2.0 engine cannot run it with as many bins as ages.
4. Scaling NA in the table does nothing, which one of opal's own tests did (`init * 1e6`). `setup_defaults`, `print()` and `summary()` therefore say when fecundity is the weight. NA counts as the default only with origin `"default"` or `"preset"`; over a value of the user it is an error. Numbers of an earlier version that are no longer the weight get a message (`setup_fecundity_not_weight`).
5. `growth_plus_group = "ss3_approximation"` depends on the age of the oldest class itself (as in Stock Synthesis), so there `min_age = 0` and "one step, shifted" differ in the plus group.
6. The unit of B0: origin `"preset"` counts as opal's own; imports have no unit, as before.

**Swordfish B7** (`study/swordfish-b7-ages.R`; conversion only): the converted model (`min_age` 0, reference ages passed as positions 2 and 16), the same with Stock Synthesis' own ages 1 and 15, and the same one step higher have identical inputs and curves on the new engine. The converter needs no change now; once the case study moves to the new engine it can pass the ages as they are.

**For later stages:** with several versions of growth, growth variability or length-weight (stages 8 and 11a; setup refuses them today) the default fecundity stops with `setup_default_fecundity`. It could follow per partition then.

**Existing tests that changed, and why.** Those that edited `min_age` by hand and expected growth from 1 now expect R43, and keep the old numbers for an import (`test-engine-inputs`, `-curves`, `-walk`, `test-selectivity-units`, `test-spec-299-gemini`). Those that read the numbers of the default fecundity from the table read them after `.opal_fill_default_fecundity()`. The three tests of the removed recalculation (#304) are replaced by `test-default-fecundity.R`.

**Verified** at 538fe5f5 (two commits, 88aada51 for #360 and 538fe5f5 for #435): whole suite 53,874 checks in 203 files, 0 failures, 42 skipped; extended tests of 16 files, 0 failures, 4 skipped (opal 0.2.1 itself is not installed here; its stored values agree); `R CMD check` without vignettes and tests: 2 notes that `dev` has too; `study/compare-inputs-with-dev.R`: 47 models, identical but for the unit of B0 (legacy preset) and the new row in Opakapaka's settings. Of the first commit alone, six test files were run. No article was rendered. No conflict with `tmp-303-outputs`, `tmp-301-rdev-est` or `tmp-301-starts-profile` (`git merge-tree`); the merged code was not tested.

**Seen, not caused here:** two runs of the new engine on the same swordfish inputs differ in the last bits (outside the tape), so its output is compared with a tolerance.

## D1 of the review: hold the CV of length at age outside `A1` and `A2` (measured, not built)

Script `study/hold-cv-outside-ages.R`; `opal_model()` changed in a copy.

| Model | Classes outside | CV at `A1`, `A2` | Effect |
| --- | --- | --- | --- |
| io_yft, opal_baseline, wcpo_bet, io-yft case study | none | 0.10, 0.10; 0.16, 0.11; 0.16, 0.11; 0.10, 0.10 | none |
| Opakapaka as bundled (corrected: none) | 1 above | 0.085, 0.085 | none, the CVs are equal |
| epo-bet, swpo-alb | none | form `"sd"` | none, that form holds the SD already |
| npo-swo, O2b | 1 below | 0.1000, 0.0998 | SD 8.08 to 8.07; objective +0.09; after a refit B0 and depletion change by less than 0.002% |
| npo-bsh, O2 | 1 below, 4 above | 0.278, 0.101 | SD of the oldest class 24.3 to 25.3 cm; objective +0.16 at the same parameters (depletion 0.7467 to 0.7468); after a refit from the same start objective +0.15, B0 -0.15% (466,101 to 465,379), depletion 0.697 in both |

* **The stored blue shark fit O2 is not at its best optimum.** Started from the estimates of the changed model, the *unchanged* model ends 0.47 lower (1444.128 against 1444.596), with B0 466,101 instead of 545,880 (15% less) and depletion 0.697 instead of 0.747. A comparison from the stored fit alone would have put this down to the CV.
* Blue shark's youngest class has a mean length of -4.0 cm on opal's curve and an SD of -1.23 (held: -1.10), so holding the CV does not mend that one: the mean length is the problem. Its import gets the new warning.

## Review of 538fe5f5: what was done

S1 to S4, D2, D3, N1 to N4, N6, N7 and the five cuts are in, as one commit on top. Not done: N5 (bounds of a fecundity without a value are not checked; nothing uses them). The import has no message of its own any more; `setup_growth_ages` at setup covers it, an edited import and a stored one. N1 is an error, not a message, for a `min_age` other than 0 or one step in a model of one's own.

**Verified after the review**, at e78e57ae (one commit on 538fe5f5). Whole suite at 782c7664: 203 files, 0 failures and one error, in `test-spec-299-m-grid.R` (f), whose model has a negative SD at two ages and now stops for that. e78e57ae changes that test only, and the file passes (20 checks): together 53,931 checks, 42 skipped. Extended tests (16 files, 4 skipped), `R CMD check` (2 notes, as `dev`) and the comparison with `dev` as before: 47 small and 4 bundled models with identical inputs, except for the unit of B0 and Opakapaka's settings row and message. 15 more mistakes on purpose, all noticed.

**Check of e78e57ae: F1, F2 and nits.** The calls of `setup_growth_ages` set the reference ages themselves, so following them twice changes nothing, and the message ends once both have origin `"user"`. For #433: a corrected data list (`A1` 1, `A2` 44) is still an import, so its configuration shows the message until the example confirms its ages with the two calls. Limit: a `min_age` edited in the table after both reference ages were set by verb gives no message. A mean length not above 0 has a message of its own (`setup_growth_length`), before the SD. `setup_bins_grid_start` does not come when nothing is at length; `init = rep(NA, n)` restores the default fecundity and `NaN` does not. Left: a CV that falls below 0 during a fit (goes with D1), and the negative reference age that `init_from()` can rightly advise. `test-min-age.R` was split in two for its time.

## The CV of length outside the reference ages (decided 2026-12-31, built)

A commit of its own, 3913e371. ENGINE-SPEC 9.5; the row of 13.2 went to 13.1 and the table of 9.3.

* **Rule**, by age as `SS_ALK.tpl` (SS_Label_Info_16.5.3): the CV of `A1` below `A1`, that of `A2` from `A2` on. It follows the preset, through one engine option, `growth_cv_outside` (`"held"`, `"line"`); no setting.
* **The 0.2.0 engine does the same under the default preset.** The adapter writes `growth_cv_hold = TRUE` in its data where a class lies outside the reference ages (or the plus group's adjustment moves the oldest one), and `opal_model()` then gives `A1` and `A2` to `get_sd_at_age()`. Data of other models are as before. `opal_from_legacy()` refuses data with the field, because the legacy preset has the line.
* **`get_sd_at_age()` with `A1` and `A2`** held the SD also under `"cv"`, while its help said "to do the same" as Stock Synthesis. It holds the CV now. Nothing in opal or in our converters called it that way.
* **Checks that can still fire:** a mean length not above 0; an SD not above 0 under the legacy preset, and under the default one only between the reference ages, when K multipliers make a fish longer than L2 there (tested). Both stay.
* **The checksum of `opal_model()` changed.** Fits stored by 0.1.5 to 0.2.4 read without a warning as before: objective, gradient and report of six models (Opakapaka, io_yft, opal_baseline, blue shark, epo-bet, swpo-alb) are identical to the last bit, so the old checksum counts as equivalent (`.opal_equivalent_signatures`). `wcpo_bet` was not in this comparison.
* **Tests that changed:** the shared small model has a class beyond `A2`, so hand calculations of its SD follow the rule (`test-default-fecundity`, `-length-grid-tails`, `-engine-curves`, `test-spec-299-engine`, `-gemini`). Two pinned objectives from before #300 are compared with the line put back (`test-engine-objective`, `test-spec-300-likelihoods`).
* **Independent check:** the 25 SDs at age that Stock Synthesis printed for blue shark, within 1e-5.
* The article `io-yft-new-interface` has equal CVs, so its results do not change.

**Verified** at 3913e371, the final head: whole suite 54,044 checks in 205 files, 0 failures, 42 skipped; extended tests of 16 files, 0 failures, 4 skipped (opal 0.2.1 itself is not installed here); `R CMD check` without tests and vignettes, 2 notes as `dev`. Compared with `dev`: 47 small models identical but for the unit of B0 (12), the new option, and `growth_cv_hold` (6 whose classes go beyond `A2`; their CVs are equal, so nothing else moves); the 4 bundled models identical but for the new option and Opakapaka's settings row and message. 13 more mistakes on purpose, all noticed, one after a test was added.

## Third look of the review (3913e371): G1 to G4 and nits, in 991d1649

* **G1:** with K multipliers the length at `A2` is not L2, so the rule matters also when `A2` is the oldest class; the adapter now writes `growth_cv_hold` there. Tested on both engines with the reviewer's model.
* **G2:** only `parameter_values(init = )` gives the reference ages origin `"user"`; `form()`, `vary()`, `priors()` and bounds leave it.
* **G3:** `init_from()` has a message (`init_from_cv_rule`) when the rules differ, matter in both and the CVs differ. `opal_compare()` shows this one rule for fits of the 0.2.0 engine; its output is otherwise as before.
* **G4:** `get_sd_at_age()` is in the NEWS entry and its help names the change.
* **Nits:** the advice of `setup_growth_sd` goes by the cause (outside the reference ages, K multipliers, NaN); NaN is an error; the checksums of 0.2.4 are stated in a test. Not done here: the start that `opal_config()` finds for cessation growth can be useless (lengths near 0), an older fault for an issue of its own. Setup now stops on it, where every SD is NaN.

**Verified** at 991d1649, the final head: whole suite 54,078 checks in 205 files, 0 failures, 42 skipped; extended tests of 16 files, 0 failures, 4 skipped; `R CMD check` without tests and vignettes, 2 notes as `dev`; comparison with `dev` as at 3913e371 (47 small and 4 bundled models). 13 more mistakes on purpose, all noticed.

## Second review by another tool (Gemini, on 991d1649): all ten findings, in b6127ebe

1. **K multipliers of an import.** 0.2.0 counts their ages from 1, as all ages of growth; the import counted them from `min_age` (on `dev` too). The `index` of a row is the age class now, everywhere, and the age of growth is `index + first_growth_age - 1`. The test helper had shifted `k_mult_ages` and so hid it; it no longer does. Of the bundled models and case studies only io_yft and swpo-alb have multipliers, both with `min_age` 1. An import with both, saved by a development version, keeps its wrong `index`: import it again.
2. **Steps that are not whole** (7 / 12 by 1 / 12): `.opal_config_sd_at_age()` and the CV rule of `init_from()` now round as the engines do. Every other division by `dt` was read: the remaining ones are of counts that are rounded, of rates, of priors, or of ages that a curve interpolates, where the last bit does not decide anything.
3. Advice of `init_from()` on reference ages: 15 digits, not for cessation growth, and no calls that setup refuses.
4. `A1` after `A2` is an error of setup; `get_sd_at_age()` wants both or none, in order. 5. No NaN outside the reference ages for equal lengths.
6. and 7. The CV rule and the message on the start of the grid read each growth with its own variability. The configuration and the fit are asked by one function.
8. Values and NA for fecundity in one call. 9. Rows of a versioned quantity that no `version_map` row uses do not count as used. 10. Done; monthly tests added.

Question 1 is in ENGINE-SPEC R43. Question 2 (`growth_first_age` when the 0.2.0 engine goes): for OPEN-ITEMS, #309.

The check of setup on K multipliers outside the ages of growth is gone: an `index` outside the age classes is refused before, by the count of rows.

**Verified** at b6127ebe, the final head: whole suite 54,416 checks in 205 files (counted from the results), 0 failures, 42 skipped; extended tests of 16 files, 0 failures, 4 skipped; `R CMD check` without tests and vignettes, 2 notes as `dev`. `opal_model()` gives objective, gradient and report of six models (Opakapaka, io_yft, opal_baseline, blue shark, epo-bet, swpo-alb) to the last bit as on `dev` 925b6f48; the inputs of the 47 small and 4 bundled models as before. 18 more mistakes on purpose: 17 noticed, and one that changes nothing (the next line sets the same origin). `dev` has moved to 23ffc0f1 (#439, #440): merged without a conflict; the 23 files concerned pass on the merged code (7,733 checks), the whole suite was not run on it.

## Last check of b6127ebe, and the merge with `dev`

* **H1:** an import saved before the meaning of `index` changed (its record has a `min_age` other than 1, there is no `growth_first_age`, and it has K multipliers) stops with `setup_legacy_import`. Tried with an import that `dev` 925b6f48 really saved (io_yft with `min_age` 0): refused on both engines.
* **`A1` after `A2` in an import:** allowed with growth variability `"cv"`, with the objective of 0.2.0 to the last bit. With `"sd"` it stays an error also for imports: that form holds the SD outside the two ages, and with their order reversed the SD between them was wrong (Gemini's finding 4).
* Nits, draft, help and NEWS as ruled; a test for the rows in use.

**Verified:** `upstream/dev` 23ffc0f1 is merged in (e46cb8b6). Whole suite there: 54,881 checks in 208 files, counted from the results, 41 skipped, one failure: `test-opal-gate.R` lists the functions that may read an element called `data`, and the new check reads the import's record. It is in the list now (349fe0c7, the head; only this line of a test changed, and that file passes). Extended tests of 16 files: 5,623 checks, 0 failures, 4 skipped. `R CMD check` without tests and vignettes: 2 notes as `dev`. Against `dev` 23ffc0f1: inputs, names and messages of the 4 bundled models identical but for the new option and Opakapaka's row and message; objective, gradient and report of six models identical to the last bit. 6 more mistakes on purpose, all noticed.

## Copilot on opal pull 442 (349fe0c7), fixed on `tmp-360-min-age`

1. True: `init_from()` stopped ("missing value where TRUE/FALSE needed") for a configuration without a mapped version of `growth_variability`, or of `growth`. Fixed, tested for both.
2. No new scientific version: see the draft, "No new model version". Checked: the field and the option change the identity of an object.
3. Partly true: `get_pla()` divides by share + 1e-12, so what a class gets from values at length is 99.9% of the right value at 6 SDs below the bins, 56% at 7, 3% at 7.5 and 0.07% at 8; 0 only further off. The message says "too low, down to 0" now.

## Merge with `dev` 09672bb7 (#446), head fa4c2822

Merged without a conflict; contains 1aeef23e. The merge touches nothing of Copilot's three points, so the answers that name 1aeef23e hold.

* **Memory job** against the new baseline (`opaka_setup`, `io_yft_setup`): 421 checks, 0 failures. Allocation 1.004 and 1.011 times the baseline (`dev` on the same machine: 0.996 for `opaka_setup`), structure 1.002 and 1.000, peak memory below it.
* **Time of `opal_setup()`**, six fresh processes each, alternating with `dev`: Opakapaka median 0.160 s (`dev` 0.161), io_yft 1.65 s (`dev` 1.95); the ranges overlap. The one run of the memory job had shown the branch 14% and 23% slower; that was noise.
* **Whole suite**, counted from the results: 56,708 checks in 222 files, 0 failures, 42 skipped. Extended tests of 16 files: 5,613 checks, 0 failures, 4 skipped (5,623 at 349fe0c7, run again to compare: one test in `test-values-v7.R` counts a check for each function that refuses the new engine, and `dev` made ten of them work). `R CMD check` without tests and vignettes: 2 notes as `dev`.
* **Against `dev` 09672bb7:** inputs, names and messages of the 4 bundled models identical but for the new option and Opakapaka's row and message; objective, gradient and report of six models identical to the last bit (wcpo_bet is not among them: the script does not prepare its data; its inputs are identical).

## Trial merge with #302 (opal pull 449, 1c0b6fcf): `tmp-360-302` in the fork, 44e78fd6

Parents: 360-min-age fa4c2822 and 302-catchability-unit 1c0b6fcf. Whichever of 442 and 449 is merged second takes this resolution. Conflicts in 7 files:

* `R/engine-inputs.R`: the options of #360, read with `set_to()` (#302's new name for `setting()` there).
* `R/opal-config-summary.R`: both lists of settings; `length_grid_tails` and `catchability_unit` through `.opal_setting_of_preset()` (#302), which replaces `.opal_length_grid_tails_of_preset()`.
* `R/opal-setup.R`, `R/opal-verbs.R`: `.opal_setup_message_old_fecundity()` and the recalculation of fecundity in `setting()` stay out (#435 calculates it at setup); #302's message on the start of catchability and its conversion come in.
* `dev/CONFIG-SPEC.md`: the `setup_defaults` row of #435, the other rows of #302. `dev/ENGINE-SPEC.md` and `test-opal-setup-catalogue.R`: both sides, without `setup_fecundity_length_grid_tails`, which no longer exists.

Roxygen changes nothing. 57 test files concerned: 16,043 checks, 0 failures, 13 skipped (extended tests are off). Not run: the whole suite, the extended tests, `R CMD check`. Both together on a yellowfin model with a default fecundity, `min_age` 0.25 and 0: setup runs, the change to `"uncentred"` and back restores the parameters, and with 0.25 the objectives in both units are those of #302 alone to 12 digits.

## `tmp-360-302` with all three: head 8044a5ff, tree 9a1b4a6d02cf

On top of 44e78fd6: 301-import d74459b3 and 301-followups 91d7a850 (no conflict). 448, 449 and 450 are merged first; if the tree of `dev` plus 360 is then this one, it is the new head of 442.

Conflicts with 301-import, 3 files: `R/opal-compare-engines.R` (its `.opal_curve_forms()`, with the CV rule of #360 in the list), `R/opal-setup.R` (its check of mortality, then the two checks of #360), `dev/CONFIG-SPEC.md` (row `setup_parameter_value` of #360, row `setup_share_conflict` of 301-import).

* **Whole suite**, from the results: 57,206 checks in 225 files, 0 failures, 42 skipped. Extended tests of 16 files: 5,612 checks, 0 failures, 4 skipped (one check fewer than before: #302 makes `opal_catchability()` work on the new engine). `R CMD check` without tests and vignettes: 2 notes as `dev`. Roxygen changes nothing.
* **Memory case:** 421 checks, 0 failures; allocation 1.041 (`opaka_setup`) and 1.013 (`io_yft_setup`) times the baseline, limit 1.10.
* **Time of `opal_setup()`** against `dev` with the three branches but without 360, eight alternating processes each, median of the fastest run: Opakapaka 0.143 s against 0.140 s, io_yft 1.78 s against 1.80 s.
* Objective, gradient and report of the six real models: to the last bit as `dev` 09672bb7.

## Peak memory of `io_yft_fn` and `io_yft_gr` in the CI of 442 (fa4c2822)

A step of R's heap, not more live memory. Scripts and all numbers: `study/peak-memory/`.

* Both cases reach their peak while the object is built, before the first call; so they show one rise, not two.
* Live heap after the build: 223.2 against 223.1 MB (`dev`). Highest heap above what was in use before (`max used`), local: 144.0 against 139.5 MB. In `dev` alone 0.25 MB held before the build moves it from 144.0 to 120.6 MB, and on a hosted machine 0.25 against 0.5 MB held moves the peak RSS of `dev` by 25 MiB (14%).
* Hosted, 10 rounds, MiB, median: 442 against `dev` 228 against 208 in both cases (+10.0%, `gr` fails: reproduced). 8044a5ff against `dev` with the three pulls 199 against 228 (-13%): the other way round. `dev` against itself: 208 and 208.
* The idle process that is subtracted is steady in the gate (359 MiB in 48 runs).
* **Proposed for the gate** (not made; a pull request of its own): in the timing A/B, hold another small amount in each round before the case (0, 0.25, 0.5, 1, 2 MB; the same on both sides), and keep the median, the 10% limit and the measure. Resampled from the hosted runs: equivalent code is over the limit in 0.8 to 3.9% of comparisons as it is now, in none of 120,000 with this (corrected later, with 128 amounts measured: 11% and 1.3%, see `prs/benchmark-heap-step/notes.md`). Nothing is waived: 25 MB added to each round is caught in 85 to 90%, although that is only 13%. Rises of 25 MB in R memory or native memory that were really made raised the peak by 36 to 45 MiB. Limits of this: two runs for each amount above 0, and the made rises were measured without held memory only.
* Tried and not proposed: collecting every 100,000 allocations during the build. It steadies the heap (79.8 against 79.8 MB) but the RSS still scatters by 20 MiB between runs. The rule of the R-only cases (RSS and heap both over) would let a rise of native memory pass.

`360-min-age` is at a32a3eb2 (pushed by the orchestrator): `dev` ad188e19 merged in, tree 9a1b4a6d02cf, that of 8044a5ff; so the results above hold for it. The proposal for the gate is a pull request of its own: `prs/benchmark-heap-step/`.
