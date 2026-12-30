# Notes: #298, part 1 (state)

Branch `298-engine-inputs` (fork), on `297-form-registry` e52c3cc4. Design: `design.md`. No name or column departs from it; the review added one message and "needs" for a single item, both now in the design. Head and checks: `pr-draft.md`.

## Settled while building

* `steps` is in part 1, though the design's list of part 1 does not name it.
* **Rounding of reference ages.** `(k / 12) / (1 / 12)` is not exactly k for k = 5, 7, 10, 14 and others, and `get_growth()` compares exactly. `.opal_whole_steps()` makes ages within 1e-8 of a whole step whole, in the adapter, the builder and `.opal_growth_curve()`. Exact values do not change.
* A version that no target uses has no row, and its parameters are not in the model, as in the adapter.
* `initial_ages$bias_adjustment` is 0 without rows, as in 0.2.0 (#358). The default of recruitment is 1 (part 2).
* If the adapter stops with an error, the builder does not run: the same problem would be reported twice.
* `.opal_adapter_limits()` holds the two reasons why 0.2.0 cannot run a model. It goes with #301, when `opal_obj()` uses the new engine.

## For the reviewer

* The state tables are now listed in `dev/ENGINE-SPEC.md` section 3, marked *(proposed, #298)* where they say when setup stores them.
* `opal_config()` refuses vectors at length when bins equal age classes (`R/config-biology.R`), so only an edited configuration reaches the lifted case.
* `setup_bias_adjustment` reads the new tables (Gemini's finding 9), so it also speaks when `inputs` is `NULL`.
* A model with `initial_f` for some fleets only still stops in setup, in the counts checks, with or without length bins; the builder accepts it.

## Review fixes (`review.md`, `fix-brief.md`)

All findings that the brief takes are done, in one commit, and the eight spec tests in another. Choices:

* **1.** `.opal_k_multiplier_ages()` holds the rule for the builder and the check, and rounds like the reference ages. The new error also covers ages above the last age of growth (`min_age` above one step); `opal_obj()` stopped there as well.
* **Bug found on `dev`, not fixed here: K multipliers and a `min_age` that is whole only but for rounding.** The adapter computes `min_age / dt` and then cuts off the decimals, so an age, or the row a multiplier is read from, can be one too low. With multipliers 0.9, 1.1 and 1.2 at index 2 to 4 and `min_age` 5/12 years by months, it takes 0.9, 0.9 and 1.1; with 7/12 setup stops with "element 1 is missing".
  * Affected: steps of 1, 2 or 4 months, and `min_age` of certain numbers of steps, such as 5, 7 or 14. Annual, half-year and quarterly models are not.
  * Ways to get there: an edit of `cfg$settings`, or an imported model with `min_age` 7 or 14 that is then changed with a verb. The import alone is right.
  * No bundled model has it, and the reviewer found none in the sandbox. It came with the adapter (#242) and is in no release.
  * One call fixes it, `.opal_whole_steps()` around `min_age / dt` in `.opal_adapter_context()`. It changes results, so the user decides. It is ready on `tmp-298-min-age` (28dbb6b5), with its text in `pr-draft-min-age.md`.
* **2.** The check of selectivity is a phase of its own before the adapter, still named "inputs"; it names the first such fleet, as before.
* **3.** `.opal_vectors_at_length()` serves both functions.
* **5.** The design's signatures stay; the values already made are optional last arguments.
* Removed as redundant: my scan of the builder's code for RTMB calls. The spec test masks them at run time and also catches a call in a helper.
* Each fix was undone in a copy: the new test for it failed, and no other in `test-engine-inputs.R`.

## After the fix check

fb123e17 has the three nits: the two copies of the multiplier-age rule name each other; `init_from()` makes setup's check, so it names a fleet without selectivity; the new error formats each age by itself.

## Gemini's review of part 1 (`gemini-review.md`, `gemini-fix-brief.md`)

Branch `tmp-298-gemini-fixes` from fb360819, rebased onto `dev` abd9c282 as `tmp-298-gemini-rebase`. All 14 findings were reproduced and are fixed, one commit per topic. Each new test fails with the code of fb360819, apart from added cases that only guard.

* **1, 11.** `.opal_engine_version_at()` and `.opal_engine_selectivity_at()` as in e8eac4da of #299, word for word. `.opal_data_frame()` stops on columns of other lengths: 1.4 microseconds a call. `ifelse()` in the builder: the ones on empty vectors are gone, also in `.opal_whole_steps()`, which returned logical for `numeric()` and for all-NA ages. The `ifelse()` calls in `R/opal-legacy.R` feed the 0.2.0 inputs, not these tables, and were left.
* **2.** Below.
* **3.** Sets are added to `partition_sets` after the groups, named by row number (`"partitions 2 3"`; `make.unique()` against a group of that name). `.opal_engine_biology()` now returns `biology` and `partition_sets`. #299's stop for a biology that does not cover all partitions stays as it is; it has to go on the table inside that list.
* **4.** The error names the parameter and the two values. The import always writes a basis: the four bundled models have vectors at age and at length, and a vector of another length stops the import as before. **One row without a basis** passes setup and stops `opal_obj()` with 0.2.0's own error ("M has length 1, ..."), as before. #299 has to say what it means there (one value for every age would be natural).
* **5.** `.opal_setup_in_use()` gives the configuration without unused versions; the counts, the selectivity checks and the length-grid check use it. So wrong rows of a version that nothing uses no longer stop setup, with or without length bins. Compositions count when in the calendar and with `use = TRUE`. `length_weight` stays required for weight compositions that are out of use: 0.2.0's data preparation still reads them (#301 can drop this).
* **6.** Partitions by name everywhere; `group` in the order of the rows and in the keys.
* **7.** Compared in steps, so 7/12 and 7 * (1/12) years count as equal. Under cessation the text says that the spread of length at age divides by the difference.
* **8, 12, 13.** As suggested. M at length is checked with the growth of its own biology row.
* **9.** `.opal_bias_engine_inputs()` puts the new tables in the shape that the functions of `opal_bias_adjust()` read, so both routes use the same rules. The adapter comparison checks that they agree on every model. The recruitment rows are read from `cfg$parameters`; with part 2, `settlement` has them.
* **14.** `.opal_key()`; the comment on `.opal_engine_growth_at_start()`; `version_index` in ENGINE-SPEC 3.3. **Leftover rows:** they are in the tables and no curve reads them. An estimated one reached the optimizer with gradient 0, in 0.2.0 too (`growth_k` under cessation, `growth_richards_b` under von Bertalanffy growth), and nothing said so. Setup now has the message `setup_parameter_unused`, with the call that fixes it (the form of #379). It comes in the diagnostics phase, so that it does not stand before a `stage_` error. The model itself is unchanged.
* **ENGINE-SPEC section 3** states what the author of the tests found missing. Nothing looked wrong when written down.

### Quotients by `dt` that are compared or used as an age (finding 2)

| Where | Use | Verdict |
|---|---|---|
| `.opal_engine_options()`, `first_age` | age | was not rounded; now `.opal_whole_steps()` |
| `.opal_adapter_context()`, `min_age` | age, integers | rounded (fb360819) |
| `.opal_engine_values()` and the adapter, A1 and A2; `.opal_growth_curve()` | compared by the curves | rounded |
| `.opal_setup_check_growth_ages()` | `%in%` the classes | rounded |
| `.opal_setup_check_growth_values()`, A1 = A2 | compared | was compared in years; now in rounded steps |
| `.opal_weight_at_age()`, `.opal_config_sd_at_age()` in `R/config-defaults.R`: A1, A2 of `get_sd_at_age()` | `idx < A1`, `idx >= A2` | harmless: the SD is continuous there, so the other side of the test gives the same value to rounding |
| `.opal_check_reference_ages()` | whole or not | has its own tolerance, 1e-8 |
| `.opal_cessation_start()`, `R/config-defaults.R` (curve at A) | index | `round()` |
| `R/config-biology.R`, `n_age` from the oldest age | count | `ceiling(x - 1e-8)` |
| `R/config-defaults.R`, `first`; `.opal_sel_grid()`; `.opal_form_reference_lengths()` | axis or interpolation | not compared |
| `1 / dt`, `12 * dt` in the calendar, config, structure and legacy code | counts | `round()` |
| `growth_t50`, `growth_age_offset` | in the curve | not compared |

### Mutations

66 changes of the code (one at a time) and 117 changes of a column (the last element of each column of each table made wrong). First against the 38 hand-worked tests of the separate author (correction, 2026-12-24: one expected value, NA for maturity and fecundity beside a spawning potential, was wrong and had been deleted in 13f2ac1b; it is back with the right value in `tmp-298-part1-final`): 136 fail there. The other 47 got a check worked out by hand in `test-engine-inputs.R` (tests named "by hand: ...", not from the adapter), and 46 of them then fail. The one left, "rows: versions by target order", cannot change a result: a parameter's rows have a version or a target, never both (CONFIG-SPEC 5.9), so it does not matter which is sorted first. Run at ddbb8e32 and 1a98b9ed, before the rebase; the rebase did not touch the tables' code.

| Change of the code | First failing test of the spec tests | Else the check by hand |
|---|---|---|
| steps: t_start wrong | steps: annual model, every column |  |
| steps: year of the next step | steps: annual model, every column |  |
| steps: dt 1 | steps: quarters of model years that start in July, every col |  |
| partitions: row order | partitions and partition_sets: one partition, and three area |  |
| partition names of versions: row order | none | partitions in another order give the same version_i |
| sets not sorted | partitions and partition_sets: one partition, and three area |  |
| bins: upper is mid | length_bins: every column, on two grids, and NULL without on |  |
| bins: start one bin late | length_bins: every column, on two grids, and NULL without on |  |
| first_age rounded off | finding 2: first_age is the whole number of steps |  |
| first_age in years | finding 2: first_age is the whole number of steps |  |
| first_growth_age from min_age | K multipliers: age in steps is index + first_age - 1 |  |
| lambda swapped | options: each lambda with its value, 0 with use = FALSE, and |  |
| names: catchability without data kept | none | every row of versions, version_index and biology |
| names: blocks from one step late | version_index: the version of each target and step, with blo |  |
| names: change of partition ignored | finding 3: biology names a set of partitions that is no conf |  |
| versions: all, also unused | none | every row of versions, version_index and biology |
| versions: form by name only | versions: every row, sorted by quantity and name, with form |  |
| version_at: exact step | none | every row of versions, version_index and biology |
| version_at: first instead of last | none | every row of versions, version_index and biology |
| version_at: empty guard gone | steps: annual model, every column |  |
| selectivity_at: length even when none | none | every row of versions, version_index and biology |
| selectivity_at: age always | initial_removals: fleet, position of its F and selectivity a |  |
| biology: sets always all | finding 3: biology names a set of partitions that is no conf |  |
| biology: new sets not added | finding 3: biology names a set of partitions that is no conf |  |
| biology: one row only | finding 3: biology names a set of partitions that is no conf |  |
| biology: fraction 0.5 | biology: one row naming every version |  |
| rows: estimate not effective | none | a dispersion of compositions that are not used is f |
| rows: unused versions kept | none | every value of a version, and none of a version tha |
| rows: index not ordered | parameters: every value on the estimation scale |  |
| rows: versions by target order | none | none: no effect, see above |
| rows: group not in the order | none | phases of rows without one, of fixed rows and of a  |
| values: selectivity natural | parameters: every value on the estimation scale |  |
| values: no scale | parameters: every value on the estimation scale |  |
| values: only init converted | random and bounds: random elements are listed and keep their |  |
| values: ref ages not rounded | K multipliers: age in steps is index + first_age - 1 |  |
| constants also parameters | constants and version_values: each value where version_value |  |
| map: share ignored | map: fixed, shared within a version and shared across versio |  |
| map: all free | map: fixed, shared within a version and shared across versio |  |
| random always FALSE | random and bounds: random elements are listed and keep their |  |
| random always TRUE | random and bounds: random elements are listed and keep their |  |
| bounds swapped | parameters and bounds: selectivity bounds and the compositio |  |
| version_values: index is position | constants and version_values: each value where version_value |  |
| version_values: position within version | parameters: every value on the estimation scale |  |
| phases: table not masked by the map | none | phases of rows without one, of fixed rows and of a  |
| phases: free lost | phases: none, the parameter column, the table, and only fixe |  |
| phases: group not in the key | none | phases of rows without one, of fixed rows and of a  |
| phases: fixed rows count | finding 8: a phase on fixed rows only gives phases NULL |  |
| phases: NA stays NA | none | phases of rows without one, of fixed rows and of a  |
| priors: selectivity natural | priors: one row per element, on the estimation scale, also o |  |
| priors: natural scale | priors: one row per element, on the estimation scale, also o |  |
| priors: spread not converted | none | a prior in years is one in steps |
| priors: type of the table | priors: one row per element, on the estimation scale, also o |  |
| priors: lambda 1 | priors: one row per element, on the estimation scale, also o |  |
| priors: mapped_only ignored | none | the priors that count, and none on a fixed input |
| priors: none kept out not | none | the priors that count, and none on a fixed input |
| initial_removals: selectivity of step 2 | none | the initial catch is taken with the selectivity of  |
| initial_removals: always empty | initial_removals: fleet, position of its F and selectivity a |  |
| initial_removals: position 1 | initial_removals: fleet, position of its F and selectivity a |  |
| initial_ages: always empty | initial_ages: age class, position of its deviation and bias |  |
| initial_ages: bias by row | none | the bias adjustment of an initial age is that of it |
| initial_ages: bias 1 without a row | none | the bias adjustment of an initial age is that of it |
| K multipliers count from 1 | K multipliers: age in steps is index + first_age - 1 |  |
| growth at start: sd ages | none | SDs of length at age between the reference ages |
| growth at start: no offset | cessation growth: mean length and SD at age at the start val |  |
| growth at start: Richards b dropped | Richards growth: mean length and SD at age at the start valu |  |
| growth at start: first row always | none | the growth of each biology |

Test names are cut at 60 characters. Columns whose last element no spec test saw, and the check that now does:

| Column | Check by hand |
|---|---|
| version_index quantity, version_index target, version_index from_step, version_index version | every row of versions, version_index and biology |
| version_values index, parameters par_sel, parameters log_SD1, parameters log_SD2 | every value of a version, and none of a version tha |
| map log_sigma_r, map log_init_F_f, map init_rdev_a, map cpue_creep, map log_cpue_tau, map log_cpue_omega, map log_L1, map log_L2, map log_k, map log_k_mult, map log_CV1, map log_CV2, map log_SD1, map log_SD2 | which elements are fixed, for every parameter |
| bounds parameter, bounds position, bounds lower, bounds upper | the bounds of every element, with those of the tabl |

## For other issues

* **Part 2:** catch without `timing` rows passes setup when `inputs` is `NULL` (review, finding 2). The builder of part 2 calls `.opal_catch_steps()`, which stops; test it there.
* **#301:** its outputs need the target and index of each parameter element. Two columns in `bounds`, which has one row per element, would do (review, question 5). `bounds` also has rows for random effects, which the optimiser's bounds must leave out.
* **#300:** `cpue_creep` can be absent and then means 0. The two questions about prior counts (review) are with the user.

* **#299, #301:** an imported model without `log_init_F_f` has no `initial_removals`; 0.2.0's adapter gives every fleet 1e-8.
* **#348 (a0eefdbb):** its conflicts with this branch are those it has with #297, plus one in `opal_setup()`: `on_context` now also sets `context`. Keep both. `context` stays `NULL` when `inputs` is `NULL`.
* **#379:** merged. The rebase onto abd9c282 had conflicts in the diagnostics list of `opal_setup()` (`setup_bias_adjustment_fixed` stays right after `setup_bias_adjustment`, as in `dev`) and in the list of `test-opal-setup-catalogue.R` (both kept). `opal-legacy.R`, `opal-object.R` and CONFIG-SPEC merged by themselves and read right; `init_from()` keeps its new code after our check of fleets without selectivity.
* **Part 2, with Gemini's fixes:** `.opal_engine_biology()` returns a list; `.opal_setup_composition_fleets()` should use part 2's cache of `samples`; `.opal_bias_engine_inputs()` can read `settlement`.

* **Part 2:** at 4b5f6589 `opaka_setup` is at 1.080 times the committed baseline (gate 1.10), so part 2 has about 0.29 MB left (before Gemini's fixes and the rebase, 0.41 MB). The throwaway builder needed 2.4 MB for all tables; more savings in setup's helpers will be needed.
* **#360:** the errors for reference ages list the ages of growth (from one step), which differ from the model's age labels when `min_age` is not `dt`.

## Outside the package tests

* Swordfish B7 and albacore M3 (converted with their case-study scripts): every table equals the adapter's to 1e-12, by the function the tests use (`expect_equal_adapter()`), and setup's messages are as expected.
* K multipliers: `compare/k-multipliers.R`, 78 models (`min_age` 0 to 2 steps and 1 to 14 months, both plus groups) against e52c3cc4. Inputs, objective and gradient of the 74 that run are identical, and so are all messages but one: `setup_bins_grid_short` of a model with the bug above, whose new length is the right one. These models have `min_age` as steps times `dt`, so they do not cover ages typed as 5/12; `compare/min-age-typed.R` does. The other 4 stop with the new error, where `opal_obj()` stopped. a930e966 had different messages in 20 of the first 36.
* `.opal_catch_steps()`: identical to the base for the five bundled configurations, B7 and M3; also with shuffled rows, duplicated rows, two pulses, a pulse row for one step, and no pulse row (the same error).

## Checks

Results are in `pr-draft.md` (the rebased head against `dev` abd9c282). Before that: Base e52c3cc4, scripts of `../297-form-registry/compare/`.
