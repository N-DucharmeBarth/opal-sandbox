# Setup builds the new engine's inputs, part 1: state

## What this changes

`opal_setup()` now also makes the inputs of the new engine, as tables: partitions, length bins, versions of growth, selectivity and the other quantities, biology, parameters with their map, bounds, priors and phases, the initial state, and options. `.opal_engine_inputs()` in the new file `R/engine-inputs.R` builds them from the configuration alone, with one function per table (`dev/ENGINE-SPEC.md` section 3). Setup makes and checks them for every model but does not store them: nothing uses them before #299 to #301. Catch, events and observations follow in part 2, on top of this branch.

Models still run on the 0.2.0 engine, and no model that ran before changes, except those with the K multiplier error below (and see reference ages). Two kinds of model that could run now stop in setup, with an error that says what to write (see new errors). What a user can notice:

* **Length bins are needed only when something is at length**: a composition, selectivity, a biological vector, or weight from the length-weight relationship. Otherwise setup accepts a model without them. If bins are missing, the error `opal_setup_length_grid_missing` names what needs them.
* **Changed results: K multipliers now act at the right ages when `min_age` is a whole number of steps only but for rounding** (own commit). In computer arithmetic 5/12 divided by 1/12 is not exactly 5. opal then used the wrong multipliers or put them one age too low, without an error, or setup stopped because a parameter was "missing". For example, with multipliers 0.9, 1.1 and 1.2 and `min_age` 5/12 years by months, it used 0.9, 0.9 and 1.1.
  * Affected are models with K multipliers, steps of 1, 2 or 4 months, and a `min_age` of certain numbers of steps, such as 5, 7 or 10. Annual, half-year and quarterly models are not, nor is the default `min_age` of one step.
  * `setting()` does not change `min_age`, so a model gets there by an edit of `cfg$settings`, or as an imported 0.2.0 model that is then changed with a verb. The import alone was right.
  * Refit such models. No bundled model is one, we found no case study with it, and the error is in no release.
* **Biology vectors at length on a grid with as many bins as age classes** pass setup too (`opal_stage_vector_basis` is gone). `biology()` and `opal_config()` still refuse them; that check goes with the old engine.
* **`opal_obj()` cannot run these two kinds of model yet.** Setup says so in a message, `setup$inputs` is `NULL`, `print()` shows the reason, and `opal_obj()` stops with `opal_setup_inputs_unavailable`.
* **Setup now reports growth settings on which `opal_obj()` used to stop later**: the SS3 plus-group approximation with Richards or cessation growth; a reference age that is not the age of a class, for cessation growth or for K multipliers; and a K multiplier at an age that the growth curve does not have.
* **Reference ages such as 7/12 years with monthly steps now work** for K multipliers and cessation. In computer arithmetic, 7/12 divided by 1/12 is not exactly 7, so `opal_obj()` stopped. A reference age within 1e-8 of a whole number of steps is now that number, which can change the objective of other models with such ages: by at most 6e-14 where the age is whole but for rounding (six monthly models), and by 6e-7 for an age at the edge of the tolerance.
* **Two new errors in setup:**
  * a vector of natural mortality, maturity, fecundity or sex ratio with more than one row whose version does not say whether it is at age or at length. The import and `biology()` always say it, so only an edited configuration is affected; it ran before, with 0.2.0's guess from the length of the vector.
  * two equal growth reference ages under cessation growth, as for the other growth forms. With anything at length such a model gave an objective that is not finite. It ran only with everything at age (weight and selectivity at age, no compositions), because nothing used the spread of length at age.
* **New message `opal_setup_parameter_unused`:** an estimated parameter that the model's form does not use, such as `growth_k` under cessation growth. It reached the optimizer with a gradient of 0, in 0.2.0 too, and nothing said so. The message prints the call that fixes it; the model is unchanged. It does not cover selectivity values that a form does not use; `form()` fixes those itself.
* **What nothing uses asks for less.** An unused version with a wrong number of rows does not stop setup, and unused versions, compositions outside the model years and compositions with `use = FALSE` do not need length bins. An unused version with a missing or invalid value still stops setup, as before.
* **The message about bias adjustment** also appears for the two kinds of model above that `opal_obj()` cannot run.
* **`opal_setup()` is faster**, because catch and unit conversion no longer work row by row (numbers below).

Please check these in particular:

* **Two routes to the same numbers.** The tests compare every table here with the 0.2.0 inputs, which other code makes from the same configuration. They share the unit, prior and selectivity conversions, so an error there would not show.
* **Not every error is reported yet for the two kinds of model that `opal_obj()` cannot run.** The old engine's data preparation does not see them, so missing `timing` rows for catch pass setup until part 2 builds the events, and the warning about `tails = "truncate"` (#380) is not given.
* **K multipliers and `min_age`.** The index of a K multiplier counts from the model's first age, but the ages of growth start at one step. The rule is now in `ENGINE-SPEC.md` section 3 and tested with `min_age` 0.
* **Two checks no longer hide errors.** The message about a length grid that is too short and the check of natural mortality at the last age used to skip themselves when something failed. They now read the new tables, and an error stops setup. Mortality is checked for every partition, not only the first.
* **The ages in the reference-age errors.** Growth counts its ages from one step whatever `min_age` is (#360). Opakapaka has `min_age` 0, so the error lists 1 to 44 years for a model whose classes are labelled 0 to 43.
* **Initial fishing mortality.** A fleet without an `initial_f` row has no initial catch in the new tables. When no fleet has a row, 0.2.0 uses 1e-8 for every fleet, so #299 will differ from it by about that much.

## Checks and sources

**Checked** on Linux with R 4.6.2, at 4b5f6589 on `dev` abd9c282, except where an earlier commit is named. The two commits after it change only tests and the workflow of the reference job: fe93a767 adds checks to one test file, which passes, and 07d5c3e7 is the repair described below.

* **Ordinary test suite, file by file:** 0 failures, about 20,860 checks passed, 20 tests skipped (they need `OPAL_EXTENDED_TESTS`, their own switch or R CMD check).
* **Extended suite:** 0 failures, 21,318 checks, 4 tests skipped (they need a switch of their own or an installed package).
* **R CMD check** without vignettes and manual: 0 errors, 0 warnings and 2 NOTEs, both there before (`.renvignore`; `head` and `tail` without import).
* **Same output as `dev`:** 9,965 of 9,966 captures of tables, messages, engine inputs and objectives are identical. The other one is Opakapaka changed to cessation growth, whose first reference age is 0: setup now stops, where `opal_obj()` stopped before.
* **Reference tests against opal 0.2.1:** all four models reproduce it (Opakapaka, IO YFT, opal_baseline, WCPO BET).
  * **Repair of this test (last commit, 07d5c3e7).** With random recruitment deviations, 47 of the 52 gradient values of Opakapaka differed from 0.2.1 in the last digits (4.6e-13 in a gradient of up to 28,000) on GitHub's Intel Xeon 8573C machines, on `dev` as on this branch. The reason is #356, which evaluates the recruitment prior before the dynamics, so the terms of the gradient are added in another order; with the prior moved back no value differs, and at the points of this test no other processor shows it. The gradient of this one case now has a relative tolerance of 1e-15. The objective, all reported values and every fixed-effect case stay exact, and the test still catches an error of 1e-14 in the gradient and of one unit in the last place in the objective or spawning biomass. The four such machines of the last run failed before and pass now, and the job prints its processor.
* **Memory, the 8 cases that build data, configuration, import, setup or model inputs:** all pass. `opaka_setup` allocates 8.0% more than the committed baseline; the gate is 10%. `io_yft_config` allocates 60% less than its baseline, `io_yft_setup` 24% less.
* **K multipliers, 256 small models** (steps of 1, 2, 3, 4, 6 and 12 months, `min_age` typed in years or imported; at 28dbb6b5): before, 18 ran with wrong multipliers or ages and 18 stopped with a "missing" parameter; all 36 are now right. The 194 that were right keep their objective and gradient exactly. The other 26 have multipliers outside the ages of growth and stop as before.
* **Swordfish B7 and albacore M3**, converted with their case-study scripts: the tables equal the 0.2.0 inputs to 1e-12 (at 28dbb6b5).

Times and allocation before and after, measured at ad8da334 against #297:

| `opal_setup()`, median | Before | After | Allocation |
|---|---|---|---|
| Opakapaka (21 calls) | 0.23 s | 0.19 s | 15.1 to 15.2 MB |
| `io_yft_obs` (3 calls) | 6 to 10 s | 2.7 s | 1,660 to 1,235 MB |
| IO YFT, imported (3) | 4.2 s | 1.5 s | 1,045 to 619 MB |
| `opal_baseline` (3) | 11.2 s | 10.3 s | 5,611 to 5,311 MB |

**Not run:** Windows, macOS, the timing cases, the instruction counts, the vignettes and the PDF manual.

**Tests.** The eight tests in `test-spec-298-state.R` were written from the specification by a separate author, without reading the code (their own commit). Another 38, in `test-spec-298-tables.R`, check every table against values worked out by hand; a separate author wrote them too. One of their expected values was wrong and is corrected: maturity and fecundity are not empty beside a supplied spawning potential, because `biology()` writes 1 at every age (the specification did not say so, and now does). Two more tests and one check followed from the review. Each test of a review fix fails without that fix.

**Mutations.** 183 deliberate errors, one at a time: 66 in the code and 117 in single columns of the tables. The 38 tests catch 136. The other 47 led to more checks worked out by hand, which catch 46; the last one cannot change a result (the order of two sort keys of which one is always empty). The reviewer put in 29 others: 25 failed a check worked out by hand, one has no effect, and the last three now fail one too.

**Sources.** No new method and no borrowed code.

NEWS (for the release that has it):

> * K multipliers act at the right ages in models with steps of 1, 2 or 4 months whose `min_age` is a whole number of steps only but for rounding, such as 5/12 years with monthly steps. The wrong multipliers were used, or they acted one age too low. Refit such models (#298).
> * `opal_setup()` no longer needs length bins for a model with nothing at length, and accepts biology vectors at length when there are as many length bins as age classes. `opal_obj()` cannot build these models yet and says so (#298).
> * `opal_setup()` reports growth settings that `opal_obj()` stopped on: `growth_plus_group = "ss3_approximation"` with Richards or cessation growth, and reference ages between age classes with cessation growth or K multipliers, and K multipliers outside the ages of growth (#298).
> * Growth reference ages that are a whole number of steps but for rounding, such as 7/12 years with monthly steps, are accepted (#298).
> * `opal_setup()` says when an estimated parameter is not used by the form of its version (`opal_setup_parameter_unused`), and stops on a biology vector that does not say whether it is at age or at length and on equal growth reference ages under cessation growth (#298).
> * An unused version with a wrong number of rows no longer stops `opal_setup()`, and versions and compositions that the model does not use do not need length bins (#298).
> * `opal_setup()` is faster for models with many catch and composition rows (#298).

Part of #298 (part 2 closes it).

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above)

Only models with the K multiplier error change. At the start values of small invented models with multipliers 0.6, 1.5 and 1.3, the objective (about 190 to 220) changes by 0.02 to 15. In fits of such models, B0 had been 5 to 18% too low and lengths up to 21 cm wrong. All other models keep their objective and gradient, to rounding: exactly, or within 2e-13 with selectivity at age, which reads `min_age` (reference ages: above).

## Checklist

- [x] `devtools::check()` passes locally (R CMD check without vignettes and manual)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded: no stored result changes; new tests cover steps of 1, 2 and 4 months and an imported model
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (`opal_setup()`'s help page)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HxAj7oAisPXT19tb8
