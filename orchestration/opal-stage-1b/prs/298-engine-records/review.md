# Review: #298 part 2, time and data (16e32a2c on fb360819)

**Result: no blocking finding. Two findings to fix before the pull request opens.** Setup makes the right inputs for the 0.2.0 engine for annual rows and model years that start in any month (item 4). But the default first and last model years then hold only part of a year's catch, and nothing says so.

## Should-fix

**1. The default calendar gives a first and a last model year with part of the catch, without a message** (`R/opal-config.R:401`; now reachable with annual data because `stage_year_start` is gone). `opal_config()` takes the model years from every month of the catch. With annual catch and a start other than January, the data never fill the first and the last model year.

Example: two fleets, 100 t a year each, 2001 to 2015, annual steps, all other arguments at their defaults, B0 set to 3000:

| Start | Catch, first year | Middle | Last year | Harvest rate, last two years |
|---|---|---|---|---|
| January | 200 | 200 | 200 | 0.0191, 0.0193 |
| October | 150 | 200 | 50 | 0.0193, 0.0049 |
| July | 100 | 200 | 100 | 0.0193, 0.0097 |

Spawning biomass, which was falling, rises after the last year (2185 to 2202 with an October start). It looks like a recovery, but the data for that year are missing. With quarterly steps and an October start, the last three steps have no catch at all. The messages speak of split catch and moved rows, not of incomplete years. The same happened before with monthly catch; with annual catch it now happens every time.

*Fix:* a warning from `opal_config()` that names the incomplete years and the remedy, for example "The catch covers 3 of the 12 months of model year 2016. Give last_year = 2015 to leave it out." Say it in the PR text and NEWS too. Whether the default years should change is question 1 below.

**2. `creep_step` is not in order of time when a step has several rows of an index** (`R/engine-records.R:71`). Rows of one step are sorted by `month`, then `season`. That is not time order when the model year crosses January, or when a series mixes months and seasons.

* July start, annual steps, index in February and November: February 2002 gets `creep_step` 1 and November 2001 gets 2. The 0.2.0 inputs have them the right way round.
* January start, a November row and a first-quarter row in each year: November comes first. The 0.2.0 inputs have the same wrong order here, so today's engine is affected too, if creep is not 0.

R17 and the maintainer's decision on creep ask for order of time. Nothing changes before #301; after it, the likelihood of a model with creep would be wrong. In my comparison by hand the order of the index rows was wrong in 72 of 432 models; every other value was right.

*Fix, tried on a copy:* order by the `t` of `.opal_row_timing()` in place of `month` and `season`. All 432 models are then right, and so is the January example. The tests cannot see the error, because their models have one index row per step, and the comparison with the adapter counts rows instead of checking their order. Add a test with two rows in a step that crosses January.

## Nits

1. **Legacy preset without `weight_bin_*`** (`R/opal-legacy.R:1096`): the settings are what that preset's two-stage mapping needs, so the new engine cannot follow 0.2.0 without them. Setup now accepts such a model and the new tables silently ignore its `min_size`. Keep the error for the legacy preset.
2. **"0 rows moved to the next model year"** (`config_year_start`, October start, annual data) is not true of the catch: a quarter of each row moves. Count rows by midpoint only for observations, or say "observations".
3. **Long lines** over 100 characters: `R/engine-records.R:38, 249, 297, 388, 395`, `R/engine-inputs.R:350`, and the new line in `.opal_catch_steps()`.
4. **PR text.** "No model that ran before changes" is right. Add finding 1. Add also that today's engine takes every observation at the start of its step: an annual index lies 9 months before its midpoint with an October start and 11 with an August start (6 with January).

## Design questions

1. **For the user, changes results: which model years by default?** (a) As now, with the warning of finding 1. (b) Only model years whose months the catch covers; the catch outside is dropped with the existing warning. I recommend (a) for this pull request: (b) changes `CONFIG-SPEC.md` 4.2 and also models with monthly data.
2. **For the user, changes results with #301:** the three points under "For the user" in `notes.md` (n under `"truncate"`, the size range on other bins, fish above the weight grid) are built as described there. I have no objection to any of them.

## What I checked

**1. No change for models that run.** My 439 captures from part 1 (inputs, messages, objective, gradient) against `dev` 59bd47ab: three differ, the same three as in part 1, all intended. These cover 400 random catch tables, units, unused versions and selectivity forms, among others. I ran 44 more odd models on both versions: unused or missing likelihood rows, shuffled tables, no fish inside the range, n that rounds to 0, compositions in years without catch, late `first_catch_step`, weight samples, broken tables. Only the text on `fraction_end` differs.

**The check removed from the adapter:** safe. `.opal_adapter()` is called only by `opal_setup()`, whose first phase makes the same check. Four broken configurations (calendar, data, `timing`, `likelihood`) stop as before. `init_from()` and the outputs of a fit use `.opal_adapter_context()`, which never had the check.

**2 and 3. Values and tails, by hand.** 420 random models, 3,356 samples: native, coarser, fractional, shorter and unequal length bins, weight samples with and without `weight_bin_*`; three distributions, both presets, both `tails`, size ranges, `n_cap`, `var_adjust`, two constants. `n`, `comp_obs`, `rebin`, `log_norm`, `cells` and the number of records all agree with my own calculation, which uses none of opal's helpers.

**4. Model years, by hand.** 432 models: annual, monthly and seasonal rows, all 12 starts, steps of 1 to 12 months, default years and years cut to 2002-2003. Catch by step and in units, and index steps and values: the 0.2.0 inputs are right in all. The new tables are right except for finding 2. For 44 models with annual rows (starts from February to December; steps of 12, 6, 3 and 1 months), objective and gradient equal those of the same model shifted to January, to 6e-14. A fit, `opal_estimates()`, `opal_catchability()`, `opal_data_weights()`, `plot_cpue()` and `plot_catch()` work on an October model.

**5. Events.** 300 random timings with one or two pulses or intervals, called below setup: 162 give events in the right order, with survival from 0 to 1 without gaps, the right owned intervals and all of the catch; 138 stop with `setup_catch_interval`, as they should.

**6 and 7. Statistics and later issues.** Apart from finding 2, nothing found that would give a wrong likelihood. By reading: #299 to #301 and #361 can be written from the tables, without the configuration.

**8. Errors.** The handler in `opal_setup()` acts on one condition class only, `opal_setup_composition_snapshot`, and only when `inputs` exists. It cannot hide anything else.

**9. Size.** `R/engine-records.R` is readable, one function per table; I would not merge anything. `opaka_setup` can save about 0.2 MB: `.opal_setup_composition_steps()` runs twice on the same data (`R/opal-setup.R:792` and `1678`, 0.43 MB together). Keep the first result in `state`. The other large cost is `.opal_config_check()` (1.5 MB), which builds the data again to compare them.

**Tests at 16e32a2c** (the same result with the fix of finding 2)**:** `test-engine-inputs.R`, `test-engine-records.R`, `test-opal-setup.R`, `test-opal-setup-catalogue.R`, `test-spec-298-state.R`: 6,111 checks, no failures, 1 skipped.

**Not run:** the full suite, the extended tests, R CMD check, the reference tests, the memory cases (the numbers above are my own profile), setup times, B7 and M3. I did not repeat the test with 18 errors put into the code.
