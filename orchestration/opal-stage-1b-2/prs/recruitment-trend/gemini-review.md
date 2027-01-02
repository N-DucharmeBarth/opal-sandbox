# Independent Code Review: `9c628ef0` (`tmp-311-recruitment-trend`)

Reviewed on R 4.6.2 against `ENGINE-SPEC.md` (sections 5, 7, 10, R44, R61–R64).

---

## Change A: Stock Tables and Plots (`fd8fcae3..48c05187`)

### Blocking

#### A1. `get_selectivity()` crashes when any `(biology, selectivity)` pair is unused in the walk, and fills `1` instead of `0` for uncovered length-based partitions
- **Where**: `stock-tables.R:389-396` (interacting with `engine-curves.R:493-511`)
- **Status**: **Verified** (R 4.6.2)
- **Failing input & what happens**:
  1. Disable a survey fleet's observations (`x <- s301_object(weights(s301_config(), "index", "cpue", use = FALSE)); get_selectivity(x)`): `.opal_engine_curves()` only populates `pass$selectivity[[b]][[sel]]` for pairs in `.opal_engine_selectivity_uses(inputs)`. Because selectivity `2` (`"cpue"`) is unused, `length(pass$selectivity[[1]]) == 1` and `pass$selectivity[[biology[s]]][[number[s]]]` throws `Error: subscript out of bounds`.
  2. Add a zero-catch fishery before an active fishery (`f1` with `catch = 0`, `f2` with `catch > 0`), or set `first_catch_step` past the model end (`s301_object(setting(s301_config(), "first_catch_step", 6L))`), or change growth/biology in a step where a fleet does not fish or sample: `pass$selectivity[[biology[s]]][[number[s]]]` is `NULL`, and `.opal_data_frame()` aborts with `Error: internal: a table of 3 rows has columns of other lengths.`
  3. On line 389 (`value <- matrix(1, nrow(inputs$length_bins), P)`): when `inputs$selectivity` has a row for only one partition (e.g. a sex-specific fishery where the other partition has no row per R59, meaning selectivity `0`), `at_length` fills `1` for the uncovered partition instead of `0` (`1` only applies to rows present in `inputs$selectivity` with `is.na(at_length)`).
- **Suggested fix**: In `.opal_table_selectivity()`, when `number[s] > length(pass$selectivity[[biology[s]]])` or `is.null(pass$selectivity[[biology[s]]][[number[s]]])`, evaluate `.opal_engine_selectivity_of_rows()` directly from `parameters`, `inputs`, and the biology curves for `biology[s]`. For `at_length`, initialize `value <- matrix(0, nrow(inputs$length_bins), P)`, set `value[, inputs$partition_sets[[rows$partition_set[i]]]] <- 1` where `is.na(rows$at_length[i])`, and fill the curve where `!is.na(rows$at_length[i])`.

#### A2. Zero removals across the model (`nrow(inputs$removals) == 0`) corrupts `get_catch()` column types and crashes `plot_catch()`
- **Where**: `stock-tables.R:176-178`, `stock-tables.R:265-273`, `stock-plots.R:113-125`
- **Status**: **Verified** (R 4.6.2)
- **Failing input & what happens**:
  Run `x <- s301_object(setting(s301_config(), "first_catch_step", 6L))` (an unfished / survey-only model with 0 removal rows):
  1. `get_catch(x)` (for both `"fit"` and `"mcmc"`, and `by_age = TRUE`) returns `partition` and `units` as `logical(0)` instead of `character(0)`, because `ifelse(logical(0), "a", "b")` evaluates to `logical(0)`. Violates `ENGINE-SPEC.md` section 3 (*"A table without rows has the same columns with the same types"*).
  2. `plot_catch(x)` crashes with `Error in data.frame(...): arguments imply differing number of rows: 0, 1` because `paste0(character(0), " (", logical(0), ")")` returns `" ()"` of length 1 and `Type = "Observed"` has length 1 while `pred$t` has length 0 (and `.opal_draw_catch()` would warn on `max(abs(numeric(0)))`).
- **Suggested fix**: In `.opal_partition_columns()`, use `ifelse(is.na(p), "all", of("name")) |> as.character()`; in `.opal_table_catch()`, use `c(.opal_count_unit(cfg), .opal_weight_unit(cfg))[r$in_weight + 1L]`. In `.opal_plot_catch_frame()` / `plot_catch()`, check `nrow(pred) == 0L` and raise a classed error (matching `plot_no_cpue` / `plot_no_composition`).

---

### Should-fix

#### A3. `get_recruitment()` hardcodes `spawning_step = c(NA_integer_, inputs$steps$step)` instead of reading `inputs$settlement`
- **Where**: `stock-tables.R:351-365`
- **Status**: **Verified** (R 4.6.2)
- **Failing input & what happens**:
  In a 2-year quarterly model (`n_step = 8`) where spawning at step `s` (`1..7`) settles at the end of step `s + 1` (`2..8`, no settlement in step 1; per `ENGINE-SPEC.md` section 3 & R34, `inputs$settlement$step` is the spawning step while `inputs$events$step` of `settlement$event` is the settlement step):
  - Row 2 (`t = 2001.25`, `value = 0`) is given `spawning_step = 1` even though no recruits settled there.
  - Rows 3–9 (`t = 2001.50..2003.00`, `value ~ 405`) are given `spawning_step = 2..8` instead of `1..7` — every cohort's spawning step is off by `+1`.
  - Similarly, in a quarterly model that spawns only in Q1, off-spawning quarters with `value = 0` and no settlement event still get `spawning_step = 2, 3, 4`.
- **Suggested fix**: Map each row of `inputs$settlement` through `inputs$events` to the state-time index where its recruits appear (`s` when `fraction == 0`, `s + 1L` when `fraction == 1`), and set `spawning_step` at each state time to the unique `inputs$settlement$step` settling there (`NA_integer_` if zero or multiple spawning steps settle at that time). When `by == "year"`, likewise derive `spawning_step` per year as that single spawning step if unique, else `NA_integer_`.

#### A4. `.opal_collapse_flow()` takes `min(t)` across *all* fleets in a step instead of per fleet
- **Where**: `stock-tables.R:254-262`
- **Status**: **Verified** (R 4.6.2)
- **Failing input & what happens**:
  In a two-pulse quarterly model where fleet `a` fishes at `fraction = 0` in step 2 (`t = 2001.250`) and is absent in step 4, while fleet `b` fishes *only* at `fraction = 0.5` in steps 2 and 4 (`t = 2001.375` and `t = 2001.875`): `get_catch(x, by = "step")` reports fleet `b` at `t = 2001.250` in step 2 (another fleet's removal time) and `t = 2001.875` in step 4, because `stats::ave(x$t, x$step, FUN = min)` ignores `x$fleet`.
- **Suggested fix**: Group by fleet as well (`stats::ave(x$t, x$step, x$fleet, FUN = min)`), or use `inputs$steps$t_start` consistently for step-level flows.

#### A5. `get_f()` orders fleets by first removal event instead of `cfg$data$fleets$fleet` and silently drops zero-catch fisheries
- **Where**: `stock-tables.R:303`
- **Status**: **Verified** (R 4.6.2)
- **Failing input & what happens**:
  Configure three fisheries `c("a_late", "b_early", "c_zero")` where `"b_early"` has catch in 2001–2003, `"a_late"` has catch only in 2002–2003, and `"c_zero"` has `0` catch in all years. `unique(r$fleet)` orders `"b_early"` ahead of `"a_late"` (contrary to `get_selectivity()`, which preserves `cfg$data$fleets$fleet` order), and gives `"a_late"` `fishing_mortality = 0` in 2001 while omitting `"c_zero"` from `fishing_mortality` altogether.
- **Suggested fix**: Order `fleets` with `intersect(as.character(cfg$data$fleets$fleet), unique(r$fleet))` (or include all `type == "fishery"` fleets from `cfg$data$fleets` in `fishing_mortality`, or document that fleets without positive catch anywhere in the model are omitted just as in `get_catch()`).

#### A6. Stock plot bands & labels: silent invalid SEs, crash on unnamed `colours`, ribbon bridging interior `NA`s, MCMC `na.rm = TRUE`, and false biomass units on egg fecundity
- **Where**: `stock-plots.R:36-74`, `plots.R:653-678`
- **Status**: **Verified** (R 4.6.2)
- **Failing inputs & what happens**:
  1. **Silent invalid SEs**: Fit a non-interior/unconverged model (`bad <- s301_attach(cfg, shift = 0.2); bad <- opal_update(bad, outputs = out)`) where `opal_derived(bad, "outputs")$se` is all `NA_real_`. Calling `plot_biomass_spawning(bad)` or `plot_recruitment(bad)` (e.g. after `opal_read()`) omits the 95% band with no warning and no caption note (unlike `plot_recruitment_trend()`, which explains why intervals are absent).
  2. **Crash on unnamed `colours`**: `plot_biomass_spawning(fit_with_outputs, colours = "red")` runs `.opal_plot_band()` (`plots.R:668`) *before* `.opal_scale_colour_labels()` (`plots.R:676`), crashing at `values[[label]]` with `Error in values[[label]]: subscript out of bounds` instead of validating `colours`.
  3. **Interior `NA`s bridged by `geom_ribbon`**: `.opal_plot_band()` subsets `df[df$Model == label & !is.na(df$low), ]` (`stock-plots.R:71`). In a quarterly model where off-spawning quarters have `recruitment = 0` and `.opal_output_valid_se()` sets `se = NA`, filtering out `!is.na(df$low)` draws a straight ribbon across the `0`-recruitment quarters instead of breaking the ribbon.
  4. **Silent `na.rm = TRUE` on MCMC draws**: `.opal_plot_series()` (`stock-plots.R:37`) passes `na.rm = TRUE` to `quantile()`, silently dropping `NA`/`NaN` draws instead of propagating or flagging them as `opal_posterior()` (`opal-posterior.R:77,118`) does.
  5. **False mass unit when fecundity is eggs**: `s301_config(units = "t")` has `fecundity = c(0, 2, 5)` (`get_ssb(x)$units` is `NA`), yet `plot_biomass_spawning(s301_object(s301_config(units = "t")), relative = FALSE)` labels the y-axis `"Spawning output (t)"` (`plots.R:653-658`).
- **Suggested fix**: Validate `colours` via `.opal_label_colours(labels, colours)` inside `.opal_plot_band()`; pass `data = df[df$Model == label, , drop = FALSE]` with `na.rm = TRUE` on `geom_ribbon()`; remove `na.rm = TRUE` from MCMC `quantile()`; add a caption note when `x$derived[["outputs"]]` has `all(is.na(se))`; and check `.opal_spawning_is_biomass()` (or `get_ssb(x)$units`) before stamping biomass units on `plot_biomass_spawning()`.

---

### Nit

- **`stock-tables.R:61-62`** (**Verified**): Help for `get_catch()` says *"in the unit of the data."* When the data give catch in `"kg"`, `"lb"`, or `"n"`, `.opal_engine_catch()` converts it to the model's biomass (`mass_units` $\times$ `count_units`, e.g. `"t"`) or count (`count_units`, e.g. `"1000s"`) unit, which is what `value` and `units` hold. Clarify as *"in the model's weight or count unit (as the data give weight or numbers)"*.
- **`_pkgdown.yml:196-198`** & **`opal-setup.R:30`** (**Verified**): `_pkgdown.yml` still lists `plot_natural_mortality` under `"Model components"` with *"The natural-mortality plot takes a data list and an RTMB runtime"*, and `opal_setup()`'s help still says *"most tables and all plots but that of a profile do not yet"* work on `event_walk`.
- **`stock-tables.R:363-365`** (**Code simplification**): `first <- match(out$year, out$year); out$step <- out$step[first]; out$t <- out$t[first]` duplicates `.opal_collapse_flow(..., by = "year")`.
- **Weak tests**:
  - `test-stock-tables.R:228-229`: Tests `get_catch(x, by = "year", source = "mcmc", draws = 3, by_age = TRUE)` on `mcmc_config()`, which is annual (`dt = 1`), comparing against `unlist(pass$catch_at_age)`. It would still pass if `by = "year"` performed no aggregation across sub-annual steps or sub-annual age classes on MCMC draws.
  - `test-stock-plots.R:69-70`: Passes `list(fit, fit)` (identical object twice) and only asserts `expect_length(p$layers, 4L)`, which would pass even if `.opal_plot_band()` drew the first model's band twice.

---

## Change B: Recruitment Trend (`48c05187..9c628ef0`)

### Blocking

#### B1. `.opal_trend_test()` miscomputes `autocorrelation` in three separate ways (`p == 1`, zero neighbours, and fixed/shared steps)
- **Where**: `recruitment-trend.R:248-253`
- **Status**: **Verified** (R 4.6.2)
- **Failing inputs & what happens**:
  1. **Gated on `if (p < 1)` (line 252)**: Pass symmetric non-zero informed deviations with zero linear slope, e.g. `estimate = c(-0.5, 0.4, 0.8, 0.4, -0.5)` at `t = 2001:2005` (or alternating `c(1, -1, 1, -1, 1)`). `slope == 0` gives `p == 1`, skipping line 252 so `autocorrelation` is `NA_real_` (instead of `+0.024` or `-0.80`), and `.opal_trend_text()` prints **`autocorrelation NA`** in the plot subtitle! The zero-variance guard is `diff(range(k$estimate)) >= 1e-12`, not `p < 1`.
  2. **Returns `0` instead of `NA_real_` when no informed pair is adjacent (line 252)**: When `d$informed = c(TRUE, FALSE, TRUE, FALSE, TRUE)` with distinct values, `neighbour` is `integer(0)` and `sum(numeric(0)) / sum(z^2)` evaluates to **`0`**, reporting `autocorrelation 0.00` from zero pairs.
  3. **Defines neighbours by row index in `d` (`diff(match(k$label, d$label)) == 1L`, line 251) instead of consecutive unshared model steps**: Because fixed deviations (`is.na(e$position)`) were already removed from `d` (`line 204`) and shared deviations were placed at `mean(t)` and re-sorted (`lines 210-236`):
     - Fixing years `2004:2005` makes `2003` and `2006` adjacent rows in `d` (3 years apart!) and counts `(2003, 2006)` as a lag-1 neighbour.
     - Sharing `2002` and `2008` puts that shared point at `t = 2005.0`, right between `2004` and `2006`, counting `(2004, shared_2002_2008)` and `(shared_2002_2008, 2006)` as lag-1 neighbours.
- **Suggested fix**: In `.opal_trend_deviations()`, record an internal integer index (e.g. `order_idx <- match(step, sort(unique(inputs$settlement$step)))` when `sum(m$column %in% elements) == 1L`, else `NA_integer_`). In `.opal_trend_test()`, compute `neighbour <- which(diff(k$order_idx) == 1L)` (where `NA` differences drop fixed gaps and shared blocks automatically), and evaluate `correlation` iff `diff(range(k$estimate)) >= 1e-12 && length(neighbour) > 0L` (else `NA_real_`).

#### B2. Uninformed shared recruitment deviations are misclassified as `informed = TRUE`
- **Where**: `recruitment-trend.R:189-190` (interacting with `engine-objective.R:147` and `ENGINE-SPEC.md` R35/R36)
- **Status**: **Verified** (R 4.6.2)
- **Failing input & what happens**:
  Fit a 5-year model (`sigma_r = 0.6`, `lambda_recruitment = 1`) where index data exist only in years 1–2 and terminal years 4–5 (which **zero** data reach) share one parameter via `map$rdev_est = factor(c(1, 2, 3, 4, 4))`. Because `.opal_deviation_term()` evaluates $\mathcal{N}(0, \sigma_R^2)$ on each element of `rdev_est` (both currently and permanently under `"legacy"` R36), an estimate shared across $m = 2$ steps has prior Hessian $2 / \sigma_R^2$, giving exact prior `se = 0.6 / sqrt(2) = 0.4243`. Line 189 compares this against `0.8 * 0.6 = 0.48`, marking the completely uninformed terminal pair **`informed = TRUE`** (while years 2–3 have `se = 0.60`, `informed = FALSE`), pulling the terminal `0` into the trend line and t-test!
  Additionally, line 190 (`is.na(d$se) | d$se <= 0.8 * prior_sd`) treats a *single* non-finite Hessian diagonal (`se[j] = NA` while other `se`s are valid) as `informed = TRUE`, whereas `plot_recruitment_trend()` line 146 checks `all(is.na(p$deviations$se))` and does not warn in the caption.
- **Suggested fix**: Scale `prior_sd` per row of `d` by the number of objective density terms $m$ that include that estimate (`prior_sd <- sigma_r / sqrt(m * lambda_recruitment)`, where $m$ is `sum(e$position == p)` when the penalty acts per element and `1L` once #361's default R35 acts on unique `z`), and change `is.na(d$se)` on line 190 to `all(is.na(d$se))` (`!is.na(d$se) & d$se <= 0.8 * prior_sd` when valid SEs exist).

#### B3. `.opal_trend_no_deviations()` ignores `inputs$deviation_map$r0` (fixed non-zero deviations), and `.opal_trend_unfished()` produces `NaN` when `spawning_biomass` underflows to `0`
- **Where**: `recruitment-trend.R:260-306`
- **Status**: **Verified** (R 4.6.2)
- **Failing inputs & what happens**:
  1. **Fixed non-zero deviations in `r0` (`lines 281-305`)**: Per `ENGINE-SPEC.md` R33 and `engine-walk.R:165` (`rdev = r0 + M z`), deviations fixed at a non-zero value live in `inputs$deviation_map$r0` (`.opal_trend_deviations()` already reads `inputs$deviation_map`). `.opal_trend_no_deviations()` zeros `parameters$rdev_est` and `parameters$init_rdev_a` (`z`), but **never zeros `inputs$deviation_map$r0`**. With `r0[2] = 1.5`, `get_recruitment_trend(x)$unfished$no_deviations` spikes to `1.76` instead of staying at $\le 1$, violating both the comment on line 279 (*"with all deviations 0, also those that are fixed at another value"*) and Intended #3.
  2. **`0 / 0 = NaN` in `B0` (`lines 262-264`)**: `ratio()` reconstructs `B0` at every step via `of("spawning_biomass") / of("static_depletion")`. When `spawning_biomass` underflows to `0` at any step (reproduced with `initial_deviation = -1000` where age 1 has `spawning_potential = 0`), `0 / 0` yields `NaN` even though `B0 = 660 > 0` and true `dynamic_unfished_spawning_biomass / B0 == 0`.
- **Suggested fix**: Zero `inputs$deviation_map$r0[] <- 0` (and `context$inputs$deviation_map$r0[] <- 0` for MCMC) inside `.opal_trend_no_deviations()`. In `.opal_trend_unfished()`, divide `dynamic_unfished_spawning_biomass` directly by `.opal_output_unfished(list(by_partition = FALSE), pass)` (which is `pass$B0`, always $> 0$) rather than reconstructing `B0` via `spawning_biomass / static_depletion`.

---

### Should-fix

#### B4. `plot_recruitment_trend()` mishandles `opal_grid` with failed scenarios, model lists mixing models with and without deviations, and captions when `n_informed < 3`
- **Where**: `recruitment-trend.R:100-172`
- **Status**: **Verified** (R 4.6.2)
- **Failing inputs & what happens**:
  1. **`opal_grid` with a failed scenario (`lines 100-104`)**: `opal_grid()` (`opal-sensitivity.R:547,597`) sets `grid$models[[i]] = NULL` when scenario `i` fails. `plot_recruitment_trend(grid)` overwrites `x <- x$models`, `.opal_plot_is_model_list(models)` returns `FALSE`, and `.opal_check_new_object(x)` throws the misleading error `plot_recruitment_trend(): x must be an object of the new engine...`.
  2. **Model list where one model has 0 estimated deviations (`lines 111-114, 146`)**: Help line 41 advises *"fit the model without deviations to see what they explain"*, yet `plot_recruitment_trend(list(with_devs = fit1, no_devs = fit2))` silently drops `no_devs`'s facet AND evaluates `no_se[2] = all(is.na(numeric(0))) = TRUE`, stamping the false caption *"Without intervals: no valid standard errors, so all deviations are in the line"* onto `with_devs`!
  3. **False line caption when `n_informed < 3` (`lines 136, 151`)**: When `lines` is `NULL` (`n_informed < 3`), no trend line is drawn, yet the caption still says `"Line: linear trend, in red where p is below 0.1"`.
  4. **Fixed x-scale across multi-model facets (`line 167`)**: Comparing models with different year spans (e.g. `1949:2023` vs `2001:2010`) squishes the shorter model into a narrow horizontal strip.
- **Suggested fix**: Drop `NULL` failed scenarios from `opal_grid$models` (matching `opal_grid()` conventions, or error clearly naming the failed scenario); compute `no_se` only over models with `nrow(p$deviations) > 0` (`nrow(p$deviations) > 0 && all(is.na(p$deviations$se))`) and keep an empty facet (`geom_blank`) for 0-deviation models in a list; omit the `"Line: ..."` sentence when `is.null(lines)`; and consider `scales = "free_x"` if model time ranges differ.

---

### Nit

- **`recruitment-trend.R:31-36`** (**Plausible misreading on seasonal models**): Help says *"where recruitment is correlated from year to year... In 30 correlated values without a trend it gives p below 0.1 in 10, 17, 28 and 40% of cases"*. For a quarterly model, `deviations` has 4 points per year (e.g. $n = 120$ for 30 years) and `autocorrelation` is lag-1 *step* (quarter-to-quarter, including seasonal pattern) autocorrelation, not year-to-year. Worth saying *"from step to step (year to year in an annual model)"*.
- **`recruitment-trend.R:162-164`** (**Nit**): When `source = "mcmc"`, the upper panel plots posterior **means** while the lower panel plots posterior **medians**; saying `"Blue: median with the deviations"` for `"mcmc"` avoids conflating the two summaries.
- **`recruitment-trend.R:300-304`** (**Code simplification**): When `ncol(values) == 0L` (all free MCMC parameters are recruitment/initial deviations), every draw has the exact same zeroed parameter vector, yet `vapply(seq_len(nrow(values)), ...)` runs `.opal_engine()` `nrow(values)` times instead of once.
- **Weak test** (`test-recruitment-trend.R:59-61`): `plot_recruitment_trend(list(one = x, two = x))` uses the same object twice and checks `nrow(ggplot_build(two)$layout$layout) == 2L` — which is also `2L` for a single-model two-panel plot! Passing 3 distinct models (or checking `names(layout)` / strip labels) would actually distinguish multi-model faceting from single-model panel stacking.

---

## Design Questions (Non-blocking)

1. **Raw vs. detrended autocorrelation in `get_recruitment_trend()$trend` (`recruitment-trend.R:250-252`)**:
   `autocorrelation` is computed on `z <- k$estimate - mean(k$estimate)` rather than on the detrended OLS `residual`. A pure deterministic trend with *independent* deviations therefore induces large positive `autocorrelation` by itself (verified on a growing-catchability model: `slope = +0.58`, `p < 0.001`, `autocorrelation = 0.56`). Because the help instructs users to *"Judge p beside the autocorrelation, which is given for this reason"*, an assessment scientist could discount a genuine trend `p`-value thinking the series merely has high AR(1) noise. Would reporting lag-1 autocorrelation of `residual` (or both) better match how the AR(1) false-alarm table is meant to be read?
2. **Readability of `plot_recruitment_trend()` on real assessments (verified visually on Opakapaka)**:
   - *Upper panel*: When `p >= 0.1` and `slope` is near 0, the solid trend line (`#4D4D4D`) uses the exact same grey as the point-ranges and sits almost on top of the dashed `y = 0` reference line, making it hard to spot at a glance.
   - *Lower panel*: `geom_blank(y = 0)` anchors the y-axis at `0`. When unfished biomass stays within `0.78–1.08` of $B_0$ (as in Opakapaka), the shaded gap between `value` and `no_deviations` is compressed into the top quarter of the panel.
3. **Depletion denominator in `plot_biomass_spawning(relative = TRUE)` and ridge scale in `plot_hrate()`**:
   - `plot_biomass_spawning(x, relative = TRUE)` (`stock-plots.R:77-78`, `plots.R:649`) plots `static_depletion` ($SB / B_0$) with y-label `"Relative spawning output"` (without naming $B_0$, without a reference line at `1`, and without an option for `dynamic_depletion`). Naming `"Spawning output / B0"` on the axis would prevent confusion with dynamic depletion ($SB / SB_{F=0}$).
   - `plot_hrate()` scales ridge height automatically per panel (`0.9 * age_step / max(value)`) with no numeric legend or subtitle indicating peak harvest rate, so a stock harvested at `H = 0.01` looks identical to one capped at `H = 0.90`.

---

## Checked and Found Clean

- **Test suites on R 4.6.2**: `devtools::test(filter = "stock-tables|stock-plots|recruitment-trend|gate")` passed (`622 PASS, 0 FAIL, 0 WARN, 0 SKIP`), and `devtools::test(filter = "model-signature")` passed (`40 PASS, 0 FAIL`), confirming **zero change to any model objective, gradient, or fit result** (Intended #5).
- **0.2.0 API & engine equivalence**: `get_recruitment()` and `get_selectivity()` of 0.2.0 are cleanly internalized as `.opal_v6_recruitment()` and `.opal_v6_selectivity()` (Intended #1). On Opakapaka, `get_ssb()`, `get_numbers()`, `get_catch()`, `get_f()`, `get_recruitment()`, and `get_selectivity()` on `event_walk` agree to machine precision with the 0.2.0 report, and all 6 stock plots match between legacy and `event_walk` inputs.
- **Annual aggregation rules, seasons, calendar offsets, and `min_age = 0`** (Intended #2):
  - Verified on quarterly (`dt = 0.25`) models, `year_start_month = 10` (October model year: `t = 2000.75`), and `min_age = 0` (`R44` `.opal_year_of_age()` grouping quarters 0, 0.25, 0.5, 0.75 into age `0` when `min_age = 0`, and quarters 1, 1.25, 1.5, 1.75 into age `1` when `min_age = 1`).
  - `by = "year"` takes start-of-year state (`step_in_year == 1`, including terminal `last_year + 1` iff the last step finishes its model year) for `get_ssb()` and `get_numbers()`, sums `get_catch()` and `get_recruitment()`, omits incomplete post-model recruitment years (`whole`), and averages annualised `fishing_mortality` across steps and sub-annual age classes while omitting `harvest_rate`.
- **Multi-pulse & capped fishing mortality and both depletion denominators**:
  - Hand-verified two fleets fishing simultaneously in one removal pulse and sequentially across two pulses in one step, including catches capped by `max_harvest_rate`: `harvest_rate` reflects the post-cap fraction taken, `-log1p(-total)` is partitioned in exact proportion to fleet `H`s, summed over pulses within the step, and divided by `dt`.
  - Both `static_depletion` ($SB / B_0$) and `dynamic_depletion` ($SB / SB_{F=0}$, `1` at `t_1` and `NA` where $SB_{F=0} = 0$) are exact in `get_ssb()`.
- **MCMC draws, random effects, and 95% bands**:
  - `source = "mcmc"` preserves requested `draws` order (e.g. `draws = c(3, 1)`), handles fixed/shared parameters and random effects via `.opal_posterior_context()`, uses `.opal_taped_walk()` when history is not needed and `.opal_engine(..., keep_history = TRUE)` for `get_catch(by_age = TRUE)`.
  - Fit bands use exact lognormal delta-method intervals $\hat{y} \exp(\pm z_{0.975}\,\text{SE}/\hat{y})$ from `opal_derived(x, "outputs")`; MCMC bands use exact 2.5%, 50%, and 97.5% quantiles.
- **Trend OLS math & help simulation claims** (Intended #3 & #4):
  - Verified `slope` (per 10 years), `se` (per 10 years), and two-sided t-test `p` with `df = n_informed - 2` against `stats::lm(estimate ~ I(t / 10))`.
  - Independently reproduced the AR(1) false-alarm rates in `plot_recruitment_trend.Rd` by Monte Carlo ($20{,}000$ series of $n = 30$ at $\rho \in \{0, 0.2, 0.4, 0.6\}$ for $p < 0.1$): obtained `10.0%, 17.4%, 27.4%, 40.3%`, matching the documented `10, 17, 28 and 40%`.
