# Code Review: `tmp-444-average-catchability` (`1c0b6fcf..10afa7fa`, issue #444)

Reviewed against `1c0b6fcf` (`302-catchability-unit`) at commit `10afa7fa` using **R 4.6.2**, together with rule R41 and section 8 (R38a) of `ENGINE-SPEC.md` and sections 5.2, 5.12, and 9.4 of `CONFIG-SPEC.md`.  
Existing test filter (`average-catchability|catchability-unit|setup-catalogue|phases|mcmc-v7`) ran with `NOT_CRAN = "true"`: **1,201 passed, 0 failed, 0 warnings, 1 skipped** (`OPAL_EXTENDED_TESTS`). All findings below were reproduced in R 4.6.2.

---

## Blocking

### 1. Holding an uninformed `q` updates `inputs$map` without updating `inputs$phases`, crashing `opal_obj()` on phased models
- **Where:** `average-catchability.R`, `engine-inputs.R`
- **Status:** Verified (R 4.6.2).
- **Failing input & what happens:**
  `.opal_engine_parameters()` builds `inputs$phases` at line 39 of `engine-inputs.R` before `.opal_engine_average_catchability()` runs at line 77. When an estimated catchability has no weighted observations and no active prior (`use = FALSE`, `lambda = 0`, or observations outside the calendar), `.opal_engine_average_catchability()` sets `inputs$map[["log_cpue_q"]][held] <- NA` and emits `setup_average_catchability_held`, leaving `inputs$phases` with non-`NA` entries at `held`. Both cumulative (`parameter_values(phase = ...)`) and explicit (`cfg$phases`) phase specifications pass `opal_setup()` and then crash `opal_obj()`:
  ```r
  cfg <- s301_random(s301_config(
    estimate = c("B0", "catchability", "recruitment_deviation"), rec_lambda = 1))
  cfg <- setting(cfg, "catchability_unit", "uncentred")
  cfg <- weights(cfg, "index", use = FALSE)
  cfg <- priors(cfg, "catchability", prior = "none")
  cfg <- parameter_values(cfg, "catchability", phase = 2)
  cfg <- parameter_values(cfg, "recruitment_deviation", phase = 2)
  opal_obj(opal_setup(cfg, engine = "event_walk"))
  # Error: Invalid phases for `log_cpue_q`: it must be NA exactly where the map fixes an element.
  ```
  With explicit rows in `cfg$phases` for `"catchability"`, `opal_obj()` likewise fails with `Invalid phases[[1]] for 'log_cpue_q': it must be NA exactly where the map fixes an element.` And if the held catchability was the only parameter starting in an intermediate phase (e.g. `B0` in phase 1, uninformed `catchability` in phase 2, `recruitment_deviation` in phase 3), setting `NA` alone leaves non-contiguous phases (`1, 3`).
- **Suggested fix:** When `any(held)` modifies `inputs$map[[name]]`, rebuild `inputs$phases` against the updated `map` (or set `held` positions to `NA` and compact/renumber phases in both cumulative and explicit forms, as `.opal_sigma_phases()` does in `tune-sigma-r.R`, dropping `phases` to `NULL` when only one phase remains).

---

### 2. User bounds on `q` whose `upper / lower` ratio equals the default span (`1e6` in `"uncentred"`, `1e4` in `"centred"`) are silently dropped without `setup_average_catchability_bounds`
- **Where:** `average-catchability.R`
- **Status:** Verified (R 4.6.2).
- **Failing input & what happens:**
  Intended #5 requires `opal_setup()` to report when user-supplied bounds on `q` have no effect in the fit. `.opal_own_bounds()` checks only `abs(q$upper / q$lower / ratio - 1) < 1e-6`, without checking whether `q$lower / 0.001` matches `q$init`, `q$prior_par1`, or the data-derived start rule (contrast `.opal_default_catchability()` in `config-catchability.R`, or `q$origin == "user"`). Any user bounds spanning `1e6` in `"uncentred"` (including natural power-of-10 bounds such as `[1e-6, 1]`, as written in `ac_share()` at `test-average-catchability.R`, or `[1e-9, 1e-3]` intended to cap `q` at `0.001`) or `1e4` in `"centred"` (`[1e-4, 1]` with `average_catchability = "yes"`) are treated as opal's defaults and silently ignored:
  ```r
  cfg <- s301_random(s301_config(
    estimate = c("B0", "catchability", "recruitment_deviation"), rec_lambda = 1))
  cfg <- setting(cfg, "catchability_unit", "uncentred")
  cfg <- parameter_values(cfg, "catchability", lower = 1e-6, upper = 1)
  opal_setup(cfg, engine = "event_walk")$messages$id
  # No "setup_average_catchability_bounds" message emitted; fit ignores [1e-6, 1]
  ```
- **Suggested fix:** Check that `q$origin != "user"` and/or anchor `start <- q$lower / 0.001` against `q$init` / `q$prior_par1` / `.opal_start_by_rule()` as `.opal_default_catchability()` already does in `config-catchability.R` (note: if `q$origin != "user"` is used, keep in mind `init_from()` sets `origin = "user"` while keeping default bounds, which `.opal_default_catchability()` handles via `q$prior_par1` and `.opal_start_by_rule()`).

---

### 3. Phased refits with `start =` (including `opal_multistart()` + `opal_jitter()`) on an already-fitted object use the old fitted `q` instead of the configured `q`
- **Where:** `average-catchability.R`, `opal-lifecycle.R`
- **Status:** Verified (R 4.6.2).
- **Failing input & what happens:**
  In a single-phase fit, `.opal_refit_runtime(x)` (`opal-lifecycle.R`) builds from `.opal_obj_unfitted(x)` so that `opal_fit(fit, start = ...)` and `opal_multistart(fit, starts)` start inner parameters from `x$parameters`, not the old fit's `x$fit$parameters`. In a phased fit, `.opal_phase_model()` calls `.opal_phase_runtime(x, .opal_fit_or(x$fit$parameters, x$parameters), ...)` regardless of whether `start` was supplied (`start$supplied`), and keeps `x$fit` on `early$x`. Because averaged `log_cpue_q` is not in `opal_rtmb(x)$par`, `start` cannot carry `log_cpue_q`, so earlier phases always start (or hold) `log_cpue_q` at the old fitted `q` (and `rdev_est` at the old fitted deviations):
  ```r
  cfg <- s301_random(s301_config(
    estimate = c("B0", "catchability", "recruitment_deviation"), rec_lambda = 1))
  cfg <- setting(cfg, "catchability_unit", "uncentred")
  cfg <- priors(cfg, "catchability", prior = "none")
  cfg <- parameter_values(cfg, "catchability", init = 0.05, phase = 2)
  cfg <- parameter_values(cfg, "recruitment_deviation", phase = 3)
  x <- opal_obj(opal_setup(cfg, engine = "event_walk"))
  fit <- opal_fit(x, check = FALSE)
  starts <- opal_jitter(fit, n = 1, scale = 0.2, around = "start", seed = 1)

  opal_phase_records(opal_fit(x,   start = starts["jitter_1"], check = FALSE))$par[[1]]
  #     log_B0 log_cpue_q
  #   6.134470  -2.995732   (uses configured q = log(0.05))
  opal_phase_records(opal_fit(fit, start = starts["jitter_1"], check = FALSE))$par[[1]]
  #     log_B0 log_cpue_q
  #   7.394132  -6.290584   (uses old fitted q = -6.291, shifting Phase 1 B0 from 461 to 1626)
  ```
- **Suggested fix:** When `start$supplied` is `TRUE` (e.g. `opal_fit(fit, start = ...)` and `opal_multistart()`), pass `.opal_obj_unfitted(x)` (or `x$parameters` when `start$supplied`) into `.opal_phase_model()` so earlier phases use `x$parameters$log_cpue_q` rather than the previous fit's `log_cpue_q`.

---

## Should-fix

### 4. Documentation and `CONFIG-SPEC.md` falsely state that `catchability` with `random = TRUE` is drawn from its prior in `simulate()` (it crashes both with and without a prior)
- **Where:** `opal-config.R`, `opal_config.Rd`, `CONFIG-SPEC.md`, `engine-objective.R`
- **Status:** Verified (R 4.6.2).
- **Failing input & what happens:**
  `opal-config.R` tells users: *"Use it only when catchability is a quantity that varies, with the prior as the distribution that it is drawn from, for example one value for each of several blocks of years: opal then treats it as it treats the recruitment deviations..."*, and `CONFIG-SPEC.md` states *"q is then a random effect like any other (only in the last phase, and drawn by a simulation)"* (whereas `ENGINE-SPEC.md` attributes that simulation behavior to future `#361`). On the `event_walk` engine today, setting `random = TRUE` on `catchability` leaves `inputs$averaged` `NULL`, so `.opal_keep_averaged()` does not unwrap the `simref` on `log_cpue_q`, and `simulate()` fails either way:
  ```r
  cfg <- s301_random(s301_config(
    estimate = c("B0", "catchability", "recruitment_deviation"), rec_lambda = 1))
  cfg <- setting(cfg, "catchability_unit", "uncentred")
  cfg <- priors(cfg, "catchability", prior = "lognormal", par1 = 0.003, par2 = 0.5)
  cfg$parameters$random[cfg$parameters$parameter == "catchability"] <- TRUE
  opal_rtmb(opal_build(opal_obj(opal_setup(cfg, engine = "event_walk"))))$simulate()
  # Error: simulate() cannot draw 'log_cpue_q', random effects that have a prior:
  #        two densities do not say which one to draw from.

  cfg_flat <- priors(cfg, "catchability", prior = "none")
  opal_rtmb(opal_build(opal_obj(opal_setup(cfg_flat, engine = "event_walk"))))$simulate()
  # Error in log_pred[k] <- log_pred[k] + log_q :
  #   incompatible types (from double to environment) in subassignment type fix
  ```
- **Suggested fix:** Either draw non-deviation `simref` parameters from their single prior in `.opal_prior_term()` (and give a clear error when a `random = TRUE` catchability has no prior under `simulate()`), or remove/defer the present-tense simulation claim in `opal_config` help and `CONFIG-SPEC.md` until `#361`.

---

### 5. Copied calls in `setup_average_catchability_bounds` and `setup_average_catchability_held` fail with `setup_share_conflict` when `share` is used, and ignore `lambda_prior == 0`
- **Where:** `average-catchability.R`
- **Status:** Verified (R 4.6.2).
- **Failing inputs & what happens:**
  1. **Shared catchability with differing `init` (`setup_average_catchability_bounds`):** `opal_setup()` accepts two catchability rows `"a"` and `"b"` with `share = "one"`, `init = c(0.002, 0.005)`, `lower = 1e-4`, `upper = 1`, and `prior = "none"`. The message advises:
     `cfg <- priors(cfg, "catchability", version = "a", prior = "lognormal", par1 = 0.002, par2 = 1); cfg <- priors(cfg, "catchability", version = "b", prior = "lognormal", par1 = 0.005, par2 = 1)`.
     Copying and running those calls makes the next `opal_setup()` abort with `opal_setup_share_conflict` (*"The rows sharing 'one' are one estimated parameter, but their priors differ"*).
  2. **Held catchability sharing `share` with an unused version (`setup_average_catchability_held`):** `.opal_catchability_at()` sees only versions in `inputs$versions`. If version `"b"` (`weights(cfg, "index", "b", use = FALSE)`) shares `share = "one"` with an unused version `"unused_v"` in `cfg$parameters`, `setup_average_catchability_held` advises `cfg <- parameter_values(cfg, "catchability", version = "b", estimate = FALSE)`. Running that call leaves `"unused_v"` with `estimate = TRUE`, so the next `opal_setup()` aborts with `opal_setup_share_conflict: Parameter 'catchability' elements sharing 'one' differ in estimate.`
  3. **Global prior weight `lambda_prior == 0` (`weights(cfg, "prior", lambda = 0)` or `use = FALSE`):** Line 98 tests `q$prior == "none" | q$prior_lambda %in% 0` without checking `inputs$options$lambda_prior != 0` (unlike line 63 in `.opal_informed_catchability()`). With `lambda_prior == 0` and `prior = "none"`, it advises `cfg <- priors(...)`, which has zero effect in the fit; once run (or under `preset = "default"`), `nrow(free)` becomes `0` and the message drops the prior advice as if an active prior existed.
- **Suggested fix:** Expand advised `version =` sets across `share` labels in `cfg$parameters` (just as `.opal_fix_calls()` does in `lambdas.R`), emit one `priors()` call per shared parameter using a single `par1` (e.g. first row's `init`), and check `inputs$options$lambda_prior == 0` in `.opal_inform_averaged()` (including `weights(cfg, "prior", use = TRUE, lambda = 1)` if needed).

---

### 6. `.opal_adapter_limits()` refuses the `0.2.0` engine under `average_catchability = "yes"` even when `random = TRUE` on `q` wins or `q` is not estimated
- **Where:** `opal-legacy.R`
- **Status:** Verified (R 4.6.2).
- **Failing input & what happens:**
  Intended #6 states *"`random = TRUE` in the rows of q wins over the setting"*, and `average_catchability` does nothing when no catchability is estimated. `.opal_adapter_limits()` checks only `.opal_average_wanted(cfg) && any(cfg$parameters$random & .opal_setup_effective_estimate(cfg) & cfg$parameters$parameter != "catchability")`, without checking whether any catchability in use is estimated and not already `random = TRUE`:
  ```r
  cfg <- s301_random(s301_config(
    estimate = c("B0", "catchability", "recruitment_deviation"), rec_lambda = 1))
  cfg$parameters$random[cfg$parameters$parameter == "catchability"] <- TRUE
  is.null(opal_setup(setting(cfg, "average_catchability", "no"),  engine = "0.2.0")$inputs) # FALSE
  is.null(opal_setup(setting(cfg, "average_catchability", "yes"), engine = "0.2.0")$inputs) # TRUE!
  ```
  (The test at `test-average-catchability.R` missed this because `only` did not have random `recruitment_deviation`.) Likewise, when catchability is fixed (`estimate = FALSE`) or `cfg$data$indices` has 0 rows, `opal_setup(setting(cfg, "average_catchability", "yes"), engine = "0.2.0")` sets `inputs = NULL` and emits `setup_new_engine_only` even though `event_walk` leaves `averaged = NULL`.
- **Suggested fix:** Require in `.opal_adapter_limits()` that `cfg` also has at least one catchability row in use (`version %in% cfg$version_map$version[cfg$version_map$quantity == "catchability" & cfg$version_map$target %in% cfg$data$indices$index]`) with `estimate %in% TRUE` and `!random`.

---

### 7. `.opal_start_in_bounds()` emits misleading `mcmc_averaged_start` messages for unfitted objects, `init = "random"`, and `lower == upper`
- **Where:** `average-catchability.R`, `opal-mcmc.R`
- **Status:** Verified (R 4.6.2).
- **Failing inputs & what happens:**
  1. **Unfitted `x` starting on its bound:** `cfg <- parameter_values(cfg, "catchability", init = 0.001, lower = 0.001, upper = 0.01)` on an unfitted `x <- opal_obj(opal_setup(cfg, engine = "event_walk"))` causes `opal_mcmc(x)` to emit `"opal_mcmc(): the fitted catchability of 'cpue' is outside its bounds, which the fit does not use..."` even though `x` has no fit and `init` is on (not outside) `lower`.
  2. **`init = "random"`:** `opal_mcmc.R:197` checks `if (is.character(init))`, which is `TRUE` for `init = "random"` (where SparseNUTS ignores `last.par.best` and initializes randomly in `[-2, 2]`), so `opal_mcmc(fit, init = "random")` still claims `"so the chains start just inside"`.
  3. **Equal bounds (`lower == upper`):** `opal_setup()` accepts `parameter_values(cfg, "catchability", init = 1e-3, lower = 1e-3, upper = 1e-3)` with `estimate = TRUE`. In `.opal_start_in_bounds()`, `inside` is `0`, leaving `log_cpue_q` on the bound while emitting `"so the chains start just inside"`, after which Stan fails with `Exception: lub_constrain: lb is -6.90776, but must be less than -6.907755`.
- **Suggested fix:** Gate `.opal_start_in_bounds()` on `identical(init, "auto") || identical(init, "last.par.best")` (not all `is.character(init)`), adapt the wording when `is.null(x$fit$opt)` (*"the starting catchability"* / *"on or outside its bounds"*), and skip/reject `lower == upper` before claiming the start was moved inside.

---

### 8. `.opal_index_residuals()` walks 40,000 Laplace evaluations per flat-prior averaged `q` and mislabels the first observation as an extreme outlier
- **Where:** `engine-objective.R`, `engine-predict.R`
- **Status:** Verified (R 4.6.2). *(Note: `opal_osa()` is still gated behind `#312`, but `.opal_index_residuals()` is already implemented on `event_walk`.)*
- **Failing input & what happens:**
  When `log_cpue_q` is averaged over without an active prior (`prior = "none"` or `lambda = 0`, as in `preset = "legacy"`), the first active observation of each catchability map level has zero prior observations of `q` conditioned on before it (`conditional = integer(0)`). Its marginal predictive density is flat over $(-\infty, \infty)$ (`delta y = 0` at every step), so `.opal_predict_index()` runs `maxit = 10000` Laplace inner solves up and `10000` down in both `coarse` and `fine` (40,000 Laplace solves per index — taking **64.8 s** on the 5-year 3-age toy model `fit8`!) and then marks row 1 (`observed = 1.3`, `predicted = 1.28`) `NA` with the false reason `"could not be calculated: an extreme outlier, or a failure of the integration"`.
- **Suggested fix:** In `.opal_index_residuals()`, identify for each uninformative-prior map level of `log_cpue_q` in `inputs$random` its first weighted index observation; keep that observation in `others` (`conditional` for subsequent observations, since it anchors `q` for rows `2..n`) while excluding it from `k` with a dedicated reason (e.g. `"informs catchability (no prior)"`), avoiding the 40,000-step flat walk.

---

## Nits

### 9. Redundant density test in `test-average-catchability.R` passes even with the branch reverted
- **Where:** `test-average-catchability.R`
- **Status:** Verified.
- **Details:** `density(average)` builds `s301_object(ac_config(average = average))` and calls `.opal_make_tape(x, x$parameters, x$map, random = NULL, silent = TRUE)` directly, bypassing `opal_mcmc()`. Because `x$parameters` and `x$map` do not differ between `"auto"` and `"no"` and `random = NULL` is hard-coded, `expect_identical(density("auto"), density("no"))` still passes if all changes in `R/average-catchability.R` and `R/opal-mcmc.R` are reverted (and lines 515–525 already test `auto$obj$fn` vs `no$obj$fn` through `mcmc_given()`).
- **Suggested fix:** Assert `expect_identical(x$random, c("rdev_est", "log_cpue_q"))` for `"auto"` inside `density()`, or fold the off-origin evaluation (`par + 0.05`) into the `mcmc_given()` test at lines 515–525.

### 10. Minor code cleanups
- **`average-catchability.R`:** `moved <- character()` before `for (name in .opal_averaged(x))` is overwritten on each iteration (`moved <- .opal_catchability_at(...)`) rather than appended (`moved <- c(moved, ...)`).
- **`average-catchability.R`:** Wrapping `inputs$versions$name[values$version[k]]` in `unique()` in `.opal_catchability_at()` guards against duplicate version names if a future catchability form has multiple positions per version.
- **`config-catchability.R`:** In `.opal_migrate_config()`, guard `average_catchability` with `if (!("average_catchability" %in% cfg$settings$setting))` rather than tying it solely to `!("catchability_unit" %in% cfg$settings$setting)`.

---

## Design Questions (non-blocking)

1. **`setup_average_catchability_bounds` under `preset = "default"` never shows the `priors()` hint** (`average-catchability.R`):
   Under `preset = "default"`, `opal_config()` writes a very wide default lognormal prior on `catchability` (`par2 = 5`, 95% range roughly $5.5 \times 10^{-5}$ to $1.8 \times 10^4$ times the start). Because `q$prior != "none"`, `nrow(free)` is `0` for every default-preset user who sets tight bounds (e.g. `parameter_values(cfg, "catchability", lower = 0.001, upper = 0.005)`), so `setup_average_catchability_bounds` only mentions switching `average_catchability` to `"no"` and never mentions tightening the prior with `priors()`. Would it be more helpful to also mention `priors()` when the row still has only the wide default `sd = 5` prior?
2. **`opal_compare()` `"Differ in"` rules table omits `average_catchability`** (`opal-compare-engines.R`):
   `opal_compare(averaged = a, outside = b)` flags the objectives as incomparable (`random effects`) and notes `cpue:catchability` is only a fixed effect in `outside`, while `out$rules` (`"Differ in"`) is empty. Recording whether catchability is averaged in `.opal_rules_of_v7()` would surface the setting difference directly in `print(opal_compare(...))`.

---

## Checked and Found Clean

- **Default & backward compatibility (Intended #1 & #2):** `opal_config()` writes `average_catchability = "auto"` under both `"default"` and `"legacy"` presets; configurations without the `"average_catchability"` row default to `"no"`; format 2 configurations migrate to `catchability_unit = "centred"` + `average_catchability = "auto"` (no averaging); `"centred"` models under `"auto"`, penalised fits (`random = FALSE`), and models whose other random effects are all fixed in the map are bit-for-bit unchanged.
- **Mathematical invariance & `B0` / `q` / SEs (Intended #3 & #4):** Under flat priors on `q`, `"centred"` and `"uncentred"` with `average_catchability = "yes"` / `"auto"` match in objective, `B0`, and `B0` SE (including with estimated `sigma_r`, multiple indices, `by_blocks()`, `by_seasons()`, and `by_mirror()`). `opal_estimates()` reports `q` (`effect = "random"`) with its delta-method SE from `RTMB::sdreport()`'s full joint precision (`diag.cov.random`, incorporating `B0` uncertainty), and `opal_catchability()` and `vulnerable_biomass` in `opal_derived(fit, "outputs")` return exact values and finite SEs.
- **Fixed, shared, mirrored, blocked, and seasonal `q` (Intended #4):** Fixed elements stay at `log(init)` in `map` while remaining free elements average; shared (`share =`), mirrored (`by_mirror()`), blocked (`by_blocks()`), and seasonal (`by_seasons()`) catchabilities map to the right number of distinct levels in `random`, with shared priors counted once.
- **Priors, bounds, and MCMC posteriors (Intended #5):** Active priors on `q` enter `.opal_prior_term()` identically; `x$bounds` excludes averaged `q` for `nlminb()` and `opal_mcmc(laplace = TRUE)` while `inputs$averaged_bounds` restores exact element-level bounds (in map-level order, including with shared and partially fixed elements) for joint `opal_mcmc(laplace = FALSE)` and `.opal_check_draws()`.
- **Phases on fresh objects, `simulate()`, profiles, grids, `init_from()`, `opal_update()`, and serialization (Intended #6):** On unfitted objects, `.opal_phase_model()` and `.opal_phase_last_start()` estimate `q` unbounded in earlier phases and seed the Laplace inner start of the final phase from the previous phase's `q`; `simulate()` preserves averaged `q` with or without a prior; `opal_profile()` refuses averaged `q` with actionable `"no"` advice and profiles `B0` cleanly (including when `B0` is the sole fixed effect, via `.opal_attach_start()`); `opal_grid()` handles both estimated and all-random scenarios; `init_from()` converts fitted `q` across units; `opal_update()` refuses model-changing arguments on v7 while allowing `outputs` and `phases`; and `opal_save()` / `opal_read(rebuild = TRUE)` round-trip `averaged` and `averaged_bounds` intact.
