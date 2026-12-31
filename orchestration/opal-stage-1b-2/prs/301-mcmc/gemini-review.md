# Code Review: `tmp-301-mcmc` at `ea1e15b6`

Reviewed against `4802247b..91f34d61` and `fa675e97..ea1e15b6` (judging the tree at `ea1e15b6`), `dev/DESIGN.md` (§2, §6, §7) and `dev/ENGINE-SPEC.md` (R1–R9, R33, R35, R44, R45, R52, R55, R62), using R 4.6.2 with `renv.lock` packages (`RTMB` 2.0, `TMB` 1.9.25, `SparseNUTS` 1.0.2, `StanEstimators` 0.4.0, `posterior` 1.8.1).

---

## Blocking

### 1. `length(x$random)` instead of `.opal_obj_has_random(x)` breaks joint MCMC checks, `opal_posterior()`, and `laplace = TRUE` when a `random = TRUE` block has all elements fixed
- **Where**: opal-mcmc.R:165-170, opal-mcmc.R:270, opal-mcmc.R:315-319, opal-lifecycle.R:1190-1192, opal-validation.R:391-393
- **Status**: `verified` (both `event_walk` and `0.2.0` engines)
- **Failing input & what happens**:
  ```r
  cfg <- parameter_values(s301_random(mcmc_config()), "recruitment_deviation", estimate = FALSE)
  x <- opal_fit(opal_obj(opal_setup(cfg, engine = "event_walk")))
  y <- opal_mcmc(x, num_samples = 20, num_warmup = 20, chains = 2, cores = 1, seed = 1)
  opal_posterior(y)
  opal_mcmc(x, laplace = TRUE, metric = "unit", chains = 1, cores = 1, seed = 1)
  ```
  When a parameter block has `random = TRUE` but all of its elements are fixed (`estimate = FALSE`), `x$random` still contains `"rdev_est"` (or `"rdev_y"` on `0.2.0`) while TMB drops it from `object$env$random` (`NULL`) and `.opal_obj_has_random(x)` is `FALSE`. Because `names(obj$par)` equals `names(obj$env$last.par.best)`, `.opal_attach_mcmc()` records `parameter_scope = "active"`. Three failures follow:
  1. **Joint sampling (`laplace = FALSE`)**: `opal_check(y, "mcmc")` skips `.opal_check_draws()`, always sets `passes = FALSE`, and emits the false warning *"The biology of the draws was not checked: they lack the random effects, such as recruitment deviations, as with laplace = TRUE. Sample with laplace = FALSE to check it"* (also a regression on `engine = "0.2.0"`, which previously ran `.opal_check_draws()`).
  2. **`opal_posterior(y)`**: stops with `"Biological posterior analysis requires complete joint draws, including random effects."` even though all free parameters were jointly sampled.
  3. **`laplace = TRUE, metric = "unit"`**: crashes *before* `tryCatch` in `.opal_laplace_run()` at `env$last.par.best[-env$random]` (`-NULL`) with an uncaught `Error in -env$random : invalid argument to unary operator`.
  (In addition, opal-mcmc.R:169-172 builds a redundant second tape when `object` already has `random = NULL`.)
- **Suggested fix**: Replace `length(x$random)` with `.opal_obj_has_random(x)` in `opal_mcmc()`, `.opal_check_laplace_metric()`, `.opal_laplace_run()`, `opal_check()`, and `.opal_posterior_context()` (see also Finding 5 for `laplace = TRUE` when `!.opal_obj_has_random(x)`).

---

### 2. `opal_posterior()` silently turns non-finite (`NaN`) outputs at the first selected draw into `NA` instead of stopping
- **Where**: opal-posterior.R:140-155 (with opal-outputs.R:329-330 and opal-posterior.R:93-99)
- **Status**: `verified`
- **Failing input & what happens**:
  ```r
  x <- s301_object(mcmc_config(random = TRUE))
  draws <- mcmc_draws(x, n = 5L, sd = 0.1)
  draws[1, "rdev_est[2]"] <- 800
  y <- opal_posterior(mcmc_attach(x, draws), "dynamic_depletion")
  opal_derived(y, "posterior")$reports[, c("year", "mean", "sd", "q0.5")]
  ```
  `.opal_draw_outputs()` constructs `table` at `context$values[1L, ]` via `.opal_output_table()`, which runs `.opal_output_no_nan()` and replaces *every* `NaN` with `NA_real_` in `table$value` (not only the `0 / 0` depletion of a non-spawning partition). In the draw loop, `wrong <- which(!is.finite(value) & !(is.na(value) & is.na(table$value)))` then excuses any cell where `table$value` was `NA` at draw 1. Here `exp(800)` overflows both fished and unfished spawning output from 2004 onward, giving `Inf / Inf = NaN` in `dynamic_depletion`; instead of stopping with `"Invalid report at retained draw 1: dynamic_depletion"` (as happens when `draws[3, "rdev_est[2]"] <- 800`), `opal_posterior()` succeeds and writes `NA` for `mean`, `sd`, and all quantiles in years 2004–2006. (test-mcmc-draws-v7.R:197-198 only corrupted draw 3, and included `spawning_biomass`, which overflows to `+Inf` before `NaN`.)
- **Suggested fix**: Determine structural `NA` positions from model structure rather than from `is.na(table$value)` at draw 1 — e.g., in `.opal_output_value()` (or a helper for `static_depletion` and `dynamic_depletion`), map only finite `0 / 0` (`spawning == 0 & unfished == 0`, i.e., a partition that does not spawn) to `NA_real_`, leaving `Inf / Inf` and `NaN` inputs as `NaN` so `!is.finite(value) & !(is.na(value) & !is.nan(value))` catches non-finite values at every draw including draw 1.

---

### 3. `opal_attach_mcmc()` accepts `opal_mcmc` draws from a 0.2.0 `opal_fit` onto an `event_walk` object and overwrites their bias adjustment
- **Where**: opal-mcmc.R:360-366, opal-mcmc.R:43-46
- **Status**: `verified`
- **Failing input & what happens**:
  ```r
  cfg_old <- s301_config(estimate = c("B0", "catchability"))
  x6 <- opal_mcmc(s301_fit(s301_object(cfg_old, engine = "0.2.0")),
                  sampler = mock_opal_sampler, check = FALSE)
  fit6 <- opal_fit(x6$data, opal_rtmb(x6, fresh = TRUE), x6$fit$opt, mcmc = x6$mcmc)

  cfg_new <- within(cfg_old, data$catch$value[1] <- 99)
  x7 <- s301_object(cfg_new, engine = "event_walk")
  y7 <- opal_attach_mcmc(x7, fit6$mcmc, check = FALSE)
  ```
  An `opal_mcmc` stored on a legacy `0.2.0` `opal_fit` (opal-fit.R:418-437, opal-fit.R:708-712) has class `"opal_mcmc"`, `target_id = NULL`, and `bias_adjustment = NULL`. Because `.opal_check_draws_owner()` returns `invisible()` whenever `is.null(mcmc$target_id)`, `opal_attach_mcmc()` accepts `fit6$mcmc` onto `x7` (different engine and different catch data) and stamps `x7`'s `bias_adjustment` and `target_id` onto it, violating Intended #2 (*"Draws of another model, or of the other engine, are refused"*).
- **Suggested fix**: Only allow `is.null(mcmc$target_id)` on `0.2.0` targets:
  ```r
  .opal_check_draws_owner <- function(x, mcmc) {
    if (!inherits(mcmc, "opal_mcmc")) return(invisible())
    if (.opal_is_v7(x)) {
      if (identical(mcmc$target_id, x$identity$target) && !is.null(mcmc$bias_adjustment)) {
        return(invisible())
      }
    } else if (is.null(mcmc$bias_adjustment)) {
      return(invisible())
    }
    .opal_abort("mcmc_other_model", ...)
  }
  ```
  (Draws passed through `opal_as_tmbfit()` have class `"tmbfit"`, not `"opal_mcmc"`, so the documented `tmbfit` behaviour is preserved.)

---

## Should-Fix

### 4. `opal_mcmc(x, chains = 1)` without `cores = 1` keeps `cores = 4L`, failing `.opal_check_installed()` under `load_all()` and spawning a worker process for one chain
- **Where**: opal-mcmc.R:159-164, opal-mcmc.R:252-266
- **Status**: `verified`
- **Failing input & what happens**:
  ```r
  # With opal loaded via pkgload::load_all() (or differing from .libPaths()):
  opal_mcmc(s301_object(mcmc_config()), chains = 1, seed = 1)
  ```
  `args` starts with `chains = 4L, cores = 4L` before `modifyList(..., supplied)`, so `.opal_snuts_counts()`'s `args$cores <- args$cores %||% args$chains %||% 4L` only acts when `cores = NULL` is explicitly passed (unlike `SparseNUTS::sample_snuts()`, where `cores = chains`). Passing `chains = 1` leaves `args$cores == 4L`:
  1. On `event_walk` under `load_all()`, `.opal_check_installed(4L)` stops with `opal_mcmc_installed_opal` (*"with more than one core each chain runs in an R process..."*) even though only one chain was requested.
  2. When `opal` is installed (both engines), `StanEstimators::stan_sample()` sets `eval_standalone = (parallel_chains > 1)` (`4 > 1`), serialising the workspace and launching a `callr::r_bg()` subprocess for a single chain.
  Verified in R 4.6.2 on `engine = "0.2.0"` that `chains = 1, cores = 1` and `chains = 1, cores = 4` with `seed = 42` produce bit-for-bit identical draws (`identical(d1, d4)` is `TRUE`), so matching `cores` to `chains` when `cores` is omitted does not alter `0.2.0` draws (Intended #8).
- **Suggested fix**: Set `cores = NULL` in the initial `modifyList()` defaults so `.opal_snuts_counts()` resolves `args$cores <- args$cores %||% args$chains` (still `4L` when `chains` defaults to `4L`, and `1L` when `chains = 1`), or clamp `args$cores <- min(args$cores, args$chains)` when `is.null(supplied$cores)`.

---

### 5. Misleading errors/warnings and unbounded internal optimisation under `laplace = TRUE` edge cases
- **Where**: opal-mcmc.R:165-185, opal-mcmc.R:269-278, opal-mcmc.R:314-324, opal-sensitivity.R:591-595
- **Status**: `verified`
- **Failing inputs & what happens**:
  1. **Model estimating only random effects + `laplace = TRUE`**:
     ```r
     cfg <- parameter_values(s301_random(mcmc_config()), "B0", estimate = FALSE)
     cfg <- parameter_values(cfg, "catchability", estimate = FALSE)
     x <- s301_object(cfg) # 5 random deviations free; opal_fit(x) and joint opal_mcmc(x) succeed
     opal_mcmc(x, laplace = TRUE, metric = "unit", cores = 1, seed = 1)
     ```
     `object$par` is empty, so line 181 throws `opal_mcmc_nothing_estimated` (*"nothing is estimated in this model, so it has no posterior"*), which is false; and in `opal_grid_mcmc(grid, laplace = TRUE, metric = "unit")`, catching `opal_mcmc_nothing_estimated` silently skips the scenario as a fixed-parameter model instead of stopping.
  2. **Model with no random effects + `laplace = TRUE`**:
     ```r
     xf <- s301_object(s301_config(estimate = c("B0", "catchability")))
     opal_mcmc(xf, laplace = TRUE, metric = "unit", chains = 1, cores = 1, num_warmup = 20, num_samples = 5, seed = 1)
     opal_mcmc(xf, laplace = TRUE, chains = 1, cores = 1, num_warmup = 20, num_samples = 5, seed = 1)
     ```
     With `metric = "unit"`, instead of stopping before sampling, it fails inside `SparseNUTS`, records an `"error"` in `mcmc_history`, and warns (`No random effects found so laplace=TRUE fails, set to FALSE`). With default `metric = "stan"`, `SparseNUTS` silently sets `laplace <- FALSE`, runs fixed-effect NUTS, and stores `settings$laplace == TRUE`.
  3. **Bounded model + `laplace = TRUE, metric = "unit", skip_optimization = FALSE`**:
     ```r
     cfg_b <- parameter_values(s301_random(mcmc_config()), "B0", lower = 1100, upper = 2000, init = 1200)
     xb <- s301_fit(s301_object(cfg_b)) # fitted log_B0 = 7.003065 (at lower bound)
     yb <- opal_mcmc(xb, laplace = TRUE, metric = "unit", skip_optimization = FALSE,
                     chains = 1, cores = 1, num_warmup = 20, num_samples = 10, seed = 1, check = FALSE)
     yb$mcmc$mle$est # log_B0 = 6.840774 < lower bound 7.003065
     ```
     `.opal_check_laplace_metric()` returns early for `metric = "unit"`, while `.opal_laplace_run()` leaves `laplace = TRUE` when `skip_optimization = FALSE`. `SparseNUTS` then runs unconstrained `nlminb(par, fn, gr)` ignoring `bounds`, moving `mle$est` and `inits` outside `[lower, upper]`.
- **Suggested fix**:
  - Test `mcmc_nothing_estimated` on `!length(object$env$last.par.best)`, and when `isTRUE(args$laplace)` without active random effects (`!.opal_obj_has_random(x)`) or without active fixed effects (`!length(object$par)`), stop before sampling with a distinct classed error (not `mcmc_nothing_estimated`).
  - In `.opal_check_laplace_metric()`, also refuse `isTRUE(args$laplace) && !isTRUE(args$skip_optimization)` when `any(is.finite(c(bounds$lower, bounds$upper)))`, even for `metric = "unit"`.

---

### 6. `.opal_warn_tempered(x)` fires before argument validation and before `mcmc_nothing_estimated`
- **Where**: opal-mcmc.R:146-185, opal-sensitivity.R:590-595
- **Status**: `verified`
- **Failing input & what happens**:
  ```r
  fixed_w <- weights(s301_config(estimate = character()), "index", lambda = 0.5)
  grid <- opal_grid(s301_object(mcmc_config()), list(fixed = fixed_w, base = mcmc_config()))
  opal_grid_mcmc(grid, sampler = mock_opal_sampler, seed = 1)
  ```
  `.opal_warn_tempered(x)` runs at line 148, before argument checks and before `mcmc_nothing_estimated` (unlike `.opal_at_bounds_warning()` and `.opal_warn_bias_below_one()` at lines 202–212, placed after validation per `#328`). On `grid`, scenario `'fixed'` first warns *"Likelihood/prior lambdas other than 1 temper the posterior: those of index 'cpue'"* and immediately reports *"nothing is estimated in the scenario 'fixed', so it has no posterior and is not sampled"* (and under `options(warn = 2)` aborts the grid). Likewise `opal_mcmc(..., chains = 0)` warns about tempering before rejecting `chains = 0`.
- **Suggested fix**: Move `.opal_warn_tempered(x)` down to line 201, after `mcmc_nothing_estimated` and all argument/metric/install checks.

---

## Nit

### 7. Two error messages suggest calls that fail or lack required arguments when copied
- **Where**: opal-gate.R:129, opal-mcmc.R:153-154
- **Status**: `verified`
- **Failing input & what happens**:
  1. On an unsampled `event_walk` object (`x <- s301_object(mcmc_config())`), `opal_as_tmbfit(x)` advises `"Give it the draws alone: opal_as_tmbfit(x$mcmc)."`, and running `opal_as_tmbfit(x$mcmc)` fails with `` `x` must be an `opal_fit` or `opal_mcmc`. ``
  2. `opal_mcmc(x, lower = 0)` advises `"change bounds with parameter_values(lower = , upper = ) and set the model up again."`, omitting the required `cfg` and `parameter` arguments (contrast opal-mcmc.R:293-294: `"parameter_values(cfg, ..., lower = , upper = ), then make a new object with opal_setup() and opal_obj()"`).
- **Suggested fix**: When `objects[[1L]]$mcmc` is `NULL`, have `.opal_gate_instead("opal_as_tmbfit")` mention sampling with `x <- opal_mcmc(x)` before `opal_as_tmbfit(x$mcmc)`, and align line 154 with line 293.

---

### 8. Test gaps in `.opal_laplace_run()` compression assertions and `local_mocked_bindings()` package argument
- **Where**: test-mcmc-v7.R:180-192, test-mcmc-processes-v7.R:56-66
- **Status**: `verified`
- **Failing input & what happens**:
  1. `test-mcmc-v7.R` checks `.opal_compressed(now)()` on a standalone closure, then checks `!identical(body(run$obj$fn), body(runtime$fn))` on `.opal_laplace_run()` without verifying that `run$obj$fn()` and `run$obj$gr()` themselves execute with `tmbad.sparse_hessian_compress == 1L` and restore `0L` if `gr()` throws.
  2. `test-mcmc-processes-v7.R:57` calls `local_mocked_bindings(.opal_adreport_outputs = ...)` without `.package = "opal"`. Because lines 24–54 of that file skip unless `opal` is loaded from an installed library (not `pkgload`), running `testthat::test_file("tests/testthat/test-mcmc-processes-v7.R")` directly against an installed `opal` fails at line 57 with `No packages loaded with pkgload`.
- **Suggested fix**: Pass `.package = "opal"` to `local_mocked_bindings()`, and pass a mock `object` into `.opal_laplace_run()` whose `fn` and `gr` assert `TMB::config(DLL = "RTMB")$tmbad.sparse_hessian_compress == 1L` (and test an error inside `run$obj$gr()`).

---

### 9. Duplicate walk of draw 1 in `.opal_draw_outputs()` and manual index rebuild in `.opal_tempered_terms()`
- **Where**: opal-posterior.R:144-148, lambdas.R:251-254
- **Status**: `verified`
- **What happens**:
  1. `.opal_draw_outputs()` evaluates `context$walk(context$values[1L, ])` at line 144 to build `table` and immediately evaluates it again at `i = 1L` in line 147 (`0.2.0` reuses `first` at line 77).
  2. `.opal_tempered_terms()` recomputes within-block indices via `stats::ave(seq_along(labels$block), labels$block, FUN = seq_along)` although `.opal_fit_elements()` already supplies `labels$position` (after `labels[!is.na(labels$position), ]`, as in opal-mcmc.R:439-441).
- **Suggested fix**: Reuse `first <- context$walk(context$values[1L, ])` for `i == 1L`, and match `.opal_key(priors$parameter, priors$position)` against `.opal_key(labels$block, labels$position)` on `labels[!is.na(labels$position), ]`.

---

## Design Questions (Non-Blocking)

1. **Tape vs plain-number boundary when the taped walk *passes* near `catch_tolerance`** (opal-validation.R:421-436, ENGINE-SPEC.md:1761-1765):
   `.opal_draw_functions_v7()` re-checks in plain numbers only when `judge(walk)` fails or errors. Because `catch_not_taken / pmax(1, catch)` on the tape can differ from plain numbers by small rounding (`~1e-12` to `3e-6` of a tiny unharvested remainder, as noted at opal-mcmc.R:401-403), a draw just above `catch_tolerance` in plain numbers can sit just below `catch_tolerance` on the tape and pass without falling back to `plain`. Would screening the tape with a slightly tighter margin (e.g. `0.99 * catch_tolerance`) before deciding via `judge(plain)` at `catch_tolerance` better uphold R55?
2. **Working-directory `.Rprofile` resetting `.libPaths()` in parallel chain workers** (opal-mcmc.R:334-345):
   `.opal_check_installed()` checks `.libPaths()` in the parent R session. When the working directory has an `renv` `.Rprofile`, `StanEstimators`'s `callr::r_bg()` worker executes `.Rprofile` on startup and overwrites `.libPaths()`, so a custom library prepended in the parent session disappears in the worker and triggers `opal_mcmc_chains_failed` (reproduced when testing an installed build in a temporary library from inside the repo root). Worth noting in `opal_mcmc_chains_failed` when `file.exists(".Rprofile")`?

---

## Checked and Found Clean

- **Target density, bounds, priors, weights, shared/fixed parameters, and multi-version curves**: Verified on `shared`, `random`, `held`, `parts`, `late`, and `opakapaka` models (test-mcmc-v7.R, test-spec-301-mcmc.R) that joint sampling passes the exact joint objective and gradient (`runtime$env$f`), keeps fixed-effect bounds in tape order, gives random deviations `(-Inf, Inf)`, suppresses `ADREPORT` taping via `object$env$opal_report_outputs(FALSE)` when workers retape, and matches analytical/quadrature posteriors. Verified `#410` (lambdas.R:221-266) on both engines so inactive priors (such as zero-weight dispersion priors on fleets without compositions) and weights on fixed parameters do not warn.
- **Draw provenance, bias adjustment, profile points, `opal_update()`, and `opal_save()`/`opal_read()`**: Verified that `x$mcmc` stores `bias_adjustment` (`recruitment` and `initial`), preserves it on re-attach, and applies `.opal_draw_inputs(x)` in both `opal_check(scope = "mcmc")` and `opal_posterior()`; refuses `v7` draws on `0.2.0` and across modified `v7` models; preserves fit-scoped `derived` analyses (`profile`, `outputs`) while dropping draw-scoped ones (`posterior`) on both engines; retains the passing posterior and `derived` when a new run fails or `check = FALSE`; migrates former `rdev_y` names in `.opal_obj_migrate()`; blocks stale engine signatures via `.opal_check_engine_inputs()`; and works end-to-end on conditional profile points (`opal_mcmc()`, `opal_check()`, `opal_posterior()`, `opal_update(outputs = )`, `opal_save()`/`opal_read()`).
- **Taped walk and plain-number fallback**: Verified in R 4.6.2 that `.opal_taped_walk()` tapes `.opal_engine(..., keep_history = TRUE)` once across all draws, handles constant-walk models where no parameter enters `walk` as an `"advector"` (e.g. only `catchability` estimated), reproduces `removal_penalty` on the tape even when taped at a zero-penalty draw, and falls back to plain numbers whenever the taped check fails or errors.
- **`opal_posterior()` R44 output layout**: Verified that `reports` matches the key columns and row order of `opal_derived(fit, "outputs")` (including `0`-row tables when all `adreport = FALSE` and `quantities = NULL`, non-`adreport` rows requested by `quantities`, subset `draws`, custom `probs`, and `parameters$label` matching `opal_estimates()`).
- **TMB compression (`#411`, R8), parallel workers, `0.2.0` parity, and test suite**: Verified `TMB::config(DLL = "RTMB")` restoration after normal completion and errors; installed `opal` into an isolated library and ran test-mcmc-processes-v7.R from an isolated directory (all 15 parallel-chain assertions for `laplace = FALSE`, `laplace = TRUE`, and `.Rprofile` failure passing); verified `.opal_snuts_counts()` (`1e5` -> `100000L`) and `0.2.0` trajectory parity; and ran `devtools::test(filter = "mcmc|posterior|spec-301|opal-gate")` with `NOT_CRAN = "true"` (`PASS 1422 | FAIL 0 | SKIP 4`).
