# Review: #298 part 1, engine inputs (state)

`298-engine-inputs` a930e966 against e52c3cc4. Linux, R 4.6.2. Findings: **1 blocking, 5 should-fix, 7 nits.**

Apart from finding 1, everything I compared is unchanged for models that run, and the tables have the right numbers where I worked them out by hand. The fixes for 1 and 5 were tried on a copy.

## Blocking

### 1. K multipliers act one age class too late when `min_age` is 0

`R/engine-inputs.R:411` (`growth$index$log_k_mult + first - 1`, with `first` = `first_growth_age` = 1).

The `index` of a `growth_k_multiplier` row counts from the model's first age, so 0.2.0's age is `index + min_age - 1` with `min_age` in steps (CONFIG-SPEC 8.2; `R/opal-legacy.R:504` and `:1180`). The new code uses 1 in place of `min_age`. The two agree only when `min_age` is one step, the only case the tests have with multipliers.

| Model | Mean length at age, 0.2.0 | From the new tables |
|---|---|---|
| test model, multipliers on index 2 to 4, `min_age` 0 | 20, 38.69, 54.18, 67.61, 77.02, 83.61 | 20, 40.47, 54.32, 65.79, 75.75, 82.71 |
| `io_yft`, imported with ages labelled from 0 | class 3: 41.38 cm | 47.14 cm; largest difference 6.9 cm |

Consequences:

* **A running model's message changes now.** `setup_bins_grid_short` says 102.7 cm where the base says 103.9 cm (110.6 instead of 111.3 with the SS3 plus group). The base is right: it agrees with the curve the model uses. The objective is unchanged.
* **#299 would repeat it.** Design section 4 maps `k_mult_ages` to `version_values$index`. An engine written from that gives an imported model of this kind different growth, with no error.

Fix (tried: both models then equal 0.2.0, and my captures match the base again):

```r
# A multiplier's `index` counts from the model's first age, growth ages from `first`.
k_mult_ages = if (length(g$log_k_mult)) growth$index$log_k_mult + inputs$options$first_age - 1,
```

Also needed:

* State the rule in ENGINE-SPEC 3, at `version_values`.
* Name the case where a multiplier's age is below 1 (index 1 with `min_age` 0) in `.opal_setup_check_growth_ages()`. With the fix alone, setup stops there with the unclassed "`k_mult_ages` must contain integer ages within the modeled age range"; on the base setup passed and `opal_obj()` stopped with the same text.
* Test multipliers with `min_age` 0 by comparing the curve with `get_growth()` on the adapter's data. `expect_equal_adapter()` compares `index` with `k_mult_ages`, which is wrong for this case.

## Should-fix

### 2. Without the adapter, two invalid models pass setup

`R/opal-setup.R:119-129`. When `inputs` is `NULL`, the checks that only the adapter makes do not run. I made the same edits to one model with and without length bins:

| Edit | With bins | Without bins |
|---|---|---|
| fleet `b` has selectivity `"none"` at length and at age | `setup_reference` | **passes** |
| no `timing` rows for catch | `setup_timing_missing` | **passes** |

The other 28 edits (each parameter dropped in turn, partial random effects, two M versions, a missing `initial_f`) give the same result in both.

Fix: move the check of a fleet without selectivity out of `.opal_adapter_context()` into a setup check that always runs. Part 2 will catch the timing case, because its builder calls `.opal_catch_steps()`; add a test there. Until then the PR text should not suggest that every error is reported.

### 3. `.opal_adapter_limits()` counts versions that nothing uses

`R/opal-legacy.R:1081-1091`. An unused `maturity` version with basis `"length"`, on a grid with as many bins as age classes, makes setup return `inputs = NULL` and `opal_obj()` refuse the model. 0.2.0 reads only the version in use (`R/opal-legacy.R:1536-1537`), so it could run it. The base stopped here too, so this is not a regression, but the new message gives a wrong reason. `.opal_setup_check_length_grid()` already filters by use.

Fix: keep only versions named in `version_map`, with one helper for both functions.

### 4. ENGINE-SPEC and CONFIG-SPEC sentences that no longer fit

* `dev/ENGINE-SPEC.md:376`, "there is one row per growth version": the builder makes one row per combination of versions of nine quantities. Two M versions with one growth version give two rows.
* `dev/CONFIG-SPEC.md:2560` and `R/opal-legacy.R:1080` say that `setup_new_engine_only` goes with #309. From #301 `opal_obj()` uses the new engine, so the message, the error and the line in `print()` would be false from then on. They should go with #301.

### 5. Allocation: the parameter rows are built four times

`R/engine-inputs.R:254, 317, 363`. `.opal_engine_parameter_rows()` runs once for the parameters, twice in `.opal_engine_map_constants()` and once for the initial removals.

| `opaka_setup`, `Rprofmem` | MB |
|---|---|
| base | 15.07 |
| branch | 15.56 |
| rows built once and passed on | 15.39 |
| and `one_version()` in the adapter returns at once when one plain `version_map` row holds | 15.21 |

Together 0.34 MB, which about doubles what part 2 has left. The first change also removes the `only` argument. Its tables are identical for Opakapaka, `io_yft` and the two small models. For the second I measured allocation only. A larger item for later: `.opal_config_check()` runs `opal_data()` again (2.9 MB).

### 6. PR text

* "No model that ran before changes" and "9,965 of 9,966 captures are identical" miss finding 1. Correct the text or fix the code first.
* "Can change other models with such ages in the last digits" holds for ages that are whole but for rounding: at most 6e-14 in the objective and 1e-14 in the gradient (six monthly models). At the edge of the tolerance (an age 9e-9 of a step off) the objective moves by 6e-7. One clause would cover it.

## Nits

1. `R/opal-setup.R:950`: with one item the text reads "the fecundity vector at length need them". Use "needs" for a single item that is singular.
2. `R/engine-inputs.R:314`: `random` and `mode` are not used yet. The comment says that #361 will use them; naming the two arguments there would help.
3. `R/engine-inputs.R:16-31`: `.opal_engine_version_names()` and `.opal_engine_partitions()` each run twice. This is cheap; pass them on if finding 5 is done.
4. An unused selectivity version at length still makes setup ask for length bins (`setup_selectivity_no_grid`). This is as on the base.
5. `bounds` has rows for random effects, which the adapter leaves out. #301 has to drop them; say so in the table's comment.
6. `notes.md` says that a model with `initial_f` for some fleets only stops in the adapter. It stops earlier, in the counts checks, with or without length bins.
7. `.opal_engine_biology()` ends in an unclassed "internal:" error when partitions that share a biology are no group. Setup rejects several partitions today, so it needs a class only at stage 11a.

## The brief's questions

1. **No change.** Identical except finding 1; cases below. `.opal_catch_steps()` gives the same result or the same error in all 2,367 random tables, 313 of them errors.
2. **Rounding.** One function, `.opal_whole_steps()`, used in the adapter, the builder, `biology()`'s curve and the setup check. I found no place that misses it. Effect: finding 6.
3. **Values by hand** (quarterly model, three fleets): M, reference ages, L1 and log k; a lognormal prior on k with its weight; bounds of k; phase; the slots and priors of a logistic, and its curve against the formula; the peak of an age-based double normal; one `share` label across two versions (one level, two prior rows); the initial tables. All correct. K multipliers: finding 1.
4. **Statistics.** Two prior counts differ from 0.2.0: questions 1 and 2 below. `initial_ages` uses 0 without rows, as 0.2.0 does (`R/dynamics.R:145`).
5. **Fitness.**
   * #299: enough, once finding 1 is stated in the specification.
   * #300: enough for priors and for the rule on shared priors. The parameter vectors have no names, so nothing in part 1 says which index or fleet an element of `log_cpue_tau`, `log_cpue_omega`, `cpue_creep` or `log_lf_tau` belongs to. Part 2's records must hold those positions, as the design says. `cpue_creep` can be absent; #300 needs to treat that as 0.
   * #301: needs target and index per element for its outputs. Two columns in `bounds`, which already has one row per element, would do.
   * #361: enough for the initial deviations; the rest is in part 2.
6. **Errors.** New errors are classed and name the version and the value. The two checks that no longer hide errors: I found no model that ran and now stops.
7. **Length bins.** Compositions, vectors at length and selectivity at length are asked for correctly. No model that needs bins passed without them.
8. **Readability.** The file is easy to follow, with one table per function. The only repetition worth removing is finding 5.
9. **PR text and specifications.** Findings 4 and 6. No NEWS edit; nothing borrowed.

## Questions that change results (for the user)

1. **Extra SD of an index whose catchability has blocks or seasons.** 0.2.0 splits the index and counts the prior on its extra SD once per block (two terms in my case). The new table has it once. I think once is right, and it follows from R57, but estimates of such a model with an estimated extra SD and a prior will change with the new engine. Is that accepted, under both presets?
2. **Mirrored selectivity under the legacy preset.** 0.2.0 counts the prior once per fleet (18 terms for three fleets, one a mirror); the new table has one version for the mirror, so 12. R57 decides this for the default preset only. Should an imported model that then uses `by_mirror()` keep 0.2.0's count? #300 can recover it from `version_index`.

## What I ran

* **Base against branch, both installed, with my own cases:**
  * 307 random catch tables, each in up to eight variants: as given, shuffled, duplicated row, two pulses, pulses for one step, a step-0 row, missing timing, missing split rows. `dt` 1, 1/2, 1/4 and 1/12; mass, count and model units; annual, monthly and mixed rows. Another 93 random draws were refused by `opal_data()` or `opal_config()`, the same way in both.
  * Setup, messages, objective and gradient at two points: three annual models with catch and bin units mixed between fleets, also with other model units; all growth forms with both variability forms; reference ages outside the classes; M at length; six monthly models with 5/12, 7/12 and similar ages; K multipliers with `min_age` 0; catchability blocks with an estimated extra SD; a mirror; the legacy preset.
* The checks by hand, the edits with and without length bins, and the allocation profiles.
* `test-engine-inputs.R`, `test-length-grid.R` and `test-opal-setup-catalogue.R` on the branch: no failures.

**Not run:** the full suite, R CMD check, the reference tests, the benchmark's memory and timing cases, swordfish B7 and albacore M3, and setup times: the PR's numbers for these are not reproduced. The unit conversions through a whole setup were compared for annual models only, because my quarterly and monthly versions were refused by `biology()` (mean length below 0). I did not run the test suite on the tried fixes. I have not read `test-reconciliation.md`.

# Fix check

`tmp-298-review-fixes` ad8da334 (613f920c, ad8da334) against a930e966, e52c3cc4 and `upstream/dev` 8e71f5f1. **The code is ready. Open: 1 should-fix, in the PR text and `notes.md` only, and 3 nits.**

## Findings of the review

| Finding | Result |
|---|---|
| 1, K multipliers | Fixed. 87 models of my own: `min_age` 0 to 14 steps, `dt` 1, 1/3, 1/4, 1/6 and 1/12, multipliers from index 1, 2 or 3. For the 74 that pass setup, the new tables give the right mean length at age. Five monthly models (`min_age` 0, 1, 5, 7 and 14 steps) also equal the growth recurrence written out by hand, to 6e-14 cm. A multiplier outside the ages of growth stops by name |
| 2, fleet without selectivity | Fixed, with and without length bins. Catch without timing still passes without bins, as decided (part 2) |
| 3, unused versions | Fixed: the model with an unused vector at length now builds |
| 4, specification sentences | Fixed |
| 5, allocation | Fixed: 15.21 MB (base 15.07, before 15.56). The tables are identical to a930e966 for Opakapaka, `io_yft` and the two small models. Readable: the rows are made once at the top and passed on |
| 6, PR text | "No model changes" is right now. The tolerance's effect is covered for reference ages |
| Nits 1, 2, 3, 5, 6 | Done |

**Nothing new broke.** My captures of the first round are identical to the base except the three with unused versions, all invalid or refused before. Objectives of the 87 models equal the base wherever both run. `compare/k-multipliers.R` gives what `notes.md` says: 78 cases, 4 stop, one message differs.

## The old bug on `dev`: confirmed, and wider than described

**What goes wrong.** 0.2.0's inputs need the ages of K multipliers in whole steps. The adapter computes `min_age / dt`, which can miss a whole number by rounding, and then cuts off the decimals (`as.integer()`). An age, or the row a multiplier is read from, is then one too low.

**Who is affected.** All three must hold:

* the model has K multipliers;
* the step is 1, 2 or 4 months (annual, half-year and quarterly steps are exact);
* `min_age` is one of certain numbers of steps, such as 5, 7, 10 or 14. The default, one step, is safe.

`setting()` refuses to change `min_age`, so there are two ways to get there:

| Way | What happens |
|---|---|
| `min_age` edited directly in `cfg$settings`, for example 5/12 | wrong multipliers or ages, or setup stops with "element 1 is missing" |
| an imported 0.2.0 model with `min_age` 7 or 14, then changed with a verb | the import alone is right, because it keeps the source's numbers. After `parameter_values(cfg, "B0", ...)`, multipliers for ages 7, 8, 9 act at 6, 8, 9, without a message about growth |

No bundled model has it: only `io_yft` has multipliers, quarterly with `min_age` 1. I found no monthly, two-monthly or four-monthly `dt` in the sandbox's case studies, simulations or shared code, by a text search.

**How much.** Small invented data, multipliers 0.6, 1.5 and 1.3, which are stronger than usual:

| Model | Mean length, largest error | B0 fitted, `dev` / corrected | Negative log-likelihood, `dev` / corrected |
|---|---|---|---|
| monthly, `min_age` 5 steps, index 2 to 4 | 20.7 cm | 334 / 352 | 466.4 / 450.8 |
| monthly, 14 steps, index 1 to 3 | 20.7 cm | 306 / 372 | 473.1 / 446.9 |
| two-monthly, 5 steps, index 2 to 4 | 18.5 cm | 296 / 312 | 437.5 / 418.9 |

The size depends on the multipliers. The imported model that was then edited changed by 2 or less in the objective.

**Since when.** e02a4df7 (#242, 2026-12-13), the first version of the adapter. It is in no release: v0.2.3 does not have `R/opal-legacy.R`.

**The fix is one call, not two.** In `.opal_adapter_context()`:

```r
min_age <- .opal_whole_steps(.opal_setting(cfg, "min_age") / dt)
```

`.opal_legacy_slots()` reads this `min_age`, so it is then right too. Tried on a copy: every affected case above is corrected, no other of the 87 models changes, and unedited imports are the same. I would take it, as its own small pull request or here if the user agrees: it changes only models that are wrong now, and the code is unreleased.

## Should-fix

**1. PR text and `notes.md` understate the bug.** Both speak of monthly models. Say "steps of 1, 2 or 4 months", that annual and quarterly models are not affected, and that an imported model can get it after an edit. `notes.md` also says that the fix needs two calls; one is enough. `compare/k-multipliers.R` sets `min_age` as `k * dt`, which is exact for 5 steps and so misses the cases typed as 5/12; the text should not suggest that the 78 models cover them. Decision 12 of `gemini-review-prompt.md` needs the same change, or the reviewer will report the two- and four-monthly cases as new.

## Nits

1. **Second copy of the multiplier-age rule.** Acceptable: the adapter's line must stay as it is until the user decides on the bug, and it goes with #309. But neither place names the other. Add to `R/opal-legacy.R:1180` "The new engine's rule: `.opal_k_multiplier_ages()`", and the reverse there. If the fix above is taken, the adapter can call that function and the copy goes.
2. `R/opal-legacy.R:1133`: the adapter's context is also used by `init_from()`, without setup's new check. For a fleet with no selectivity, `init_from()` now says "Selectivity form 'none' of 'b' is not available on this engine" instead of naming the real problem. Still a classed error. Calling the new check there would restore the text.
3. The new error lists ages as "5.00000, 5.33333 and 5.66667 years" (`dt` 1/3). Formatting each age by itself gives "5, 5.33333 and 5.66667".

## PR text and Gemini prompt

The head, the decisions and the list of what was not run are right, apart from the should-fix above. I reproduced the 78 K multiplier models and the allocation of `opaka_setup` (+0.9% by my measure, 1.2% in the text).

## What I ran

At ad8da334: the captures, edits and allocation profile of the first round; the 87 models on `upstream/dev`, e52c3cc4 and ad8da334; `compare/k-multipliers.R`; imports with 3, 4, 6 and 12 steps a year, as imported and after an edit; six fits. Tests: `test-engine-inputs.R`, `test-spec-298-state.R`, `test-length-grid.R`, `test-opal-setup-catalogue.R` and `test-opal-setup.R`, no failures. One test of the last file could not run in my set-up (it needs `pkgload`), at a930e966 as well.

**Not run:** the full suite, the extended tests, R CMD check, the reference tests, the other memory cases, B7 and M3, and setup times. I did not repeat the check that each new test fails without its fix, and did not run the test suite on the tried fix.

## Last check: fb123e17 and the `min_age` fix 28dbb6b5

* **fb123e17: right.** The three nits are done. In my cases, only the text that lists the ages changes against ad8da334, and `init_from()` again names the fleet without selectivity.
* **28dbb6b5: right, and I recommend it.** Of my 87 models, the 14 that were wrong or stopped now have the right multipliers at the right ages; the other 73 are identical, as are my 439 earlier captures. Imported models with 1-, 2- and 4-month steps are right after a verb, and unchanged before it. `compare/min-age-typed.R` gives the numbers in `pr-draft-min-age.md` (18 wrong and 18 stopped before, none after; 194 unchanged).
* **One sentence to correct in `pr-draft-min-age.md`** ("Numerical impact"): "All other models keep their objective and gradient exactly" is not true with selectivity at age, which reads `min_age`. In 18 such models without multipliers and with a rounded `min_age`, the objective moves by up to 2e-13 and the gradient by up to 4e-14. Write "to rounding (2e-13 or less)".
* The corrected parts of `pr-draft.md`, `notes.md` and the Gemini prompt are accurate.
* **Not run:** the test suites, R CMD check, the reference tests, B7 and M3, and the memory cases at these two heads.

## Rebase check: fb360819 on 59bd47ab

**Ready. No blocking or should-fix finding.** One small addition to the PR text and one note for #301.

**1. Resolutions: right.** Of the nine commits, only the third, fourth and sixth differ from 28dbb6b5, and only in surrounding lines and the resolved ones. `opal_setup()` keeps both `sel_versions` and `context`. `test-opal-setup-catalogue.R` keeps dev's `setup_truncate_tails` and the three new ids.

**2. Interactions: no error found.**

* **Models that only the new engine can run** (no length bins; mortality at length with as many bins as age classes): setup, `print()` and the stop in `opal_obj()` work. `setup$names` is an empty record: no origins, and no index versions although the model has an index. Nothing reads it, because `opal_obj()` stops first.
* **Names of K multipliers:** in nine models with 1, 2, 4 and 12 month steps, every label has the right age, index and value. On dev the ages in the labels are right too, but six of the nine models are wrong: four show wrong multipliers (for `min_age` 5/12: 0.6, 1.5, 1.5 instead of 0.6, 1.5, 1.3; the same with 5 steps of 4 months; 0.6, 0.6, 1.5 with index 2 to 4 or `min_age` 14/12), and two stop in setup (`min_age` 7 steps, by 1 or 2 months).
* **Truncate warning:** same text and record as on dev when `inputs` are made. When `inputs` is `NULL` it is not given: the same model warns with mortality at age and says nothing with mortality at length. Dev stopped for that model, so nothing is lost, but part 2 or #301 must bring it.
* **Same results:** my 439 captures and 87 K multiplier models are identical to those of 28dbb6b5, and so are the imports edited with a verb. Against 59bd47ab, three captures differ, the same three as before the rebase, all intended; `setup$names` and `sel_versions` are identical in the others.
* **Repeated helpers:** none that needs a change now. `.opal_names_record()` finds the origin of each engine element through the adapter's slots. `.opal_engine_parameter_rows()` already has vector, position and table row, so #301 can take the origin from there.

**For #301:** `setup$names` and `setup$sel_versions` both come from the adapter's context. They must come from the new tables when `opal_obj()` uses the new engine, or models without length bins lose their labels.

**3. The K multiplier commit** is unchanged (`=` in the range-diff).

**4. `pr-draft.md`.** The text on K multipliers, the NEWS entry and "Numerical impact" agree with what I found. To change:

* "Not every error is reported yet ...": add that the warning about `tails = "truncate"` is not given for these models either.
* "Checks", with the new base: "The last commit, fb123e17, came after" is no longer true; the last commit is the K multiplier fix, fb360819.

**Ran at fb360819:** the comparisons above, and the 14 test files on the new tables, the setup catalogue, the length grid, #348 and #380: 3,850 checks, no failures, no skips. **Not run:** the full suite, R CMD check, the reference tests, B7, M3, and memory.

## Gemini fix check

Head 4b5f6589 (`tmp-298-gemini-rebase`) on dev abd9c282. **Ready after two corrections, both of text and tests: the code needs no change.** No blocking finding.

### Should-fix

1. **An expected value of the separate test author was deleted, and the texts say none was changed.** Commit 13f2ac1b, "correct two set-ups of the hand-worked tables", also removes `expect_equal(c(x$biology$maturity, x$biology$fecundity), c(NA_integer_, NA_integer_))` from "weight at age and spawning potential" (`tests/testthat/test-spec-298-tables.R:366`). The code gives 6 and 2 there. The code is right: with a spawning potential, `biology()` writes maturity and fecundity of 1 at every age, so both have a version. But the sentence in ENGINE-SPEC 3.3 that says so ("also beside a version of spawning potential") came 19 minutes after the deletion. `pr-draft.md` ("their expected values are unchanged") and `notes.md` ("unchanged") are therefore wrong.
   * Fix: put the check back with the right value (the versions `maturity` and `fecundity` "base", with five values of 1 each), and say in the PR that one expected value was wrong and why.
2. **The new stop on equal reference ages does hit models that ran.** Cessation growth, everything at age (weight and selectivity at age, no compositions), length bins present, both reference ages 3: on abd9c282 `opal_obj()` runs, with a finite objective and gradient (17.7030 with CVs, 17.1329 with SDs), because nothing reads the SDs. Now setup stops (`R/opal-setup.R`, `.opal_setup_check_growth_values()`). With anything at length the model never ran (objective not finite, CV and SD, also with equal CVs or SDs). The stop is what the brief chose and von Bertalanffy growth stops in the same case, so I would keep it. But `pr-draft.md` says "for models that could not run or were ambiguous", and "no model that ran before changes". Name this case.
3. **`pr-draft.md` and its NEWS entry: "no longer checks versions and compositions that the model does not use" is too wide.** Only the number of rows, the need for length bins and the selectivity checks leave them out. An unused version with a missing `init`, a value outside its bounds or an invalid prior still stops setup, as on dev. Write "An unused version with a wrong number of rows no longer stops setup, and versions and compositions that nothing uses do not need length bins".

### Nits

* **Three of my mutations pass every hand-worked test** (see 4): `growth_plus_group` always `"none"`, `target` left out of the sort key of the parameters, and `share` ignored for random elements. The other tests catch the first two; nothing catches the third. Three short checks close them.
* `setup_parameter_unused` does not name unused selectivity slots: `parameter_values(cfg, "selectivity", version = "a", index = 4, estimate = TRUE)` on a logistic gives a gradient of 0 and no message. `form()` itself releases such slots.
* `pr-draft.md`, the bias adjustment bullet: "the two kinds of model below" are above it.

### By scope

**1. Findings of Gemini.** I ran an example of each at the head: 1 to 9 and 11 to 14 are fixed at the cause. For 2: 18 pairs of first age and step length, all whole. For 6: identical tables with the partition rows reversed. For 13: the zero mortality of the second biology is named. For 10, see 4. The two test files run against fb360819 give 33 failing tests, among them tests of findings 1 to 9 and 11 to 14; at the head none fails.

**2. New faults.**

* *Vector without a basis:* no import is hit. The four bundled models import with a basis on every vector, before and after a verb, and their 0.2.0 inputs are identical to dev's. `biology()`, `vary()` and `parameter_values()` keep the basis. `form(form = "vector")` for weight or spawning potential leaves it NA, but writes no rows, so dev stopped there too. Only an edited configuration is hit: with `basis` set to NA for natural mortality, maturity, fecundity or sex ratio the model ran on dev and now stops. The PR says so.
* *Equal reference ages:* should-fix 2. No bundled model has them.
* *Length bins:* right for compositions outside the calendar and with `use = FALSE`; `use = NA` and a missing likelihood row stop with their own errors. With length bins, `use = FALSE` still runs.
* *`setup_parameter_unused`:* for the three growth forms with CVs and SDs, I estimated each parameter in turn. The message comes exactly for those that no curve reads: changing them moves only their own prior. No bundled model gets it. The printed call runs, also with three parameters, and the message is then gone.

**3. Rebase: right.** The range-diff shows only context changes and the resolved lists. The diagnostics keep #379's message, the catalogue keeps the entries of both sides, `init_from()` keeps #379's code after the check of the fleets, and CONFIG-SPEC has the rows of both.

**4. Tests.** No expected value calls a function of the code. Two checks by hand take names or lengths from the output ("which elements are fixed", "the bounds of every element"), but not the values. 29 mutations of my own, one at a time: 25 fail a spec test or a check by hand, one has no effect (observation rows of an index without data, which setup refuses), and three are missed (nits). Mutations that fail include `>` for `>=` in the version lookup, maturity and sex ratio swapped, positions reversed, prior weights reversed, the offset sign, CV1 and CV2 swapped, and phases in reverse order.

**5. Documents.** ENGINE-SPEC section 3 agrees with the code: columns, types, order and options, on three models. `pr-draft.md`: the findings above. I did not repeat its counts of the full suite, the 9,966 captures, memory or times.

**Ran at 4b5f6589:** the two new test files (3,733 checks), `test-spec-298-state.R`, `test-length-grid.R`, `test-opal-setup.R`, `test-opal-setup-catalogue.R`, `test-opal-legacy.R` and `test-silent-changes.R` (1,861 checks, 2 skipped): no failures. **Not run:** the full and extended suites, R CMD check, the reference tests, memory, times, B7 and M3.
