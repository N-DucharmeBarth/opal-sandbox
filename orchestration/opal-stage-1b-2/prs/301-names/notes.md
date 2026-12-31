# #301 B3: estimates by name, data weights, comparisons, start values

Base: opal `dev` c8b95748. Branch `301-names`, pushed to the fork as `tmp-301-names`.

## Plan

1. Names. `R/opal-names-v7.R` turns the rows of the configuration's `parameters` table that the
   model uses into the table of elements that `R/opal-names.R` already works with. All that
   follows (one row per estimate, table values, standard errors, labels at bounds, messages) is
   the code of both engines.
2. `opal_estimates()` and `opal_data_weights()` refuse a `cfg` that is not the fit's
   (`opal_config_mismatch`), by the hash of the configuration that identifies the object.
3. `opal_data_weights()`: one table of terms, filled by a reader per engine.
4. `opal_compare()`: engine, rules and forms that differ; estimates matched by their table keys.
5. `init_from()`: from the elements of a fit of the new engine to the rows of `cfg`.
6. Tests, mistakes on purpose, documentation, `_test-times.csv`, the two slow tests.

## Proposals *(proposed; the orchestrator rules)*

**1. Fits whose data or rules differ** (decided by the project lead, 2026-12-30). Three groups:

* `delta` is `NA`, with the reason: other observations (values, years and steps, series or fleets, bins,
  proportions), another distribution, constant or form of the constant, other random effects.
* `delta` with a note: `lambda`, sample sizes with caps and variance adjustments, SDs of an index, priors, number of
  deviations, rule of the penalty, catches, fixed `sigma_r`, bias adjustments.
* `delta` without a note: nothing of these differs. Forms and rules of the model are what a comparison is for.

`.opal_observations` (`R/objective-terms.R`) has the tables and columns of the first group; every other difference
gives a note. One message (`opal_compare_objective`) and the columns `comparable` and `differs`. The rule of the penalty
is not noted where the penalty is at most `penalty_tolerance` of `opal_check()` (1e-10) in both fits.

* **Sample size and observations** are apart for the multinomial, the Dirichlet and the Dirichlet-multinomial of the
  default preset: proportions are compared, and the size by itself. The Dirichlet-multinomial of 0.2.0 and of the legacy preset
  has whole fish only. With another size, proportions within `1/n1 + 1/n2` count as the same: a sample of few fish that differs by one
  or two fish then gets a note, not `NA`. With the same size they are compared exactly. A sample whose size rounds to 0 is not
  in the fit, so it counts as missing (`NA`).
* A series or fleet with `lambda` 0 in one fit and the same observations gets a note. One that is not used
  (`use = FALSE`) or not there is another set of observations.
* The size of the constant is counted with its form (`NA`): it changes the observations. *(proposed)*

**2. Names of `opal_report()`.** Only `objective_terms` and its seven names, which one table in
the code (`.opal_objective_terms`) lists beside 0.2.0's (`lp_*_w`). No other name of the report is
read by the comparison, so #303 and #311 can change the others.

**3. One name for an estimate at a bound.** The label (`B0`, `cpue:catchability`) is the name on
both engines, in `opal_check()` (`metrics$at_bounds$label`), `summary()`, the warnings and
`opal_estimates()`. The engine's name stays beside it (`parameter`, `engine_name`), as on 0.2.0's
engine. `get_bounds()` takes a runtime, which has no configuration, so it keeps the engine's
names. One line of `test-values-v7.R` had the engine's name in the warning; it now has the label.

## How it is made

* One list of quantities: the elements of the parameter vectors (`R/opal-names.R`). A fit of the
  new engine fills it from its configuration (`R/opal-names-v7.R`), one of 0.2.0 as before.
  `opal_estimates()`, the labels at bounds, `opal_compare()` and `init_from()` read that list.
* One list of terms (`R/objective-terms.R`), read by `opal_data_weights()` and `opal_compare()`.
* **The engine's names (#361).** They are only in `.opal_parameter_spec`. A stored fit has the old
  name of a renamed vector; `.opal_former_names` (`R/config-parameters.R`), empty now, says which name
  that is today. A test renames `rdev_y` to `rdev_est` with a line in that table and asks for the same
  estimates and start values from a stored fit.
* `init_from()` from a fit of the new engine goes by name (version, target, slot, model year and
  step, or age). So `cfg` can have other years, fleets or versions; what has no row, and what gets no
  value, is said. No bias adjustment is taken from such a fit (#373); one that differs is said.
* `init_from()` from a fit of 0.2.0's engine goes by name too when its rows are not the same in the same
  order as those of `cfg`, or a selectivity has another length grid. With equal rows it goes by position
  as before. A bare list goes by position; that of a new-engine fit has an attribute and is refused.

## The rulings on the two reviews

| Finding | Done |
|---|---|
| D1 bare list of a new-engine fit | `legacy_argument` with the call `init_from(cfg, fit)`; the list has the attribute `engine`, also in `fit$fit$parameters` |
| D2, S1 | the tolerance of the checks; the exception for a small constant is gone |
| S2, D3 | year, step and series or fleet in the tables of the terms, counts per bin; `mean_bin` and `squares` are gone; other data named (as decided since, proposal 1) |
| S3 | random effects compared by name |
| D4 | the check of `opal_report()` before anything is read |
| D5 | table of former names in place of the guess |
| S4 | message `init_from_fixed` on both engines, with the call that sets the values back; help corrected |
| D6 | by name; values change where they were in the wrong row (below) |
| S5 | each of the 13 mistakes is noticed (below) |
| D9, D11 | `NA`; each number is compared by itself |
| N3, N4, N5, N6 and D8, N7, N8 | done. N5: something that is no configuration is `weights_fit` in `opal_data_weights()` and `estimates_argument` in `opal_estimates()` |
| D10 | not one line, so left |
| N1, D7, N2 | as ruled, no change |

**Values that change with the default engine (D6).** `init_from(cfg, fit)` for a fit of 0.2.0's engine where
the rows of `cfg` are others: fleets in another order, other years, another number of fleets, another
length grid. Before, values went by position: to another fleet or year when the sizes were equal, and an
error (`opal_legacy_shape`) when they were not. Nothing changes where the rows are the same; the messages
gain `opal_init_from_fixed`.

## The rulings on the check of b9482067

| Finding | Done |
|---|---|
| A | `.opal_unmarked()`: the mark is no part of the comparison, nor of the hash that identifies the object. Test with a list without it. By hand: a fit of Opakapaka made and saved with c8b95748 is read with `rebuild = TRUE`; report (same terms), check, estimates, weights, runtime, diagnosis, comparison and `init_from()` work |
| F1 | `n == .opal_legacy_size(name, ctx)`; test with an index 1000 times as large, both engines, and one with a value that two indices share |
| F2 | help, CONFIG-SPEC, NEWS entry and draft: `init_from()` first, then `vary()` or `form()` |
| F3 | the table of priors has the key of the element: parameter, version, target, slot, place. The same on both engines |
| Cuts | `rows()` and `only_order` are gone; fixed text. The calls in `.opal_init_inform_lost()` stay: without them messages lose calls that work |
| Nits done | "has" or "have"; a table compared with itself is not ordered; `sigma_r` is found under a former name; CONFIG-SPEC says that `init_from_no_rows` can come twice |
| Nits left | not one line: bias adjustment by name into a `cfg` without its rows; growth versions named though fixed and equal |
| Mistakes not noticed | tests for the recycled q and the columns that are partly `NA`. Not for the two that change only a message |

Left as on `dev`: a 0.2.0 fit with one catchability for two indices gives it to every index of `cfg`, also to a third.

## Numbers

Both engines, legacy preset, `newton_steps = 5`, matched by label. Every other column of
`opal_estimates()` is identical.

| Model | Estimates | `delta` | Largest difference of an estimate, engine scale | Standard errors, weights, start values |
|---|---|---|---|---|
| `opal_baseline` | 294 | 1e-12 | 2e-14 | equal within 1e-9; two estimates at a bound, so no standard errors on either |
| `wcpo_bet`, bundled inputs, `log_B0` = 15 | 270 | 1e-10 | 1e-11 | equal within 1e-9 |
| Opakapaka | 127 | 2e-12 | 2e-15 | equal within 1e-9 |
| `io_yft` | 310 | 9e-12 | 6e-15 | equal within 1e-9 |

The default engine against c8b95748: `opal_estimates()`, `opal_data_weights()`, `opal_compare()`,
`init_from()`, `summary()` and their messages are identical for fits of Opakapaka (from a data list
and from a configuration), and at the start for `opal_baseline` and the small model with each of the
three distributions and with two versions of catchability. One thing differs: with an index table that
is a tibble without a column `index` (`wcpo_bet`), `opal_data_weights()` no longer gives the
tibble's warning about a missing column.

Setup still refuses partitions and several versions over time on both engines, so the tests of those
switch its stage checks off (`names_all_stages()`); the fit objects are otherwise made as by a user.

## Gemini's review of 07e09f3d (triage.md, 2026-12-31)

| Finding | What was done |
|---|---|
| B1 | Each composition bin has its lower and upper edge in the table of the samples, and whether the sample leaves out predicted fish (`truncated`: some bin of the model is not wholly in the sample's bins). Both are observations: `delta` is NA. A size range that cuts nothing off, and one model on both engines, give no difference |
| B2 | The tolerance for whole fish goes by `rounding`, not by the sample size. Its column itself is no longer a difference |
| B3.1 | Estimates are matched by quantity and label |
| B3.2 | `init_from()` stops (`init_from_units`, new) where `length_units`, `mass_units` or `count_units` differ, on both engines; a bare list has no units. `opal_compare(parameters = TRUE)` leaves out estimates with another unit and names them |
| B4 | Versions are counted by quantity; the group comes before the quantity. The test's own list of names follows CONFIG-SPEC 5.12a |
| B5 | The unit of a slot comes from the settings, so no grid is needed |
| B6.1 | One function, `.opal_of_every_index()`, for comparison and start values |
| B6.2 | A message names the block that has no names; its rows are not in the message on missing values |
| S1 | 1 and 0 where a row is missing. No verb adds the rows alone, so the message gives calls of `parameter_values()` that fix the deviations and estimate them again; a test runs them |
| S2, S3, S4, S5 | As ruled |
| S6 | Each of the four tests now fails with its code broken (swapped bounds, no limit or no message for a value beyond the range, one index only, a wrong slope). The checks on the bounds in `test-spec-301-order.R` are back beside the original expectations |
| N1 | Rows and elements are made once, the terms once, `setdiff()`, the early return, `.opal_parameter_list_rows()` |
| N3, design 2 | As ruled. Design 2 changes nothing today: no parameter that can be estimated has the engine's name |

`R/` grew by 163 lines in this round (286 added, 123 removed, without the merge of dev), mostly in
`init-from-names.R` (+67), `objective-terms.R` (+41) and `opal-compare-engines.R` (+36): the units, the edges of the bins,
the missing rows and the messages are new; the simplifications of N1 do not make up for them.

Not covered: bins of the same model in cm and in mm count as other bins (`delta` is NA), since nothing is converted.

## Check of efc3bc4b (review.md and triage.md, 2026-12-31)

| Point | What was done |
|---|---|
| G1 | Each sample has its rule, `tails`: "accumulate", "truncate" or "weight_bins" (accumulated within the weight bins of the legacy preset, which leave out heavier fish). `truncated` is no longer a difference by itself: another rule is one only where one of the two models has fish that it leaves out. Tests with other length grids and another length-weight, both directions, both presets, and both engines for the legacy one |
| G2 | The message gives the calls of `setting()` for the units of the fit, and says that the values of `cfg` have to be in these units. A test runs the calls |
| B0 | Left out and named where only one of the fits has a unit for it |
| Cuts 2 to 5 | Done. For 2 the message speaks of "the objective" in all cases. Cut 3 is a `match()` on both tables |
| Draft | Estimates in other units |

`R/` grew by 38 lines (78 added, 40 removed): the rule of a sample needs 25 of them, because the engine's inputs do not say
whether a weight sample is on the model's own weight bins. One case is not told apart: legacy preset, a size range, and
sample bins that are a part of the model's weight bins.
10 more mistakes on purpose, all noticed.

## Mistakes made on purpose

After Gemini's review: 34 in the new code. 31 were noticed at first, three after additions to the tests (whole fish in the
first comparison, and the version and the place by name of one catchability for several indices).

Each in a copy of the package, against the new test files.

First head (8bee2ff3): 47, of which 42 were noticed at first and four more after additions to the tests.

After the check of b9482067 and the decision on `delta`: 29 more, 10 in the changes for A, F1 and F3 and 19 in the rule for
`delta`. 25 were noticed at first, four after additions to the tests (a value missing in both tables, the form of the constant
alone, one fish at the same sample size, dispersions of samples without weight).

After the rulings: 84. They are the 13 mistakes of S5 and 22 others in the code of the rulings, 35 of the first 47
(the other 12 have no code to change any more), 10 that replace those of the 12, and 4 for the two faults
below. Noticed at first: 81. Two more after additions to the tests: the sample size left out of the comparison,
and the dispersions of a multinomial fit of 0.2.0 (its test could not fail). Left: naming a row by its version
where it also has a target. No parameter has both, so it changes nothing. The first 80 ran before the
last commit (b9482067), which changes two readers and adds tests; the 4 for those readers ran on it.

**Two faults of the changes for the rulings**, found by the extended whole-model tests and corrected in b9482067,
each with a test in the small model:

* A composition sample in a step without catch of its fleet had no year in the table of the terms (`io_yft`), so
  the two engines did not match. The step now comes from the configuration's timing.
* A fit of the new engine without rows of bias adjustment was read as having none (`opal_baseline`, `wcpo_bet`),
  so a difference was said that is not there. Now what the engine uses is read: 1 for recruitment, 0 for initial ages.

`test-object-v7.R`: 9 mistakes in the messages of the engine's records, against the two slow tests as
they were and as they are now. Failures are the same in number for each (2, 3, 1, 2, 1, 4, 1, 1, 1), and 0
without a mistake. Time 108 s before, 40 s now (three processes at once).

## Where B3 reads or writes a name of the engine (for the rename of `rdev_y` to `rdev_est`)

Nothing in B3's code has `rdev_y` as text for the new engine. Fits are matched by labels and keys of the
configuration. A test renames the vector in the table and in a stored fit, and compares both with a
fit of 0.2.0.

| Place | What it does | To do for the rename |
|---|---|---|
| `R/config-parameters.R`, `.opal_parameter_spec$engine` | the one table of names | the new name, for the new engine only (see below) |
| `R/opal-names-v7.R`, `.opal_names_context_v7()` | finds the vector of each row by the column `name` of `.opal_engine_parameter_rows()` | nothing |
| `R/config-parameters.R`, `.opal_former_names` | says which vector a stored fit's old name is | **the entry `c(rdev_est = "rdev_y")`** |
| `R/opal-names-v7.R`, `.opal_stored_names()`, `.opal_present_name()` | read that table, for vectors and for random effects | nothing |
| `R/objective-terms.R`, `.opal_engine_name()` | looks a name up in the table; used for `length_comp_theta` and `weight_comp_theta` (at-bound flag of the data weights), for `sigma_r` and for the calls printed by `init_from()` | nothing |
| `R/objective-terms.R`, `.opal_term_data_v6()` | `rdev_y`, `init_rdev_a` as text: the reader of 0.2.0's fits | nothing: 0.2.0 keeps its names |
| `R/opal-data-weights.R`, `.opal_weigh_v6()` | `log_lf_tau`, `log_wf_tau` as text, for 0.2.0 | nothing |
| `engine_name` of `opal_estimates()`, `largest_diff` of `opal_compare()`, `parameter` of `metrics$at_bounds` | show the engine's name to the user | they show the new name |

**Watch in the rename itself.** The same table also reads fits and data lists of 0.2.0:
`.opal_legacy_spec("rdev_y")` (`R/opal-legacy.R:512`) finds its row by the column `engine`. If the name is
only replaced there, naming the estimates of a 0.2.0 fit stops with "No parameter for 0.2.0 field
'rdev_y'". The table needs both names, one per engine. That code is older than B3 and not changed here.

## Checks on the last code (efc3bc4b)

`upstream/dev` a04317d4 (#377, #427) is merged in; the merge had no conflicts. Everything below ran on the merge (a6efa46e),
except where it says otherwise. efc3bc4b changes one thing after it, in `.opal_bins_v6()`, whose result only `opal_compare()` uses:
a 0.2.0 data list without bin schemes (`io_yft`) pools predicted fish outside its range, which the table held as unknown, so a
fit that cuts them off would have had a `delta` without a note. Run again on efc3bc4b: the 26 test files that use `opal_compare()` or `init_from()`, extended (7,247 passed, 0 failed, 0 skipped), and `R CMD check` (as below).

* The four bundled models, one pass each at the starting values (no fit): legacy preset on both engines, `delta` without a
  note for all four. Against the default preset's setting `delta` is NA for the form of the constant, as before; besides that only the weight
  samples of `opal_baseline` differ, where the legacy preset does cut fish off. `wcpo_bet` has no compositions here.
* Whole suite, `NOT_CRAN=true`, one process per file: 200 files, 53,201 passed, 0 failed, 44 skipped.
* Extended, 8 files, 2,549 passed (one fewer than before: #427 changed two tests of `test-opal-setup.R`), 0 failed, 0 skipped: `test-names-models-v7.R` (four models, 9.3 min with other
  processes), `test-values-v7.R`, `test-opal-setup.R`, `test-opal-legacy.R`, `test-cleanup-338.R`,
  `test-plots-configured.R`, `test-io-yft-new-interface-part1.R`, `-refined.R`. Not run extended:
  `test-engine-equality.R`, `test-engine-objective.R`, `test-io-yft-matches-0.2.0.R`,
  `test-io-yft-random-effects.R`, `test-opal-baseline.R`.
* Against opal 0.2.1: `test-reference-0.2.1.R` and `test-reference-harness.R`, 336 passed, no skips.
* The default engine against c8b95748, as under "Numbers": outputs and messages identical.
* `R CMD check` (`--no-manual --ignore-vignettes --no-tests`): 0 errors, 0 warnings, 2 notes
  (`.renvignore`; `head`/`tail` not imported in the composition code), neither from this branch.
* A fit made and stored with c8b95748 (`opakapaka`) is read with `rebuild = TRUE`; check, estimates, weights, comparison and
  start values work on it.
* `test-compare-v7.R` takes about 70 s, also in the whole suite, over the 60 s the brief aims for.
* Size: the changes after the reviews add 298 lines net to `R/` (against c8b95748: +801 before, +1,099 now), although
  some code went. Most are the tables of year, step and series per term, start values by name, and `init_from_fixed`.
* Gemini's findings add 163 lines more (above).
