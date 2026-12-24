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

## Fix check: `tmp-298-records-fixes` 6a66c6ee (2026-12-24)

Read: the five commits on 16e32a2c. Run on Linux with R 4.6.2. Nothing was pushed to an opal branch.

**Not quite ready: two small should-fix points in the new warning, both in `.opal_config_incomplete_years()`. No model result is affected.** All findings of the first review are closed.

### Should fix

1. **The suggested years can themselves be incomplete, and then nothing says so.** The remedy names the nearest model year inside that has *any* catch (`R/opal-config.R`, `inside <- all_years[fished]`). A year that the user gives is not checked, so following the advice silences the warning.
   * Example: annual catch 2001-2015 (200 t a year), an annual index to 2017, October start. The warning says "Give first_year = 2002 and last_year = 2016". With these years the last catches are 200, 200, 200, **50** t and the last harvest rate falls from 0.0191 to 0.0048, without a message. The right last year is 2015.
   * The same happens when an index starts before the catch (first year), with an isolated early year of catch, and when catch in the first two years covers only a few months. An index that runs beyond the catch is common.
   * Fix: `inside <- all_years[fished & covered == sum(expected)]`. The "Add the missing catch" text then also covers a model with no complete year. `CONFIG-SPEC.md` 9.2 ("the nearest ones inside with catch") changes with it.
2. **Complete monthly data without zero rows often get the warning.** One month without catch anywhere in the first or last year is enough. Simulated complete monthly catch, 2001-2015, January start, each month having catch with probability p (150 data sets each):

   | p | Warned at 6a66c6ee | With the fix below |
   |---|---|---|
   | 0.98 | 38% | 4% |
   | 0.95 | 73% | 8% |
   | 0.90 | 95% | 26% |
   | 0.80 | 99% | 29% |

   The text then advises leaving out two good years. Data that start or stop inside a year always miss the *outer* months, so it is enough to ask whether the first fishing month of the first year, and the last fishing month of the last year, has a row:

   ```r
   if (!any(expected)) return(invisible(NULL))
   rows <- months_with(TRUE)[, expected, drop = FALSE]
   covered <- rowSums(rows)
   short <- derived & !c(rows[1L, 1L], rows[length(all_years), sum(expected)])
   ```

   The rule of "at least half of the years" stays. I tried both fixes together: in the 312 cases below the same cases warn as before, only the suggested years change, and `test-opal-config.R` passes unchanged (235 checks). Each fix needs a test.

### Nits

1. `DESIGN.md` section 9, row "the prior of a value shared by several elements counts once": "The legacy preset keeps that" is now true of imported sharing only (decision of 23 December, R57). Add "for imported models".
2. `ENGINE-SPEC.md` after the table of R49: "Penalised legacy fits below that `hmax` therefore reproduce 0.2.0, apart from the recompute exceptions". The new creep row is a further exception; name it there.
3. `ENGINE-SPEC.md` section 12, #300: "recover B0 and selectivity under both `tails` settings". In the study `"truncate"` on both sides gives a selectivity width 9 to 94% too high on average; #380 asks only for the length at 50%. Write "selectivity at 50%".
4. `ENGINE-SPEC.md`: the function for `sigma_r` (#377) is in the order of work and in 13.1, but has no row of tests in section 12.
5. STATUS.md records #384 as a new issue with a "to do", not as a DECISION line; the two documents list it as decided on 23 December. Confirm it with the user. They also do not say when it comes (selectivity with #305, growth and M with stage 8).
6. Gemini prompt, item 10, and `notes.md`, "For the user", item 4: creep of imported models is no longer a question; it was decided on 23 December.
7. PR text: the reworded `config_year_start` message (observations only) is not mentioned, neither there nor in the Gemini prompt, which says that messages should be the same. "The five test files that it touches": 6a66c6ee touches none; write "the five affected test files".

### Limit of the warning, acceptable

A month counts as covered when any fleet has catch in it. If the main fleet's data stop in March and a small fleet has all 12 months, there is no warning. A check by fleet would warn whenever a fleet starts or ends, so I would leave it and say so in the comment. A fishery that grew from two months to twelve and whose last year stops in July is missed too.

### What was checked

* **First review.** July example: `creep_step` 0 to 7 in time order (November 2001 before February 2002). January example: the first quarter before November in each year. October annual catch: the warning gives 9 and 3 months, and 2002 to 2015; with these years every catch is 200 t. Legacy preset without `weight_bin_*`: error `setup_bins`; default preset: accepted with `inputs` NULL. The long lines are gone from the two engine files.
* **Calendar.** 432 hand-checked models all right; 162 event timings all right (the other 138 of 300 gave the intended interval error); the 44 odd models give the same as 16e32a2c.
* **The warning.** 312 cases: 26 kinds of data (annual, quarterly, monthly, closed seasons, mixed fleets, a start in mid-year, a growing fishery, one and two years, a gap, an index beyond the catch at either end), six start months, two step lengths. The calendar is identical to 16e32a2c in every case. The numbers of months are right where I worked them out. The suggested years never gave an error or a second warning, but see should-fix 1. Also right: only one of the years given, a composition beyond the catch, December-February seasons, zero rows. Imports do not call `opal_config()`.
* **`state$samples`.** Safe. `state$cfg` is set once and no check changes it. If the calculation fails, nothing is stored, and a phase with a problem stops setup before the second use.
* **Year-start message.** Now true: it counts index rows and composition samples, and catch is left out. Text and specification agree.
* **Specification.** #380, #377, shared priors, creep and `"pope"` agree with the DECISION lines, with `CONFIG-SPEC.md` and with the code, except for the nits.
* **Tests** at 6a66c6ee: engine-inputs, engine-records, opal-config, opal-setup, opal-setup-catalogue, setup-start-messages, spec-298-records, spec-298-state: 6,785 checks, 0 failures, 1 skip.
* **Rerun?** 6a66c6ee needs nothing more: its line only returns early when both years are given, where nothing could be reported. After the two fixes, `test-opal-config.R` and the memory case `opaka_setup` are enough.
* **Not run**, as agreed: the extended suite, the captures and the memory cases.

## Second fix check: 6a66c6ee..9d7311a5 (2026-12-24)

**Ready.** Both should-fix points and the seven nits are closed. One wording nit is left in the PR text.

* **The changed rule for the suggested years is right.** They must pass the same test as the warning. In my 312 cases the calendars equal 16e32a2c, the same cases warn as with my proposal, and no suggested year gives an error or a second warning; each has a catch row in its outer fishing month. In the example (index to 2017, October start) it suggests 2002 and 2015. The simulated complete monthly data warn in 4, 8, 26 and 29% of cases (38, 73, 95 and 99% before).
* **Accepted difference from "complete years only":** where the early data have a gap (catch in 1950, then from 2001, October start), it suggests 1951, which has 3 of 12 months. The default years do not warn of gaps inside the series either.
* **#384** agrees with the DECISION line of 24 December in both documents: registering a form from a script is the user's decision, the rest is named as our design.
* **PR text and Gemini prompt** are true at 9d7311a5, except: "So a closed season or a single empty month gives no warning". An empty first or last fishing month does (January 2001 in the new test). Write "a single empty month in between".
* **Tests** at 9d7311a5: opal-config 242, opal-setup-catalogue 15, spec-298-records 32, no failures. Nothing more needs a rerun.

## Check after the rebase

Head b6dc0dab (`tmp-298-records-rebase`) on part 1 fe93a767. **Ready after two should-fix points: one in the builder, one in the tests.** No blocking finding, and neither point can change a model that runs today.

### Should-fix

1. **Times that are equal but for rounding break the order of the events** (Gemini's finding 2 on part 1, in part 2's own code). `.opal_engine_events()` sorts by the exact `fraction` (`R/engine-records.R:360`), while the survival intervals and the keys use `paste()`, which keeps 15 digits (`:376`, and the event keys). With one index at 0.3 and another at 0.1 + 0.2 in the same step, the order is index, survival 0.3 to 1, index: the second index sees the numbers of the end of the step. With a removal at 0.3 and a snapshot at 0.1 + 0.2, the snapshot runs after the removal, against R10. No error is given.
   * Reach: only times that a user edits. The times that opal derives from month, season and year did not differ in the last digits (steps of 12, 6, 3 and 1 months; 1, 2, 4 and 12 seasons). Setup refuses any time other than 0 until stage 6.
   * Fix: round `fraction` and `fraction_end` once where they are read (`:55`, the index records and `:201`), for example to 12 decimals, with a test on 0.3 and 0.1 + 0.2.
2. **Seven of my 32 mutations pass every test of both files**, the comparison with the adapter included. Each needs one short check by hand:

   | Change | Check that finds it |
   |---|---|
   | `fished` looks at the fraction only, not at the step | `"continuous"` with a step without catch: its survival has `fished` TRUE, those of the steps with catch FALSE |
   | `distribution` of the records in reverse order | lengths and weights with different distributions |
   | a size range that keeps one bin gives no record under `"truncate"` | counts 1, 2, 1 with `min_size` and `max_size` 20: n = 2, one observation, edges 20 and 30 |
   | `year` is the model year | October start, sample of November 2002: `year` 2002, step of model year 2003 |
   | `extra_sd` points at the hyperstability | an index without an `index_extra_sd` row beside one with it |
   | n of the default Dirichlet-multinomial rounded | `var_adjust` that gives n = 4 / 0.7 |
   | samples of one step in reverse order of time | two snapshots in a step: records in order of time |

### Nits

* Two more mutations are found only by the comparison with the adapter: `sd_log` in reverse order, and the column `constant` always 0. Both columns go with the adapter in #309, so give them a check by hand as well.
* The builder ignores the `group` of likelihood rows, thetas and recruitment bias adjustments (`:204` and the matches by `target` or `index`): the first row wins without a word. Setup refuses such models until stage 11a. Add it to the list for that stage in `notes.md`.
* `gemini-review-prompt.md`: see 5.

### By scope

**1. Rebase: right.** In the range-diff only context changes in the commits that were there before; the new commits are those that `notes.md` names. In the event and record tables:

* *Order of input rows:* identical tables, except `index_records$row`, for three models with every table of the configuration and the data shuffled, and for reversed partitions.
* *Induced sets:* mortality by area gives two biology rows and the right sets. Events then name the biology of the first partition without an error. Setup refuses such models, and #299 adds the error.
* *Empty tables:* right types, also without any index row, and with compositions left out by `use = FALSE` or outside the calendar and no length bins.
* *Quotients by `dt`:* none in the record code; its times come from months. See should-fix 1 for edited ones.
* *Messages that need 0.2.0's inputs:* the bias adjustment now reads `settlement`. `composition_no_catch` still reads them, which is right: it describes 0.2.0, and the new engine makes a snapshot there. `setup_truncate_tails` is missing for models with `inputs` NULL, as `notes.md` and the PR say.

**2. The author's tests: every change is listed, with a right reason.** Against 0b5e99f3 there are four: the two `"pope"` times, the steps test, and "sample" or "samples". The three commits of the author are complete. The value changed by 862582de is right: by R54 and R32 an observed proportion is (p + a) / (1 + n_bin a), here with 4 bins, and only then do the observations sum to n. It was changed at 16:06 on 23 December, before the builder was committed.

**3. Test integrity.** The spec file calls one function of the package, the builder itself. The "by hand" tests in `test-engine-records.R` (11, not 10) take no expected value from the code; `name()` and the pointers read the tables. Of 32 mutations of my own, 22 fail a check worked out by hand, 2 only the comparison with the adapter, 1 has no effect on the model (the numbering of the deviation rows, which the map follows), and 7 pass everything (should-fix 2). `pr-draft.md` says that all 192 were found. That is true of those, but say that a second set found gaps, once these are closed.

**4. Documents: right.** CONFIG-SPEC 4.2 has the decision on incomplete years with its date and the user's reason. ENGINE-SPEC (R46, the #310 row and the table of decisions) and DESIGN section 9 have #397 as decided: both functions, both conditions, the classed error, the two ways out, and nothing held fixed silently. The figure of 1.5 to 1.8 agrees with the draft of the issue.

**5. `gemini-review-prompt.md`.** The hashes and branches are right, and the scope is right. It asks for mutations first, which found the most in part 1. To add:

* the other kinds of error found in part 1, by name: times or quotients equal but for rounding, shuffled input rows, keys that ignore the `group`, tables without rows, and messages that are lost when `inputs` is NULL;
* the question whether an expected value is taken from the code, and whether the author's file 0b5e99f3 differs in anything that the PR does not list;
* `setup-start-messages` and `silent-changes` in the test filter: b6dc0dab changes a message that they test.

**Ran at b6dc0dab:** `test-engine-records.R`, `test-spec-298-records.R`, `test-engine-inputs.R`, `test-spec-298-state.R`, `test-spec-298-tables.R`, `test-setup-start-messages.R`, `test-opal-setup-catalogue.R` and `test-silent-changes.R`: no failures. **Not run:** the full and extended suites, R CMD check, captures, reference tests, memory, times, B7 and M3.

### Fix of these points: b6dc0dab..3069dc76

**Ready: both should-fix points and the nits in the code and tests are closed; no new finding.**

* **`.opal_engine_times()` is right.** In 3,000 random sets of times, those that differ by rounding became one, and none moved by more than 1e-9. Multiples of 1/12 and 1/4, 1/3 and 2/3 stay exact. In a chain 0.8e-9 apart (0.3 and three later ones), the first two become 0.3 and the last two become the third: each time is compared with the kept one, so a chain does not run on. Times near 0 or 1 become 0 or 1. Looking at all steps together joins times of different steps too, by 1e-9 at most, which changes nothing that matters.
* **Interval ends** follow the same rule. What the rule makes invalid (an empty interval, an observation at 1) gives setup's own `setup_fraction` error, from the check that moved unchanged out of the structure check. In setup, an edited time, 1e-12 too, is still refused by the stage checks first.
* **Mutations.** My nine (the seven, and `sd_log` and `constant`) each fail a "by hand" test now. So do four on the new function: no rule, 1e-7 for 1e-9, ends left out, 0 and 1 not preferred.
* **Ran at 3069dc76:** `test-engine-records.R`, `test-spec-298-records.R`, `test-opal-setup.R`: 5,180 checks, 0 failures, 1 skip. Nothing else was run.

## Check after the Gemini fixes: 3069dc76..fef96747

**Ready after one should-fix in the code and three missing tests. No must-fix.** Every finding is closed as ruled.

### Should-fix

1. **With an edge tolerance of 0 a size range can keep one bin too many** (`.opal_engine_scheme()`, the end of the last bin). `max_size + width` is not always exactly the next edge of the grid, and with tolerance 0 the snap does not correct it. Older than this round (3069dc76 has it), but of the kind of B3. Example that `opal_setup()` accepts: bins from 0 by 0.3, 9 bins of 1 fish, `max_size = 1.5`, `"truncate"`, `length_edge_tol = 0` (same for weights). The new tables keep 7 bins, n = 7. 0.2.0 keeps 6 bins, and so does the new code with tolerance 1e-9. Take the edge from the grid instead:

   ```r
   sum(on_grid[-(n + 1L)] < own[which.min(abs(own - limit[2])) + 1L])
   ```

   Tried: the example gives 6, the six test files below still pass, and no difference of this kind is left in the random sets.
2. **Three errors pass the tests worked out by hand:**
   * `(legacy && native)` made `legacy` in the line that puts edges on the grid. By hand: legacy, weight grid 0 to 6 by 2, tolerance 0.05, sample edges 0, 2.04, 6. The scheme keeps 0, 2.04, 6, as 0.2.0 does.
   * The message on a range without fish given when only one of the samples has none inside. By hand: `min_size` 20, a sample with fish in 10 to 20 only and one with fish in 30 to 40 only: no message.
   * The same message without the type in its key. By hand: fleet a has a length sample outside its range and a weight sample without a range: one message, for length.
3. **The remaining difference from 0.2.0 is only in `notes.md`.** Keeping it is right: 0.2.0 gives the second sample the first one's mapping, so its result depends on the order of the samples; the difference is of the size of the tolerance (1e-8 of a bin by default). Put it in the PR text and in ENGINE-SPEC, in the #298 row of the acceptance table, which now allows only the exceptions of CONFIG-SPEC 8.5.

### Checked

* **Random sets.** About 10,000 configurations with two samples each: random grids, edges, limits and tolerances (0 to 0.49 of a bin), lengths and weights, cm, mm, kg and lb, both `tails`. 5,031 under legacy against 0.2.0's inputs (observations and `rebin`), 5,026 under the default preset against a separate calculation of my own.
  * Tolerance above 0: no difference, apart from the shared scheme of point 3 (3 sets).
  * Tolerance 0: 66 sets differ under legacy, and 24 samples under the default preset. Some are point 1. The others stay with its fix: numbers equal but for rounding are not equal at tolerance 0, in 0.2.0 or after a change of units. Nothing to do.
  * 3069dc76 in the same test fails with tolerances above 0 as well.
* **Messages.** `setup_composition_outside` has the right id and text for `"truncate"` and `"accumulate"`, and does not appear for the four bundled models, unused samples or samples partly outside. `setup_no_version` for `length_weight` replaces R's error `invalid 'ncol' value (< 0)`; in the four cases I tried (used or not, with a weight grid or not), none that ran before is refused.
* **Mutations.** I put in 29 errors of my own in the changed code and the bins, with the comparison with 0.2.0 switched off. 24 fail a test. Of the 5 that pass, 3 are point 2. The other two matter little: limits put on the sample's edges first (only for a limit off its edge by less than the tolerance), and the message for samples without any fish (`opal_data()` drops them). Of the 24, 7 fail only in `test-engine-records.R`; all 7 fail there on written values or texts, not on a helper. The worker's list of 59 is not in `notes.md` by name for this round, so I could not repeat it one by one.
* **The author's files.** `test-spec-298-records-review.R` is the same file as on the author's branch (57386f3a). `test-spec-298-records.R` differs from 0b5e99f3 only in the two `"pope"` values and the singular text, as the PR text says.

### Memory of `opaka_setup`

Measured with `profmem`: 15.56 to 15.67 MB, 0.11 MB more. In the composition records 0.084 MB: the midpoint times 0.041, the message 0.014, and mostly the sums of fish by sample for the rest. The key in full precision costs 0.003, the snapping 0.004. About 0.08 MB can be had back with the same results (15.59 MB):

* take `count <- d$count[b]` once per sample, and use `fish[i]` for `inside[i]` when all bins are kept;
* call `.opal_engine_message_outside()` only `if (any(fish > 0 & inside == 0))`;
* in `engine-inputs.R`, use row numbers (`which(events$kind == "index")`) and not a copy of the rows.

Worth it, as 1.089 is close to the gate of 1.10, but not needed for the merge.

**Ran at fef96747**, and again with the fix of point 1 and the memory changes: `engine-records`, `engine-inputs`, `spec-298-records`, `spec-298-records-review`, `opal-config`, `opal-setup-catalogue`: 20,321 checks, 0 failures. **Not run:** the full and extended suites, R CMD check, captures, reference tests, the memory gate itself, times.
