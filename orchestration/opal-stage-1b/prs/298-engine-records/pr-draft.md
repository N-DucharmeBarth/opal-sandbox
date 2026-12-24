# Setup builds the new engine's inputs, part 2: time and data

## What this changes

`opal_setup()` now makes the rest of the new engine's inputs: the events of every step in the order the engine will run them, the catch each one takes, recruitment, the index and composition records with their observations, and how each sample's bins are compared with the model's length bins. The code is in the new file `R/engine-records.R`, one function per table (`dev/ENGINE-SPEC.md` sections 3.1, 3.2 and 3.4). As in part 1, setup makes and checks the tables for every model but does not store them: nothing uses them before #299 to #301.

Models still run on the 0.2.0 engine, and no model that ran before changes. What a user can notice:

* **Model years that do not start in January now take annual data rows.** `opal_setup()` used to stop (`opal_stage_year_start`). An annual index or composition row belongs to the model year that contains the middle of its calendar year; annual catch is split by months. The 0.2.0 engine runs these models already. It takes every observation at the start of its step, so an annual index lies 9 months before its midpoint with an October start (6 with January).
* **A warning about incomplete model years** (`opal_config_years_incomplete`). `opal_config()` takes the first and last model year from the data. With annual catch and a start other than January, both hold only part of a year's catch. Their harvest rate is then too low, and spawning biomass can seem to recover at the end. The warning names the years and gives the `first_year` and `last_year` that leave them out and give no second warning. It covers monthly and seasonal catch too. The default years do not change (decided by the user, 2026-12-24).
* **Weight compositions without the settings `weight_bin_start`, `weight_bin_width` and `weight_bin_count` pass setup.** Only the 0.2.0 engine needs these settings, so `opal_obj()` stops for such a model until the new engine is there, and setup says so. The legacy preset still needs them.
* **The message on the start of model years** (`opal_config_year_start`) now counts the observations that move to the next model year (index rows and composition samples). It also counted catch rows, which are split by month instead.
* **A catch interval with a method that takes the catch at one instant** is now named as such (`opal_setup_catch_interval`) instead of as something for a later stage.
* **Size limits are checked for every composition.** A `min_size` or `max_size` that is negative or not finite is an error (`opal_setup_likelihood`). It used to pass for weight compositions without the `weight_bin_*` settings.
* **Weight compositions with `weight_bin_*` settings but no `length_weight`** stop with an error that names it, not with an error of R.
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

## After the Gemini review

All findings are fixed. None changed the result of a model, because models still run on the 0.2.0 engine.

* **Bin edges and size limits near an edge of the grid** (B1). An edge or a limit within `length_edge_tol` or `weight_edge_tol` of a grid edge now is that edge before the bins are chosen, as in 0.2.0. Before, a limit just below an edge could keep one bin too many. The end of the last bin is now read from the grid, which also corrects one bin too many with an edge tolerance of 0.
* **Weight compositions** (B2, B3). Samples that are not used no longer give a stray warning of R. With `weight_edge_tol = 0` the last bin of a size range is kept.
* **Samples whose edges differ by more than the tolerance** (B4) no longer share a mapping, so the order of the samples does not matter.
* **Order of the composition records** (S1): by the time in the model year, as for indices.
* **Size limits** (S2): checked for every row. A size range without any fish of a fleet gives a message (`opal_setup_composition_outside`), for now only for models that wait for the new engine.
* **Incomplete model years** (N1, D3): "1 fishing month", and the suggested years are tested themselves.
* **Specifications** (N2, N3, D1, D2): what the limits mean without model bins, who reads the columns that the walk does not need, and several `length_weight` versions (stage 8).

**One difference from 0.2.0 remains under the legacy preset.** When the bin edges of two samples are not the grid's and agree within the edge tolerance, 0.2.0 gives the second sample the mapping of the first, so its result depends on the order of the samples. The new tables give each its own. The difference is of the size of the tolerance, by default 1e-8 of a bin. The tables of the four bundled models agree with 0.2.0. `ENGINE-SPEC.md` lists it with the acceptance tests of #298.

The untested behaviours that the review found (S3) now have tests. We also went through every setting that the new code reads, and each now has a test with a value other than the default.

## Checks and sources

**Checked** on Linux with R 4.6.2. The numbers below are from 098d8a11, on `dev` c4926d37 with part 1. The extended suite and R CMD check ran on the same commits on `dev` as it is after part 1 (PR 402) is merged. "Before" is `dev`, so the comparisons cover both parts.

* **Tests at this commit:** `engine-inputs`, `engine-records`, `length-grid`, `opal-config`, `opal-legacy`, `opal-setup-catalogue`, `opal-setup`, `opal-structure`, `setup-start-messages`, `silent-changes-gemini`, `silent-changes-registry`, `silent-changes`, `spec-298-records-review`, `spec-298-records`, `spec-298-state`, `spec-298-tables`, `spec-379-priors`: 23,293 checks, 0 failures, 2 skipped. At b6dc0dab and shortly before, 142 of the 144 test files, each on its own: 25,367 checks, 0 failures, 19 skipped. The other two are the reference and the memory tests below.
* **Extended suite:** 0 failures, 37,937 checks, 4 tests skipped (they need a switch of their own or an installed package).
* **R CMD check** without vignettes and manual: 0 errors, 0 warnings and 2 NOTEs, both there before (`.renvignore`; `head` and `tail` without import).
* **Same output as before:** 9,963 of 9,966 captures of tables, messages, engine inputs and objectives are identical to `dev`. The other three are messages of setup: Opakapaka with cessation growth and a first reference age of 0 now stops (part 1), and the message about `fraction_end` on index and composition rows is reworded (two captures).
* **Reference tests against opal 0.2.1:** all four models reproduce it (Opakapaka, IO YFT, opal_baseline, WCPO BET).
* **Swordfish B7 and albacore M3**, converted with their case-study scripts: every table of both parts equals the 0.2.0 inputs to 1e-12 (at 004241a8).
* **Hand-worked tests:** `test-spec-298-records.R` and `test-spec-298-records-review.R` are by a separate author, who worked the values out from the specification. The second file is for the Gemini review: 28 tests, 12 of which fail without the fixes. It is in unchanged. In the first file these expectations differ from the author's version before the review (0b5e99f3):
  * "R12: unedited catch rows follow the catch method": the expected catch time under `"pope"` is removed. It comes with that method (stage 6).
  * "R12: a split row keeps its step and share; its fraction follows the method": the same.
  * "R18: asking for catch_weighted in a step without catch gives a message": the exact text is "1 length composition sample of", no longer "samples".

  The author had changed one expected value earlier (862582de): observations with `add_to_comp` are divided by 1 + 4 × the constant, as R54 and R32 say.
* **Do the tests notice errors?** We put in 242 errors one at a time: 171 in the code and 71 in single columns of the tables, among them those that the reviewers had found to pass. The separate author's tests find 183. The other 59 are found by `test-engine-records.R`, without its comparison with the 0.2.0 inputs. This was before the last two changes. The reviewer then found three more that passed; each now fails a test worked out by hand.
* **Memory, the 8 cases that build data, configuration, import, setup or model inputs:** all pass, and no object grows beyond its gate. `opaka_setup` allocates 15.77 MB, 8.0% more than the committed baseline (`dev`: 15.51 MB, 6.2% more; part 1 alone: 15.77 MB); the gate is 10%.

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
> * `opal_setup()` stops for a `min_size` or `max_size` that is negative or not finite, for every composition (#298).
> * A `fraction_end` for catch that is taken at one instant is the error `opal_setup_catch_interval` (#298).

Closes #298. Stacked on part 1 (`298-engine-inputs`): merge that first.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (R CMD check without vignettes and manual)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HxAj7oAisPXT19tb8
