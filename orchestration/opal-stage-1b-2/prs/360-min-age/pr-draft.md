# The first age class can be age 0, and the default fecundity follows growth and weight (#360, #435)

## What this changes

**First age class (#360).** `opal_config(min_age = )` is the age of the class that recruits enter: 0, or one step (the default, as before). All ages of the model follow it: growth with its reference ages, `growth_t50`, `growth_age_offset` and K multipliers, vectors at age, selectivity at age, and the ages in names, tables and plots. So the ages of an annual Stock Synthesis model can be given as they are. The fish below the first reference age can still differ: Stock Synthesis grows them in a straight line from its first length bin, opal continues the curve, and `biology()` stops where that gives a mean length not above 0.

* A model with `min_age = 0` equals one with `min_age = dt` whose ages are all one step higher. Two formulas of Stock Synthesis are exceptions, because they read the age of the oldest class itself: with `growth_plus_group = "ss3_approximation"` the length of the plus group differs, and double normal selectivity at age differs slightly.
* `min_age = 0` needs the new engine. The engine of 0.2.0 counts the ages of growth from one step, so `opal_setup()` says that it cannot run the model and names `engine = "event_walk"`.
* A model imported by `opal_from_legacy()` keeps its growth on both engines. When growth and the ages shown start at different ages, `opal_setup()` says so, with the mean length of the youngest class, and gives the calls that correct the reference ages if they were meant as ages. The message ends once the user has given both with `parameter_values(init = )`. A new setting, `growth_first_age`, holds this in the tables. Only the import writes it.
* `opal_setup()` stops when a mean length at age, or its SD, is not above 0 at the starting values; under the legacy preset it warns. The SD can fall below 0 under the legacy preset outside the reference ages, where the CV runs on in a straight line, and under both presets between them, when K multipliers make a fish there longer than L2. It also names classes that are shorter than the length bins.
* **K multipliers of an import (an older fault, also on `dev`).** opal 0.2.0 counts the ages of its multipliers from 1, whatever `min_age` is. `opal_from_legacy()` counted them from `min_age`: a valid model with `min_age` 0 and a multiplier at the oldest age was refused, and others got wrong ages in tables. The row's `index` is now the age class. No bundled model or case study has both multipliers and a `min_age` other than 1.
* `opal_setup()` refuses a first reference age after the second. An import with growth variability `"cv"` may still have it, as in opal 0.2.0.
* `init_from()` says when the lengths `growth_L1` and `growth_L2` of the fit are at other ages than those of the configuration.

**Default fecundity (#435).** Without `fecundity` or `spawning_potential`, fecundity is the weight, so spawning output is mature biomass. `opal_config()` used to write the numbers of that moment, and a later change of growth or length-weight left them behind without a word. Now the rows have no value (`init` is `NA`), and `opal_setup()` calculates the weight of the configuration as it then is.

* It follows growth, length-weight, a weight vector, `length_grid_tails`, `growth_plus_group` and K multipliers, whether changed by a verb or in the table.
* A fecundity that was given, edited or imported never changes. `parameter_values(cfg, "fecundity", init = NA)` restores the default.
* With as many length bins as age classes it is the weight at age of the *starting* growth, also when growth is estimated, as before.
* `setting(cfg, "length_grid_tails", )` no longer rewrites fecundity, and the message `setup_fecundity_length_grid_tails` is gone: neither is needed.
* B0 now has its unit (for example t) under the legacy preset too, when fecundity is opal's default.

**CV of length outside the reference ages (decided 2026-12-31).** Under the default preset, fish younger than the first reference age now have its CV, and fish of the second and older that of the second, as in Stock Synthesis. Before, the CV ran on in a straight line, which could make the SD of the youngest fish too small, too large or negative; `min_age = 0` makes such classes common. The rule holds on both engines, for all forms of growth and for estimated CVs. The legacy preset, and so every imported model, keeps the straight line, with a warning where the SD is not above 0. The exported `get_sd_at_age()` with `A1` and `A2` now holds the CV under `"cv"`, as Stock Synthesis; it held the SD. `init_from()` says when the fit and the configuration go by different rules and it matters, and `opal_compare()` shows the rule, also for two fits of the 0.2.0 engine.

### What could go wrong

* **Scaling the default in the table does nothing.** `cfg$parameters$init[rows] * 2` is still `NA`, so fecundity stays the weight. `print()`, `summary()` and `opal_setup()` say so ("Fecundity is the weight of the fish ..."). Values written there, or given with `parameter_values()`, are used. When only some elements have a value, `opal_setup()` lists the others.
* **Code that reads the default fecundity from `cfg$parameters`** now gets `NA`. The numbers are in the inputs that `opal_setup()` returns.
* **A configuration saved earlier** keeps the fecundity numbers it has, so it gives the same results, and they still do not follow a later change. `opal_setup()` says when they are no longer the weight, and gives the line that makes them follow. The same message comes when a user has edited these numbers in the table; it also gives the line that keeps them without the message.
* **`min_age` edited by hand in `cfg$settings`** moved selectivity at age but not growth. It now moves both, and only 0 or one step is accepted. In an import growth stays as it was, and the message on growth ages comes.
* **A model under the default preset with a mean length below 0 at some age ran before and now stops.** So does one whose SD is below 0, which there only K multipliers can still cause.
* **A default-preset model with classes outside the reference ages gives other results** than on `dev` when its two CVs differ (see "Numerical impact"). Its data list for the 0.2.0 engine has a new field, `growth_cv_hold`, and cannot be imported again.
* **An import saved by an earlier development version, with K multipliers and a `min_age` other than 1, has to be made again.** Its multipliers have the numbers of other classes, and its growth would change; `opal_setup()` stops and says so. No bundled model or case study is one.
* **The bundled Opakapaka example has the message on growth ages** each time it is set up. That is right: its fish are one year ahead in growth. #433 corrects the example.

### NEWS entry

```
- `opal_config(min_age = 0)` makes the first age class age 0, as in Stock
  Synthesis; the default stays one step. All ages of the model follow it,
  growth included. It needs the new engine:
  `opal_setup(cfg, engine = "event_walk")`. `opal_from_legacy()` keeps the
  growth of an imported model, which opal 0.2.0 counts from one step;
  `opal_setup()` says so when the ages shown start elsewhere (#360).
- `opal_setup()` stops when mean length at age or its SD is not above 0 at the
  starting values (a warning under the legacy preset). Under the default preset the CV of
  length outside the reference ages is that of the nearest one, as in Stock
  Synthesis; it followed the straight line between them. Results change for
  models with ages outside the reference ages and two different CVs. The
  legacy preset keeps the line (#360).
- `opal_setup()` refuses a first reference age of growth after the second,
  except in an import. `init_from()` says when the reference ages, or the rule
  for the CV outside them, differ between the fit and the configuration (#360).
- `get_sd_at_age()` with `A1` and `A2` under `sd_model = "cv"` holds the CV
  below `A1` and from `A2` on, as Stock Synthesis does. It held the SD, so such
  a call gives other numbers. It needs both ages or none, `A1` below `A2`
  (#360).
- `opal_from_legacy()` places the K multipliers of a model whose `min_age` is
  not 1 at the right age classes. It refused some of these models, or showed the
  multipliers at the wrong ages (#360).
- The default fecundity, the weight of the fish, is calculated by
  `opal_setup()`, so it follows a later change of growth or of the
  length-weight relationship. Its rows in `cfg$parameters` have no value (`NA`)
  until you give one. Under the legacy preset, B0 now has the biomass unit when
  fecundity is the default (#435).
```

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above)

**Changes:** SD of length at age, and with it weight, selectivity and predicted compositions at age, in default-preset models that have classes outside the reference ages and two different CVs. Measured by applying the rule to our case studies on the 0.2.0 engine:

| Model | Classes outside | CVs | Effect |
| --- | --- | --- | --- |
| Blue shark (npo-bsh, O2) | 1 below, 4 above | 0.278, 0.101 | SD of the oldest class 24.3 to 25.3 cm; objective +0.16 at the same parameters; after a refit B0 -0.15%, depletion 0.697 in both |
| Swordfish (npo-swo, O2b) | 1 below | 0.1000, 0.0998 | objective +0.09; after a refit B0 and depletion change by less than 0.002% |
| Opakapaka, `io_yft`, `opal_baseline`, `wcpo_bet`, epo-bet, swpo-alb | none, equal CVs, or form `"sd"` | | none |

These models are imports, so they keep their results; the table shows what the rule would do to them.

**No new model version.** `.opal_model_scientific_version` stays at v6, and the golden test passes with its stored reference: `opal_model()` gives the same objective, gradient and report for the same data. The new rule comes with a new field of the data, `growth_cv_hold`, which `opal_setup()` writes under the default preset. A stored fit has no such field, so it keeps its rule and its value, and stays valid. The field is part of the hash that says which model an object is, as is the option of the new engine, so a fit of one rule is never taken for one of the other (tested).

**Does not change:** the inputs of both engines are identical to `dev` to the last bit for the four bundled models, which are imports, with their names and messages, also after a change by a verb, and for 46 small models (annual, quarterly and monthly; the three forms of growth, both forms of variability, with as many length bins as ages and with more, both presets). Four things differ: the new option of the CV rule, and the field `growth_cv_hold` where a class lies outside the reference ages; the unit of B0 under the legacy preset, and for the imported Opakapaka example one more setting in its tables and the message on growth ages.

A model whose growth or length-weight was changed after `opal_config()` does change: its spawning output is now mature biomass, which it was not before.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (hand calculations of the SD at the class beyond the second reference age follow the new rule; the stored reference values did not change)
- [x] Backward compatibility considered, and any breaking change documented (see "What could go wrong")
- [x] Roxygen documentation regenerated if signatures changed (`opal_config()`, `biology()`, `setting()`, `opal_from_legacy()`)

## Tests

Whole suite with `NOT_CRAN=true`: 57,206 checks in 225 files, 0 failures, 42 skipped, with `dev` (#448, #449 and #450) merged in. The memory benchmark passes against the new baseline (`opaka_setup` allocates 1.041 times the baseline, `io_yft_setup` 1.013 times). The extended tests of the files concerned (16 files) pass too. The comparison with stored values of opal 0.2.1 passes; the one with opal 0.2.1 itself needs its library and runs in CI.

* `test-min-age.R` (39 s) and `test-min-age-imports.R` (20 s): a model with `min_age = 0` and one with every age shifted by hand have the same inputs, curves, objective, gradient and report, in years and quarters, for all forms of growth, with vectors and selectivity at age and K multipliers. Lengths, M, maturity, weight and selectivity of a model from age 0 are also worked out by hand.
* `test-default-fecundity.R` (23 s): the default is compared with a weight at age calculated by hand after each kind of change.
* `test-growth-cv-outside.R` (25 s): the 25 SDs at age that Stock Synthesis printed for North Pacific blue shark, within 1e-5; the rule by hand for each form of growth, in years and quarters, on both engines; estimated CVs against finite differences.
* 110 mistakes made on purpose are all noticed. Seven were not at first, and the tests were extended for them. An independent review made 50 more; those it found unnoticed have a test now.
* Monthly models have tests of their own, because steps of a month are not whole numbers in the computer: setup and the engine have one SD of length for every reference age by 1, 2 and 4 months.
* Two models as users of opal 0.2.0 have them (`min_age` 0 and 3, K multipliers up to the oldest age) give the objective of 0.2.0 after the import.
* Existing tests that set `min_age` by hand and expected growth from one step now expect the new rule; their old numbers are kept for an import. The three tests of the recalculation in `setting()` are replaced, because it is gone.
* The shared small test model has a class beyond the second reference age, so hand calculations of its SD follow the new rule. Two objectives stored from before #300 are compared with the old line put back.
* Fits stored by opal 0.1.5 to 0.2.4 still read without a warning: `opal_model()` gives their objective, gradient and report to the last bit (six models compared).
* The swordfish model of the case studies, converted with shifted reference ages, equals the one with Stock Synthesis' own ages: identical inputs and curves.

*(proposed)* in the specifications: the setting `growth_first_age`, the messages `config_min_age`, `setup_legacy_import`, `setup_growth_ages`, `setup_growth_length`, `setup_growth_sd`, `setup_bins_grid_start`, `init_from_reference_ages`, `init_from_cv_rule`, `setup_default_fecundity`, `setup_fecundity_part_default` and `setup_fecundity_not_weight`, and the default fecundity without values. No vignette file changes. In the article `io-yft-new-interface`, whose first model uses the default fecundity, one message has a few more words; its numbers do not change.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KTmyX1Y4STRsU4tFS
