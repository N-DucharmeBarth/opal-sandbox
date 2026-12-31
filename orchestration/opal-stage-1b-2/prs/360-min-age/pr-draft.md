# The first age class can be age 0, and the default fecundity follows growth and weight (#360, #435)

## What this changes

**First age class (#360).** `opal_config(min_age = )` is the age of the class that recruits enter: 0, or one step (the default, as before). All ages of the model follow it: growth with its reference ages, `growth_t50`, `growth_age_offset` and K multipliers, vectors at age, selectivity at age, and the ages in names, tables and plots. So the ages of an annual Stock Synthesis model can be given as they are.

* A model with `min_age = 0` equals one with `min_age = dt` whose ages are all one step higher. One exception: `growth_plus_group = "ss3_approximation"` reads the age of the oldest class itself, as Stock Synthesis does, so there the length of the plus group differs.
* `min_age = 0` needs the new engine. The engine of 0.2.0 counts the ages of growth from one step, so `opal_setup()` says that it cannot run the model and names `engine = "event_walk"`.
* A model imported by `opal_from_legacy()` keeps its growth on both engines. When its `min_age` is not 1, a message says that growth counts from one step and how to correct `A1` and `A2` if they were meant as ages. A new setting, `growth_first_age`, holds this in the tables. Only the import writes it.

**Default fecundity (#435).** Without `fecundity` or `spawning_potential`, fecundity is the weight, so spawning output is mature biomass. `opal_config()` used to write the numbers of that moment, and a later change of growth or length-weight left them behind without a word. Now the rows have no value (`init` is `NA`), and `opal_setup()` calculates the weight of the configuration as it then is.

* It follows growth, length-weight, a weight vector, `length_grid_tails`, `growth_plus_group` and K multipliers, whether changed by a verb or in the table.
* A fecundity that was given, edited or imported never changes.
* With as many length bins as age classes it is the weight at age of the *starting* growth, also when growth is estimated, as before.
* `setting(cfg, "length_grid_tails", )` no longer rewrites fecundity, and the message `setup_fecundity_length_grid_tails` is gone: neither is needed.
* B0 now has its unit (for example t) under the legacy preset too, when fecundity is opal's default.

### What could go wrong

* **Scaling the default in the table does nothing.** `cfg$parameters$init[rows] * 2` is still `NA`, so fecundity stays the weight. `print()`, `summary()` and `opal_setup()` say so ("Fecundity is the weight of the fish ..."). Values written there, or given with `parameter_values()`, are used. When only some elements have a value, `opal_setup()` lists the others.
* **Code that reads the default fecundity from `cfg$parameters`** now gets `NA`. The numbers are in the inputs that `opal_setup()` returns.
* **A configuration saved earlier** keeps the fecundity numbers it has, so it gives the same results, and they still do not follow a later change. `opal_setup()` says when they are no longer the weight, and gives the line that makes them follow. The same message comes when a user has edited these numbers in the table; it also gives the line that keeps them without the message.
* **`min_age` edited by hand in `cfg$settings`** moved selectivity at age but not growth. It now moves both, and the engine of 0.2.0 refuses the model.
* **The bundled Opakapaka example has the message on growth ages** each time it is imported. That is right: its fish are one year ahead in growth. #433 corrects the example.

### NEWS entry

```
- `opal_config(min_age = 0)` makes the first age class age 0, as in Stock
  Synthesis; the default stays one step. All ages of the model follow it,
  growth included. It needs the new engine:
  `opal_setup(cfg, engine = "event_walk")`. `opal_from_legacy()` keeps the
  growth of an imported model, which opal 0.2.0 counts from one step, and says
  so when the model's `min_age` is not 1 (#360).
- The default fecundity, the weight of the fish, is calculated by
  `opal_setup()`, so it follows a later change of growth or of the
  length-weight relationship. Its rows in `cfg$parameters` have no value (`NA`)
  until you give one. Under the legacy preset, B0 now has the biomass unit when
  fecundity is the default (#435).
```

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

For existing models the inputs of both engines are identical to `dev` to the last bit: the four bundled models with their names and messages, also after a change by a verb, and 46 small models (annual, quarterly and monthly; the three forms of growth, both forms of variability, with as many length bins as ages and with more, both presets). Two things differ: the unit of B0 under the legacy preset, and one more setting in the tables of the imported Opakapaka example.

A model whose growth or length-weight was changed after `opal_config()` does change: its spawning output is now mature biomass, which it was not before.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed)
- [x] Backward compatibility considered, and any breaking change documented (see "What could go wrong")
- [x] Roxygen documentation regenerated if signatures changed (`opal_config()`, `biology()`, `setting()`, `opal_from_legacy()`)

## Tests

Whole suite with `NOT_CRAN=true`: 53,874 checks in 203 files, 0 failures, 42 skipped. The extended tests of the files concerned (16 files) pass too. The comparison with stored values of opal 0.2.1 passes; the one with opal 0.2.1 itself needs its library and runs in CI.

* `test-min-age.R` (40 s): a model with `min_age = 0` and one with every age shifted by hand have the same inputs, curves, objective, gradient and report, in years and quarters, for all forms of growth, with vectors and selectivity at age and K multipliers. Lengths, M, maturity, weight and selectivity of a model from age 0 are also worked out by hand.
* `test-default-fecundity.R` (26 s): the default is compared with a weight at age calculated by hand after each kind of change.
* 39 mistakes made on purpose are all noticed. Five were not at first, and the tests were extended for them.
* Existing tests that set `min_age` by hand and expected growth from one step now expect the new rule; their old numbers are kept for an import. The three tests of the recalculation in `setting()` are replaced, because it is gone.
* The swordfish model of the case studies, converted with shifted reference ages, equals the one with Stock Synthesis' own ages: identical inputs and curves.

*(proposed)* in the specifications: the setting `growth_first_age`, the messages `config_min_age`, `legacy_growth_ages`, `setup_default_fecundity`, `setup_fecundity_part_default` and `setup_fecundity_not_weight`, and the default fecundity without values. No vignette file changes. In the article `io-yft-new-interface`, whose first model uses the default fecundity, one message has a few more words; its numbers do not change.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KTmyX1Y4STRsU4tFS
