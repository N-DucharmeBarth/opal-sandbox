# Setup builds the new engine's inputs, part 2: time and data

## What this changes

`opal_setup()` now makes the rest of the new engine's inputs: the events of every step in the order the engine will run them, the catch each one takes, recruitment, the index and composition records with their observations, and how each sample's bins are compared with the model's length bins. The code is in the new file `R/engine-records.R`, one function per table (`dev/ENGINE-SPEC.md` sections 3.1, 3.2 and 3.4). As in part 1, setup makes and checks the tables for every model but does not store them: nothing uses them before #299 to #301.

Models still run on the 0.2.0 engine, and no model that ran before changes. What a user can notice:

* **Model years that do not start in January now take annual data rows.** `opal_setup()` used to stop (`opal_stage_year_start`). An annual index or composition row belongs to the model year that contains the middle of its calendar year; annual catch is split by months. The 0.2.0 engine runs these models already. It takes every observation at the start of its step, so an annual index lies 9 months before its midpoint with an October start (6 with January).
* **A warning about incomplete model years** (`opal_config_years_incomplete`). `opal_config()` takes the first and last model year from the data. With annual catch and a start other than January, both hold only part of a year's catch. Their harvest rate is then too low, and spawning biomass can seem to recover at the end. The warning names the years and gives the `first_year` and `last_year` that leave them out. It covers monthly and seasonal catch too. The default years do not change.
* **Weight compositions without the settings `weight_bin_start`, `weight_bin_width` and `weight_bin_count` pass setup.** Only the 0.2.0 engine needs these settings, so `opal_obj()` stops for such a model until the new engine is there, and setup says so. The legacy preset still needs them.
* **The message on the start of model years** (`opal_config_year_start`) now counts the observations that move to the next model year (index rows and composition samples). It also counted catch rows, which are split by month instead.
* **A catch interval with a method that takes the catch at one instant** is now named as such (`opal_setup_catch_interval`) instead of as something for a later stage.
* **A model with no `timing` rows for its catch stops in setup** also when `opal_obj()` cannot run it (left open in part 1).

Please check these in particular:

* **When the catch counts as incomplete.** The warning asks only whether the first fishing month of the first year and the last fishing month of the last year have a catch row. A fishing month is one with catch in at least half of the model years with catch. So a closed season or a single empty month in between gives no warning, and catch rows with value 0 cover their months. A month counts when any fleet has catch in it: if one fleet's data stop early while another's go on, there is no warning.
* **Creep in the order of time.** An index can have several rows in one step. The new tables order them by their midpoints. The 0.2.0 inputs can have them in another order, for example a November row before a first-quarter row; `opal_obj()` uses that order until #301.
* **Tails (#380).** The new tables follow the decision: `"accumulate"` puts fish outside `min_size` and `max_size` in the end bins, `"truncate"` drops them, both in data and prediction. Under `"truncate"` the sample size is that of the fish inside, before `n_cap` and `var_adjust`. The legacy preset keeps the rule of 0.2.0, which the tables call `"truncate_predicted"`. Until #301 `opal_obj()` still uses the rule of 0.2.0 under both presets, so the warning `opal_setup_truncate_tails` stays as it is; with #301 it must be for the legacy preset only.
* **The size range now applies to every sample**, as `CONFIG-SPEC.md` section 5.2 says. 0.2.0 ignores `min_size` and `max_size`, without a message, for samples whose bins are not the model's. A default-preset model with such samples and a size range will therefore change with #301. A sample bin that lies partly inside the range is kept whole, because its fish cannot be divided.
* **Weight compositions with fish heavier than the weight grid** also change with #301 under the default preset: the new tables put these predicted fish in the last bin, 0.2.0 in none.
* **Samples in a step without catch.** Under the default preset they will be compared with the numbers at age times selectivity, not with a flat composition. Setup does not say this yet of a model that `opal_obj()` runs, because it is not true there until #301.
* **The tests compare the tables with the 0.2.0 inputs**, which other code makes from the same configuration. Both use the same functions for catch by step, for units and for rounding counts, so an error there would not show.

## Checks and sources

**Checked** on Linux with R 4.6.2, at 004241a8 on part 1 (fb360819). "Before" is `dev` 59bd47ab, so the comparisons cover both parts. Three commits came after:

* 6a66c6ee skips the search for incomplete years when both years are given. The five affected test files and the 8 memory cases passed on it.
* 4ee830d4 changes when the warning about incomplete model years is given and which years it suggests; 9d7311a5 changes documents only. At 9d7311a5, `test-opal-config.R` (242 checks), `test-opal-setup-catalogue.R` (15), `test-spec-298-records.R` (32) and `test-spec-298-state.R` (85) pass, the memory case `opaka_setup` allocates the same as before, and `document()` changes nothing. The full suite, R CMD check, captures and reference tests were not run again.

The other results, at 004241a8:

* **Full test suite with the extended tests** (`OPAL_EXTENDED_TESTS=true`): 0 failures, 22,603 checks passed. Four tests were skipped: the benchmark (its memory cases ran separately, below), the two Opakapaka simulation self-tests, which have their own switch, and one that runs only in R CMD check.
* **R CMD check** (no vignettes, no manual): 0 errors, 0 warnings, 2 NOTEs (`.renvignore`, and `head` and `tail` without their package), as before.
* **Same output as before:** 9,963 of 9,966 captures of tables, messages, engine inputs and objectives are identical. The other three are messages of setup: Opakapaka with cessation growth and a first reference age of 0 now stops (part 1), and the message about `fraction_end` on index and composition rows is reworded (two captures).
* **Reference tests against opal 0.2.1:** all four models reproduce it (Opakapaka, IO YFT, opal_baseline, WCPO BET).
* **Swordfish B7 and albacore M3**, converted with their case-study scripts: every table of both parts equals the 0.2.0 inputs to 1e-12.
* **Do the tests notice errors?** 18 errors were put into the new code one at a time; the new tests found each one. One needed a test that was then added. Four more tests, in `test-spec-298-records.R`, are by a separate author, who wrote them from the specification.
* **Memory, the 8 cases that build data, configuration, import, setup or model inputs:** all pass, and no object grows. `opaka_setup` allocates 15.73 MB, 7.7% more than the committed baseline; the gate is 10%. `dev` is at 15.48 MB and part 1 at 15.65 MB.

| `opal_setup()` | Before | After | Allocation |
|---|---|---|---|
| Opakapaka, median | 0.27 to 0.34 s | 0.29 to 0.39 s | 15.5 to 15.7 MB |
| `io_yft_obs`, median | 8.4 to 9.2 s | 2.8 to 3.1 s | 1,666 to 1,209 MB |

Times are from two runs on a busy machine. For Opakapaka they show no clear difference.

**Not run:** Windows, macOS, the timing cases, the instruction counts, the vignettes and the PDF manual.

**Sources.** No new method and no borrowed code.

NEWS (for the release that has it):

> * `opal_setup()` accepts annual data rows in models whose years do not start in January: an annual index or composition row belongs to the model year that contains the middle of its calendar year, and annual catch is split by months (#298).
> * `opal_config()` warns when the catch covers only part of the first or last model year that it took from the data (#298).
> * `opal_setup()` accepts weight compositions without the `weight_bin_*` settings under the default preset. `opal_obj()` cannot build these models yet and says so (#298).
> * A `fraction_end` for catch that is taken at one instant is the error `opal_setup_catch_interval` (#298).

Closes #298. Stacked on part 1 (`298-engine-inputs`): merge that first.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (run as `R CMD check`, without vignettes and manual)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HxAj7oAisPXT19tb8
