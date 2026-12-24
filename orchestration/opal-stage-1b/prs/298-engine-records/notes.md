# Notes: #298, part 2 (time and data)

Branch `298-engine-records` (fork), built on part 1 at fb123e17, rebased on fb360819 (`tmp-298-rebase`, on `dev` 59bd47ab). Design: `../298-engine-inputs/design.md` sections 9 and 12, and `part-2-brief.md` there. Head and checks: `pr-draft.md`.

## For the user

1. **n under `"truncate"`.** Built as n of the fish inside = n times the share inside, before `n_cap` and `var_adjust`. 0.2.0 counts all fish, also those outside.
2. **The size range on samples with other bins than the model's.** `CONFIG-SPEC.md` 5.2 says it applies to every sample; 0.2.0 ignores it there. Built as the specification says, for the default preset. It changes such models with #301. No bundled model has a size range on such samples.
3. **Predicted fish above the weight grid**, default preset, `weight_bin_*` settings given: in the last bin (`CONFIG-SPEC.md` 3.4 and 5.2), 0.2.0: in none. Changes with #301.
4. **Imported index with creep, rows out of time order** (design, section 11, question 3): decided on 2026-12-23: creep follows time for imported models too, with a message on import (#301). The tables do so already.

## Settled while building, by the specification

* The third rule of `schemes$tails` is `"truncate_predicted"`: only predicted fish are dropped. Under the legacy preset `"truncate"` always has this name, also when no fish lie outside.
* **No message of its own for `"truncate"` under the legacy preset.** I had written one (`setup_tails_legacy`). After the rebase it said the same as the warning `setup_truncate_tails` of PR 386, and also when no fish lie outside, where nothing is wrong. It is gone; the warning, unchanged, is the "setup message" of the decision.
* A sample bin that lies partly inside the size range is kept whole. A range without any bin of the sample: no record under `"truncate"`; all fish in the nearest bin under `"accumulate"`.
* Weight samples of a model without a weight grid: `max_size` is the lower edge of the last bin of the sample that is kept.
* **Weight compositions without `weight_bin_*`** are an adapter limit: the specification uses the settings only for the legacy two-stage mapping, and with a grid that holds all fish both routes give the same matrix. It is a third reason in `.opal_adapter_limits()`.
* For the Dirichlet, `cells` has every bin and `log_norm` is NA.
* Under the legacy preset the `form` of a likelihood row is not read, as in 0.2.0 (R18).
* `setup_catch_interval`: `opal_setup()` makes the first check only. The second ("no fraction_end") is made by the builder, so that a user of `"continuous"` reads that the method is not there yet, and not first that an interval is missing.
* `setup_composition_snapshot` can be reached from `opal_setup()`, other than the design says: `stage_composition_form` stops only models with other catch or observation times. The message is not true of the 0.2.0 engine, so setup leaves it out while `inputs` exists.
* Spawning and settlement are at fraction 1; setup refuses other times until stage 7. The times of `"pope"` come with that method (stage 6).
* `min_size` above `max_size` is now an error for weight compositions without a weight grid too.

## After the review (`review.md`, `fix-brief.md`)

* **Incomplete model years** (`config_years_incomplete`). The brief says "all months" of the year. Built a little narrower: a month counts when at least half of the model years with catch have catch in it. Read literally, a fishery that is open from April to September would get the warning in every model. Rows with value 0 cover their months.
  * The remedy names the nearest model year inside that has catch in its own outer month. If there is no such pair, the text says to add the catch or give the years.
  * A last model year that only an index or a composition reaches gives the warning too ("0 of the 12 months").
  * **Who gets it now:** no bundled data set (`io_yft_obs`, and the data of Opakapaka, `opal_baseline` and WCPO bigeye given to `opal_config()`), no article and no help example. Imports never do. Of the two sandbox models, albacore M3 would, for 1954, if its data were given to `opal_config()` without `first_year` (3 of 8 fishing months); its script gives the years. Swordfish B7 would not.
* **After the fix check** (`review.md`): the warning asks only for the outer fishing month at each end, and the suggested years pass the same test. The reviewer proposed to suggest complete years only; the coordinator chose the same test for both, because "complete" would skip good years of monthly data with one empty month. One fleet's data that stop early while another's go on give no warning (accepted, in the code comment).
* **`creep_step`** is in order of the rows' midpoints. Rows with the same midpoint are ordered by month, then season.
* **`"pope"`:** `ENGINE-SPEC.md` R12 and `CONFIG-SPEC.md` 5.4 now say that the builder follows it from stage 6 on.
* **Spec tests:** four tests of `tmp-298-spec-tests` are in `test-spec-298-records.R`, unchanged, with the helpers they need. The creep test has a second one beside it, with the reviewer's two examples. It fails without the fix.
* **For the user, still open:** whether incomplete model years stay in by default (review, design question 1).

## The warning `setup_truncate_tails` (PR 386)

* **Does its text still fit?** Yes, until #301. Setup builds the new tables too, but `opal_obj()` runs on 0.2.0's inputs, where `"truncate"` treats data and prediction differently under both presets.
* **With #301** the text is wrong for the default preset, which then drops the fish on both sides. The warning should be given only for schemes with the rule `"truncate_predicted"`. It should be made from the new tables, as it comes from the 0.2.0 data preparation, which goes. The help of `weights()` ("Use it only when the data hold no fish outside the range") and the `tails` row of `CONFIG-SPEC.md` 5.10 change with it.
* **A model whose `inputs` is `NULL`** (brief, item 7) gets no warning today.
  * Default preset: it needs none. Only the new engine will run it, and there both sides are treated alike. The warning would be wrong.
  * Legacy preset: the warning would be right. It is missing until #301, when the change above adds it. No fit is affected before that, as `opal_obj()` stops for such a model.
  * Possible later, not needed: under the default preset, a message with the share of fish left out, because n becomes smaller.

## Allocation

`opaka_setup` had 0.67 MB left. The new tables cost about 1.7 MB. The largest single cost in setup was `.opal_config_check()`, 1.5 MB, which ran twice on the same configuration: once in setup's structure phase and again at the start of the adapter. The adapter's call is gone (nothing else calls the adapter). Result at 16e32a2c, by the memory case: 15.91 MB, 1.090 times the baseline. After the review the composition samples by step are made once: **15.73 MB, 1.077 times the baseline** (part 1: 15.65 MB, `dev` 59bd47ab: 15.48 MB). The gate is 16.06 MB, so 0.33 MB is left. #301 gives much back: the 0.2.0 inputs go.

## For other issues

* **#299:** `removals$ref` of an event is the first row; the rows of one event are together. An accumulator that nothing adds to has `open` and `close` NA and stays 0 (69 of `io_yft`, legacy).
* **#300:** `index_records$creep`, `hyperstability` and `extra_sd` are NA when the model has no such row; creep then means 0. `n` and `comp_obs` already follow the tails rule.
* **#301:** the warning about `"truncate"` (above); remove the handler around `.opal_engine_inputs()` in `opal_setup()` that leaves out `setup_composition_snapshot`, and `.opal_adapter_limits()`.
* **#361:** `.opal_engine_settlement()` and `.opal_engine_deviation_map()` are called by `.opal_engine_map_constants()`, so they are made again when the map changes.
* **ENGINE-SPEC (item 6 of the brief):** the orchestrator's text for #377, #380 and #384 is in the branch (44f28dc9).

## Outside the package tests

Swordfish B7 (468 events, 106 compositions) and albacore M3 (793 events, 346 compositions), converted with their case-study scripts: every table of both parts equals the 0.2.0 inputs to 1e-12, by the functions the tests use.
