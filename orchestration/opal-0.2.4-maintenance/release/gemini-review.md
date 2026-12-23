Gemini review of release-0.2.4 at 8012cb8d, pasted by the user 2026-12-23 (local paths removed).

# Independent Code Review: `opal` 0.2.4 (`898a3853...8012cb8d`)

Reviewed commit `8012cb8dd94bc9a6c2af9cd558807e67e435861a` (`fork/release-0.2.4`) against released `0.2.3` (`898a3853`, `origin/main`) across all 99 changed files, installing both versions into isolated libraries under R 4.6.2 on Windows 11 x64.

---

## Findings

### Blocking

#### 1. Uncaught `sprintf("%d")` error in `.opal_warn_compositions_without_catch()` aborts `opal_fit()` and `opal_multistart()` on non-integer numeric step/fleet indices that `0.2.3` built and fitted
- **Location:** `composition-no-catch.R` (`R/composition-no-catch.R:57-60, 72-96`), `test-fit-start-warnings.R` (`tests/testthat/test-fit-start-warnings.R:81-88`)
- **Status:** Verified (side-by-side in `0.2.3` and `0.2.4`)
- **Concrete input & what happens:**
  ```r
  z <- opal_example_inputs("multinomial", seed = 712)
  z$data$lf_year_fi[[1]][12] <- 12.5   # also triggers at 1.5 when step 1 has 0 catch
  x <- opal_obj(z$data, z$parameters, z$map)
  opal_fit(x, check = FALSE)
  ```
  - In **0.2.3**: `opal_fit()` succeeds (`convergence = 0`, `objective = 240.3783`), because `get_length_like()` at `likelihoods.R` (`R/likelihoods.R:187`) indexes `catch_pred_fya[f, ys, ]`, where R truncates positive numeric subscripts toward zero (`12.5` → `12L`).
  - In **0.2.4**: `opal_build(x)` succeeds, then `opal_fit(x, check = FALSE)` and `opal_multistart()` abort before optimisation with:
    `Error in sprintf("step %d", step) : invalid format '%d'; use format %f, %e, %g or %a for numeric objects`.
  - Two bugs combine here:
    1. `.opal_compositions_without_catch()` (`R/composition-no-catch.R:57`) checks `used$step <= nrow(fished)` on raw numeric values (`12.5 <= 12` is `FALSE`) instead of integer-truncated subscripts, falsely classifying step `12.5` as uncaught even though all 12 steps have positive catch.
    2. Despite line 73's comment (`# It only informs: data it cannot read must not stop a fit.`), `tryCatch(..., error = function(e) NULL)` wraps only `.opal_compositions_without_catch(data)` on line 73, leaving `sprintf("step %d", step)` (line 80) and `sprintf("fleet %d", f)` (line 92) outside `tryCatch`. The guard test in `test-fit-start-warnings.R:81-88` missed this because it mocked `.opal_compositions_without_catch()` to throw inside line 73's `tryCatch`.
- **Suggested fix:** Coerce positive numeric subscripts with `as.integer()` in `.opal_composition_samples()` (`composition-no-catch.R`, `R/composition-no-catch.R:18-26`) to match R's array indexing in `get_length_like()` / `get_weight_like()`, and wrap the entire message-construction block of `.opal_warn_compositions_without_catch()` up to `msg <- ...` inside `tryCatch(..., error = function(e) NULL)` (keeping `.opal_warn("composition_no_catch", msg)` outside `tryCatch` so `options(warn = 2)` still catches the warning). Add an unmocked test with fractional/malformed `lf_year_fi`.

---

### Should-fix

#### 2. `opal_bias_adjust()` fails with `"Initial parameters are outside the bounds."` on a legacy `opal_fit` whose optimum sits within the `1e-8` bound slack
- **Location:** `bias-adjustment.R` (`R/bias-adjustment.R:291-308`), `opal-io.R` (`R/opal-io.R:42-58`), `opal-object.R` (`R/opal-object.R:820-822`)
- **Status:** Verified
- **Concrete input & what happens:**
  ```r
  z <- opal_example_inputs()
  z$map$rdev_y <- NULL
  f <- opal_fit(opal_obj(z$data, z$parameters, z$map), newton_steps = 5L)
  b <- f$bounds
  b$lower[1] <- f$fit$opt$par[1] + 1e-10   # within 1e-8 bound slack
  leg <- opal_fit(z$data, opal_rtmb(f, fresh = TRUE), f$fit$opt, bounds = b)
  conv <- opal_from_fit(leg)               # or opal_read() on a saved legacy fit
  opal_bias_adjust(conv)
  ```
  `validate_opal_fit()`, `opal_from_fit()`, and `methot_taylor_ramp(conv)` all succeed (because `opal_fit()` and `opal_attach_fit()` allow up to `1e-8` bound slack), but `opal_bias_adjust(conv)` aborts with `Error: Initial parameters are outside the bounds.`.
  In `.opal_bias_refit()`, `start` is clamped to `[lower, upper]` (lines 294–296), then `x["build"] <- list(NULL)` forces `opal_fit()` to run `.opal_build(x)` before `start` is applied. For an `opal_obj` converted from a legacy `opal_fit`, `x$parameters` holds the fitted `parList` (`1e-10` outside `x$bounds`), which fails `.opal_build()`'s zero-slack check at `R/opal-object.R:820`. (`test-bias-adjustment-defaults.R`, `tests/testthat/test-bias-adjustment-defaults.R:97-108`, tested `opal_attach_fit()` where `x$parameters` remained at the interior initial value.)
- **Suggested fix:** Build the updated runtime directly in `.opal_bias_refit()` and populate `x$build` (as `.opal_from_fit()` does at `R/opal-io.R:52-54`), or relax `.opal_build()` / `.opal_bias_refit()` so a pre-existing `x$parameters` within `1e-8` of `x$bounds` does not fail before `start` is substituted.

#### 3. When `init_rdev_a` is estimated without `data$init_bias_adj_a` and all `mt$b_a == 0`, `opal_bias_adjust()` leaves `data$init_bias_adj_a` `NULL`, drops it from diagnostics, and triggers `opal_init_bias_adj_default`
- **Location:** `bias-adjustment.R` (`R/bias-adjustment.R:274-282`)
- **Status:** Verified
- **Concrete input & what happens:**
  ```r
  z <- opal_example_inputs()
  z$data$lf_switch <- 0L; z$data$wf_switch <- 0L
  z$data$cpue_data <- z$data$cpue_data[z$data$cpue_data$ts >= 19, ]
  z$data$cpue_data$se <- 0.5
  z$data$init_bias_adj_a <- NULL
  z$parameters$init_rdev_a <- rep(0, z$data$n_age)
  z$map$rdev_y <- NULL; z$map$init_rdev_a <- NULL
  fit <- suppressMessages(opal_fit(opal_obj(z$data, z$parameters, z$map), newton_steps = 5L))
  adj <- opal_bias_adjust(fit, max_refits = 5L)
  ```
  Here `se_a` is ~`0.4002 > sigma_r = 0.4`, so `methot_taylor_ramp(fit)$b_a` is `c(0, 0, 0, 0, 0)`. Because `.opal_bias_vectors()` returns `current` (`NULL`) whenever `is.null(current) && all(value == block$absent)` (`absent == 0` for `initial`), `adj$data$init_bias_adj_a` stays `NULL`, `adj$fit$diagnostics$bias_adjustment$init_bias_adj_a` is `NULL` (while `se_a` has length 5), and `opal_check()` at the end of `opal_bias_adjust()` emits `opal_init_bias_adj_default` (*"Initial deviations (init_rdev_a) are estimated but the data have no init_bias_adj_a... Supply init_bias_adj_a, one value per age class, to set it."*), contradicting `?opal_bias_adjust` (`R/bias-adjustment.R:516-517, 579-581`).
- **Suggested fix:** Pass `estimated` to `.opal_bias_vectors(mt, x, form, estimated)` and keep `NULL` only when `!length(value) || (!any(estimated[[key]]) && is.null(current) && all(value == block$absent))`.

#### 4. New duplicate-abbreviation `makeadfun_args` warning in `opal_read()` is unclassed (`simpleWarning`) and absent from `NEWS.md`'s warning-classes table
- **Location:** `opal-fit.R` (`R/opal-fit.R:1603-1610`), `NEWS.md` (`NEWS.md:85-103`)
- **Status:** Verified (side-by-side in `0.2.3` and `0.2.4`)
- **Concrete input & what happens:**
  Save a pre-build `opal_obj` envelope carrying `makeadfun_args = list(r = TRUE, ri = FALSE)` (both matching `ridge.correct`, as in `test-spec-338-makeadfun-args.R`, `tests/testthat/test-spec-338-makeadfun-args.R:203-216`) and call `opal_read(file)` under `options(warn = 2)`.
  - In **0.2.3**: `opal_read(file)` succeeds with zero warnings.
  - In **0.2.4**: `opal_read(file)` calls bare `warning(..., call. = FALSE)` (`class(w)` is `c("simpleWarning", "warning", "condition")`), stopping scripts under `options(warn = 2)` with no custom `opal_*` class for `suppressWarnings(..., classes = ...)`, contrary to `NEWS.md:88-90` (*"Each new warning has a class of its own"*).
- **Suggested fix:** Emit `.opal_warn("makeadfun_args_duplicate", ...)` at `R/opal-fit.R:1605` and list `opal_makeadfun_args_duplicate` in the `NEWS.md` warning table.

---

### Nit

#### 5. `opal_read(file, rebuild = TRUE)` and `opal_from_fit()` do not emit `opal_data_length_grid_workspace` when rebuilding a legacy `opal_fit` whose length grid comes from the workspace
- **Location:** `opal-io.R` (`R/opal-io.R:25-68, 244-247`), `opal-object.R` (`R/opal-object.R:760-773`)
- **Status:** Verified
- **Concrete input & what happens:**
  Define `len_lower`, `len_upper`, `len_mid` in `.GlobalEnv`, remove them and `len_bin_*`/`n_len` from `z$data`, fit and save a legacy `opal_fit` via `save_opal_fit(leg, file)`, then run `opal_read(file, rebuild = TRUE)`. Because `opal_read()` returns early through `.opal_from_fit()`, which calls `opal_fit_object()` and caches the rebuilt runtime without calling `.opal_warn_length_grid_workspace(x$data)`, zero `opal_data_length_grid_workspace` warnings are emitted (even on a subsequent `opal_build()`, unless `warn = TRUE` hits line 794). `?opal_build` (`R/opal-object.R:760-773`) lists `opal_read(rebuild = TRUE)` among the functions that warn.
- **Suggested fix:** Call `.opal_warn_length_grid_workspace(x$data)` in `.opal_from_fit()` after `opal_fit_object()` succeeds.

#### 6. Partial `$` matching in `.opal_inform_init_bias_adj()` silences `opal_check()`'s `#358` note when `data` has a prefix-matching field name
- **Location:** `lambdas.R` (`R/lambdas.R:134-145`)
- **Status:** Verified
- **Concrete input & what happens:**
  On an object with estimated `init_rdev_a`, `data$init_bias_adj_a = NULL`, and a misspelled field `data$init_bias_adj_age <- rep(1, data$n_age)`, `opal_model()` (`exists("init_bias_adj_a", inherits = FALSE)`) uses `0` and `.opal_warn_bias_below_one()` (`x$data[["init_bias_adj_a"]]`) warns that `data$init_bias_adj_a` is absent, but `opal_check()` emits no `opal_init_bias_adj_default` note because `is.null(x$data$init_bias_adj_a)` partially matches `init_bias_adj_age`.
- **Suggested fix:** Replace `$` with `[[` (`x$parameters[["init_rdev_a"]]`, `x$map[["init_rdev_a"]]`, `x$data[["init_bias_adj_a"]]`) in `.opal_inform_init_bias_adj()`.

#### 7. `#369`'s second way out ("combine weight bins of the composition data") on wide `wf_wide` narrows the final bin to `wt_bin_width` unless `wf_upper_edge` is given
- **Location:** `composition-schemes.R` (`R/composition-schemes.R:498-500`), `prep-wf.R` (`R/prep-wf.R:34-37, 122-129`)
- **Status:** Verified
- **Concrete input & what happens:**
  With `wt_bin_start = 1, wt_bin_width = 1, n_wt = 20L`, combining wide 1-kg columns `1:20` into two wide columns `"1"` (`1:10`) and `"11"` (`11:20`) and calling `prep_wf_data(d, wf_coarse, wf_switch = 3L)` produces `wf_scheme_edges[[1]] == c(1, 11, 12)` instead of `c(1, 11, 21)`, because `prep_wf_data()` defaults `wf_upper_edge` to `max(lower_edges) + data$wt_bin_width` (unlike `prep_lf_data()`, which defaults `lf_upper_edge` to the model grid's upper edge). This inflates the last bin's plotted density (`plot_composition(..., scale = "auto")`) by 10x, sets `bin_upper = 12` in `opal_osa()`, and drops predicted mass above `12` if `wf_tails = "truncate"`. (`test-dm-rounding-message.R`, `tests/testthat/test-dm-rounding-message.R:209-216`, only tested `prep_lf_data()` for this way out.)
- **Suggested fix:** When `prefix == "wf"`, mention `wf_upper_edge` (or long format with `bin_upper`) in the bin-combining bullet of `.opal_dm_rounding_message()`, and add a `prep_wf_data()` bin-combining check to `test-dm-rounding-message.R`.

#### 8. `.opal_bias_refusals()` rejects fits with a zero-weight prior entry (`lambda = 0` or `data$lambdas$prior = 0`) on `rdev_y` or `init_rdev_a`
- **Location:** `bias-adjustment.R` (`R/bias-adjustment.R:120-131`)
- **Status:** Verified
- **Concrete input & what happens:**
  Take a penalised fit and disable a prior via `opal_set_prior_lambda(x, "rdev_y", 0)` (or `data$lambdas$prior <- 0`). The objective, optimum, and Hessian are identical to having no prior entry, yet `methot_taylor_ramp()` and `opal_bias_adjust()` abort with `opal_bias_adjust_prior` because line 125 inspects `x$data$priors` indices without checking effective `lambda > 0`.
- **Suggested fix:** Check `get_lambdas(x$data)$prior != 0` and whether any estimated index of `block$parameter` has a non-zero prior `lambda` (after `.opal_resolve_priors_mapped_only()`).

#### 9. `.opal_truncate_warning()` and `.opal_dm_rounding_read()` report fisheries disabled via `data$lambdas$lf[f] == 0` / `data$lambdas$wf[f] == 0`
- **Location:** `composition-schemes.R` (`R/composition-schemes.R:366-368, 444-447`)
- **Status:** Verified
- **Concrete input & what happens:**
  ```r
  d <- list(len_bin_start = 10, len_bin_width = 10, n_len = 4L, n_fishery = 3L,
            lambdas = list(lf = c(0, 1, 1)))
  w <- rbind(
    data.frame(fishery = 1, year = 1, month = 1, ts = 1, `10` = 0.2, `20` = 0.2, `30` = 4.6, `40` = 0, check.names = FALSE),
    data.frame(fishery = 2, year = 1, month = 1, ts = 1, `10` = 0,   `20` = 50,  `30` = 50,  `40` = 0, check.names = FALSE)
  )
  prep_lf_data(d, w, lf_switch = 3L, lf_minbin = c(2, 2, 2), lf_maxbin = c(3, 3, 3), lf_tails = "truncate")
  ```
  Both `opal_setup_truncate_tails` and `opal_setup_dm_integerization` name `fishery 1`, even though `lambdas$lf[1] == 0` excludes fishery 1 from the likelihood (whereas `.opal_compositions_without_catch()` at `R/composition-no-catch.R:55` filters `lambdas[[p]] > 0`). Also, `.opal_truncate_warning()` tests `!(removed %in% 1)` (treating `removed = 2` as fitted) whereas `.opal_dm_rounding_read()` tests `is.na(removed) | removed == 0`.
- **Suggested fix:** Exclude fisheries where `tryCatch(get_lambdas(data)[[prefix]][f] == 0, error = function(e) FALSE)` is `TRUE`, and align the `removal_switch_f` predicate to `is.na(removed) | removed == 0` in both helpers.

#### 10. `-Inf` catch wording says `-Inf` is treated as "no catch for the whole fleet", whereas positive catch cells in other steps of that fleet are still removed
- **Location:** `opal-validation.R` (`R/opal-validation.R:223-224`), `opal-object.R` (`R/opal-object.R:764-765`), `opal_build.Rd` (`man/opal_build.Rd:41-42`), `NEWS.md` (`NEWS.md:53-54`)
- **Status:** Verified
- **Concrete input & what happens:**
  On a stored `opal_obj` from `opal_example_inputs()` where `catch_obs_ysf[1, 1, 1]` is `30` and `catch_obs_ysf[2, 1, 1]` is `-Inf`, `opal_report(opal_build(u))$catch_pred_ysf[1, 1, 1]` is `30`: `do_dynamics()` (`dynamics.R`, `R/dynamics.R:264`) checks `catch_obs_ysf[y, s, f] > 0` cell-by-cell and still removes step 1's catch from `number_ysa`. `-Inf` only makes `sum(catch_obs_ysf[, , 1]) <= 0` in `opal_model()` (`model.R`, `R/model.R:266`), switching the fleet's composition predictions (`comp_pred_fya`) from catch-at-age to `number_ysa[, 1, ] * sel_fya`.
- **Suggested fix:** Match the wording used for `negative-changes-fleet` at `R/opal-validation.R:194-196` — e.g., that `-Inf` makes the fleet's total catch `-Inf` so its compositions are predicted as if the fleet had no catch, even where its other steps remove catch.

---

## Design Questions (Non-Blocking)

1. **Unwarned upward bias adjustment (\(b > 1/m\), including default \(b = 1\)) on shared random or sampled deviations biases mean recruitment downward** (`bias-adjustment.R`, `R/bias-adjustment.R:469-473, 704-720`):
   Because `get_recruitment_prior()` sums `dnorm()` over every element of `rdev_y`, \(m\) steps sharing one map level receive marginal prior variance \(\sigma_R^2 / m\) and need \(b = 1/m\). Leaving `bias_adj_y` absent (default `1`) biases expected recruitment by \(\exp((1/m - 1)\sigma_R^2 / 2) - 1\) (\(-6.5\%\) for \(m = 2, \sigma_R = 0.52\), as `?methot_taylor_ramp` notes; \(-12.6\%\) for \(m = 4\) seasonal steps sharing an annual random deviation at \(\sigma_R = 0.6\)). `.opal_warn_bias_below_one()` already computes `copies <- tabulate(level)[level]`; warning when `copies > 1 & b > 1 / copies + 1e-8` as well would catch the default `bias_adj_y = NULL` trap on multi-season shared random-effect models.
2. **`simulate()` draws shared random-deviation map levels independently rather than once per map level** (`recruitment.R`, `R/recruitment.R:15-29`; `opal-object.R`, `R/opal-object.R:868-869`):
   Documented under `?opal_build` ("Limits"), `simulate()` draws each free element independently from \(\mathcal{N}(0, \sigma_R^2)\) instead of drawing one \(\mathcal{N}(0, \sigma_R^2 / m)\) value per shared map level, so simulation-based calibration/parametric bootstrap does not match the fitted Laplace model when `rdev_y` or `init_rdev_a` shares map levels across seasons/ages.
3. **Alternating 2-cycle in `opal_bias_adjust(max_refits > 1)` when a deviation touches a bound, even under `form = "ramp"`** (`bias-adjustment.R` `R/bias-adjustment.R:228, 257, 567-569`):
   Documented in `?opal_bias_adjust`, setting \(b = 0\) at a bound shifts log-recruitment by \(+b\,\sigma_R^2/2\), which can pull the deviation off the bound on the next refit and cycle until `max_refits`. Under `form = "ramp"`, line 257 also forces `ramp_y` to `0` at bounded steps instead of evaluating the fitted ramp curve `.opal_fit_bias_ramp(...)$values` across all estimated steps, which would avoid the discontinuity at bounded steps.

---

## What Was Checked and Found Clean

- **Windows model signatures & cross-version I/O (Review Area 2):**
  - `0.2.3` installed on Windows hashes to `aa398708a97d185c3bed357074a7b8bc` and `0.2.4` hashes to `4b96f17387d3a12be2fff771344c4d7f` — exact matches to `.opal_equivalent_signatures`.
  - Unbuilt, built, fitted, OSA-derived, profiled, and random-effect `opal_obj` files saved by `0.2.3` on Windows read in `0.2.4` (`rebuild = FALSE` and `rebuild = TRUE`) with zero warnings and identical outputs.
  - Legacy `save_opal_fit()` files saved by `0.2.3` (fixed-effect and mapped-random-effect) read via `read_opal_fit()` and `opal_read()` without model-signature warnings.
  - Installing `0.2.4` with `R_KEEP_PKG_SOURCE=yes` from CRLF-converted `R/*.R` sources and `pkgload::load_all()` on both LF and CRLF trees all produce `4b96f17387d3a12be2fff771344c4d7f`; `test-model-signature.R` passes with `0` skips.
- **Numerical equivalence (`0.2.3` vs `0.2.4`, Review Area 1):**
  - Exact agreement (`0` difference in objective, gradient, parameters, and `opal_report()`) across `opal_baseline`, `opaka_quickstart_inputs()`, all 3 `opal_example_inputs()` composition families, Laplace random-effect fits, `opal_osa()` residuals and SDNR summaries (`include` column added cleanly), `opal_profile()`, `opal_multistart()`, `opal_attach_fit()`, stored `-Inf` catch objects, and workspace-length-grid builds.
  - `opal_grid(..., resume = TRUE)` reuses `0.2.3` checkpoints (`reused == TRUE`) when `x` is read from a `0.2.3` file, and refits to identical objectives when `x` is freshly constructed in `0.2.4`.
- **Leftovers of `dev` & static checks (Review Area 3):**
  - Zero references to `dev`-only symbols (`opal_setup`, `opal_config`, `weights`, etc.) in `NAMESPACE`, `R/`, `man/`, `NEWS.md`, `README.*`, `_pkgdown.yml`, or `tests/`.
  - `codetools::checkUsagePackage("opal")`, `tools::checkDocFiles()`, `tools::checkDocStyle()`, `tools::codoc()`, `tools::undoc()`, and `tools::checkRd()` all clean; every new warning, message, and refusal class was raised and inspected.
- **`methot_taylor_ramp()` and `opal_bias_adjust()` (Review Area 4):**
  - Verified \(b = 1 - \text{SE}^2 / \sigma_R^2\) clamping, fixed-at-0 vs fixed-at-nonzero rules, SS3 5-parameter ramp and `rmse`, and all refusals (unfitted, random effects, `lambdas$rec != 1` / `lambdas$init_rec != 1`, priors, shared map levels, non-converged KKT gradient, non-PD Hessian).
  - Reproduced all documented opakapaka numbers: from \(b = 1\) (`B0 = 4740.48`), 1 refit gives `B0 = 4460.55` (`-0.057%` from settled `4463.10`, matching "within 0.06%"; `max_change = 0.061`), settles at refit 3 (`max_change = 2.9e-4 < 1e-3`), and settled `form = "ramp"` gives `B0 = 4459.13` (`-0.089%` vs `"values"`, matching `-0.09%`).
- **`simulate()` (Review Area 5):**
  - Across 2,000 draws (`sigma_r = 0.6`), verified free random `rdev_y` and `init_rdev_a` mean/SD, lognormal mean factor at \(b = 0\) (`1.205` vs \(\exp(0.18) = 1.1972\)), exact preservation of `NA`-mapped elements, downstream propagation into `number_ysa` and `cpue_log_obs`, fixed-effect non-simulation, error when `data$priors` targets a random deviation block, and `opal_fit_object_not_rebuilt` fallback warning when a legacy fit's custom `obj` disagrees with rebuilt `data`.
- **`#369` and `#380` figures and ways out, warning once-per-call discipline, versions, and revert sensitivity (Review Areas 6–9):**
  - Verified rounding shares, medians, `1e-8` boundary at `5%`, left-out sample counts, truncation percentages (including opakapaka `0.383%` → `0.4%` and `io_yft_data` `5.103%` → `5.1%` multinomial sample-size truncation in `?opal_build`), single-emission behaviour across `opal_fit()`, `opal_multistart()`, `opal_profile()`, and `opal_grid()`, and version `0.2.4` consistency across `DESCRIPTION`, `NEWS.md`, `README.Rmd`, and `README.md`.
  - Targeted `NOT_CRAN=true` suite passed `[ FAIL 0 | WARN 0 | SKIP 0 | PASS 1545 ]`; supplementary suite (`biological-validation|composition-schemes-prep|makeadfun-args-reserved|multistart|golden|opal-io|opal-object`) passed `[ FAIL 0 | WARN 0 | SKIP 1 | PASS 926 ]` (1 `R CMD check`-only skip); all new behaviour tests fail as expected when run against `0.2.3`.

---

## What Was Not Run

- Simulation self-calibration suite gated by `OPAL_SELFTEST=true` (`tests/testthat/test-simulation.R`).
- Full `R CMD check` tarball build and Quarto rendering of `vignettes/assessment-tools.qmd`.
- Valgrind memory checks and benchmark scripts.
- Long multi-chain `SparseNUTS` production runs on full `io_yft_data` and `wcpo_bet_data` (short MCMC warning/smoke runs were executed).

---

## System and R Version

- **OS & Hardware:** Microsoft Windows 11 Enterprise x64 (`10.0.26100`), Intel Core Ultra 9 185H
- **R:** `R version 4.6.2 (2026-10-29 ucrt)`, platform `x86_64-w64-mingw32/x64` (LAPACK `3.12.1`)
- **Key packages (locked `renv` library):** `RTMB 2.0`, `RTMBdist 1.2.1`, `TMB 1.9.25`, `Matrix 1.7-6`, `SparseNUTS 1.0.2`, `StanEstimators 0.4.0`, `renv 1.3.1`, `testthat` (edition 3)
