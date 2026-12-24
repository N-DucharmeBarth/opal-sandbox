# Setup builds the new engine's inputs, part 2: time and data

## What this changes

`opal_setup()` now makes the rest of the new engine's inputs: the events of every step in the order the engine will run them, the catch each one takes, recruitment, the index and composition records with their observations, and how each sample's bins are compared with the model's length bins. The code is in the new file `R/engine-records.R`, one function per table (`dev/ENGINE-SPEC.md` sections 3.1, 3.2 and 3.4). As in part 1, setup makes and checks the tables for every model but does not store them: nothing uses them before #299 to #301.

Models still run on the 0.2.0 engine, and no model that ran before changes. What a user can notice:

* **Model years that do not start in January now take annual data rows.** `opal_setup()` used to stop (`opal_stage_year_start`). An annual index or composition row belongs to the model year that contains the middle of its calendar year; annual catch is split by months. The 0.2.0 engine runs these models already. It takes every observation at the start of its step, so an annual index lies 9 months before its midpoint with an October start (6 with January).
* **A warning about incomplete model years** (`opal_config_years_incomplete`). `opal_config()` takes the first and last model year from the data. With annual catch and a start other than January, both hold only part of a year's catch. Their harvest rate is then too low, and spawning biomass can seem to recover at the end. The warning names the years and gives the `first_year` and `last_year` that leave them out. It covers monthly and seasonal catch too. The default years do not change (decided by the user, 2026-12-24).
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
* **Times that are equal but for rounding**, for example 0.3 and 0.1 + 0.2, are one time in the new tables: times of catch, indices and compositions that agree to 1e-9 get the value 0 or 1 when they are that near to it, else the smallest of them. Other times stay exactly as given. This matters only for times that a user edits, which setup refuses until stage 6.
* **Samples in a step without catch.** Under the default preset they will be compared with the numbers at age times selectivity, not with a flat composition. Setup does not say this yet of a model that `opal_obj()` runs, because it is not true there until #301.
* **The tests compare the tables with the 0.2.0 inputs**, which other code makes from the same configuration. Both use the same functions for catch by step, for units and for rounding counts, so an error there would show only in the tests with values worked out by hand.

## Checks and sources

**Checked** on Linux with R 4.6.2. The head is 3069dc76, on part 1 (fe93a767), which is on `dev` abd9c282. "Before" is `dev`, so the comparisons cover both parts.

* **Tests at this commit:** the files that the last change touches or that test it (`engine-records`, `engine-inputs`, `spec-298-records`, `spec-298-state`, `spec-298-tables`, `opal-setup`, `opal-setup-catalogue`, `opal-config`, `opal-structure`, `setup-start-messages`, `silent-changes`): 0 failures. At b6dc0dab and shortly before, 142 of the 144 test files, each on its own: 25,367 checks, 0 failures, 19 skipped. The other two are the reference and the memory tests below.
* **Not run at this commit:** the extended tests other than the reference tests, and R CMD check. At 004241a8, before the last changes and the rebase, they gave 0 failures (22,603 checks passed) and 0 errors, 0 warnings, 2 NOTEs (`.renvignore`, and `head` and `tail` without their package).
* **Same output as before:** 9,963 of 9,966 captures of tables, messages, engine inputs and objectives are identical. The other three are messages of setup: Opakapaka with cessation growth and a first reference age of 0 now stops (part 1), and the message about `fraction_end` on index and composition rows is reworded (two captures).
* **Reference tests against opal 0.2.1:** all four models reproduce it (Opakapaka, IO YFT, opal_baseline, WCPO BET).
* **Swordfish B7 and albacore M3**, converted with their case-study scripts: every table of both parts equals the 0.2.0 inputs to 1e-12 (at 004241a8).
* **Hand-worked tests:** `test-spec-298-records.R` is by a separate author, who wrote it from the specification. All of it is in, except for these expectations, which we changed or removed:
  * "R12: unedited catch rows follow the catch method" and "R12: a split row keeps its step and share": the expected catch times under `"pope"` are removed, one in each. They come with that method (stage 6).
  * "design section 2: the steps are the calendar" is removed. `test-spec-298-tables.R` has the same expected values.
  * "R18: asking for catch_weighted in a step without catch gives a message": the message may now say "1 ... sample" as well as "1 ... samples".

  The author changed one expected value (862582de): observations with `add_to_comp` are divided by 1 + 4 × the constant, as R54 and R32 say. The author removed none.
* **Do the tests notice errors?** 192 errors were put in one at a time: 121 in the code and 71 in single columns of the tables. The separate author's tests found 133. The other 59 are found by tests in `test-engine-records.R`, without their comparison with the 0.2.0 inputs. A reviewer then put in 32 other errors: seven passed every test, and two were found only by the comparison with the 0.2.0 inputs. Each of the nine now fails a test with values worked out by hand. The file has 18 such tests: 11 from the first round and 7 from the second.
* **Memory, the 8 cases that build data, configuration, import, setup or model inputs:** all pass, and no object grows beyond its gate. `opaka_setup` allocates 15.78 MB, 8.1% more than the committed baseline (part 1: 15.77 MB); the gate is 10%.

Times of an earlier version (004241a8) against `dev` 59bd47ab:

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

- [ ] `devtools::check()` passes locally (to run on the final commit; passed at 004241a8)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HxAj7oAisPXT19tb8
