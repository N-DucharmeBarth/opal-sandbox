# Setup builds the new engine's inputs, part 1: state

## What this changes

`opal_setup()` now also makes the inputs of the new engine, as tables: partitions, length bins, versions of growth, selectivity and the other quantities, biology, parameters with their map, bounds, priors and phases, the initial state, and options. `.opal_engine_inputs()` in the new file `R/engine-inputs.R` builds them from the configuration alone, with one function per table (`dev/ENGINE-SPEC.md` section 3). Setup makes and checks them for every model but does not store them: nothing uses them before #299 to #301. Catch, events and observations follow in part 2, on top of this branch.

Models still run on the 0.2.0 engine, and no model that ran before changes (but see reference ages below). What a user can notice:

* **Length bins are needed only when something is at length**: a composition, selectivity, a biological vector, or weight from the length-weight relationship. Otherwise setup accepts a model without them. If bins are missing, the error `opal_setup_length_grid_missing` names what needs them.
* **Biology vectors at length on a grid with as many bins as age classes** pass setup too (`opal_stage_vector_basis` is gone). `biology()` and `opal_config()` still refuse them; that check goes with the old engine.
* **`opal_obj()` cannot run these two kinds of model yet.** Setup says so in a message, `setup$inputs` is `NULL`, `print()` shows the reason, and `opal_obj()` stops with `opal_setup_inputs_unavailable`.
* **Setup now reports growth settings on which `opal_obj()` used to stop later**: the SS3 plus-group approximation with Richards or cessation growth; a reference age that is not the age of a class, for cessation growth or for K multipliers; and a K multiplier at an age that the growth curve does not have.
* **Reference ages such as 7/12 years with monthly steps now work** for K multipliers and cessation. In computer arithmetic, 7/12 divided by 1/12 is not exactly 7, so `opal_obj()` stopped. A reference age within 1e-8 of a whole number of steps is now that number, which can change the objective of other models with such ages: by at most 6e-14 where the age is whole but for rounding (six monthly models), and by 6e-7 for an age at the edge of the tolerance.
* **`opal_setup()` is faster**, because catch and unit conversion no longer work row by row (numbers below).

Please check these in particular:

* **Two routes to the same numbers.** The tests compare every table here with the 0.2.0 inputs, which other code makes from the same configuration. They share the unit, prior and selectivity conversions, so an error there would not show.
* **Not every error is reported yet for the two kinds of model that `opal_obj()` cannot run.** The old engine's data preparation does not see them, so missing `timing` rows for catch pass setup until part 2 builds the events.
* **K multipliers and `min_age`.** The index of a K multiplier counts from the model's first age, but the ages of growth start at one step. The rule is now in `ENGINE-SPEC.md` section 3 and tested with `min_age` 0.
* **A bug in the 0.2.0 path, found here and not fixed.** It needs three things: K multipliers, steps of 1, 2 or 4 months, and a `min_age` of certain numbers of steps, such as 5, 7 or 14 (for example 5/12 years with monthly steps). opal then uses the wrong multipliers or puts them one age too low, without an error, or setup stops because a parameter is "missing". Annual, half-year and quarterly models are not affected, nor is the default `min_age` of one step.
  * `setting()` does not change `min_age`, so a model gets there by an edit of `cfg$settings`, or as an imported 0.2.0 model that is then changed with a verb. The import alone is right.
  * The new tables are right. Fixing the old path takes one call but changes the results of these models, so it is left for a decision.
* **Two checks no longer hide errors.** The message about a length grid that is too short and the check of natural mortality at the last age used to skip themselves when something failed. They now read the new tables, and an error stops setup.
* **The ages in the reference-age errors.** Growth counts its ages from one step whatever `min_age` is (#360). Opakapaka has `min_age` 0, so the error lists 1 to 44 years for a model whose classes are labelled 0 to 43.
* **Initial fishing mortality.** A fleet without an `initial_f` row has no initial catch in the new tables. When no fleet has a row, 0.2.0 uses 1e-8 for every fleet, so #299 will differ from it by about that much.

## Checks and sources

**Checked** on Linux with R 4.6.2, at ad8da334 on e52c3cc4 (the branch of #297). The last commit, fb123e17, came after: it changes two error texts and comments, and the 29 test files that use setup, the new tables or `init_from()` pass on it.

* **Full test suite with the extended tests** (`OPAL_EXTENDED_TESTS=true`): 0 failures, 18,265 checks passed. Four tests were skipped: the benchmark (its memory cases ran separately, below), the two Opakapaka simulation self-tests, which have their own switch, and one that runs only in R CMD check.
* **R CMD check** (no vignettes, no manual): 0 errors, 0 warnings, 2 NOTEs, both there before (`.renvignore`, and `tail`).
* **Same output as before:** 9,965 of 9,966 captures of tables, messages, engine inputs and objectives are identical. The other one is Opakapaka changed to cessation growth, whose first reference age is 0: setup now stops, where `opal_obj()` stopped before.
* **K multipliers:** 78 small models more, with `min_age` from 0 to 14 steps. Their `min_age` is computed as steps times `dt`; ages typed as 5/12 years, which the bug above also affects, are not among them. The 74 that run have identical inputs, objective and gradient. One message differs, the length in `setup_bins_grid_short` for a model with the bug above; the new length is the right one. The other 4 have a multiplier at age 0 and stop in setup instead of in `opal_obj()`.
* **Reference tests against opal 0.2.1:** all four models reproduce it (Opakapaka, IO YFT, opal_baseline, WCPO BET).
* **Swordfish B7 and albacore M3**, converted with their case-study scripts: the tables equal the 0.2.0 inputs to 1e-12.
* **Memory, the 8 cases that build data, configuration, import, setup or model inputs:** all pass, and no object grows. `opaka_setup` allocates 1.2% more than #297 and 5.4% more than the committed baseline; the gate is 10%. Peak memory is 0.84 to 1.14 times that of #297; the highest is `io_yft_legacy`, which allocates the same amount and is below its baseline.

| `opal_setup()`, median | Before | After | Allocation |
|---|---|---|---|
| Opakapaka (21 calls) | 0.23 s | 0.19 s | 15.1 to 15.2 MB |
| `io_yft_obs` (3 calls) | 6 to 10 s | 2.7 s | 1,660 to 1,235 MB |
| IO YFT, imported (3) | 4.2 s | 1.5 s | 1,045 to 619 MB |
| `opal_baseline` (3) | 11.2 s | 10.3 s | 5,611 to 5,311 MB |

**Not run:** Windows, macOS, the timing cases, the instruction counts, the vignettes and the PDF manual.

**Tests.** The eight tests in `test-spec-298-state.R` were written from the specification by a separate author, without reading the code (their own commit). Each test of a review fix fails without that fix.

**Sources.** No new method and no borrowed code.

NEWS (for the release that has it):

> * `opal_setup()` no longer needs length bins for a model with nothing at length, and accepts biology vectors at length when there are as many length bins as age classes. `opal_obj()` cannot build these models yet and says so (#298).
> * `opal_setup()` reports growth settings that `opal_obj()` stopped on: `growth_plus_group = "ss3_approximation"` with Richards or cessation growth, and reference ages between age classes with cessation growth or K multipliers, and K multipliers outside the ages of growth (#298).
> * Growth reference ages that are a whole number of steps but for rounding, such as 7/12 years with monthly steps, are accepted (#298).
> * `opal_setup()` is faster for models with many catch and composition rows (#298).

Part of #298 (part 2 closes it). Stacked on #297: merge that first.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (run as `R CMD check`, without vignettes and manual)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (`opal_setup()`'s help page)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HxAj7oAisPXT19tb8
