# Independent Code Review: `tmp-377-tune-sigma-r` (`2085bf64...981898ac`)

Reviewed commit `981898ac` against `2085bf64` on **R 4.6.2 (2026-10-29 ucrt)**. All reproductions below were run in R 4.6.2 without modifying the repository (`HEAD` remains detached at `981898ac` with a clean working tree).

---

## Blocking

### 1. `.opal_sigma_ss3()` divides `g` only by `sum(counted$estimated)` and hard-clamps at `0.25`, refusing sound models and distorting `approximate_se`
- **Location:** [tune-sigma-r.R:63-66], interacting with [tune-sigma-r.R:150-156] and [tune-sigma-r.R:231-236]
- **Status:** **Verified** (R 4.6.2)
- **Failing input & what happens:**
  `.opal_sigma_ss3()` maps the SS3 objective gradient `g` to an implied `sigma_r` via:
  ```r
  sigma_r * sqrt(max(1 - g / sum(counted$estimated), 0.25))
  ```
  `g` includes curvature from priors on `log_sigma_r` and from fixed non-zero deviations (`!free & dev != 0`), neither of which is reflected in `sum(counted$estimated)`. Whenever `g >= 0.75 * sum(counted$estimated)`:
  1. **Sound model refused (`opal_tune_sigma_r_not_settled`):** `implied / sigma_r` is hard-clamped to `0.5` (`change == -log(2)` identically). Two consecutive refits on that flat plateau have `fit$change == last$change == -log(2)` up to rounding, producing a near-zero secant `slope` and a huge spurious `distance` that slams the search away by `largest_step = log(2)`.
     - *Reproduction:* `inp <- tune_data(n = 4); inp$map$init_rdev_a <- factor(rep(NA, 5))` with prior `list(type = "normal", par1 = log(0.6), par2 = 0.02, index = match("log_sigma_r", names(inp$parameters)))`, starting at `sigma_r = 0.6`. Refits 9 and 10 (`sigma_r = 0.6331` and `0.6164`) both hit the `0.5` ratio clamp (`implied = 0.3165` and `0.3082`), yielding `distance = -1.662e+14`, jumping to `0.3082`, and failing after 40 refits with `opal_tune_sigma_r_not_settled` on a well-identified unimodal model. (The same clamp triggers without any prior when e.g. 2 deviations are estimated alongside 30 fixed non-zero SS3 deviations.)
  2. **Distorted `approximate_se` and residual gradient when settled:** On `tune_data(n = 6)` with the same `par2 = 0.05` prior width used in [test-tune-sigma-r-inputs.R:16] (`start = 0.597`), the upper probe point `0.6266` hits the clamp (`implied = 0.3133`, ratio `0.5000`), inflating `approximate_se` by 23% (`0.0610` vs `se_log_sigma_r = 0.0497`) and leaving SS3's gradient at `-0.147` at the returned `sigma_r = 0.5962`.
- **Suggested fix:** Replace `sigma_r * sqrt(max(1 - g / sum(counted$estimated), 0.25))` with `sigma_r * exp(-g / (2 * sum(counted$estimated)))` (so `change = -g / (2 * n)` smoothly with no flat plateau; `.opal_sigma_search()` already bounds `step` to `[-log(2), log(2)]` at line 191, and `-2 * n * probe$slope` in `.opal_sigma_probe()` then equals `(g(v + h) - g(v - h)) / (2 * h)` directly without logarithmic or clamp bias).

### 2. `.opal_sigma_fix()` returns early when `sigma_r` was already fixed in `fit`, so `opal_update(tuned, data = ...)` silently resets `sigma_r` to the model default
- **Location:** [tune-sigma-r.R:260-267] (interacting with [opal-lifecycle.R:74-81])
- **Status:** **Verified** (R 4.6.2)
- **Failing input & what happens:**
  The comment on `.opal_sigma_fix()` states: *"`x` with `sigma_R` fixed ... what was estimated or a default becomes a value that `opal_update()` keeps."* However, when `fit` was constructed with default parameters/map/bounds (e.g. `opal_obj(d, model = "opakapaka")` or `model = "baseline"`, where `get_map()` / `opal_baseline_map` already fixes `log_sigma_r`), `position <- which(names(x$fit$opt$par) == "log_sigma_r")` is empty and line 263 (`if (!length(position)) return(x)`) returns before line 267 (`x$configuration$origins[c("parameters", "map", "bounds")] <- "supplied"`).
  - *Reproduction:* Fitting `opal_obj(dA, model = "opakapaka")` (where `origins` are all `"default"` and default `sigma_r = 0.52`) and running `tunedA <- opal_tune_sigma_r(fitA, tolerance = 0.01, check = FALSE)` tunes `sigma_r` to `0.1542`, but leaves `tunedA$configuration$origins` at `"default"`. Calling `laterA <- opal_build(opal_update(tunedA, data = dA_mod))` sees `origins$parameters == "default"`, wipes `parameters` to `NULL`, and resets `exp(laterA$parameters$log_sigma_r)` back to `0.52`.
- **Suggested fix:** Set `x$map$log_sigma_r <- factor(NA)` and `x$configuration$origins[c("parameters", "map", "bounds")] <- "supplied"` before `if (!length(position)) return(x)`.

### 3. `.opal_sigma_search()` overwrites `distance` with `probe$distance` before checking convergence and `.opal_sigma_probe()` checks only endpoints, accepting off-root points and local maxima
- **Location:** [tune-sigma-r.R:156-175] and [tune-sigma-r.R:218-237]
- **Status:** **Verified** (R 4.6.2)
- **Failing input & what happens:**
  1. **Premature settling far outside `tolerance` on curved monotone functions:** On every iteration *after* the probe, line 156 defines `distance <- -fit$change / slope` (anchored at the current `value`). On the iteration *where* `.opal_sigma_probe()` runs, however, line 166 overwrites `distance` with `probe$distance = -mean(change) / probe$slope` (the zero of the wide `±0.05` secant chord, ignoring `fit$change` at `value`) right before line 174 (`if (b_settled && abs(distance) <= tolerance) return(...)`). On a smooth, strictly monotone decreasing function `change(v) = -0.5 * d + 4 * d^2 - 30 * d^3` (`d = v - log(0.5)`, `b_change = 0`, `tolerance = 1e-3`) started at `log(0.6127)`, step 2 lands at `sigma_r = 0.5075` where `probe$distance = -4.66e-5 <= 1e-3`; `.opal_sigma_search()` immediately returns `"settled"` with `log(sigma_r / 0.5) = +0.0149` (**15x `tolerance`**) and `fit$change = -0.0067` (**6.7x `tolerance`**).
  2. **Local maximum returned as `"settled"`:** `.opal_sigma_probe()` checks `change[1] > 0 && change[2] < 0` at `value ± 0.05` without comparing against `fit$change` at `value`. For `change(v) = -200 * (v - log(0.5)) * ((v - log(0.5))^2 - 0.03^2)` started at `log(0.5) - 0.05`, `v = log(0.5)` is a **local maximum** of the objective (`change'(log(0.5)) = +0.18 > 0`, flanked by minima at `log(0.5) ± 0.03`). Step 1 moves `+0.05` (`shortest_step`) onto `log(0.5)`, `.opal_sigma_probe()` evaluates `log(0.5) ± 0.05` (`change = +0.016` and `-0.016`), gets `probe$held = TRUE` and `probe$distance = 0`, and returns the local maximum `0.5` as `"settled"` with no warning.
- **Suggested fix:** Keep `distance <- -fit$change / probe$slope` for the convergence test at line 174 (never let `probe$distance` bypass a non-zero `fit$change` at `value`), and pass `fit$change` into `.opal_sigma_probe()` so `probe$held` also requires `change[1] > fit$change && fit$change > change[2]` (both half-intervals `[value - step, value]` and `[value, value + step]` have negative slope).

---

## Should-fix

### 4. `.opal_sigma_ss3_se()` ignores `check_args$gradient_tolerance` and masks `.opal_bias_point(x)$active` instead of `held`, creating an invalid hybrid Hessian when `held != active`
- **Location:** [tune-sigma-r.R:80-95] and [tune-sigma-r.R:806-808]
- **Status:** **Verified** (R 4.6.2)
- **Failing input & what happens:**
  1. Line 806 calls `.opal_sigma_ss3_se(x, ...)` *before* line 808 runs `.opal_run_check(x, "fit", args$check_args)`, while `x$validation` is `list()`, and does not pass `args$check_args$gradient_tolerance`. Thus `.opal_bias_point(x)` at line 91 always uses default `1e-3`, ignoring both `check_args$gradient_tolerance` and `fit`'s stored gradient tolerance. (Line 368 in `.opal_sigma_first_state()` similarly omits `gradient_tolerance`.)
  2. `.opal_bias_methot_taylor()` drops deviations from `counted` whenever `point$held` is `TRUE` (any outward gradient `> 0` at a bound), so line 89 subtracts `2 * dev_j^2 / sigma_r^2` from `hessian[k, k]`. Line 91, however, masks `hessian` with `point$active` (`held & abs(gradient) > tolerance`), despite the comment `# The parameters of the fit that are held at a bound are left out`. Whenever a deviation is held at a bound with `0 < abs(gradient) <= tolerance`, its penalty is removed from `hessian[k, k]` while its row/column stays in `hessian[!active, !active]` still carrying `opal`'s penalty cross-partial `hessian[k, j] = -2 * dev_j / sigma_r^2` and diagonal `1 / sigma_r^2`.
  - *Reproduction:* On `tune_data()` with `cpue_data$se[21] = 1e6`, `rdev_y[20]` bounded above at `-1.5` (`grad = -7.94`), and `check_args = list(gradient_tolerance = 20)`, `.opal_sigma_ss3_se()` at line 806 uses `1e-3` (`se = 0.1378`), whereas calling `.opal_sigma_ss3_se()` on the returned fit `x2` (which now carries `gradient_tolerance = 20`, so `held = TRUE, active = FALSE`) yields `se = 1.8467` (13x wrong).
- **Suggested fix:** Pass `gradient_tolerance = args$check_args$gradient_tolerance` to `.opal_sigma_ss3_se()` (and `.opal_sigma_first_state()`), and mask `point$held` in line 91 (`active <- append(.opal_bias_point(x, gradient_tolerance)$held, FALSE, after = k - 1L)`), matching `counted` and the comment on line 90.

### 5. `"ss3"` penalizes fixed non-zero deviations in an unestimated block with weight `1` even when that block's likelihood weight is `0` (or `!= 1`)
- **Location:** [tune-sigma-r.R:31-35], [tune-sigma-r.R:49-58], and [bias-adjustment.R:143-146]
- **Status:** **Verified** (R 4.6.2)
- **Failing input & what happens:**
  `.opal_bias_check_formula()` only checks `.opal_bias_refusals()` (`lambda != 1`, priors, shared levels) on blocks with `any(estimated[[key]])`. When `init_rdev_a` is completely fixed in `map` at non-zero values and its penalty is switched off (`data$lambdas$init_rec = 0`, e.g. `weights(cfg, "initial_recruitment", use = FALSE)`), `.opal_bias_check_formula()` accepts the fit, `.opal_sigma_deviations()` includes `!free & dev != 0` from `init_rdev_a` in `counted`, and `.opal_sigma_ss3_slope()` subtracts `0 * penalty(init_rdev_a)` while adding `1 * penalty(init_rdev_a)`.
  - *Reproduction:* `inp <- tune_data(); inp$map$init_rdev_a <- factor(rep(NA, 5)); inp$parameters$init_rdev_a <- c(1.5, -1.5, 1.2, -1.2, 1.0); inp$data$lambdas$init_rec <- 0`. `opal_tune_sigma_r(tune_fit(inp), "ss3")` is not refused and tunes `sigma_r` to `0.969` (vs `0.671` with zero `init_rdev_a`), driven by a block whose likelihood weight is `0`.
- **Suggested fix:** In `.opal_sigma_deviations()` under `"ss3"`, exclude blocks with `lambdas[[block$lambda]] == 0` (or run `.opal_bias_refusals()` on any block that contributes `!free & dev != 0` elements so `lambda != 1` is refused consistently).

### 6. `.opal_sigma_probe()` passes decayed `share` into `.opal_sigma_settle_b()`, leaving up to ~30% of monotonic `b` changes unsettled in 10 refits
- **Location:** [tune-sigma-r.R:161], [tune-sigma-r.R:221], and [tune-sigma-r.R:243-255]
- **Status:** **Verified** (R 4.6.2)
- **Failing input & what happens:**
  Once one poorly informed deviation oscillates during the search, `share` decays to `1/8` and never resets. `.opal_sigma_probe()` passes that `share = 1/8` into `.opal_sigma_settle_b()` at `value ± 0.05`. Because `k = 1` evaluates at `state`'s previous `b` and `k = 2..10` each move only `1/8` of the way, every well-behaved deviation retains `(7/8)^9 = 30.1%` of its `b` lag from `value` when the `k = 1:10` loop terminates (without checking whether `b` settled). On a nearly flat/uninformed surface, that residual lag steepens `probe$slope` and shrinks `probe_se`.
  - *Reproduction:* Calling `.opal_sigma_search()` on an uninformed model (true slope `-0.005`, `n = 100`, true `SE = 1.0 > 0.5`) with one oscillating `b` component (`max(0.1 - 3 * b, 0)`) and one lagging component (`-0.25 * (v - b_lag)`) drives `share` to `1/8` and biases `probe_se` down from `1.000` to `0.749` (and below `0.5` — falsely returning `"settled"` — when the lag coupling is `-0.6`).
- **Suggested fix:** Start `.opal_sigma_settle_b()` with `share = 1` on its first refit at the new `v = value ± step` (so non-oscillating deviations take the full step to `v`'s adjustment, and `.opal_sigma_share()` inside `.opal_sigma_settle_b()` then halves `share` only if `b` oscillates there), or carry `share` only after that initial full update.

### 7. `.opal_inform_sigma_r_estimated()` advises `opal_tune_sigma_r()` on models that `opal_tune_sigma_r()` always refuses
- **Location:** [tune-sigma-r.R:523-533]
- **Status:** **Verified** (R 4.6.2)
- **Failing input & what happens:**
  Unlike `.opal_setup_text_bias_adjustment()` ([bias-adjustment.R:770]), `.opal_inform_sigma_r_estimated()` advises *"Estimate the deviations as random effects, or fix `sigma_r`, fit, and let `opal_tune_sigma_r()` find it"* without checking whether `opal_tune_sigma_r()` can run on the model once `sigma_r` is fixed.
  - *Reproduction:* On `opal_obj(inp$data, inp$parameters, inp$map, random = "rdev_y")` with `log_sigma_r` and `init_rdev_a` as fixed effects (tested in [test-tune-sigma-r-messages.R:24]), `opal_fit()` emits that exact advice; following it (`fix sigma_r`, refit, call `opal_tune_sigma_r()`) immediately fails with `opal_bias_adjust_random`. The same dead-end advice is given on models with shared seasonal deviations (`opal_bias_adjust_shared`), priors on deviations, or `lambdas$rec = 0` (where a zero-lambda block does not pull `sigma_r` down at all).
- **Suggested fix:** Require `lambdas[[block$lambda]] > 0` for a block to trigger `fit_sigma_r_estimated`, and check `.opal_bias_random(x)` and `.opal_bias_refusals()` before including `"or fix sigma_r, fit, and let opal_tune_sigma_r() find it"` in the advice.

### 8. Invalid `...` refit arguments are caught as `opal_tune_sigma_r_no_estimate` with advice `"Try another start."`
- **Location:** [tune-sigma-r.R:330-332], [tune-sigma-r.R:436-445], and [bias-adjustment.R:353-376]
- **Status:** **Verified** (R 4.6.2)
- **Failing input & what happens:**
  `.opal_bias_check_args()` validates `check` and `check_args` up front, but does not validate unknown `...` argument names or `n_passes`, `newton_steps`, `verbose`, and `control`. Because `.opal_sigma_refit()` catches all errors from `do.call(.opal_bias_refit, ...)`, a caller typo such as `opal_tune_sigma_r(tune_base(), iter_max = 100)` or `n_passes = 0` raises `opal_tune_sigma_r_failed` / `opal_tune_sigma_r_no_estimate`:
  `opal_tune_sigma_r(): no estimate of sigma_r with method "update". Refit 1, with sigma_r = 0.6: the refit stopped with an error: unused argument (iter_max = 100). Try another start.`
- **Suggested fix:** Check `names(args)` against `c("control", "n_passes", "newton_steps", "check", "check_args", "verbose")` and validate `n_passes`, `newton_steps`, `verbose`, and `control` in `.opal_bias_check_args()` before the first refit, raising `bias_adjust_argument`.

---

## Nit

### 9. `.opal_sigma_phases()` drops valid multi-phase plans to `NULL` when `log_sigma_r` was alone in phase 1
- **Location:** [tune-sigma-r.R:276-296]
- **Status:** **Verified** (R 4.6.2)
- **Failing input & what happens:**
  In cumulative form, line 291 (`used <- sort(unique(c(1, unlist(phases, use.names = FALSE))))`) always keeps `1` in `used`, even when every remaining estimated parameter was explicitly assigned to phases `>= 2`. On `tune_data()` with `init_rdev_a` fixed and `phases = list(log_sigma_r = 1, log_B0 = 2, rdev_y = rep(3, 30))` (or explicit `list(list(log_B0 = FALSE, rdev_y = rep(FALSE, 30)), list(rdev_y = rep(FALSE, 30)), list())`), `.opal_sigma_fix()` leaves phases numbered `2, 3` (or keeps an empty explicit phase 1), `.opal_phase_sets()` errors, and `.opal_sigma_fix()` sets `x$phases <- NULL` instead of preserving the 2-phase `log_B0 -> rdev_y` plan.
- **Suggested fix:** Include `1` in `used` only when at least one remaining estimated parameter is omitted from cumulative `phases`, and drop empty phase sets in explicit `phases`.

### 10. Two assertions in `tests/testthat/` would pass with the behavior they describe reverted
- **Location:** [test-tune-sigma-r-messages.R:54-55] and [test-tune-sigma-r-search.R:70-77]
- **Status:** **Verified** (R 4.6.2)
- **Failing input & what happens:**
  1. [test-tune-sigma-r-messages.R:54-55] comments `# The configured object's names and tables still describe the result`, but only asserts `nrow(opal_estimates(tuned)) == length(tuned$fit$opt$par)`. If `tuned$configuration$setup` were wiped to `NULL`, `opal_estimates()` would fall back to engine names ([opal-names.R:279-280]) with the exact same `nrow` and the test would still pass.
  2. [test-tune-sigma-r-search.R:70-77] tests `sides` in `list(c(-1, -1), c(1, 1), c(-1, 1))`, all of which have `probe$slope >= 0` (`0`, `0`, `+0.6`) and exit at line 163 (`probe$slope >= 0`), never exercising `probe$held` (`change[1] > 0 && change[2] < 0`) inside `.opal_sigma_search()` when `probe$slope < 0`.
- **Suggested fix:** Also assert `"B0" %in% est$label` in `test-tune-sigma-r-messages.R:55`, and use `list(c(-1, -2), c(2, 1), c(-1, 1))` in `test-tune-sigma-r-search.R:71`.

### 11. Minor diagnostic/warning wording and `opal_profile()` `prior_mapped_only` edge cases
- **Location:** [tune-sigma-r.R:479-497] and [tune-sigma-r.R:70-74,536-541]
- **Status:** **Plausible** (verified from code structure)
- **Details:**
  - When refit $k > 1$ or a probe refit fails, `condition$last_fit` holds the last *successful* refit, whereas `sigma_r_tuning$note` says ``"`sigma_r` is fixed at the last value tried"``.
  - `.opal_sigma_warn_several()` (`paste(format(signif(away, 3)), collapse = ", ")`) can emit duplicate rounded values and always uses singular `"the refit at %s"`.
  - If `fit` is a conditional fit extracted from `opal_profile()` with `prior_mapped_only = TRUE` and `sigma_r` fixed, `opal_profile()` ([opal-sensitivity.R:71]) has already set `attr(data$priors, "opal_mapped_only_resolved") <- TRUE` with `lambda = 0` on `log_sigma_r`, so `.opal_sigma_free()` and `.opal_inform_sigma_r_prior()` treat the prior on `sigma_r` as absent.
- **Suggested fix:** Say `"at the last value that succeeded"` in `.opal_sigma_last_fit()`, deduplicate `format(signif(away, 3))` with singular/plural phrasing in `.opal_sigma_warn_several()`, and document or guard pre-resolved `prior_mapped_only` priors.

---

## Design Questions

1. **What should `tuned$parameters` hold ([tune-sigma-r.R:308-325])?**
   `opal_bias_adjust()` leaves `x$parameters` at `fit$parameters` (the configured starting values), whereas `.opal_sigma_start()` sets `new$parameters <- x$fit$parameters` before each refit, leaving `tuned$parameters` at the *penultimate* refit's optimum shifted to the final `sigma_r` (neither `fit$parameters` nor `tuned$fit$parameters`). Would `tuned$fit$parameters` (or `fit$parameters` with `log_sigma_r` updated) be cleaner and avoid leaving `diagnostics$optimisation$start` on the final object?
2. **Prior curvature vs data information in `approximate_se` under `"ss3"` ([tune-sigma-r.R:101,515-520,605-610]):**
   Under `"ss3"`, a prior on `log_sigma_r` enters `g`, so `probe_se <= 0.5` can pass even when the data themselves hold virtually no information on `sigma_r`, while `?opal_tune_sigma_r` describes `approximate_se` under *"How well the data determine it"*. Should the `tune_sigma_r_found` message or help note that under `"ss3"` `approximate_se` (and `se_log_sigma_r`) include any prior on `sigma_r`?

---

## Checked and Found Clean

- **Test suite on R 4.6.2:** `devtools::test(filter = "tune-sigma-r|bias-adjust|spec-301-gate|opal-gate")` with `NOT_CRAN = "true"` passed all 1,118 assertions (`0` failures, `0` warnings, `0` skips).
- **Stock Synthesis (`b2b0b03`) and `r4ss::SS_output()` parity:**
  - Verified against `SS_popdyn.tpl` (lines 29–62, `sd_offset_rec = sum(biasadj) * sd_offset` including `recdev_read`) and `SS_objfunc.tpl` (lines 757–767, 886–891): `.opal_sigma_ss3_slope()` accurately removes `opal`'s `rdev_y` and `init_rdev_a` penalties and substitutes `sum(counted$b) * log(sigma_r) + sum(counted$dev^2) / (2 * sigma_r^2)` while retaining `log_sigma_r`'s indirect gradient through `-0.5 * b * sigma_r^2` in `get_initial_numbers()` and `get_recruitment()` and any prior on `log_sigma_r` (including under `prior_mapped_only = TRUE` on ordinary `opal_obj` fits).
  - Verified against `r4ss::SS_output()` (lines 2752–2844): `.opal_sigma_update()` (`sqrt(stats::var(dev) + mean(se^2))`) matches `sqrt_sum_of_components` (`SD_of_devs^2 + mean_SEsquared`) over combined initial-age and recruitment deviations, and is unbiased (`E[var(hat_d) + mean(SE^2)] = sigma_r^2`) for any `n >= 2`.
  - Under the linear-Gaussian model, `1 / sqrt(-2 * n * probe$slope)` in `.opal_sigma_probe()` exactly equals the marginal-likelihood Fisher information `(2 * sum(b^2))^(-1/2)`.
- **Intended behaviors 1–7:** Classed `opal_tune_sigma_r_no_estimate` errors with `method`, `path`, and sealed `last_fit` (`sigma_r = NA_real_`); `opal_tune_sigma_r_no_minimum` / `no_hessian` warnings when SS3's `b`-held Hessian is indefinite or unavailable; step halving (`share`) without loosening `b_enough` (and intentional omission in `opal_bias_adjust()` documented in `?opal_bias_adjust` and `dev/ENGINE-SPEC.md` R35); handling of zero-fixed, non-zero-fixed, and bound-held deviations; recruitment-preserving warm starts clamped to bounds; single-fire `opal_fit_sigma_r_estimated` across `opal_fit()`, `opal_multistart()`, `opal_bias_adjust()`, `opal_profile()`, and `opal_grid()`; and `?opal_tune_sigma_r` configuration round-trip.
- **State, side effects, and engine gate:** Input `fit` is never mutated; `.opal_obj_cache` stays bounded; no options or RNG state are left dirty on error or interruption; `opal_tune_sigma_r` is properly gated for `event_walk` (contract v7) in `R/opal-gate.R` and listed in `tests/testthat/test-spec-301-gate.R`.
