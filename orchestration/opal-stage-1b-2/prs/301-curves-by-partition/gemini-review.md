# Independent Code Review: `tmp-301-partition` (`07db2d71...3f263d40`)

Reviewed commit `3f263d40` against `07db2d71` in [opal-review-301p](.) using **R 4.6.2**, alongside [dev/DESIGN.md](dev/DESIGN.md) (§§5.4, 5.5, 6, 7), [dev/ENGINE-SPEC.md](dev/ENGINE-SPEC.md) (§§2–7, 10.1, 13.2), and [dev/CONFIG-SPEC.md](dev/CONFIG-SPEC.md). The branch was left untouched (`git status` clean).

---

## Findings

### Blocking

#### 1. Catch-weighted female and male composition samples at different fractions/months of the same step bypass `not_run` and run as two separate samples on the same accumulator
- **Where:** [R/engine-records.R:326-333](R/engine-records.R), [R/engine-records.R:446-448](R/engine-records.R), [R/engine-inputs.R:51-55](R/engine-inputs.R)
- **Failing input & what happens:** Take `parts_config()` with `"female"` length compositions in month 2 (`timing$fraction = 0.2`) and `"male"` length compositions in month 8 (`timing$fraction = 0.7`) of the same step, fleet, and type, either with `likelihood$form = "catch_weighted"`, under `preset = "legacy"`, or with the default `form = "auto"` when the fleet has two catch pulses in the step (`timing(cfg, "catch", "a", fraction = c(0, 0.5), share = c(0.5, 0.5))`).
  In `.opal_engine_accumulators()`, `time[form != "snapshot"] <- NA`, so both samples receive the **same** `accumulator` (`1L`) and are compared against the exact same expected numbers at age. However, `.opal_engine_samples_not_run()` runs before form resolution and keys by `(fleet, type, step, fraction)` (`0.2` vs `0.7`). `inputs$not_run` stays `character(0)`, and `.opal_engine_objective()` silently evaluates the female and male records as two independent within-sex compositions (`obj = 720.5217`), discarding the sex ratio and violating Intended #5 and `ENGINE-SPEC` R60 (*"Samples of different months count as one time when the engine compares them with the same numbers"*).
- **Status:** **Verified** in R 4.6.2 (reproduced under both `form = "catch_weighted"` and `form = "auto"` with two catch pulses).
- **Suggested fix:** Resolve each sample's composition form (or accumulator) before `.opal_engine_samples_not_run()`, replace `fraction` with `NA` where `form != "snapshot"` (matching `.opal_engine_accumulators()`), and check `intersect(time[s$sex %in% "female"], time[s$sex %in% "male"])` on `(fleet, type, step, effective_fraction)`. Also update the parenthetical in [dev/ENGINE-SPEC.md:585](dev/ENGINE-SPEC.md) so it notes that catch-weighted samples of a step share one comparison time regardless of `fraction`.

---

#### 2. Partition-grouped parameter rows (`group != "all"`) on versioned quantities bypass `not_run` and `.opal_engine_check()` when indices do not collide, applying one group's value to all partitions
- **Where:** [R/engine-checks.R:36-37](R/engine-checks.R), [R/engine-checks.R:68-69](R/engine-checks.R), [R/engine-checks.R:97-98](R/engine-checks.R)
- **Failing input & what happens:** Take `cfg <- parts_config(list())` (one `"base"` growth version shared by all four partitions) and append a group-specific optional parameter row:
  ```r
  cfg$parameters <- rbind(
    cfg$parameters,
    .opal_parameter_rows("growth", "growth_k_multiplier", 0.5, 1,
                         version = "base", group = "female", index = 2L, origin = "user")
  )
  ```
  (The same happens with `growth_age_offset` for `group = "female"`, or if an existing row of a versioned parameter has `group` edited from `"all"` to `"female"`.)
  `.opal_engine_not_run(cfg)` skips `other_group(pt)` for all `versioned` quantities (`other_group(pt) & !versioned`), assuming `.opal_engine_tables_not_run()` will detect them via `anyDuplicated(values[c("version", "parameter", "index")]) > 0L`. Because `version_values` drops `group` and there is no `"all"` row for `(version = 1, parameter = "log_k_mult", index = 2)`, there is no duplicate. `inputs$not_run` is empty, `.opal_engine_check()` passes without error, and `.opal_engine()` silently applies the `"female"` K multiplier to **all four partitions** (males get mean length `54.47` at age 2 instead of `42.27`).
- **Status:** **Verified** in R 4.6.2.
- **Suggested fix:** Check `!(pt$group %in% whole)` across all in-use parameter rows in `.opal_engine_not_run(cfg)` (including `versioned` quantities once unused versions are excluded, as in `.opal_setup_in_use(cfg)`), while keeping the `anyDuplicated(values[...])` check in `.opal_engine_tables_not_run()` for hand-built `inputs`.

---

#### 3. Catchability (or stock-recruit) versions that differ by partition starting after step 1 bypass `.opal_engine_check()` and silently use partition 1's version for all partitions
- **Where:** [R/engine-checks.R:89-93](R/engine-checks.R), [R/engine-records.R:118-119](R/engine-records.R)
- **Failing input & what happens:** Take `cfg <- parts_config()`, run `vary(cfg, "catchability", "cpue", by = by_partitions("male"))`, replace the `"male"` row in `cfg$version_map` with rows for `step = 3:5`, and set `parameter_values(cfg, "catchability", version = "cpue_male", init = 999)`. All partitions use `"cpue"` in steps 1–2, and males switch to `"cpue_male"` in steps 3–5.
  Because `inputs$version_index` records only change steps (`from_step`) per partition, partitions 1–2 have `(from_step = 1, version = 1)` and no row at `from_step = 3`, whereas partitions 3–4 have `(from_step = 1, version = 1)` and `(from_step = 3, version = 2)`. In `.opal_engine_tables_not_run()`:
  ```r
  shared <- unique(shared[c("quantity", "target", "from_step", "version")])
  by_partition <- shared$quantity[duplicated(shared[c("quantity", "target", "from_step")])]
  ```
  `shared` has two rows with distinct `from_step` (`1` and `3`), so `duplicated(...)` is `c(FALSE, FALSE)`. `.opal_engine_check()` passes without error, and `.opal_engine_index_records()` reads `partition = 1L` at every step, silently ignoring `"cpue_male"`.
- **Status:** **Verified** in R 4.6.2.
- **Suggested fix:** Evaluate `.opal_engine_versions_by_partition(v, at$quantity[i], at$target[i], at$from_step[i], nrow(inputs$partitions))` across `at <- unique(shared[c("quantity", "target", "from_step")])` (as `.opal_engine_biology()` and `.opal_engine_selectivity()` do in [R/engine-inputs.R:219-266](R/engine-inputs.R)), and flag any row where a partition differs from column 1.

---

#### 4. Selectivity `"none"` (`at_length = NA, at_age = NA`) crashes `.opal_engine()` instead of giving `1` at every age as `ENGINE-SPEC` R59 specifies
- **Where:** [R/engine-inputs.R:284-286](R/engine-inputs.R), [R/engine-curves.R:374-391](R/engine-curves.R) (and [R/engine-checks.R:95](R/engine-checks.R))
- **Failing input & what happens:** `ENGINE-SPEC` R59 ([dev/ENGINE-SPEC.md:503-506](dev/ENGINE-SPEC.md)) specifies: *"`at_length` and `at_age` are the versions of the two components of selectivity... NA in both, which is the form `"none"`, is 1 at every age."* Both routes fail:
  1. **Direct table (`at_length = NA, at_age = NA`):** Set `e$selectivity$at_length[1] <- NA_integer_; e$selectivity$at_age[1] <- NA_integer_`. `.opal_engine_check(e)` passes, and `.opal_engine(e$parameters, e)` passes `version = NA_integer_` into `.opal_engine_selectivity_curve()`, indexing `inputs$versions[NA_integer_, ]` and crashing with `Error in if (v$quantity == "selectivity_age") ... : missing value where TRUE/FALSE needed`.
  2. **Builder (`form = "none"` in both components):** Run `cfg <- form(parts_config(), "selectivity_length", "a", form = "none")` (so both `selectivity_length` and `selectivity_age` are `"none"`). In `.opal_engine_selectivity_used()`, `used$at_age[none$at_age & !none$at_length] <- NA` leaves `at_age` pointing at the `"none"` version of `selectivity_age` (not `NA`), `.opal_engine_check()` passes, and `.opal_engine()` crashes with `Error in f(x, par) : could not find function "f"` because `.opal_forms$selectivity_age$forms$none$engine` is `NULL` ([R/opal-forms.R:194](R/opal-forms.R)).
- **Status:** **Verified** in R 4.6.2 (both routes).
- **Suggested fix:**
  - In `.opal_engine_selectivity_used()` ([R/engine-inputs.R:285](R/engine-inputs.R)), replace `used$at_age[none$at_age & !none$at_length] <- NA` with `used$at_age[none$at_age] <- NA`.
  - In `.opal_engine_selectivity_of_rows()` ([R/engine-curves.R:378-390](R/engine-curves.R)), when `is.na(selectivity$at_length) && is.na(selectivity$at_age)`, return `list(at_age = rep(1, inputs$options$n_age), in_weight = if (in_weight) weight)`.
  - Also check how `(NA, NA)` on one partition interacts with an active `at_length` on another partition of the same fleet ([R/engine-checks.R:95](R/engine-checks.R) and [R/engine-curves.R:399](R/engine-curves.R)): currently `by_length <- !is.na(s$at_length)` classifies `(NA, NA)` with `at_age` (`!by_length`), triggering `"a fleet with selectivity at length for some partitions and at age for others"`.

---

### Should-Fix

#### 5. `.opal_engine_inputs(cfg)` crashes mid-build instead of populating `inputs$not_run` on `recruitment()` with multiple groups/rows and on `.opal_reserved_parameters`
- **Where:** [R/engine-records.R:624-638](R/engine-records.R), [R/engine-checks.R:39-70](R/engine-checks.R), [R/engine-inputs.R:354-385](R/engine-inputs.R)
- **Failing input & what happens:**
  1. **Multi-row `recruitment`:** Run `cfg <- recruitment(parts_config(), group = c("female", "male"), share = c(0.6, 0.4))` (or `add("recruitment", pool = "other")` from [tests/testthat/test-engine-partitions.R:821](tests/testthat/test-engine-partitions.R)) and call `.opal_engine_inputs(cfg)`. Although `.opal_engine_not_run(cfg)` records `"several settlements in a step"`, `.opal_engine_settlement()` then evaluates `rep(r$share, n)` (length `10` for `nrow(r) = 2, n = 5`) inside `.opal_data_frame(..., n = 5)`, crashing with `Error: internal: a table of 5 rows has columns of other lengths.` before `inputs` is returned.
  2. **Reserved parameters:** Add any parameter from `.opal_reserved_parameters` ([R/opal-forms.R:368-378](R/opal-forms.R)) — `selectivity_scale` (even with `group = "female"`, skipped by `!versioned`), `initial_catch`, `initial_recruitment_offset`, or `catch_sd` — to `cfg$parameters`. `.opal_engine_not_run(cfg)` returns `character(0)` for all four, and `.opal_engine_inputs(cfg)` crashes inside `.opal_engine_values()` with an unclassed `Error: Unknown parameter '<name>'.`.
- **Status:** **Verified** in R 4.6.2 (all 5 inputs).
- **Suggested fix:**
  - Record `intersect(pt$parameter, names(.opal_reserved_parameters))` in `.opal_engine_not_run(cfg)` and exclude those rows in `.opal_engine_parameter_rows()`.
  - In `.opal_engine_settlement()`, guard `nrow(r) != 1L` (e.g. `r <- r[1L, , drop = FALSE]` when `nrow(r) > 1L`, or expand `n * nrow(r)` rows), so `.opal_engine_inputs(cfg)` returns cleanly and `.opal_engine()` stops via `inputs$not_run`.

---

#### 6. `"fleets in areas"` check in `.opal_engine_not_run(cfg)` refuses valid single-area configurations with mixed `NA` fleet areas, and depends on row order when areas > 1
- **Where:** [R/engine-checks.R:45-47](R/engine-checks.R)
- **Failing input & what happens:**
  1. **Sound single-area config refused:** `cfg <- partition(engine_config(), sex = c("female", "male"), areas = "n")` with `cfg$data$fleets$area <- c("n", NA)`. Per [dev/CONFIG-SPEC.md:111](dev/CONFIG-SPEC.md), `NA` means *"the only area"*, so both fleets fish in `"n"`. Because `unique(area)` is `c("n", NA)` while `unique(cfg$partitions$area)` is `"n"`, `!identical(...)` is `TRUE` and `.opal_engine()` stops with `"internal: the engine does not run fleets in areas."`.
  2. **Order-dependent omission on multi-area config:** `cfg <- partition(engine_config(), areas = c("n", "s"))`. With `cfg$data$fleets$area <- c("n", "s")`, `.opal_engine_not_run(cfg)` returns `character(0)` (`identical(c("n", "s"), c("n", "s"))` is `TRUE`); reordering to `c("s", "n")` returns `"fleets in areas"` (violating Invariant 8, though `.opal_engine_tables_not_run()` still stops the multi-area model on `"several areas"`).
- **Status:** **Verified** in R 4.6.2.
- **Suggested fix:** Compare non-`NA` fleet areas against a single non-`NA` partition area:
  ```r
  stock_areas <- unique(cfg$partitions$area)
  fleet_areas <- unique(area[!is.na(area)])
  "fleets in areas" = length(fleet_areas) > 0L &&
    (length(stock_areas) != 1L || is.na(stock_areas) || !identical(fleet_areas, stock_areas))
  ```

---

#### 7. `.opal_engine_check()` does not validate partition-specific `schemes[[s]]$rebin` lists, allowing silent partition omission or `NA` objectives on damaged inputs
- **Where:** [R/engine-checks.R:84-95](R/engine-checks.R), [R/engine-likelihood.R:60-63](R/engine-likelihood.R), [R/engine-likelihood.R:105-124](R/engine-likelihood.R)
- **Failing input & what happens:** Take a multi-partition model with weight compositions and differing `length_weight` (`e <- parts_inputs(parts_weight_config(sex = c("female", "male", NA)), values)`), and drop the male piece from the weight scheme (`e$schemes[[ws]]$rebin <- e$schemes[[ws]]$rebin[1]`). `.opal_engine_check(e)` passes with no error. In `.opal_samples_by_rebin()`, combined (`sex = NA`) weight samples silently drop males from the predicted composition, and male (`sex = "male"`) weight samples yield zero pieces (`Reduce("+", list())` -> `NULL` -> `numeric(0)`), causing `.opal_engine_objective(e$parameters, e)` to return `NA` with no error.
- **Status:** **Verified** in R 4.6.2.
- **Suggested fix:** Check in `.opal_engine_check()` that `composition_records$scheme` lies in `seq_along(inputs$schemes)` and that for every used scheme whose `rebin` is a list, its `partitions` vectors are non-empty subsets of `1:n_partition` that partition `1:n_partition` without gaps or overlaps (paralleling `.opal_engine_check_sets()` and `.opal_engine_check_cover()` on `biology`).

---

### Nit

#### 8. `.opal_engine_number_of()` will fail to match `selectivity` numbers that contain partition gaps (stage 11b)
- **Where:** [R/engine-inputs.R:338-347](R/engine-inputs.R)
- **Failing input & what happens:** When a `selectivity` number omits an unfished partition (`row[p]` is `NA_integer_`, as `ENGINE-SPEC` R59 defines for stage 11b), `in_table[row]` produces `"NA"` (one token) for partition `p`, whereas `.opal_engine_version_text(used)` produces `"NA NA"` (two tokens: `at_length` and `at_age`), so `match(..., known)` returns `NA_integer_`. Not triggered today because `.opal_engine_selectivity()` enforces full partition coverage before stage 11b.
- **Status:** **Plausible** (verified by inspection; unreachable through `.opal_engine_selectivity()` until stage 11b).
- **Suggested fix:** Replace missing entries of `in_table[row]` with `paste(rep(NA, length(used)), collapse = " ")` before collapsing across partitions.

---

#### 9. `.opal_setup_message_grid_short()` inspects only the first `biology` number
- **Where:** [R/opal-setup.R:2080-2086](R/opal-setup.R)
- **Failing input & what happens:** `first <- which(engine$biology$biology == engine$biology$biology[1L])` checks all partitions of step 1's `biology`, whereas if growth or growth variability changes in a later step (`biology` 2 has larger `L2` or `sd`), those rows are skipped (unlike `.opal_engine_mortality_at_start()`, which checks every row of `engine$biology`).
- **Status:** **Plausible** (`opal_setup()` currently stops on time-varying growth at `stage_versions` before diagnostics; relevant once stage 8 lifts that check).
- **Suggested fix:** Check `which(!duplicated(paste(engine$biology$growth, engine$biology$growth_variability)))` across all rows of `engine$biology`.

---

#### 10. Test coverage blind spots in `tests/testthat/test-engine-partitions.R`
- **Where:** [tests/testthat/test-engine-partitions.R:77-105](tests/testthat/test-engine-partitions.R), [tests/testthat/test-engine-partitions.R:645-705](tests/testthat/test-engine-partitions.R), [tests/testthat/test-engine-partitions.R:800-866](tests/testthat/test-engine-partitions.R)
- **Failing input & what happens:**
  1. `parts_weight_config()` sets `length_weight_b = 1` for every partition (`lw_a = 0.1` vs `0.2`, `lw_b = 1`). Mutating `ab[[1]] * edges^ab[[2]]` in [R/engine-records.R:146](R/engine-records.R) to `ab[[1]] * edges` (or reading partition 1's `lw_b` for all partitions) would pass every test in `test-engine-partitions.R`.
  2. Lines 86–105 test `selectivity_length` changing at step 4 for males in `.opal_engine_inputs()`, without running `.opal_engine()` or `.opal_composition_expected()` on that configuration.
  3. Lines 811–862 call `.opal_engine_not_run(cfg)` directly rather than `.opal_engine_inputs(cfg)` + `.opal_engine()`, which hid Finding 5.
- **Status:** **Verified** by inspection and R 4.6.2 probes.
- **Suggested fix:** Test distinct nonlinear exponents `lw_b` (e.g. `2.8` vs `3.2`) in a weight-composition test, run `parts_expect_equal()` on the step-changing partition selectivity model, and run `.opal_engine_inputs(cfg)` -> `expect_error(.opal_engine(...))` on every `not_run` case.

---

## Design Questions

1. **Registry-driven `length_weight` in `.opal_engine_bin_grid()` ([R/engine-records.R:141-147](R/engine-records.R)):**
   `R/engine-curves.R` evaluates `length_weight` via `.opal_engine_curve()` through `.opal_forms` (`#384`, `ENGINE-SPEC` R15), whereas `.opal_engine_bin_grid()` hardcodes `lw_a`, `lw_b`, `inputs$constants`, and `ab[[1]] * edges^ab[[2]]`. Should `.opal_engine_bin_grid()` call `.opal_engine_curve(v, edges, inputs$parameters, inputs)` instead (and list estimated `length_weight` parameters alongside weight compositions in `not_run`), so user-registered `length_weight` forms work for weight-composition bin edges too (`DESIGN.md` §7)?
2. **Validating catch-weighted accumulator selectivity numbers in `.opal_engine_check()` vs `.opal_accumulator_curves()` ([R/engine-likelihood.R:348-351](R/engine-likelihood.R)):**
   `ENGINE-SPEC` §3.4 states that if a catch-weighted accumulator's removals name different `selectivity` numbers while a curve at length is kept (R58), the engine stops with an internal error, and R59 states that table validation runs once when `.opal_engine()` is called rather than on each objective evaluation. Currently that check is in `.opal_accumulator_curves()` (likelihood only), so calling `.opal_engine()` directly (as `get_*()` or numeric passes will do) silently adds unselected (`available`) and selected (`catch_at_age`) numbers together in `walk$compositions`, while objective calls re-run the check every evaluation. Should this check move to `.opal_engine_check(inputs)`?

---

## Checked and Found Clean

- **Test suite (R 4.6.2):** `Rscript --no-init-file -e "Sys.setenv(NOT_CRAN = 'true'); devtools::test(filter = 'engine|spec-298|spec-299|spec-300|length-within-age|setup-catalogue')"` passed in full: **26,890 passed, 0 failed, 0 warnings** (6 extended tests skipped).
- **Single-partition invariance (Intended #1):** Confirmed across `engine-equality`, `spec-298`, `spec-299`, `spec-300`, `length-within-age`, and `test-engine-partitions.R` that 1-partition models are numerically unchanged, and 4-partition models with identical curves (shared or separate versions) reproduce the 1-partition trajectories, harvest rates, caps, vulnerable quantities, and non-prior objective terms to `1e-12`.
- **Independent multi-partition calculation (from `ENGINE-SPEC` equations alone, zero `opal` calls):** Built and verified in R 4.6.2 a non-Cartesian 3-partition model (`f_fast`, `f_slow`, `m_slow`) combining Richards and von Bertalanffy growth, linear-SD and linear-CV growth variability, partition-specific `M`, female-only maturity, weight-at-age alongside nonlinear partition-specific `length_weight` (`lw_b = 3.1` vs `2.9`) with R58 rescaling, sex-specific length selectivity (`ll`) and 3-way age selectivity (`ps`), two catch pulses per step (`0` and `0.5`) mixing weight and numbers catch, a mid-step biomass survey (`0.5`), and sexed/combined length and weight compositions with `min_size` tail accumulation. Growth, SD, age-length keys, `sel`, `sel_w`, terminal `N[age, partition]`, mid-step index predictions, and all length and weight composition probability vectors matched our independent calculation to `2.8e-14`–`2.8e-17`.
- **Order of operations and curve/key sharing (Intended #3, R15, R30, R58, R59):** Verified `.opal_once()` keys in [R/engine-curves.R](R/engine-curves.R) and batching in [R/engine-likelihood.R](R/engine-likelihood.R): growth keys and length-selectivity curves are computed once per distinct version/growth and applied after summing over sharing partitions, while differing length-selectivity curves multiply each partition group's numbers at length before summing and rebinning; batched, constant-key, mixed fixed/taped-key, and 1-bin rebinning paths agree with plain per-sample evaluation on values and AD Jacobians without introducing needless zero additions on single-key models.
- **Unfished partitions and sample partition coverage (Intended #4, #5, R59, R60):** Verified that `.opal_engine_selectivity()` enforces full partition coverage via `.opal_engine_check_cover()`, `.opal_engine_curves()` assigns zero selectivity and zero selected weight to partitions omitted from `inputs$selectivity`, `.opal_engine_check_samples()` stops when a sample covers only unfished partitions (for both snapshot and catch-weighted forms, while allowing empty no-catch accumulators per R18), and samples covering a mix of fished and unfished partitions compare against the fished ones.
- **Weight compositions by partition (Intended #6, §6):** Verified `.opal_engine_bin_grid()` and `.opal_engine_scheme()`: sample edges, `min_size`/`max_size` pooling, snapping tolerance (from the narrowest weight bin across relationships), and observed counts/`n` belong to the sample, while `rebin` maps each partition's length bins through its step-1 length-weight relationship under `"accumulate"`, `"truncate"`, and legacy native weight grids, collapsing to one matrix when relationships are shared and stopping via `not_run` when `length_weight` changes after step 1.
- **AD gradients, `simulate()`, and one-step-ahead residuals:** Verified finite objectives and 5-point central-difference gradients in R 4.6.2 across all estimated parameters (`init_rdev_a`, `log_init_F_f`, growth, SD/CV, length/age selectivity, `log_B0`, `rdev_y`, index and composition dispersions), both in normal regimes (`max rel err = 5.6e-9`) and when stressing the harvest-rate cap, lost-catch penalty, and initial-survival smooth floor (`max rel err = 6.2e-7`); verified `obj$simulate()` and `.opal_engine_composition_residuals()` under both fixed effects and Laplace random effects (`random = "rdev_y"`) on multi-partition sexed length and weight compositions.
- **Existing tests:** Checked every modified test and helper in the diff; none weakened existing checks.
