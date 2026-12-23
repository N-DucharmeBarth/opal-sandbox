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
