# Code Review: `8044a5ff..fd8fcae3` (`#311` first part, `#389`)

Reviewed commit `fd8fcae3` against `8044a5ff` in `opal-review-311` using R 4.6.2 (ucrt). Ran the requested test filter (`1353 passed, 0 failed`), the full plot test suite (`602 passed, 0 failed`), numerical probes across bundled and synthetic models, and visual inspection of 18 rendered PNGs across `plot_composition()`, `plot_mean_size()`, and `plot_cpue()`.

---

## Blocking

### B1. `plot_composition()` and `plot_mean_size()` on the `0.2.0` engine include removed (`use = FALSE`) fleets whenever `lambda == 0`
- **Location:** `opal-posterior.R:344`
- **Status:** `verified`
- **Failing input & what happens:**
  ```r
  cfg <- engine_config(preset = "legacy")
  k <- cfg$likelihood$component == "length_composition" & cfg$likelihood$target == "b"
  cfg$likelihood$use[k] <- FALSE
  cfg$likelihood$lambda[k] <- 0
  x_new <- opal_obj(opal_setup(cfg, engine = "event_walk"))
  x_old <- opal_obj(opal_setup(cfg, engine = "0.2.0"))
  ```
  In `.opal_composition_rows()`, `z$include` is `!lambda_zero && data$removal_switch_f[f] == 0 && n > 0`. Line 344 filters with `z$include || (z$lambda == 0 && z$n > 0)`, omitting the `removal_switch_f == 0` check in the `lambda == 0` branch (contradicting the comment on line 343: *"not those of a fishery that is removed or without fish"* and `R/data-fit.R:19-20`). On `x_new`, fleet `"b"` is absent everywhere; on `x_old`, `plot_mean_size(x_old)` draws an extra panel of open points and expected line for removed fleet `"b"`, and `plot_composition(x_old)` falsely adds `"Left out, not fitted (weight 0): b (5)"` to its caption.
- **Suggested fix:** Check `removal_switch_f` in the `lambda == 0` branch:
  ```r
  removed <- .opal_data_of(x)$removal_switch_f
  rows <- Filter(function(z) z$include || (removed[z$fishery] == 0 && z$lambda == 0 && z$n > 0), rows)
  ```

### B2. `.opal_plot_samples_old()` misses `flat = TRUE` when `lambda == 0`, so `plot_mean_size()` draws uniform fallback proportions as model predictions with 95% bars
- **Location:** `opal-posterior.R:346` (with `composition-no-catch.R:13`)
- **Status:** `verified`
- **Failing input & what happens:**
  ```r
  d <- engine_data()
  d$catch <- d$catch[!(d$catch$fleet == "a" & d$catch$year == 2003), ]
  cfg <- weights(engine_config(data = opal_data(d), preset = "legacy"),
                 "length_composition", "a", lambda = 0)
  f_new <- opal_obj(opal_setup(cfg, engine = "event_walk"))
  f_old <- opal_obj(opal_setup(cfg, engine = "0.2.0"))
  ```
  On `f_new`, `.opal_flat_samples()` checks `is.na(a$open)` independent of `lambda`, so 2003 has `flat = TRUE`, `line = NA`, `low = NA` (drawn as a cross with no bar and skipped by the expected line). On `f_old`, `.opal_compositions_without_catch()` calls `.opal_fishery_fitted()`, which filters `!(lambda %in% 0)`. Consequently `none` has 0 rows, `flat` is `FALSE` for 2003, and `plot_mean_size(f_old, fishery = "a")` draws the 2003 zero-catch uniform `1/B` fallback as a connected expected mean (`line = 55`) with a 95% interval (`low = 48.27`).
- **Suggested fix:** Allow `.opal_compositions_without_catch()` / `.opal_composition_samples()` to include `lambda == 0` fisheries (while still excluding `removal_switch_f != 0`) via an argument such as `include_unweighted = TRUE`, and call that from `.opal_plot_samples_old()`.

### B3. Multi-model `plot_cpue(..., relative = FALSE)` computes shared per-index y-limits from undrawn `sigma` bars of secondary models
- **Location:** `plots.R:512-517`
- **Status:** `verified`
- **Failing input & what happens:**
  Take the two-index quarterly model from `test-plots-data-fit.R:248-268` (`"small"` = `1..4` with `sd_log = 0.1`, `"large"` = `1000`) as `m1`, and `m2` identical except `weights(cfg, "index", "small", lambda = 0.01)` (so `m2` has `sigma = 0.1 / sqrt(0.01) = 1.0`). In `plot_cpue(list(m1, m2), labels = c("base", "low_wt"), relative = FALSE)`, only `obs = df[df$is_obs, ]` (`m1`'s bars, max `4.87`) is drawn, yet `.opal_plot_index_limits(df)` evaluates `exp(log(df$value) + stats::qnorm(0.975) * df$sigma)` over *all* rows of `df`. All four `"small"` season panels expand from y-top `4.87` to `28.40`, compressing the plotted observations, bars, and both models' predicted lines into the bottom 17% of the panels.
- **Suggested fix:** Restrict the interval upper bound in `.opal_plot_index_limits()` to rows whose observation bars are actually drawn (`df$is_obs`):
  ```r
  bar <- ifelse(df$is_obs, exp(log(df$value) + stats::qnorm(0.975) * df$sigma), NA_real_)
  top <- pmax(bar, df$pred, na.rm = TRUE)
  ```

---

## Should-fix

### S1. `.opal_plot_composition_scale()` groups `by = "sample"` by `(fishery, step)` instead of `(fishery, year)`, failing `scale = "auto"` on sub-annual models
- **Location:** `opal-posterior.R:427`
- **Status:** `verified`
- **Failing input & what happens:**
  Quarterly model (`dt = 0.25`) where fleet `"a"` in 2001 has five 20-cm bins (`seq(20, 120, by = 20)`) in Season 1 (`step = 1`) and three 30-cm bins (`seq(20, 110, by = 30)`) in Season 2 (`step = 2`). Both `?plot_composition` (`"when bin widths differ or a fishery-year has different bin schemes"`) and the comment on line 422 (`"the samples of a fleet and year differ in their bins"`) group by fleet and year (as `0.2.0` did with `paste(z$fishery, z$year)`). Line 427 uses `paste(first$fishery, first$step)`, putting Q1 and Q2 in separate groups (`mixed = FALSE`), so `plot_composition(x, by = "sample", scale = "auto")` plots 20-cm and 30-cm proportions on one shared `"Proportion"` y-axis (`scales = "fixed"`).
- **Suggested fix:** Change `paste(first$fishery, first$step)` to `paste(first$fishery, first$year)`.

### S2. `.opal_plot_sum_samples()` merges distinct 1-bin schemes that share a midpoint
- **Location:** `opal-posterior.R:395-396`
- **Status:** `verified`
- **Failing input & what happens:**
  ```r
  s1 <- data.frame(fleet = "a", type = "length", year = 2001, bin_lower = 20, bin_upper = 40, count = 50)
  s2 <- data.frame(fleet = "a", type = "length", year = 2002, bin_lower = 0, bin_upper = 60, count = 50)
  x <- s301_object(fit_config(rbind(s1, s2), distribution = "multinomial", tails = "truncate"))
  plot_composition(x, by = "fleet")$data
  ```
  `x$engine_inputs$schemes` has 2 distinct schemes (`[20, 40]` vs `[0, 60]`), because fish outside `[20, 40]` are truncated in 2001 and kept in 2002. In `.opal_plot_sum_samples()`, `c(z$middle, z$bin_upper[-nrow(z)])` determines contiguous unwidened edges only when `nrow(z) >= 2`; for `nrow(z) == 1`, `z$bin_upper[-1]` is `numeric(0)` and both samples get key `"30"`, merging them into a single `"2 samples"` panel spanning `[0, 60]`.
- **Suggested fix:** Key by unwidened bin edges (e.g., reconstruct unwidened edges for `nrow(z) >= 2`, or carry unwidened bin width alongside `middle` from `.opal_bin_middles()` / `.opal_composition_rows()` so `paste(z$middle, z$unwidened_width, collapse = ",")` distinguishes every scheme including 1-bin schemes).

### S3. Multi-model `plot_cpue()` silently drops observations when an annual (`dt = 1`) index has two observations in one year, and `plot_mean_size()` ignores sub-step `t`
- **Location:** `plots.R:270`, `plots.R:566`, and `mean-size.R:72`
- **Status:** `verified`
- **Failing input & what happens:**
  `opal_data()`, `opal_config()`, and `opal_setup()` accept an index with two observations in different months of an annual step (`dt = 1`, e.g., `month = 3` and `month = 9` in 2001–2004, `nrow(get_index_fit(x2)) == 8`). If `x1` has 7 of those rows (omitting `2004, month = 9, value = 0.4`) and `x2` has all 8, `plot_cpue(list(x1, x2), relative = FALSE)` sets `frame$month <- as.integer(round(meta$calendar$t_start[frame$ts] * 12))` (the step start for both March and September) and deduplicates `is_obs` via `f$cell <- paste(f$series, f$month)`. As a result, `x2`'s September 2004 observation is marked `is_obs = FALSE` (`sum(p$data$is_obs) == 7`) and silently dropped from the plotted points. In addition, once Stage 6 activates `fraction > 0`, `t_start[frame$ts]` in `.opal_plot_cpue_slots()` and `.opal_step_time(named, df$step)$time` in `plot_mean_size()` will ignore the within-step time `fit$t`.
- **Suggested fix:** In `.opal_plot_cpue_slots()`, compute `month` from `frame$time` (or include the within-step observation index/month from `cfg$data$indices[fit$row, ]` in `cell`), and in `.opal_plot_samples_new()` pass `t = fit$t` through so `plot_mean_size()` uses `fit$t` on the new engine just as `plot_cpue()` does.

### S4. `plot_cpue()` draws the `1.3` mm thick `given` bar on top of unfilled `shape = 1` points, obscuring `lambda == 0` open points when `index_extra_sd > 0`
- **Location:** `plots.R:470-481`
- **Status:** `verified` (inspected on rendered PNG)
- **Failing input & what happens:**
  ```r
  assessment <- opal_read(system.file("extdata", "opaka_quickstart_fit.rds", package = "opal"))
  plot_cpue(opal_update(assessment, lambdas = list(cpue = c(0, 1))))
  ```
  `geom_point(..., shape = .data$lambda != 0)` uses `shape = 1` (transparent interior, default `size = 1.5` mm) and is added *before* both solid `geom_linerange` layers, including `extra` (`linewidth = 1.3` mm). In panel `1 / 1 / 1` (`tau = 0.1`), the opaque `1.3` mm vertical bar is painted directly over each `1.5` mm unfilled ring, nearly filling it in so weight-0 observations look almost indistinguishable from fitted points (and even without `extra`, the solid bar bisects every open circle into a `Φ` glyph; the legend key at the bottom also remains a solid filled circle when all points have `lambda = 0`).
- **Suggested fix:** Draw `geom_point()` *after* both `geom_linerange()` layers using `shape = 21` with `fill` mapped to `lambda != 0` (`"white"` for `FALSE`, `.opal_colours[["truth"]]` for `TRUE`), and do the same for `"left out"` points in `.opal_draw_mean_size()`.

### S5. Two-sex models with combined-sex (`sex = NA`) samples label facet strips with literal `"NA"`
- **Location:** `mean-size.R:158-161` and `opal-posterior.R:436-440`
- **Status:** `verified` (inspected on rendered PNGs)
- **Failing input & what happens:**
  Take the two-sex fixture from `test-data-fit.R:277-292`, where fleet `"a"` has `"female"` and `"male"` samples and fleet `"b"` has unsexed combined samples (`sex = NA`, `partition = "all"`). Because `!all(is.na(df$sex))` is `TRUE`, `sex` is included in the facet variables while `df$sex` retains `NA_character_` for fleet `"b"`. Both `plot_composition()` (`b / NA / 5 samples`) and `plot_mean_size()` (`b / NA`) display literal `"NA"` in the panel strip, which reads as missing/corrupt metadata rather than sexes combined.
- **Suggested fix:** When `!is.null(df$sex) && !all(is.na(df$sex))`, replace `NA` in the strip variable with `"all"` or `"combined"` (matching `partition = "all"`).

### S6. `?get_composition_fit` example computes wrong sample means when tails are pooled, steps are seasonal, or a fleet has length and weight compositions
- **Location:** `data-fit.R:78-83` and `data_fit.Rd:81-86`
- **Status:** `verified`
- **Failing input & what happens:**
  The `@examples` block under `# The mean length of each sample, observed and expected` runs:
  ```r
  fit <- get_composition_fit(x)
  mid <- (fit$bin_lower + fit$bin_upper) / 2
  means <- aggregate(cbind(observed = observed * mid, expected = expected * mid) ~ fleet + year,
                     fit, sum)
  ```
  1. When tails are pooled (`weights(setup_legacy_config("opakapaka"), "length_composition", min_size = 30, max_size = 65)`), `fit$bin_lower` and `fit$bin_upper` are widened to the sample's outer bin edges, so `mid` differs from the likelihood's bin midpoints and `means$expected` differs from `get_mean_size_fit(x)$expected` by up to `7.26 cm`.
  2. On a quarterly model (`dt = 0.25`), `aggregate(... ~ fleet + year, fit, sum)` sums all 4 seasonal samples in each year, returning `~284.9 cm` for fish whose mean length is `~71.0 cm` (and also sums `"length"` + `"weight"` if a fleet has both).
- **Suggested fix:** Point users to `get_mean_size_fit(x)` (`head(get_mean_size_fit(x))`, and add `[get_mean_size_fit()]` / `[plot_mean_size()]` to `@seealso` on line 66), or if keeping a manual aggregation, group by `sample + type + fleet + year` and note that `get_mean_size_fit()` uses unwidened end-bin midpoints.

### S7. `cpue$se` partially matches `cpue$season` in legacy `plot_cpue(data, object)` calls when `cpue_data` has no `se` column
- **Location:** `plots.R:557`
- **Status:** `verified`
- **Failing input & what happens:**
  ```r
  d <- list(first_yr = 2001L, n_year = 4L, n_season = 2L,
            cpue_data = data.frame(ts = 1:4, fishery = 1L, value = c(1.0, 1.2, 0.9, 1.1)))
  obj <- list(report = function() list(cpue_pred = rep(1, 4), cpue_sigma = rep(0.1, 4)))
  plot_cpue(d, obj)$data$given
  ```
  Lines 545–547 switched to `!("..." %in% names(cpue))` to avoid `$` partial matching and populate `cpue$season` (`1, 1, 2, 2`). Line 557 then evaluates `cpue$se`, which partially matches `cpue$season` (`given` becomes `1, 1, 2, 2` instead of `0.1`; and if `cpue_data$season` is character, e.g. `"S1"`, `.opal_index_sd(cpue$se, ...)` errors with `non-numeric argument to binary operator`).
- **Suggested fix:** `cpue$given <- if ("se" %in% names(cpue)) .opal_index_sd(cpue[["se"]], cpue$lambda) else cpue$sigma`.

---

## Nit

### N1. `plot_cpue()` emits `geom_line(): Each group consists of only one observation` when rendering a 1-observation panel
- **Location:** `plots.R:482` and `plots.R:501`
- **Status:** `verified`
- **Failing input & what happens:**
  `ggplot2::ggplotGrob(plot_cpue(s301_object(s301_config(value = 1.0, sd = 0.2, index_years = 4))))` emits `` `geom_line()`: Each group consists of only one observation. `` Unlike `plot_mean_size()` (`mean-size.R:171`), which filters `geom_line()` to `size > 1L` and tests `ggplotGrob()`, `plot_cpue()` passes all rows of `df` to `geom_line()` and only tests `ggplot_build()` (`test-plots-data-fit.R:245`).
- **Suggested fix:** Filter `geom_line(data = df[size > 1L, , drop = FALSE], ...)` using the same group size vector used to construct `lone`.

### N2. `.opal_bin_middles()` scans and splits `cfg$data$compositions` only to discard it
- **Location:** `mean-size.R:101-105` and `data-fit.R:226-246`
- **Status:** `verified`
- **Failing input & what happens:**
  On `opal_baseline` (`292,760` composition rows), `.opal_bin_middles(x)` calls `.opal_sample_edges(..., widen = FALSE)`, which builds `key(d)` over every row of `cfg$data$compositions` and `split()`s them, then skips `if (widen && ...)` and returns `inputs$schemes[[s]]$edges` unchanged.
- **Suggested fix:** Remove `widen` from `.opal_sample_edges()` and compute `.opal_bin_middles(x)` directly from `inputs$schemes`:
  ```r
  .opal_bin_middles <- function(x) {
    inputs <- x[["engine_inputs"]]
    middles <- lapply(inputs$schemes, function(s) (s$edges[-length(s$edges)] + s$edges[-1L]) / 2)
    as.numeric(unlist(middles[inputs$composition_records$scheme]))
  }
  ```

### N3. Help-text inaccuracies on `flat` quantiles/bars and pooled non-native bin extents
- **Location:** `mean-size.R:31-33` (`plot_mean_size.Rd:65-67`) and `opal-posterior.R:240-241` (`plot_composition.Rd:44-45`)
- **Status:** `verified`
- **Failing input & what happens:**
  1. `R/mean-size.R:32-33` states of a `flat` sample: *"It is drawn as a cross without a bar, and its `expected`, `sd` and `residual` are `NA`."* With `show = "quantiles"`, a `flat` sample *is* drawn with a bar (`observed_q10` to `observed_q90`), and in `get_mean_size_fit()` its `expected_q10`, `expected_q50`, and `expected_q90` are also `NA`.
  2. `R/opal-posterior.R:240-241` states: *"End bins that pool native tails (`minbin`/`maxbin`, `min_size`/`max_size`) extend to the ends of the native grid"*. On the new engine (`min_size`/`max_size`), pooling applies to non-native sample schemes as well and extends to the ends of *the sample's own bins*, not the native population grid (as `R/data-fit.R:59-60` correctly documents).
- **Suggested fix:** Clarify in `R/mean-size.R` that `expected_q10`–`expected_q90` are also `NA` and the cross has no bar in `show = "mean"`, and update `R/opal-posterior.R` to say `min_size`/`max_size` extend to the ends of the sample's bins.

### N4. Three assertions in the new tests would still pass if the code under test were broken or removed
- **Location:** `test-data-fit.R:260`, `test-data-fit.R:326`, and `test-plots-data-fit.R:269-277`
- **Status:** `verified`
- **Failing input & what happens:**
  1. `test-data-fit.R:260` checks `expect_equal(i$t, cfg$calendar$t_start[i$step] + e$events$fraction[event])` (missing `* cfg$calendar$dt[i$step]`, and `e$events$fraction` is `0` on `engine_albacore`, so dropping `+ timing$fraction * dt` in `.opal_observed_when()` still passes this check).
  2. `test-data-fit.R:326` loops `for (f in list(get_index_fit, get_composition_fit))` to test `opal_new_engine_only`, omitting `get_mean_size_fit`.
  3. `test-plots-data-fit.R:269-277` tests `opal_plot_runtime` on `plot_cpue(r)` and `plot_composition(r)` but omits `plot_mean_size(r)`: deleting `.opal_refuse_new_objective(x, NULL)` at `R/mean-size.R:64` still passes the entire test suite (throwing `validate_opal_obj`'s error instead of `opal_plot_runtime`).
- **Suggested fix:** Multiply by `cfg$calendar$dt[i$step]` (or note `fraction == 0`) at `test-data-fit.R:260`, add `get_mean_size_fit` to `test-data-fit.R:326`, and add `expect_error(plot_mean_size(r), class = "opal_plot_runtime")` to `test-plots-data-fit.R:275`.

---

## Design Questions (never blocking)

1. **Proportion `sd > 1` in `get_composition_fit()` when $n \lambda < 1$:**
   On `opal_baseline` (where `var_adjust` scales sample sizes down to `min(n) = 3.8e-4`), `get_composition_fit()` produces `sd` up to `8.64` for a proportion bounded in $[0, 1]$, following R63's exact formula $\sqrt{p(1 - p) / (n\lambda)}$. In R56 (`dev/ENGINE-SPEC.md`), OSA residuals treat multinomial and Dirichlet-multinomial samples with $n < 1$ as weights rather than fish counts because no distribution on the simplex has variance $> p(1 - p)$. Should `get_composition_fit()` keep the quasi-likelihood scale $\sqrt{p(1-p)/(n\lambda)}$ when $n\lambda < 1$ (with a sentence in `@details`), or return `NA` where no sampling distribution exists?
2. **`plot_composition(x, by = "sample")` with `flat == TRUE` samples:**
   When `by = "fleet"`, zero-catch `flat` samples under the legacy preset are excluded and named in the caption; when `by = "sample"`, they are drawn with a flat horizontal `1 / n_bins` `"fitted line"` and no caption note (`test-plots-data-fit.R:101` asserts `expect_no_match(..., "no catch")`). Could an assessment scientist inspecting single samples read that flat line as a genuine selectivity/numbers prediction rather than 0.2.0's zero-catch uniform rule, and would a short caption note (like `plot_mean_size()`'s) prevent misreading?
3. **Per-record `lambda` in `.opal_plot_sum_samples()` (`R/opal-posterior.R:397`):**
   `df$weight <- 1 / .opal_sampling_factor(df$n, df$theta, df$distribution)` intentionally omits `df$lambda` (which avoids `NA` for Dirichlet-multinomial when `lambda != 1`, and cancels out while `lambda` is constant per fleet and type). R63 states *"Every property of a sample (`distribution`, `n`, `theta`, `lambda`) is that of its own record, never of its type"*: if a future configuration gives records of one fleet different non-zero `lambda`s, their relative weight in the objective is proportional to `lambda` times `1 / k_unweighted`. Worth multiplying by `df$lambda` there so per-record weights hold automatically?

---

## Checked and Found Clean

- **Objective & engine invariance:** Expected compositions and indices come directly from `.opal_composition_expected()` and `.opal_index_expected()` on `.opal_object_pass(x)`. Reconstructing the negative log-likelihood from `get_composition_fit()` and `get_index_fit()` matches `opal_report(x)$objective_terms` to `< 3e-14` across multinomial, Dirichlet-multinomial, and Dirichlet likelihoods, fixed-effect and Laplace random-effect (`rdev_est`) fits, Effort creep, hyperstability, centred and uncentred (`V0`-referenced) catchability, and block-split catchability versions.
- **No unintended changes to `0.2.0` engine results:** Adding `n` and `bin_middle` to `.opal_composition_rows()` (`R/opal-residuals.R:155-156`) does not alter `opal_osa()` or any `0.2.0` model evaluation, gradient, or report. Cross-engine equality holds to `< 1.5e-13` on `opakapaka`, `io_yft` (1,114 quarterly samples, 4 seasonal indices), `opal_baseline` (length and weight compositions, 292,760 bin rows), and multi-block/creep/hyperstability test models.
- **Variance & Francis (2011) TA1.8 formulas:** Verified analytically and against Monte Carlo draws for multinomial $k = 1/(n\lambda)$, saturating Dirichlet-multinomial $k = (n + \theta)/[n(1 + \theta)]$, and Dirichlet $k = 1/(n\theta + 1)$, including `n_cap`, `var_adjust`, `lambda = 0` treated as `1`, `NA` for Dirichlet/DM with `lambda` $\notin \{0, 1\}$, and estimated `theta` evaluated at `x$fit$parameters`.
- **Tails, units, `add_to_comp`, `min_age = 0`, and partitions:** Verified `tails = "accumulate"` (widened `bin_lower`/`bin_upper` in `get_composition_fit()`, unwidened bin midpoints in `get_mean_size_fit()` and `.opal_binned_quantiles()`), `tails = "truncate"` (default vs legacy `truncate_predicted`), unit conversion (`mm` $\to$ `cm`, `lb` $\to$ `kg`), `add_to_comp` placement under both presets (R32, R54), `min_age = 0` vs `min_age = dt` (0 difference), and R61 partition columns (`partition`, `sex`, `area`, `morph`).
- **Gate, profile points, and Roxygen/pkgdown sync:** Stored profile points (`opal_point`) and raw new-engine RTMB runtimes are properly refused; `NAMESPACE`, `_pkgdown.yml`, `man/*.Rd`, `dev/CONFIG-SPEC.md`, and `dev/ENGINE-SPEC.md` R63 are consistent; repository working tree at `fd8fcae3` was left completely unmodified.
