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
