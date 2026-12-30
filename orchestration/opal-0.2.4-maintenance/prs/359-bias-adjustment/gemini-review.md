<!-- Gemini review of opal branch 359-bias-adjustment (c6fe6d5f), run by the user 2026-12-22; local paths shortened -->

# Code Review: `N-DucharmeBarth/opal` `359-bias-adjustment` (`c6fe6d5f` vs `dev` `b69f483b`)

Environment: Windows x86\_64, R 4.6.2 (ucrt). Branch left untouched (`HEAD` at `c6fe6d5fac834f7f7c7e88b355f9c09953336cb3`).  
`devtools::test(filter = "bias-adjustment|spec-359|spec-368|composition-no-catch|opal-setup-catalogue")` ran in 364.8 s with **`FAIL 3 | WARN 2 | SKIP 0 | PASS 327`**.

---

## Blocking

### B1. Data list that builds and fits on `dev` stops with `subscript out of bounds` when `first_yr_catch > last_yr` and `nrow(catch_obs_ysf) < n_year`
* **Location:** [composition-no-catch.R:45-55](R/composition-no-catch.R#L45-L55) (called from [opal-fit.R:617](R/opal-fit.R#L617) and [opal-multistart.R:281](R/opal-multistart.R#L281))
* **Status:** **Verified** (R 4.6.2)
* **Failing input and what happens:** Take `d <- small_opal_object(FALSE)$data` (`first_yr = 1L`, `n_year = 2L`, `n_season = 1L`, `n_fishery = 2L`, length compositions in steps `1:2`) and set an unfished model period with `d$first_yr_catch <- 3L` and `d$catch_obs_ysf <- array(100, dim = c(1L, 1L, 2L))`. In the engine, [model.R:265](R/model.R#L265) (`sum(catch_obs_ysf[, , f])`) only indexes dimension 3, and [dynamics.R:234](R/dynamics.R#L234) / [dynamics.R:258](R/dynamics.R#L258) guard `if (y >= fy)` (`fy = 3`) before indexing `catch_obs_ysf[y, s, f]`. Consequently, `opal_build()` succeeds (`fn = 45.71021`) and `.opal_optimise()` fits cleanly on `dev`. On this branch, `opal_fit()` stops in `.opal_compositions_without_catch()` at line 55:
  ```
  Error in fished[cbind(used$step, used$fleet)] : subscript out of bounds
  ```
  because `nrow(fished)` is `1` while `used$step` contains `2`. This violates Design Decision #1 (*"nothing that builds, fits or loads today is refused"*).
* **Suggested fix:** Guard row/column bounds before matrix-indexing `fished` (any step `< first` or `> nrow(fished)` has no catch removed by `do_dynamics()`):
  ```r
  in_bounds <- !is.na(used$step) & !is.na(used$fleet) &
    used$step >= 1L & used$step <= nrow(fished) &
    used$fleet >= 1L & used$fleet <= ncol(fished)
  step_fished <- logical(nrow(used))
  step_fished[in_bounds] <- fished[cbind(used$step[in_bounds], used$fleet[in_bounds])]
  has_catch <- !is.na(used$fleet) & used$fleet >= 1L &
    used$fleet <= length(has_fleet_catch) & has_fleet_catch[used$fleet]
  without <- which(has_catch & !step_fished)
  ```

---

### B2. Test `"a deviation weakly active at a bound gets no SE, and the others keep theirs"` fails on Windows R 4.6.2 (`FAIL 3`)
* **Location:** [test-bias-adjustment-defaults.R:85-103](tests/testthat/test-bias-adjustment-defaults.R#L85-L103) (interacting with `.opal_kkt_held()` at [opal-lifecycle.R:500-505](R/opal-lifecycle.R#L500-L505))
* **Status:** **Verified** (R 4.6.2; accounts for all 3 test failures in `devtools::test()`)
* **Failing input and what happens:** Line 91 places an upper bound `bounds$upper[position] <- par[[position]]` at the unconstrained Newton-polished optimum of `defaults_opaka()`. At an unconstrained optimum, `gradient[position]` is floating-point roundoff around zero whose sign is platform/BLAS-dependent: on Windows R 4.6.2 (ucrt), `gradient[position]` is `+2.051137e-14 > 0`. Because `.opal_kkt_held()` requires `upper - par <= tolerance & gradient < 0` at an upper bound, `point$held[position]` is `FALSE`, causing:
  * `mt$at_bound$rdev_y` = `integer(0)` (expected `20L`),
  * `mt$se_y[20]` = `0.400...` (expected `NA_real_`),
  * `mt$b_y[20]` = `0.369...` (expected `0`).
* **Suggested fix:** Displace `bounds$upper[position]` and a copy of `opt$par[position]` slightly below the unconstrained optimum (e.g., `par[[position]] - 1e-5`), where $H_{ii} \approx 6$ guarantees a deterministic outward gradient $\approx -6 \times 10^{-5} < 0$ across platforms while $|g_i| \ll 10^{-3}$ keeps the bound weakly active (`!active[position]`), and compare `mt$se_y[-20]` against the inverse of the full Hessian at that point (or widen `tolerance` to `1e-4`).

---

### B3. `opal_fit()` runs `.opal_warn_fit_start(data)` before `validate_opal_obj()`, argument checks, `opal_build()`, and `.opal_optimise_start()`
* **Location:** [opal-fit.R:617-620](R/opal-fit.R#L617-L620) vs [opal-lifecycle.R:206-214](R/opal-lifecycle.R#L206-L214) (compare [opal-multistart.R:260-281](R/opal-multistart.R#L260-L281) and [opal-mcmc.R:98-114](R/opal-mcmc.R#L98-L114), both of which validate arguments and call `opal_build(x)` first)
* **Status:** **Verified** (R 4.6.2 — all three failure modes below reproduced)
* **Failing inputs and what happens:**
  1. **Missed warning when `parameters = NULL` on an unbuilt `opal_obj`:** Let `d_bl <- opal_baseline_data; d_bl$bias_adj_y <- rep(0.5, d_bl$n_year)` with `random = "rdev_y"` and a `map` estimating two `rdev_y` elements. Calling `opal_fit(opal_obj(d_bl, parameters = NULL, map = m_bl, random = "rdev_y", model = "baseline"))` emits **0** `opal_bias_adjust_below_one` warnings because `data$parameters` is still `NULL` at line 617 (`.opal_bias_estimated()` returns `logical()`), whereas `opal_fit(opal_build(...))` emits **1** warning.
  2. **Spurious warning when `map = NULL` on an unbuilt `opal_obj`:** Let `sm <- small_opal_object(FALSE)`, set `p2 <- sm$parameters; p2$init_rdev_a <- rep(0, sm$data$n_age)`, and construct `u2 <- opal_obj(sm$data, parameters = p2, map = NULL, random = "init_rdev_a")`. `opal_build(u2)` populates the default `get_map()` which fixes all `init_rdev_a` to `NA`, so `opal_fit(opal_build(u2))` emits **0** warnings — yet `opal_fit(u2)` emits **1** false `opal_bias_adjust_below_one` warning because `u2$map` is still `NULL` at line 617.
  3. **Changed caller `tryCatch(..., warning = ...)` and invalid-input error behaviour:** Calling `tryCatch(opal_fit(low, n_passes = 0L), warning = identity, error = identity)` on a built random-effects object `low` with `bias_adj_y < 1` previously returned the `simpleError` `` `n_passes` must be a positive integer ``; it now intercepts `opal_bias_adjust_below_one` before `.opal_optimise_check_args()`, `validate_opal_obj()`, `opal_build()` (e.g. `opal_data_catch_invalid`), or `.opal_optimise_start()` run.
* **Suggested fix:** Move `warned <- .opal_warn_fit_start(x)` and the `.opal_muffle_init_note(..., warned)` wrapper inside `.opal_optimise()` ([opal-lifecycle.R:213](R/opal-lifecycle.R#L213)) immediately after `x <- opal_build(x)` and `start <- .opal_optimise_start(x, object, start)`. `opal_multistart()` already muffles `.opal_fit_start_classes` inside `.opal_multistart_one()`, so multistart still warns once.

---

## Should-Fix

### S1. `opal_bias_adjust()` overwrites `data$bias_adj_y` with `0` when all `rdev_y` are fixed by `map` and only `init_rdev_a` is estimated
* **Location:** [bias-adjustment.R:243-246](R/bias-adjustment.R#L243-L246) and [bias-adjustment.R:303](R/bias-adjustment.R#L303)
* **Status:** **Verified** (R 4.6.2)
* **Failing input and what happens:** Take `sm <- small_opal_object(FALSE)` where `map$rdev_y = factor(rep(NA, 2))` (all `rdev_y` fixed at `0`), `init_rdev_a` is estimated (`map$init_rdev_a = NULL`), and `data$bias_adj_y` is `NULL` (which means `1` in the engine per Design Decision #2 and [model.R:113](R/model.R#L113)). Calling `adj <- opal_bias_adjust(opal_fit(sm, newton_steps = 5L))` sets `adj$data$bias_adj_y` to `c(0, 0)` instead of leaving `data$bias_adj_y` unchanged. In [recruitment.R:32](R/recruitment.R#L32), changing `bias_adj_y` from `1` to `0` multiplies deterministic recruitment in every year by $\exp(+\frac{1}{2}\sigma_R^2)$, dropping `B0` on this fixture from `2,025,243` to `1,715,553` (-15.3%); it would also clobber non-zero fixed `rdev_y` carried from an external fit. By contrast, line 245 explicitly preserves `data$init_bias_adj_a` when `!any(estimated$initial)`.
* **Suggested fix:** Make `bias_adj_y` symmetric with `init_bias_adj_a` in `.opal_bias_vectors()` and `.opal_bias_iterate()`:
  ```r
  # R/bias-adjustment.R:244
  bias_adj_y = if (any(estimated$recruitment)) {
    if (form == "ramp") mt$ramp_y else mt$b_y
  } else data$bias_adj_y

  # R/bias-adjustment.R:303
  if (any(estimated$recruitment)) vectors$bias_adj_y - used$bias_adj_y,
  ```

---

### S2. `opal_setup()` advises calling `opal_bias_adjust()` on configurations that `opal_bias_adjust()` refuses (`lambda != 1` or deviation priors)
* **Location:** [bias-adjustment.R:500-513](R/bias-adjustment.R#L500-L513) vs `.opal_bias_check_prior()` at [bias-adjustment.R:93-128](R/bias-adjustment.R#L93-L128)
* **Status:** **Verified** (R 4.6.2)
* **Failing input and what happens:** Let `cfg <- setup_legacy_config("opakapaka")`.
  * `opal_setup(weights(cfg, "recruitment", lambda = 0))` (deviations unpenalised, not penalised at all!),
  * `opal_setup(weights(cfg, "recruitment", lambda = 2))`, and
  * `opal_setup(priors(cfg, "recruitment_deviation", prior = "normal", par1 = 0, par2 = 1))`
  all emit `opal_setup_bias_adjustment`: *"The recruitment deviations are penalised fixed effects with a bias adjustment of 1: such a fit overstates unfished biomass (B0). After opal\_fit(), opal\_bias\_adjust() refits with the Methot-Taylor adjustment."* Following that instruction and calling `opal_bias_adjust()` on the resulting fit immediately errors with `opal_bias_adjust_prior`. (Also, line 506 tests `.opal_bias_values(inputs, block)[free] >= 1`, so `init = 2` is misreported as *"a bias adjustment of 1"*.)
* **Suggested fix:** In `.opal_setup_message_bias_adjustment()`, skip any block whose lambda in `get_lambdas(inputs$data)[[block$lambda]]` is not `1` or whose estimated elements have a prior row in `inputs$data$priors` (sharing a predicate with `.opal_bias_check_prior()`), and check `abs(b - 1) <= 1e-8` (or word `>= 1` accurately if values above `1` are intended to trigger the note).

---

### S3. `.opal_compositions_without_catch()` checks catch across trailing unused columns when `dim(catch_obs_ysf)[2] > data$n_season`
* **Location:** [composition-no-catch.R:45](R/composition-no-catch.R#L45) vs [dynamics.R:257](R/dynamics.R#L257)
* **Status:** **Verified** (R 4.6.2)
* **Failing input and what happens:** Take `d <- small_opal_object(FALSE)$data` (`n_season = 1L`) and widen `d$catch_obs_ysf` to `dim = c(2L, 2L, 2L)` with `catch_obs_ysf[2, 1, 1] <- 0` and `catch_obs_ysf[2, 2, 1] <- 200`. Because `do_dynamics()` only loops `for (s in seq_len(n_season))` (`s = 1`), fleet 1 removes zero catch in step 2 and `opal_report()`'s step-2 length-composition prediction is flat (`rep(1/15, 15)`). Yet `.opal_compositions_without_catch(d)` runs `apply(catch > 0, c(1L, 3L), any)` across season column `2` as well, sees `200 > 0`, and returns `0` offending samples with no warning. *(Note: keep `has_fleet_catch <- apply(catch, 3L, sum) > 0` across the whole array, because [model.R:265](R/model.R#L265) sums `catch_obs_ysf[, , f]` without slicing `n_season`.)*
* **Suggested fix:** Slice active seasons when computing `fished`:
  ```r
  n_s <- min(dim(catch)[2L], if (is.null(data$n_season)) dim(catch)[2L] else as.integer(data$n_season))
  fished <- apply(catch[, seq_len(n_s), , drop = FALSE] > 0, c(1L, 3L), any)
  ```

---

### S4. Broken roxygen2 Markdown in `opal_bias_adjust()` renders `"1."` as a truncated sentence and `<ol>` list in `man/opal_bias_adjust.Rd`
* **Location:** [bias-adjustment.R:416-417](R/bias-adjustment.R#L416-L417) and [opal_bias_adjust.Rd:68-75](man/opal_bias_adjust.Rd#L68-L75)
* **Status:** **Verified** (inspected generated Rd)
* **Failing input and what happens:** Line 417 starts with `#' 1. A single refit against the settled solution: ...`. Because `Roxygen: list(markdown = TRUE)` is active, roxygen2 parses `1.` at column 1 as an ordered Markdown list, rendering `?opal_bias_adjust` as:
  > Measured effects on unfished biomass `B0`, starting from an adjustment of  
  > 1. A single refit against the settled solution: ...
* **Suggested fix:** Keep `1.` off the start of the roxygen line (e.g., put `adjustment of 1.` at the end of line 416) and regenerate `man/opal_bias_adjust.Rd` with `devtools::document()`.

---

### S5. Missing `NEWS.md` entries (required by `#368` acceptance criteria) and >10 s test files without `Test-time rationale` / `_test-times.csv`
* **Location:** [NEWS.md](NEWS.md), [\_test-times.csv](tests/testthat/_test-times.csv), [test-bias-adjustment.R](tests/testthat/test-bias-adjustment.R), [test-spec-359-bias-adjust.R](tests/testthat/test-spec-359-bias-adjust.R), [test-spec-359-refits.R](tests/testthat/test-spec-359-refits.R), [test-bias-adjustment-defaults.R](tests/testthat/test-bias-adjustment-defaults.R)
* **Status:** **Verified**
* **What happens:**
  1. Issue `#368` explicitly lists `NEWS entry` under Acceptance, and the PR adds two exported functions (`methot_taylor_ramp()`, `opal_bias_adjust()`) plus three new diagnostic/setup conditions (`#359`, `#368`), but `NEWS.md` is untouched.
  2. Per [.github/CONTRIBUTING.md](.github/CONTRIBUTING.md), any test file over 10 s requires a `Test-time rationale:` line in the PR description explaining what a small fixture cannot exercise. Four new files exceed 10 s (totaling ~365 s locally in R 4.6.2, with `defaults_opaka()`, `bias_opaka()`, and `spec359_b_one_fit()` fitting three separate full Opakapaka baselines in three different environments rather than sharing one cached helper fit in `helper-spec-359.R`).
* **Suggested fix:** Add `NEWS.md` bullets for `#359` and `#368`, share a single cached penalised Opakapaka fit across `test-bias-adjustment*.R` and `test-spec-359*.R` (or move smaller structural assertions onto `small_opal_object`), and include `Test-time rationale:` in the PR description for any file remaining over 10 s.

---

## Nit

### N1. Weak assertion `expect_lte(length(hit), 1L)` in `test-spec-368-composition-no-catch.R` would pass if all warnings were suppressed
* **Location:** [test-spec-368-composition-no-catch.R:171-175](tests/testthat/test-spec-368-composition-no-catch.R#L171-L175)
* **Status:** **Verified**
* **Failing input and what happens:** `x` is a data-list fit (`x$configuration$setup` is `NULL`) with catch zeroed at step 10, so `opal_bias_adjust(x, max_refits = 3, tolerance = 0)` must emit `opal_composition_no_catch` **once** on the first refit and muffle refits 2–3 (`length(hit) == 1L`). Because line 174 asserts `expect_lte(length(hit), 1L)`, a bug that muffled the first refit as well (`length(hit) == 0L`) would still pass.
* **Suggested fix:** Replace `expect_lte(length(hit), 1L)` with `expect_length(hit, 1L)`.

---

### N2. Total sample count in `opal_composition_no_catch` sums only affected composition types while labelling the denominator `"composition samples"`
* **Location:** [composition-no-catch.R:94-95](R/composition-no-catch.R#L94-L95)
* **Status:** **Verified** (R 4.6.2)
* **Failing input and what happens:** In a model with 75 active length samples (1 in a zero-catch step) and 50 active weight samples (all in steps with catch), `sum(found$total[unique(s$type)])` evaluates to `75`, emitting `"1 of 75 composition samples..."`; if 1 weight sample also lacks catch, the denominator jumps to `"2 of 125 composition samples..."`.
* **Suggested fix:** Either use `sum(found$total)` for the total across all active composition samples, or qualify the noun when only one type is affected (`"1 of 75 length composition samples..."`).

---

### N3. `opal_attach_fit()` allows `1e-8` bound slack, whereas `.opal_bias_refit()` passes `start = x$fit$opt$par` to `.opal_fit_start()` with zero slack
* **Location:** [bias-adjustment.R:252](R/bias-adjustment.R#L252) and [bias-adjustment.R:263](R/bias-adjustment.R#L263) vs [opal-fit.R:724](R/opal-fit.R#L724) and [opal-multistart.R:192](R/opal-multistart.R#L192)
* **Status:** **Verified** (R 4.6.2)
* **Failing input and what happens:** Attach an external optimiser solution where `opt$par[1] == bounds$lower[1] - 1e-10`: `att <- opal_attach_fit(sm, opt)` succeeds (within `1e-8` tolerance), `methot_taylor_ramp(att)` succeeds, and `opal_bias_adjust(att)` fails inside `.opal_bias_refit()` with `` Error: `start` must be inside the bounds. ``
* **Suggested fix:** Clamp `start` to `[x$bounds$lower, x$bounds$upper]` inside `.opal_bias_refit()` (`pmin(pmax(x$fit$opt$par, x$bounds$lower), x$bounds$upper)`) before calling `opal_fit(..., start = start)`.

---

### N4. `opal_bias_adjust(..., check = FALSE, check_args = list(gradient_tolerance = -1))` silently produces `max_change = NA` instead of an argument error
* **Location:** [bias-adjustment.R:275-278](R/bias-adjustment.R#L275-L278) and [bias-adjustment.R:297-298](R/bias-adjustment.R#L297-L298)
* **Status:** **Verified** (R 4.6.2)
* **Failing input and what happens:** Calling `opal_bias_adjust(fit, max_refits = 1L, check = FALSE, check_args = list(gradient_tolerance = -1))` bypasses `opal_check()`'s validation of `gradient_tolerance`, then `.opal_bias_compute(..., strict = FALSE)` sees `max_gradient_kkt <= -1` as `FALSE` and returns `NULL`, emitting the misleading message `"max_change NA: the last refit has no valid standard errors"`.
* **Suggested fix:** Validate `args$check_args$gradient_tolerance` (single finite positive number) in `.opal_bias_refit_args()`.

---

### N5. `.opal_bias_se()` does not wrap `.opal_hessian_pd()` in `tryCatch()`, unlike `opal_check()`
* **Location:** [bias-adjustment.R:158-160](R/bias-adjustment.R#L158-L160) vs [opal-lifecycle.R:849-852](R/opal-lifecycle.R#L849-L852)
* **Status:** **Plausible**
* **Failing input and what happens:** If `point$object$he(point$par)` contains `NaN`/`Inf` or triggers a LAPACK failure in `.opal_hessian_pd()`'s `eigen()` fallback (which `#284` specifically guarded in `opal_check()`), `.opal_bias_se()` lets a raw base-R error escape instead of returning `NULL` so `.opal_bias_compute()` can raise classed `opal_bias_adjust_hessian` (`strict = TRUE`) or record `max_change = NA` (`strict = FALSE`).
* **Suggested fix:** Wrap lines 158–159 in `tryCatch(..., error = function(e) list(positive = FALSE))`.

---

### N6. Partial `$` matching in `R/composition-no-catch.R` despite exact-matching comment, plus two unmuffled `nlminb` `NA/NaN` warnings in tests
* **Location:** [composition-no-catch.R:7, 24, 40, 43](R/composition-no-catch.R#L7) and [test-bias-adjustment.R:54, 85](tests/testthat/test-bias-adjustment.R#L54)
* **Status:** **Verified**
* **Failing input and what happens:**
  1. Line 7 states `# Names are matched exactly ([[).`, but lines 24, 40, and 43 use `data$removal_switch_f`, `data$catch_obs_ysf`, `data$first_yr_catch`, and `data$first_yr`. On a partial list containing `first_yr_catch = 5L` without `first_yr`, `is.null(data$first_yr)` is `FALSE` because `data$first_yr` partially matches `data$first_yr_catch`, yielding `first = 1L` instead of treating `first_yr` as absent.
  2. `devtools::test()` emits `WARN 2` from `stats::nlminb` (`NA/NaN function evaluation`) at `test-bias-adjustment.R:54` and `:85`.
* **Suggested fix:** Replace `data$...` with `data[["..."]]` in `R/composition-no-catch.R`, and muffle benign `nlminb` step-halving `NA/NaN` warnings in `test-bias-adjustment.R` if test runs are expected to be warning-clean.

---

## Design Questions (Non-Blocking)

1. **Round-trip of adjusted bias vectors back into `opal_config` (`dev/DESIGN.md` §2 Principle 1 & §5.7):**  
   * *"A saved model is its configuration tables, not an R object"* (`DESIGN.md` §2.1). `opal_setup()` directs configured-model users to `opal_bias_adjust()`, which updates `x$data$bias_adj_y` and `x$data$init_bias_adj_a` on the `opal_obj`. However, `init_from(cfg, adjusted)` ([opal-legacy.R:1938](R/opal-legacy.R#L1938)) only copies `fit$parameters` and leaves `recruitment_bias_adjustment` / `initial_bias_adjustment` at `1` in `cfg$parameters`. Should `init_from()` (or a dedicated verb/helper) also carry adjusted bias vectors back into `cfg$parameters`, or should `?opal_bias_adjust` show how to persist `adjusted$data$bias_adj_y` into `cfg` via `parameter_values()`?

2. **Return shape of `methot_taylor_ramp()` under Stage 1b `#361` (`dev/DESIGN.md` §5.4 & §7):**  
   * Under `#361` (`rdev = M z`, `recruitment(deviations = "per_year" | "per_event")`), the estimated vector `z` no longer indexes `1:n_step` 1-to-1, and under Stage 5/7 (`DESIGN.md` §5.5, §7: AR(1), random walk, DSEM), prior covariance is non-diagonal ($\Sigma \neq \sigma_R^2 I$) where $1 - \text{SE}_i^2/\sigma_R^2$ does not apply. Since `methot_taylor_ramp()` is exported now (`DESIGN.md` §7: *"Return shapes and table layouts are a public interface"*), is locking in `b_y` / `se_y` / `b_a` / `se_a` as top-level names intentional for 0.2.x with a planned extension or deprecation in contract v7?

3. **Running `opal_check()` and `check_estimability()` on intermediate refits of `opal_bias_adjust()`:**  
   * With default `check = TRUE`, every intermediate refit inside `.opal_bias_iterate()` runs a full `opal_check()` + `check_estimability()` (printing `"All parameters are estimable"` to stdout and re-emitting any `opal_converged_at_bounds` warning on every refit), and then `.opal_bias_compute()` evaluates `object$he(par)` and `.opal_hessian_pd()` a second time per refit. Passing `check = FALSE` on intermediate refits and running `opal_check()` once on the final refit (or only when stopping) would avoid duplicate Hessian evaluations, repeated stdout chatter, and repeated bound warnings without altering any numerical estimate.

---

## Checked and Found Clean

* **Methot & Taylor (2011) formula and shared-deviation note:** Verified $b_i = \min(\max(1 - \text{SE}_i^2 / \sigma_R^2, 0), 1)$ against [recruitment.R:32](R/recruitment.R#L32) (`rec = BH * exp(rdev - 0.5 * bias_adj_y * sigma_R^2)`). Checked the exact Gaussian identity behind the documented approximation for $m$ deviations tied by `map`: with penalty $-\frac{m}{2\sigma_R^2}\delta^2$ (`rdev_y` enters `likelihoods.R` after `map` expansion), the posterior variance of a shared $\hat\delta$ is $s\sigma_R^2/m$ and sampling variance is $s(1-s)\sigma_R^2/m$, giving exact lognormal exponent $-\frac{1}{2}(1 - 2s + 2s^2)\sigma_R^2$ vs applied $-\frac{1}{2}(1 - s/m)\sigma_R^2$; for $m = 2$, $(1-2s)(1-s)$ versus $(1 - s/2)$ peaks at $s \approx 0.25$ and matches the documented discrepancy in [bias-adjustment.R:336-341](R/bias-adjustment.R#L336-L341) (Project Principle #7 satisfied: approximation is explicitly stated and quantified).
* **SS3 five-parameter ramp & deterministic multi-start Nelder–Mead:** Checked `.opal_fit_bias_ramp()` ([bias-adjustment.R:15-75](R/bias-adjustment.R#L15-L75)) against `get_bias_adj_vector()` ([recruitment.R:81-118](R/recruitment.R#L81-L118)) and SS3's 4-breakpoint + `max_bias_adj` parameterization: exact recovery on narrow, wide, step, constant, and single-usable-deviation inputs; deterministic (`set.seed` not touched).
* **Hessian inverse diagonal and bound partitioning:** Verified `.opal_bias_se()` (`diag(chol2inv(R))` when Cholesky succeeds, and `(V^2) %*% (1 / lambda)` when falling back to symmetric eigendecomposition: $\text{diag}(V \Lambda^{-1} V^\top)_i = \sum_k V_{ik}^2 / \lambda_k$). Verified strongly active parameters (`held & |g| > tolerance`) are dropped from the Hessian before inversion while weakly active parameters (`held & |g| <= tolerance`) stay in the Hessian and receive `SE = NA`, `b = 0` (Design Decision #3).
* **Refusal conditions (Design Decision #4):** Verified both `methot_taylor_ramp()` and `opal_bias_adjust()` refuse unfitted objects, models with `random` effects, non-converged KKT gradients, non-PD reduced Hessians, models with no estimated deviations, `lambdas$rec != 1` / `lambdas$init_rec != 1`, and priors on estimated deviations in `data$priors` (including factor `map` with reordered, dropped, or shared levels).
* **Fixed-point iteration (`opal_bias_adjust()`):** Verified `max_change` compares the newly implied bias vector of the chosen `form` against `used`, preserves `phases` without re-running intermediate phases, drops stale `mcmc` and `derived` slots, leaves the input `fit` unmodified, and round-trips cleanly through `opal_save()` / `opal_read()`.
* **Defaults, objectives, and gradients untouched (Design Decision #1 & #2):** Verified bundled models (`opal_baseline_data`, `opal_opakapaka_data`, `io_yft_data`) have identical `fn` and `gr` before and after the PR when `opal_bias_adjust()` is not called; absent `init_bias_adj_a` is treated as `0` and absent `bias_adj_y` as `1`.
* **`opal_multistart()` and `opal_mcmc()` warning handling:** Verified `opal_multistart()` warns once up front, muffles `.opal_fit_start_classes` per start so `table$warning` stays `FALSE` (`test-multistart.R`: 67/67 pass), and `opal_mcmc()` warns once when estimated (hence sampled) deviations have $b < 1$ while muffling the duplicate auto-`opal_fit()` warning via `.opal_muffle_init_note()`.
* **Zero-catch fleets & composition likelihood parity (Design Decision #6):** Verified `.opal_composition_samples()` matches `likelihoods.R` for multinomial (`switch == 1, 2`) and Dirichlet–multinomial (`switch == 3`, `n_int_fi` vs `floor(n + 0.5)`), `removal_switch_f == 0`, `lambdas[[p]][f] > 0`, and skips index-only fleets with zero total catch.
* **Catalogue sync & CRAN/local test skips:** Verified `dev/CONFIG-SPEC.md` and `R/opal-setup.R` match (`test-opal-setup-catalogue.R` passes), and confirmed none of the 8 new/modified test files contain `skip_on_cran()`, `skip_on_ci()`, or hidden skips (`SKIP 0`).
