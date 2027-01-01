# Code Review: `opal` `f45de1b1..67ff9d03` (Issue #301, Final Part)

Reviewed commit `67ff9d03` against base `f45de1b1` using R 4.6.2 on Windows (`[ FAIL 0 | WARN 0 | SKIP 1 | PASS 1297 ]` on the filtered test suite).

---

## Blocking

### 1. `simulate()` on `event_walk` aborts with a false "two densities" error on every random-effect prior configuration allowed by Point 3 (and when a prior sits on a held deviation)
- **Location:** `R/engine-objective.R:153-161`, `R/engine-objective.R:114-131`, `R/opal-setup.R:293-309` (cf. `dev/ENGINE-SPEC.md:1331-1335` and R52).
- **Failing inputs & what happens:** Point 3 and `dev/ENGINE-SPEC.md:1331-1335` allow three classes of random-effect models with priors on `engine = "event_walk"` under the default preset, stating *"then the prior is the only one, as for another random effect"* and that *"only `simulate()` stops"* under the legacy preset. All three fail in `opal_rtmb(obj)$simulate()`:
  1. **Non-deviation random effect with a prior** (exact setup from `test-messages-v7.R:173-176`):
     ```r
     q <- s301_lognormal(s301_config(estimate = c("B0", "catchability")), "catchability", 1, 0.5)
     q$parameters$random[q$parameters$parameter == "catchability"] <- TRUE
     opal_rtmb(s301_object(q))$simulate()
     ```
     Stops with: `Error: simulate() cannot draw 'log_cpue_q', random effects that have a prior: two densities do not say which one to draw from.` (By contrast, `opal_rtmb(s301_object(q, engine = "0.2.0"))$simulate()` succeeds, so this is also a regression relative to `0.2.0`.)
  2. **Random deviations with `rec_lambda = 0` (or `use = FALSE`) and a prior** (exact setup from `test-messages-v7.R:179-189`):
     ```r
     cfg <- priors(s301_random(s301_config(estimate = c("B0", "recruitment_deviation"), rec_lambda = 0)),
                   "recruitment_deviation", prior = "normal", par1 = 0, par2 = 0.6)
     opal_rtmb(s301_object(cfg))$simulate()
     ```
     First `.opal_deviation_term()` enters `if (inherits(x, "simref"))` despite `lambda == 0`, warns `"The deviations 'rdev_est' are simulated without their weight (lambda) of 0."` and draws `rdev_est` from `N(0, sigma_r)`; then `.opal_prior_term()` aborts with `"simulate() cannot draw 'rdev_est', random effects that have a prior: two densities do not say which one to draw from."`
  3. **Random deviations (`rec_lambda = 1`) where only a held element (`estimate = FALSE`) has a prior** (with default `prior_mapped_only = FALSE`):
     ```r
     cfg <- s301_random(s301_config(estimate = c("B0", "recruitment_deviation"), rec_lambda = 1))
     cfg <- priors(cfg, "recruitment_deviation", index = 1, prior = "normal", par1 = 0, par2 = 0.6)
     cfg <- parameter_values(cfg, "recruitment_deviation", index = 1, estimate = FALSE)
     opal_rtmb(opal_obj(opal_setup(cfg, engine = "event_walk")))$simulate()
     ```
     `.opal_setup_check_prior_random()` accepts `cfg` because `estimate` is `FALSE` on index 1, but `priors$use` is `TRUE` (`prior_mapped_only = FALSE`), and `.opal_prior_term()` checks `inherits(x, "simref")` on the whole `parameters[["rdev_est"]]` vector and aborts with the same error.
- **Reproduced:** **Verified** (all three cases reproduced in R 4.6.2).
- **Suggested fix:**
  - In `.opal_deviation_term()` (`R/engine-objective.R:117`), if `lambda == 0` and `inputs$priors` has any active (`use & lambda != 0`, with `inputs$options$lambda_prior != 0`) row for `name`, return `0` without drawing so the prior is the sole density.
  - In `.opal_prior_term()` (`R/engine-objective.R:150-165`), under `inherits(x, "simref")`:
    - Ignore positions fixed by `inputs$map[[name]]` (`is.na(map[pos])`) when deciding whether a random vector has a second density (and restore fixed elements via `x$getOrig()`, as `get_recruitment_prior()` does).
    - Stop with the two-density message only if `name` was already drawn by `.opal_deviation_term()` (i.e., `rdev_est` or `init_rdev_a` with non-zero block weight, the legacy-preset case).
    - Otherwise draw the unfixed elements from their prior density (scaled by `inputs$options$lambda_prior * priors$lambda`, stopping clearly if any unfixed element of `x` lacks a prior, shares a map level, or uses a prior transform that `simref` cannot draw directly).

---

### 2. `.opal_setup_check_biology()` still refuses `event_walk` models without `length_weight` when weight compositions are unused because they lie outside the calendar (and mishandles multi-row likelihood targets)
- **Location:** `R/opal-setup.R:1353-1363`.
- **Failing input & what happens:** Intended point 6 states *"Weight samples that are not used need no length-weight relationship"*, and `dev/CONFIG-SPEC.md:604` / `dev/ENGINE-SPEC.md:631` define used compositions as *"compositions in a step of the calendar and with `use = TRUE`"*. Both `.opal_setup_check_length_grid()` (`R/opal-setup.R:1411`) and `.opal_setup_check_dispersion_rows()` (`R/opal-setup.R:1126`) use `.opal_setup_composition_fleets(cfg, "weight")`, and `.opal_engine_composition_records()` skips out-of-calendar samples (`!is.na(s$step[k]) & lik$use[k]`). However, `.opal_setup_check_biology()` reads `cfg$data$compositions` directly and only removes `lik$target[lik$use %in% FALSE]`:
  ```r
  dat <- opal_data(
    catch = data.frame(fleet = "net", year = 2001:2003, value = 5, units = "t"),
    compositions = data.frame(fleet = "net", type = "weight", year = 2000,
                              bin_lower = c(0, 2, 4), bin_upper = c(2, 4, 8), count = c(5, 9, 2)))
  bio <- biology(natural_mortality = 0.4, growth = c(L1 = 50, L2 = 90, k = 0.5, A1 = 1, A2 = 3),
                 growth_cv = 0.1, maturity = 1, fecundity = c(0, 2, 5),
                 weight = c(1, 3, 4), length_weight = NULL, steepness = 0.75, n_age = 3)
  cfg <- opal_config(dat, first_year = 2001, last_year = 2003, dt = 1,
                     catch_method = "harvest_rate", biology = bio,
                     length_bins = c(start = 20, width = 5, count = 25))
  opal_setup(cfg, engine = "event_walk")
  ```
  `opal_config()` drops the year-2000 sample (`config_outside_calendar`) while writing `lik$use = TRUE` for `'net'`, `.opal_setup_composition_fleets(cfg, "weight")` is `character(0)`, yet `opal_setup(cfg, engine = "event_walk")` errors with `opal_setup_no_version: No length_weight version applies to the population in 2001-2003`. In addition, `setdiff(fleets, lik$target[lik$use %in% FALSE])` (unlike `.opal_setup_check_index_terms()` at line 1192) would drop a fleet that has one `use = TRUE` row and one `use = FALSE` row across groups.
- **Reproduced:** **Verified** in R 4.6.2.
- **Suggested fix:** Replace lines 1358–1360 with `.opal_setup_composition_fleets(cfg, "weight")` when `new` is `TRUE` (simpler and consistent with every other setup check):
  ```r
  fleets <- if (new) {
    .opal_setup_composition_fleets(cfg, "weight")
  } else {
    unique(cfg$data$compositions$fleet[cfg$data$compositions$type == "weight"])
  }
  ```
  (Adjust the unit test at `tests/testthat/test-messages-v7.R:262-279` so its synthetic `compositions` rows carry valid `year`, `month`, `season`, and `count` columns inside `cfg$calendar`.)

---

## Should-Fix

### 3. `legacy_creep_order` gives broken sorting advice when `year_start_month != 1` or `month` is absent, fires falsely when the two engines agree, and misses within-step month disorder on non-imported configs
- **Location:** `R/opal-legacy.R:223-237`, `R/opal-setup.R:197` (and `.opal_adapter_cpue()` at `R/opal-legacy.R:1646-1663`).
- **Failing inputs & what happens:**
  1. **Advice fails when `year_start_month != 1`:** Import `opakapaka` with `calendar = list(first_year = 1949, dt = 1, year_start_month = 10)`, `cpue_creep = 0.05`, and two `index_1` rows in `ts = 1` with `month = c(2, 10)` (Feb 1949 placed before Oct 1948 in the Oct 1948–Sep 1949 model year). `opal_from_legacy()` emits `legacy_creep_order` and advises `"sort data$cpue_data by ts and month before opal_from_legacy()."` Sorting by `(ts, month)` keeps `month = 2` before `month = 10`, so `opal_from_legacy()` emits `legacy_creep_order` again and the engines still disagree. (Same for any seasonal step crossing Dec–Jan, e.g. `dt = 0.25, year_start_month = 12`.)
  2. **Advice errors when `cpue_data$month` is absent:** `month` is optional in 0.2.0 `cpue_data` (`R/opal-legacy.R:332`). With `data$cpue_data$month <- NULL` and `ts` out of order, the message still says `"sort data$cpue_data by ts and month"`, and `order(data$cpue_data$ts, data$cpue_data$month)` fails with `Error in order(...): argument 2 is not a vector`.
  3. **False positive when the index is unused (`use = FALSE` or `cpue_switch = 0`):** Importing with `data$cpue_switch <- 0`, or calling `cfg <- weights(cfg, "index", target = "index_1", use = FALSE)` before `opal_setup(cfg)`, still emits `legacy_creep_order` claiming `"so the two engines give different results"`, although neither engine uses the index (objective difference `-3.6e-12`).
  4. **False positive when `ts` is out of order on a series that also has `>= 2` rows in one step:** In `io_yft` with `cpue_creep = 0.05` and `index_1` rows `(ts = 2, month = 4)`, `(ts = 1, month = 1)`, `(ts = 1, month = 2)`, both `opal_from_legacy()` and `opal_setup()` emit `legacy_creep_order`, yet `.opal_adapter_cpue()` checks `!anyDuplicated(keys)` (`keys = paste(ind$index, step[o])`), skips `rec$cpue_keys`, and leaves `cpue_data` sorted in time order — so both engines give the exact same objective (`-1.8e-11` difference).
  5. **Silent engine mismatch on non-imported / edited configs with within-step month disorder:** Build a fresh `opal_config(..., dt = 1, preset = "legacy")` with `indices` at `year = c(2001, 2001, 2002), month = c(8, 3, 6)` and `index_creep = 0.1`. Neither engine emits `legacy_creep_order`, yet `.opal_adapter_cpue()` sorts by `order(pos, step, t)` where `t = cfg$calendar$t_start[step]` (ignoring `month` and `season`), whereas `event_walk` sorts by `.opal_engine_midpoint()`, producing an objective difference of `1.49782` (and violating Invariant 8 on `0.2.0`).
- **Reproduced:** **Verified** (all five cases reproduced in R 4.6.2).
- **Suggested fix:**
  - In `.opal_adapter_cpue()` (`R/opal-legacy.R:1646-1663`), sort non-restored rows by `.opal_engine_midpoint(cfg, ind)` (plus `month`, `season`) instead of `cfg$calendar$t_start[step]`, and include `month` in `cpue_keys` so multi-observation steps in unchanged imports retain source row order.
  - In `.opal_legacy_message_creep()`, restrict to indices with `lik$use %in% TRUE` and rows inside the calendar (`!is.na(step)`).
  - Tailor the sorting advice: omit `and month` when `"month"` is absent (or `ts` alone is unsorted); when `year_start_month != 1` and within-step months are unsorted, advise sorting by `ts` and `(month - year_start_month) %% 12`.

---

### 4. `.opal_selects_by_length()` cross-pairs `selectivity` curves with `biology` keys across partitions and steps instead of matching `(biology, selectivity)` uses and partition sets
- **Location:** `R/opal-setup.R:262-286` and `R/opal-setup.R:247-250`.
- **Failing input & what happens:** Under ENGINE-SPEC R59, `inputs$biology` and `inputs$selectivity` carry combination numbers and `partition_set` indices, and `.opal_engine_selectivity_uses(inputs)` pairs `(biology, selectivity)`. `.opal_selects_by_length()` discards both pairings: it collects `keys` for all `at_age` rows of `inputs$biology` and tests every row of `curves` against **every** `key` in `keys` (`any(vapply(keys, ...))`). On R59-valid 2-partition `engine_inputs` (passing `.opal_engine_check()`) where partition 1 (`female`: `L1 = 50, L2 = 90, CV = 0.1`) has flat logistic selectivity (`l50 = 1`) and partition 2 (`male`: `L1 = 87, L2 = 88, CV = 0.001`, all ages inside one 5 cm bin `[85, 90]`) has steep logistic selectivity (`l50 = 70`), each partition's own relative mean-length shift is `0.00000000`, yet `.opal_selects_by_length()` returns `1L` because it evaluates `male`'s curve on `female`'s key. Likewise, in `.opal_setup_message_weight_of_selected()`, filtering `removals` and `index` by `selectivity %in% numbers` alone (ignoring event `biology`) will falsely name a mirrored fleet that only fishes in steps whose `biology` has weight at length.
- **Reproduced:** **Verified** in R 4.6.2 on `.opal_selects_by_length()` with R59-valid `engine_inputs` (multi-partition `opal_setup()` is gated by `stage_sex` until stage 11a, but `R/opal-setup.R` and `R/engine-curves.R` already implement R59).
- **Suggested fix:** Loop over `(biology, selectivity)` rows of `uses[uses$in_weight, ]`, pair rows of `inputs$biology` (`at_age`) and `inputs$selectivity` (`!is.na(at_length)`) whose `partition_sets` overlap, and match `removals` and `index_records` in `.opal_setup_message_weight_of_selected()` on `(biology, selectivity)` pairs rather than `selectivity` alone.

---

### 5. `opal_setup(cfg, engine = "0.2.0")` passes silently when spawning output is zero at every age, contradicting `CONFIG-SPEC.md`
- **Location:** `R/opal-setup.R:191-193` vs `dev/CONFIG-SPEC.md:2902` and `dev/ENGINE-SPEC.md:894-896`.
- **Failing input & what happens:**
  ```r
  cfg <- s301_config()
  cfg$parameters$init[cfg$parameters$parameter == "maturity"] <- c(0, 0, 1)
  cfg$parameters$init[cfg$parameters$parameter == "fecundity"] <- c(1, 1, 0)
  opal_setup(cfg, engine = "0.2.0")
  ```
  `opal_setup(cfg, engine = "event_walk")` stops with `opal_setup_parameter_value` (`"Spawning output is zero at every age at the starting values..."`), whereas `opal_setup(cfg, engine = "0.2.0")` succeeds without error (failing only later in `opal_build()` with `start_not_finite`). `dev/CONFIG-SPEC.md:2902` lists `"spawning output that is 0 at every age (from #301 on)"` under `setup_parameter_value` for `opal_setup()` in general (unlike `setup_spawning_youngest` and `setup_spawning_youngest_only`, which explicitly state `With engine = "event_walk"`), and `opal_setup()` builds `engine_inputs` on `0.2.0` specifically to surface invalid model inputs at setup time (`R/opal-setup.R:162-163`).
- **Reproduced:** **Verified** in R 4.6.2.
- **Suggested fix:** Run the zero-spawning-at-every-age check (`!(sum(output) > 0)`) whenever `sound_mortality && !is.null(engine_inputs)` on both engines, keeping `setup_spawning_youngest_only` and `setup_spawning_youngest` gated on `new`.

---

### 6. `setup_spawning_youngest` prints `"100%"` instead of `"over 99%"` at the `share == 0.995` boundary
- **Location:** `R/engine-inputs.R:675`.
- **Failing input & what happens:**
  ```r
  cfg <- s301_config()
  cfg$parameters$init[cfg$parameters$parameter == "natural_mortality"] <- c(0, 0, log(2))
  cfg$parameters$init[cfg$parameters$parameter == "maturity"] <- 1
  cfg$parameters$init[cfg$parameters$parameter == "fecundity"] <- c(199, 1, 0)
  opal_setup(cfg, engine = "event_walk")
  ```
  Unfished survivorship is `c(1, 1, 2)`, unfished spawning output is `c(199, 1, 0)`, so `share` is exact binary float `199 / 200 = 0.995`. Because line 675 checks `if (share > 0.995)` instead of `>= 0.995`, `format(signif(100 * 0.995, 2))` rounds `99.5` to even (`"100"`), emitting: `"Fish do not spawn in the step in which they recruit: the youngest age class, 100% of the unfished spawning output at the starting values, is left out of B0 and of spawning output."`
- **Reproduced:** **Verified** in R 4.6.2.
- **Suggested fix:** Change `if (share > 0.995)` to `if (share >= 0.995)` at `R/engine-inputs.R:675`.

---

### 7. Two new tests in `test-messages-v7.R` pass with the code they test mutated (`abs()` on selection direction; fleet-first negative-catch ordering)
- **Location:** `tests/testthat/test-messages-v7.R:58-120` (testing `R/opal-setup.R:281`) and `tests/testthat/test-messages-v7.R:291-299` (testing `R/opal-legacy.R:212`).
- **Failing mutations & what happens:**
  1. Every selectivity curve tested in `test-messages-v7.R` (`logistic` and `c(few / 3, few, rep(1, bins - 2))`) is monotonically increasing, so `colSums(key * curve * mid) / taken / all - 1` is strictly positive. Dropping `abs()` in `R/opal-setup.R:281` — which would miss dome-shaped (`double_normal` / `double_richards`) curves selecting shorter fish of an age class — leaves the entire test suite passing.
  2. In `test-messages-v7.R:291-299`, negative catches are placed at `[3, 1, 2]` (step 3, fleet 2) and `[2, 1, 1]` (step 2, fleet 1). Because `[2, 1, 1]` has *both* a smaller step and a smaller fleet, changing `order(at[, 3], at[, 1])` to step-first `order(at[, 1], at[, 3])` at `R/opal-legacy.R:212` still passes. (Also, for a 3D array with `n_season == 1`, `which(catch < 0, arr.ind = TRUE)` is already in column-major `(at[, 3], at[, 1])` order.)
- **Reproduced:** **Verified** by inspection of all test cases in `test-messages-v7.R`.
- **Suggested fix:** Add a descending-limb `double_normal` test case where `selected_mean / all - 1 <= -0.01` with no class `>= +0.01`, and place negative catches at `[2, 1, 2]` and `[3, 1, 1]` so fleet-first order (`fleet_1` in 1951 before `fleet_2` in 1950) differs from step-first order.

---

## Nit

### 8. Stale roxygen comment on `opal_from_legacy()` still claims `legacy_month_outside_step` is the only import message
- **Location:** `R/opal-legacy.R:86-89` (and `man/opal_from_legacy.Rd`).
- **What happens:** `?opal_from_legacy` still reads: *"The import is silent apart from the message `legacy_month_outside_step` (an index row whose month is outside its step) and any warnings"*, omitting `legacy_catch_negative` and `legacy_creep_order`.
- **Reproduced:** **Verified** in source.
- **Suggested fix:** Name `legacy_catch_negative` and `legacy_creep_order` alongside `legacy_month_outside_step` and regenerate `man/opal_from_legacy.Rd`.

---

### 9. Redundant `s301_object()` build in `test-messages-v7.R:103`, and `setup_weight_of_selected` is not exercised in `test-engine-messages.R`
- **Location:** `tests/testthat/test-messages-v7.R:102-103` and `tests/testthat/test-engine-messages.R:8-36`.
- **What happens:**
  1. `s301_setup(weight_at_age_config())$engine_inputs$parameters` is already non-`NULL` at setup time, so `inputs$parameters <- s301_object(weight_at_age_config())$parameters` on line 103 builds an `opal_obj` unnecessarily.
  2. `test-engine-messages.R` checks that every message difference between `"0.2.0"` and `"event_walk"` is documented in `message_differences()`. `setup_spawning_youngest` was added there, but no model in `messages_models()` has `weight` at age without `length_weight` (`io_yft` has both), leaving `setup_weight_of_selected` out of that cross-engine check.
- **Reproduced:** **Verified** in R 4.6.2.
- **Suggested fix:** Remove line 103 in `test-messages-v7.R`, and optionally add a weight-at-age-only model to `messages_models()` with a `setup_weight_of_selected` entry in `message_differences()`.

---

### 10. Remedy text in `.opal_engine_youngest_spawning()` names `maturity` and `fecundity` even when `spawning_potential` overrides them
- **Location:** `R/engine-inputs.R:652-664` (context of modified `.opal_engine_spawning_message()`).
- **What happens:** When a model provides `spawning_potential` (which replaces `sex_ratio * maturity * fecundity`, `R/engine-curves.R:354`) as `c(0, 0, 0)` or `c(1, 0, 0)` while `maturity` and `fecundity` hold positive values (e.g. the neutral `1`s `biology()` writes), `setup_parameter_value` and `setup_spawning_youngest_only` still tell the user to fix `maturity` and `fecundity` without mentioning `spawning_potential`.
- **Reproduced:** **Plausible** from `R/engine-curves.R:354-359` and `R/config-biology.R:451-466`.
- **Suggested fix:** Branch the remedy text on `any(!is.na(inputs$biology$spawning_potential))` to name `spawning_potential` when active.

---

## Design Questions (Non-Blocking)

1. **All-fixed random blocks still trigger RTMB's unused second tape (`env$ADGrad`):** In both `R/opal-object.R:591` and `R/engine-walk.R:403`, `random = if (length(random)) random` checks `length(random)` rather than whether any element of `random` is unfixed in `map` (`.opal_obj_has_random()`). Verified in R 4.6.2: when `x$random = "rdev_y"` (or `"rdev_est"`) and `map` sets every element to `NA`, TMB sets `env$random = NULL`, yet RTMB still builds `env$ADGrad` (`!is.null(env$ADGrad)` is `TRUE`). Filtering `random` to blocks with at least one non-`NA` map entry would avoid the second tape there too (note that on `0.2.0`, legacy `opal_fit(data, obj, opt)` reads `obj$env$.random`, which would then become `character(0)`).
2. **1% mean-length threshold vs cubic weight scaling in `setup_weight_of_selected`:** Because fish weight scales roughly as $L^3$, a `0.95%` shift in selected mean length (silent under `< 0.01`) implies roughly a `2.9%` shift in selected mean weight (`1.0095^3 - 1`), before accounting for within-age variance. Is 1% on length (rather than ~1% on implied $L^3$) the intended sensitivity?
3. **Unweighted `taken >= 0.01 * max(taken)` filter on high-$M$ stocks:** In `.opal_selects_by_length()`, `taken` is selectivity at age unweighted by survivorship. For high-$M$ species where age-1 abundance is orders of magnitude above the oldest class, an age class with `taken = 0.008 * max(taken)` can still represent a non-trivial share of catch in numbers.

---

## Checked and Found Clean

- **Filtered test suite on R 4.6.2:** Ran `devtools::test(filter = "messages-v7|setup-catalogue|engine-walk|make-tape|opal-legacy")` with `NOT_CRAN = "true"`; all 1,297 assertions passed with 0 warnings and 0 failures.
- **Point 1 (Invariance of existing models):** Verified no changes to engine calculations, parameter maps, likelihood terms, or priors for models that already ran on either `"0.2.0"` or `"event_walk"`.
- **Point 2 (`legacy_catch_negative`):** Verified on `opakapaka` (0, 1, and 2 negative cells, plus `0` cells) and `wcpo_bet` (`-1` in `fleet_12` at 2018, month 1). Confirmed `cfg$legacy$catch` still restores negative codes for bit-exact `0.2.0` round-trips when the catch/timing/calendar hash matches.
- **Point 3 (`setup_prior_random` setup logic & copied remedy):** Verified `preset = "legacy"` and `engine = "0.2.0"` pass; verified `prior` `lambda = 0` / `use = FALSE`, `recruitment` and `initial_recruitment` `lambda = 0` / `use = FALSE`, per-row `prior_lambda = 0`, and `estimate = FALSE` exclusions; verified `recruitment_deviation` and `initial_deviation` are checked independently against their own component weights; verified singular/plural phrasing and that copying `cfg <- priors(cfg, "<parameter>", prior = "none")` resolves the error.
- **Point 4 (`setup_weight_of_selected` engine match & zero-take guard):** Verified `.opal_engine_selected_weight()` matches R58 (`sel * W` without `length_weight` vs length-selected weight scaled by `W / mean_weight` with both); verified `weight` with `basis = "length"`, `selectivity_age`, `units = "numbers"`, `preset = "legacy"`, and off-grid zero-take curves (`taken == 0`) all stay silent without `NaN` or division by zero.
- **Point 5 (`sound_mortality` guard):** Verified terminal `M <= 0` and default-preset off-bins `M` (`setup_mortality_length_bins`) set `sound_mortality <- FALSE` and suppress cascading spawning messages/errors so setup reports one root problem.
- **Point 7 (`random = NULL` on `0.2.0`):** Verified in R 4.6.2 that `MakeADFun(..., random = NULL)` skips `env$ADGrad` (`is.null(env$ADGrad)` is `TRUE` vs `FALSE` for `character()`), yields bit-identical `fn`, `gr`, `he`, `report`, `simulate()` (under fixed seed), and `RTMB::sdreport()`, preserves exact `random` argument matching alongside `makeadfun_args` (`inner.control`, `hessian`, `checkParameterOrder`), and leaves `opal_fit()`, legacy `opal_fit(data, obj, opt)`, `check_estimability()`, `opal_multistart()`, `opal_mcmc()` (`SparseNUTS`), `opal_save()` / `opal_read(rebuild = TRUE)`, and `x$identity` completely unchanged.
- **Other diff hunks:**
  - Sample-order preservation in `.opal_engine_message_empty()` (`R/engine-records.R:307`) via `factor(text, unique(text))` for `setup_dirichlet_empty` and `setup_dirichlet_zero`.
  - `.opal_format_apart()` and nearest-end bin comparison in `.opal_setup_mortality_off_bins()` (`R/opal-setup.R:1748-1792`).
  - `summary.opal_obj()` and `print.summary.opal_obj()` `forms` output on v7 objects (`R/opal-compare-engines.R:96-111`, `R/opal-object.R:1493-1507`), with `0.2.0` summaries untouched.
  - `?weights.opal_config` Dirichlet effective sample size example (`R/opal-verbs.R:819-822`): verified MLE concentrations (`314.97`, `80.87`, `37.30`, and `1453.56` pooled → `315`, `81`, `37`, `1,454`).
  - Gate issue references in `R/opal-gate.R:60-65` and catalogue entries in `tests/testthat/test-opal-setup-catalogue.R:66-67`.
