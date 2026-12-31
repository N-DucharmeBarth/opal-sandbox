# The first age class can be age 0, and the default fecundity follows growth and weight (#360, #435)

## What this changes

**First age class (#360).** `opal_config(min_age = )` is the age of the class that recruits enter: 0, or one step (the default, as before). All ages of the model follow it: growth with its reference ages, `growth_t50`, `growth_age_offset` and K multipliers, vectors at age, selectivity at age, and the ages in names, tables and plots. So the ages of an annual Stock Synthesis model can be given as they are. The fish below the first reference age can still differ: Stock Synthesis grows them in a straight line from its first length bin, opal continues the curve, and `biology()` stops where that gives a mean length not above 0.

* A model with `min_age = 0` equals one with `min_age = dt` whose ages are all one step higher. One exception: `growth_plus_group = "ss3_approximation"` reads the age of the oldest class itself, as Stock Synthesis does, so there the length of the plus group differs.
* `min_age = 0` needs the new engine. The engine of 0.2.0 counts the ages of growth from one step, so `opal_setup()` says that it cannot run the model and names `engine = "event_walk"`.
* A model imported by `opal_from_legacy()` keeps its growth on both engines. When growth and the ages shown start at different ages, `opal_setup()` says so, with the mean length of the youngest class, and gives the calls that correct the reference ages if they were meant as ages. The message ends once the user has set both. A new setting, `growth_first_age`, holds this in the tables. Only the import writes it.
* `opal_setup()` stops when a mean length at age, or its SD, is not above 0 at the starting values; under the legacy preset it warns. With growth variability `"cv"` the CV runs on in a straight line outside the reference ages, and a class of age 0 often lies below them. It also names classes that are shorter than the length bins.
* `init_from()` says when the lengths `growth_L1` and `growth_L2` of the fit are at other ages than those of the configuration.

**Default fecundity (#435).** Without `fecundity` or `spawning_potential`, fecundity is the weight, so spawning output is mature biomass. `opal_config()` used to write the numbers of that moment, and a later change of growth or length-weight left them behind without a word. Now the rows have no value (`init` is `NA`), and `opal_setup()` calculates the weight of the configuration as it then is.

* It follows growth, length-weight, a weight vector, `length_grid_tails`, `growth_plus_group` and K multipliers, whether changed by a verb or in the table.
* A fecundity that was given, edited or imported never changes. `parameter_values(cfg, "fecundity", init = NA)` restores the default.
* With as many length bins as age classes it is the weight at age of the *starting* growth, also when growth is estimated, as before.
* `setting(cfg, "length_grid_tails", )` no longer rewrites fecundity, and the message `setup_fecundity_length_grid_tails` is gone: neither is needed.
* B0 now has its unit (for example t) under the legacy preset too, when fecundity is opal's default.

### What could go wrong

* **Scaling the default in the table does nothing.** `cfg$parameters$init[rows] * 2` is still `NA`, so fecundity stays the weight. `print()`, `summary()` and `opal_setup()` say so ("Fecundity is the weight of the fish ..."). Values written there, or given with `parameter_values()`, are used. When only some elements have a value, `opal_setup()` lists the others.
* **Code that reads the default fecundity from `cfg$parameters`** now gets `NA`. The numbers are in the inputs that `opal_setup()` returns.
* **A configuration saved earlier** keeps the fecundity numbers it has, so it gives the same results, and they still do not follow a later change. `opal_setup()` says when they are no longer the weight, and gives the line that makes them follow. The same message comes when a user has edited these numbers in the table; it also gives the line that keeps them without the message.
* **`min_age` edited by hand in `cfg$settings`** moved selectivity at age but not growth. It now moves both, and only 0 or one step is accepted. In an import growth stays as it was, and the message on growth ages comes.
* **A model under the default preset with a mean length or an SD below 0 at some age ran before and now stops.** For the SD the message gives the call that holds it: `form(cfg, "growth_variability", form = "sd")`.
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
  starting values (a warning under the legacy preset). `init_from()` says when
  the reference ages of growth differ between the fit and the configuration
  (#360).
- The default fecundity, the weight of the fish, is calculated by
  `opal_setup()`, so it follows a later change of growth or of the
  length-weight relationship. Its rows in `cfg$parameters` have no value (`NA`)
  until you give one. Under the legacy preset, B0 now has the biomass unit when
  fecundity is the default (#435).
```

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

For existing models the inputs of both engines are identical to `dev` to the last bit: the four bundled models with their names and messages, also after a change by a verb, and 46 small models (annual, quarterly and monthly; the three forms of growth, both forms of variability, with as many length bins as ages and with more, both presets). Three things differ: the unit of B0 under the legacy preset, and for the imported Opakapaka example one more setting in its tables and the message on growth ages.

A model whose growth or length-weight was changed after `opal_config()` does change: its spawning output is now mature biomass, which it was not before.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed)
- [x] Backward compatibility considered, and any breaking change documented (see "What could go wrong")
- [x] Roxygen documentation regenerated if signatures changed (`opal_config()`, `biology()`, `setting()`, `opal_from_legacy()`)

## Tests

Whole suite with `NOT_CRAN=true`: (to be run again on the final head) 53,931 checks in 203 files, 0 failures, 42 skipped. The extended tests of the files concerned (16 files) pass too. The comparison with stored values of opal 0.2.1 passes; the one with opal 0.2.1 itself needs its library and runs in CI.

* `test-min-age.R` (39 s) and `test-min-age-imports.R` (14 s): a model with `min_age = 0` and one with every age shifted by hand have the same inputs, curves, objective, gradient and report, in years and quarters, for all forms of growth, with vectors and selectivity at age and K multipliers. Lengths, M, maturity, weight and selectivity of a model from age 0 are also worked out by hand.
* `test-default-fecundity.R` (23 s): the default is compared with a weight at age calculated by hand after each kind of change.
* 61 mistakes made on purpose are all noticed. Six were not at first, and the tests were extended for them. An independent review made 20 more; one that it found unnoticed has a test now.
* Existing tests that set `min_age` by hand and expected growth from one step now expect the new rule; their old numbers are kept for an import. The three tests of the recalculation in `setting()` are replaced, because it is gone.
* The swordfish model of the case studies, converted with shifted reference ages, equals the one with Stock Synthesis' own ages: identical inputs and curves.

*(proposed)* in the specifications: the setting `growth_first_age`, the messages `config_min_age`, `setup_growth_ages`, `setup_growth_length`, `setup_growth_sd`, `setup_bins_grid_start`, `init_from_reference_ages`, `setup_default_fecundity`, `setup_fecundity_part_default` and `setup_fecundity_not_weight`, and the default fecundity without values. No vignette file changes. In the article `io-yft-new-interface`, whose first model uses the default fecundity, one message has a few more words; its numbers do not change.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KTmyX1Y4STRsU4tFS
