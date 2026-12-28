# Independent Code Review: `opal` Issue #388 (`8b4d69cf` vs `59bd47ab`)

Reviewed commit `8b4d69cf` (`fork/388-no-standard-errors`) against base `59bd47ab` in a clean detached checkout, with `59bd47ab` checked out in `../opal-before-388` and loaded in separate R 4.6.2 sessions. No pull request text or notes were read; neither checkout was modified.

## Statistical Assessment of Project Lead's Decisions

1. **Withhold all SEs rather than auto-fixing and recomputing (Decision 1):** Statistically sound. Silently conditioning on a parameter changes the statistical model and understates uncertainty relative to the unconstrained specification; requiring an explicit refit makes the conditioning assumption transparent.
2. **A parameter held at a bound removes all SEs even when the full Hessian is positive definite (Decision 2):** Statistically sound. At an inequality-constrained optimum $\hat{\theta} = (\hat{\theta}_{\text{free}}, \theta_{\text{bound}})$, $\nabla_{\text{bound}} \ell(\hat{\theta}) \neq 0$ and the asymptotic distribution is a boundary mixture (Self & Liang 1987; Andrews 1999), not multivariate normal with covariance $H(\hat{\theta})^{-1}$. Inverting the full Hessian folds spurious boundary-parameter cross-terms $H_{\text{ff}}^{-1} H_{\text{fb}} S^{-1} H_{\text{bf}} H_{\text{ff}}^{-1}$ into every correlated free parameter's variance; only after fixing $\theta_{\text{bound}}$ does $H_{\text{ff}}^{-1}$ give valid conditional standard errors.
3. **Judge a user-supplied `sdreport` by the current `opal_check()`, else by its own `pdHess` (Decision 3):** Reasonable for ordinary `RTMB::sdreport()` calls, **except** when `sdreport` was created with `ignore.parm.uncertainty = TRUE` (where `TMB::sdreport()` hardcodes `pdHess = TRUE` without computing any fixed-effect Hessian; see **[B1]**), or when the fit stopped early with a large gradient where `pdHess` is `TRUE` at a non-stationary point (see **[DQ1]**).

---

## Blocking Findings

### [B1] Supplied `sdreport` with `ignore.parm.uncertainty = TRUE` reports `se = 0` for fixed effects and bypasses `not_pd` on unchecked bad fits

* **Location:** [opal-estimates.R:29-31](R/opal-estimates.R), [opal-estimates.R:182-194](R/opal-estimates.R), [opal-estimates.R:227-239](R/opal-estimates.R)
* **Status:** **Verified** (reproduced in R 4.6.2).
* **Concrete input and what happens:** `?opal_estimates` explicitly mentions supplying an `sdreport` created with `ignore.parm.uncertainty = TRUE` (`"(an sdreport you give that was made with ignore.parm.uncertainty = TRUE does not)"`). Inside `RTMB:::sdreport_patch` / `TMB::sdreport`, `ignore.parm.uncertainty = TRUE` sets:
  ```r
  hessian.fixed <- NULL
  pdHess <- TRUE
  Vtheta <- matrix(0, length(par.fixed), length(par.fixed))
  ```
  Two invalid-SE failures follow:
  1. **Checked good fit (`fit_re`):**
     ```r
     x_re <- opal_build(small_opal_object(random = TRUE))
     fit_re <- opal_check(opal_fit(x_re, newton_steps = 0L))
     sdr_ipu <- RTMB::sdreport(opal_rtmb(fit_re), par.fixed = fit_re$fit$opt$par,
                               ignore.parm.uncertainty = TRUE)
     opal_estimates(fit_re, sdreport = sdr_ipu)[, c("label", "effect", "estimate", "se", "se_method")]
     ```
     returns `se = 0.000000` (`se_method = "direct"`, or `"delta"` after multiplying `0 * abs(slope)`) for `log_B0` / `B0` instead of `NA`—reporting zero estimation error when fixed-effect uncertainty was omitted.
  2. **Unchecked non-minimum / indefinite fit (`moved`):**
     ```r
     away <- fit_re$fit$opt; away$par[] <- away$par + 1.5
     away$objective <- as.numeric(opal_rtmb(x_re)$fn(away$par))
     moved <- opal_attach_fit(x_re, away, check = FALSE)
     sdr_moved <- RTMB::sdreport(opal_rtmb(moved), par.fixed = moved$fit$opt$par,
                                 ignore.parm.uncertainty = TRUE)
     opal_estimates(moved, sdreport = sdr_moved)
     ```
     Whereas `opal_estimates(moved)` withholds all 3 SEs with `opal_estimates_hessian`, passing `sdr_moved` sees `sdr_moved$pdHess == TRUE`, emits **no message**, and returns `se = 0.000000` for `log_B0` and ordinary-looking `se = c(0.5998866, 0.6000000)` for `rdev_y[1:2]` at an indefinite non-optimum.
* **Suggested fix:** Detect `ignored_fixed <- length(par) > 0L && is.matrix(sdreport$cov.fixed) && all(sdreport$cov.fixed == 0)` (impossible for any positive-definite inverse Hessian, whose diagonal is strictly positive). When `ignored_fixed` is `TRUE`, keep `se[] <- NA_real_` for fixed effects, and do not accept `sdreport$pdHess` as a positive-definite Hessian check on an unchecked fit (test `.opal_fit_hessian()` as for `sdreport = NULL`, or require a current `opal_check()`).

---

### [B2] `.opal_sdreport_matches()` strips names (`unname()`) and ignores parameter layout, accepting an `sdreport` from another model/fit

* **Location:** [opal-estimates.R:175-180](R/opal-estimates.R), [opal-estimates.R:309-318](R/opal-estimates.R)
* **Status:** **Verified** (reproduced in R 4.6.2).
* **Concrete input and what happens:** `.opal_sdreport_matches()` compares `unname(sdreport$par.fixed)` against `unname(par)` within `tolerance = 1e-6`, discarding `names(sdreport$par.fixed)`, `names(sdreport$par.random)`, and `sdreport$env$parameters`. If a user passes an `sdreport` from another fit of the same vector length whose numerical values coincide within `1e-6` (for example two models attached at starting values, or even estimating *different* parameters), `opal_estimates()` silently stamps the other model's SEs onto this fit:
  ```r
  data_a <- make_opal_fit_data()
  data_a$sel_fa_external <- matrix(1, data_a$n_fishery, data_a$n_age)
  data_a$cpue_data$value <- c(1.005, 0.995)
  pars_a <- make_opal_fit_parameters(data_a)
  pars_a$log_B0 <- 14.52; pars_a$log_cpue_q <- 0; pars_a$log_wf_tau <- c(0, 0)

  # Fit 1: estimates (log_B0, log_cpue_q) -> well-determined, pdHess = TRUE
  map_good <- make_opal_fit_map(pars_a); map_good$log_cpue_q <- NULL
  obj_good <- opal_build(opal_obj(data_a, pars_a, map_good))
  fit_good <- opal_attach_fit(obj_good, list(par = c(log_B0 = 14.52, log_cpue_q = 0),
    objective = as.numeric(opal_rtmb(obj_good)$fn(c(14.52, 0))), convergence = 0L), check = FALSE)
  sdr_good <- RTMB::sdreport(opal_rtmb(fit_good), par.fixed = fit_good$fit$opt$par)

  # Fit 2: estimates (log_B0, log_wf_tau[1]) -> flat parameter, singular Hessian!
  map_flat <- make_opal_fit_map(pars_a); map_flat$log_wf_tau <- factor(c(1, NA))
  obj_flat <- opal_build(opal_obj(data_a, pars_a, map_flat))
  fit_flat <- opal_attach_fit(obj_flat, list(par = c(log_B0 = 14.52, log_wf_tau = 0),
    objective = as.numeric(opal_rtmb(obj_flat)$fn(c(14.52, 0))), convergence = 0L), check = FALSE)

  opal_estimates(fit_flat, sdreport = sdr_good)[, c("label", "estimate", "se")]
  ```
  `opal_estimates(fit_flat)` alone withholds all SEs (`opal_estimates_hessian`), whereas `opal_estimates(fit_flat, sdreport = sdr_good)` silently returns `se = c(35.33394, 0.1581159)`—assigning `log_cpue_q`'s standard error to the completely flat `log_wf_tau`.
* **Suggested fix:** Check `identical(names(sdreport$par.fixed), names(par))`, check `identical(names(sdreport$par.random), names(best[names(best) %in% fit$random]))` when random effects are present, and when `is.environment(sdreport$env) && is.list(sdreport$env$parameters)` verify that `names(sdreport$env$parameters)` and fixed parameter values match `fit$fit$parameters`. Also tighten `tolerance = 1e-6` (for `log_B0 = 15`, `1e-6` relative allows `1.5e-5`, enough to cross a parked bound's gradient sign).

---

## Should-Fix Findings

### [S1] `opal_estimates(fit, cfg)` on a fit without `$configuration$setup` prints the engine-scale bound instead of the table-unit bound

* **Location:** [opal-estimates.R:272-276](R/opal-estimates.R), [opal-lifecycle.R:636-649](R/opal-lifecycle.R), [opal-names.R:365-374](R/opal-names.R)
* **Status:** **Verified** (reproduced in R 4.6.2).
* **Concrete input and what happens:** Read a legacy/unrecorded fit (`opaka_quickstart_fit.rds`, where `fit$configuration$setup` is `NULL`), import its configuration `cfg` via `opal_from_legacy()`, park `log_B0` at its upper bound `8.411625285` (`B0 = 4499.067`), and call `opal_estimates(fit, cfg = cfg)`. The returned table is in `cfg`'s units (`label = "B0"`, `estimate = 4499.06684`), and `.opal_estimates_bound_text()` takes `label` from `table$label` (`B0 (log_B0)`), **but** calls `.opal_table_bounds(fit, at_bounds, digits = 10)` without `cfg`. Because `.opal_named_rows(fit)` returns `NULL` when `is.null(fit$configuration$setup)`, the message prints:
  ```text
  opal_estimates(): a parameter is held at a bound: B0 (log_B0) at its upper bound (engine value 8.411625285). ... Fix it at its bound and refit: with a configuration, parameter_values(..., init = <the bound>, estimate = FALSE)...
  ```
  If the user passes `init = 8.411625285` into `parameter_values(cfg, "B0", ...)`, `B0` is fixed at `8.41` instead of `4499.07`.
* **Suggested fix:** Pass `cfg` (or `names_ctx` already constructed in `.opal_estimates_table()`) into `.opal_estimates_bound_text()` and `.opal_table_bounds()` so bounds are converted to table units whenever either `fit$configuration$setup` or `cfg` names the parameter.

---

### [S2] Equality bounds (`lower == upper`) disagree with `opal_check()` on `"lower"` vs `"upper"`

* **Location:** [opal-estimates.R:267](R/opal-estimates.R) vs [opal-lifecycle.R:613](R/opal-lifecycle.R)
* **Status:** **Verified** (reproduced in R 4.6.2).
* **Concrete input and what happens:** Both `parameter_values()` and `.opal_normalize_bounds()` permit `lower == upper`:
  ```r
  cfg_eq <- parameter_values(spec348_config(), "B0", init = 4000, lower = 4000, upper = 4000)
  fit_eq <- opal_check(spec348_attach(spec348_obj(cfg_eq)))
  opal_estimates(fit_eq)
  ```
  At `B0 = 4000`, `gradient = -9.051 < 0`. `opal_check()`'s `.opal_at_bounds()` uses `ifelse(gradient > 0, "lower", "upper")` and records/warns `B0 (log_B0) at its upper bound (4000 t, engine value 8.29405)`. `.opal_estimates_bound_text()` instead uses `ifelse(abs(value - upper) < abs(value - lower), "upper", "lower")`; because `0 < 0` is `FALSE`, `opal_estimates(fit_eq)` prints `B0 (log_B0) at its lower bound (init = 4000, in t)`, contradicting `opal_check()`.
* **Suggested fix:** Read `side` from `fit$validation$fit$metrics$at_bounds$bound` when the fit check is current, and otherwise from `ifelse(as.vector(sdreport$gradient.fixed)[held] > 0, "lower", "upper")`, matching `.opal_at_bounds()`.

---

### [S3] Four cases where pasting the `estimates_at_bound` refit advice fails as printed

* **Location:** [opal-estimates.R:272-293](R/opal-estimates.R), [opal_estimates.Rd:130-136](man/opal_estimates.Rd)
* **Status:** **Verified** (all four reproduced in R 4.6.2).
* **Concrete inputs and what happens:**
  1. **Shared parameter (`cfg$parameters$share`):** Set `share = "gill"` on `length_comp_theta` for `"Long line A"` and `"1"`, and bound at `1.1`. `opal_estimates()` prints only `Long line A:length_comp_theta (log_lf_tau[1]) at its upper bound (init = 1.1)` without mentioning `shared` (`"1:length_comp_theta"`). Running `parameter_values(cfg, "length_comp_theta", target = "Long line A", init = 1.1, estimate = FALSE)` fails `opal_setup()` with `opal_setup_share_conflict: Parameter 'length_comp_theta' elements sharing 'gill' differ in estimate.`
  2. **Selectivity probability slot rounded to `0` or `1` by `digits = 10`:** Set double-normal `plateau_fraction` bound to `0.99999999999` (valid in `(0, 1)`). `format(..., digits = 10)` prints `(init = 1)`. Pasting `init = 1` into `parameter_values(..., init = 1, estimate = FALSE)` fails `opal_setup()` with `Selectivity 'plateau_fraction' of 'Long line A' is 1; it must be in (0, 1)`.
  3. **Unused factor level in `map` (`opal_update()` path):** On a fitted model where `fit$map$par_sel` is a 6-level factor, setting `map$par_sel[map$par_sel == "1"] <- NA` without `factor()` / `droplevels()` leaves `"1"` in `levels(map$par_sel)`. `RTMB::MakeADFun()` creates a dummy parameter for the unused level (`28` active parameters vs `27` bounds), failing `opal_build()` with `opal_bounds_layout`.
  4. **All fixed parameters at bounds (e.g. 1-parameter model):** On `small_opal_object(FALSE)` with `log_B0` held at `upper = 14.4`, the message advises `Fix it at its bound and refit ...; the standard errors of the others are then valid` (0 other parameters exist), and following the `opal_update()` + `opal_fit()` path crashes inside `stats::nlminb()` with `'d' must be a nonempty numeric (double) vector`.
* **Suggested fix:**
  1. When `table$shared` is non-`NA` on a held row, include the shared label(s) in `.opal_estimates_bound_text()` (e.g. `shared with 1:length_comp_theta`).
  2. Use higher digits (`digits = 17`) whenever `digits = 10` rounds a `"prob"` bound in `(0, 1)` to `"0"` or `"1"` (or a positive `"log"` bound to `"0"`).
  3. Mention `factor()` / `droplevels()` in the `map` instructions (`a map with NA there, dropping unused factor levels with factor()`).
  4. Omit the refit-for-others sentence when `all(held) && !length(fit$random)`.

---

### [S4] `.opal_estimates_sdreport()` silently swallows `.opal_fit_hessian()` errors and falls back to numerical `optimHess` / `pdHess`

* **Location:** [opal-estimates.R:214-239](R/opal-estimates.R), [opal-estimates.R:327-336](R/opal-estimates.R)
* **Status:** **Verified** (by code path & mocked `.opal_fit_hessian` error).
* **Concrete input and what happens:** In `.opal_estimates_sdreport()`, `.opal_fit_hessian(obj, par)` is wrapped in `tryCatch(..., error = function(e) NULL)`. If `obj$he(par)` errors on a nearly flat fixed-effect model (e.g. `no_se_obj(c("log_cpue_q", "log_cpue_omega"))`), `hessian` becomes `NULL`, `RTMB::sdreport()` silently computes a finite-difference `optimHess` (`pdHess = TRUE`), and `.opal_estimates_hessian_pd()` sees `is.null(hessian)` and returns `isTRUE(sdreport$pdHess)` (`TRUE`), showing invalid SEs where `opal_check()` fails (`passes = FALSE`). Likewise, if `opal_check()` itself caught an error (`record$passes == FALSE`, `!is.null(record$error)`, `record$metrics$positive_hessian == NULL`), `.opal_estimates_checked_pd()` returns `NULL` rather than `FALSE`.
* **Suggested fix:** Let `.opal_fit_hessian()` errors propagate out of `.opal_estimates_sdreport()` to `opal_estimates()`'s `tryCatch` (returning `NA` SEs with `opal_estimates_no_se`), and treat a current `fit$validation$fit` with `!is.null(record$error)` as failed rather than `NULL`.

---

### [S5] Six code rules in the diff lack unit-test coverage (mutations survive with 0 test failures)

* **Location:** [test-estimates-no-se.R](tests/testthat/test-estimates-no-se.R), [opal-estimates.R:200-290](R/opal-estimates.R), [opal-object.R:1244-1245](R/opal-object.R)
* **Status:** **Verified** (in-memory mutation testing across `test-estimates-no-se.R`, `test-spec-348-bounds.R`, `test-spec-348-random.R`, `test-outputs-by-name.R`, and `test-converged-at-bounds.R`).
* **Concrete mutations and results:**

  | Rule / Branch | Mutation | Result |
  |---|---|---|
  | Clear fixed `se` on `not_pd` ([opal-estimates.R:200](R/opal-estimates.R)) | `if (any(held))` | Caught (13 failures) |
  | Clear fixed `se` on `any(held)` ([opal-estimates.R:200](R/opal-estimates.R)) | `if (not_pd)` | Caught (6 failures) |
  | Clear `random_se` on `not_pd` ([opal-estimates.R:202](R/opal-estimates.R)) | `if (any(held)) random_se <- NULL` | Caught (1 failure) |
  | **Clear `random_se` on `any(held)` when PD** ([opal-estimates.R:202](R/opal-estimates.R)) | `if (not_pd) random_se <- NULL` | **Survived (0 failures)** |
  | Stored `opal_check()` overrides `sdreport` ([opal-estimates.R:229](R/opal-estimates.R)) | Ignore `checked` | Caught (8 failures) |
  | Stale `opal_check()` ignored ([opal-estimates.R:217](R/opal-estimates.R)) | Ignore `.opal_validation_current()` | Caught (2 failures) |
  | Unchecked supplied `sdreport` uses `pdHess` ([opal-estimates.R:233](R/opal-estimates.R)) | Always `TRUE` | Caught (3 failures) |
  | Free-subblock Hessian on active bound ([opal-estimates.R:237](R/opal-estimates.R)) | Test full `hessian` | Caught (2 failures) |
  | **Weakly active bound kept in Hessian test** ([opal-estimates.R:235](R/opal-estimates.R)) | `active <- held` | **Survived (0 failures)** |
  | **`all(active)` returns `TRUE`** ([opal-estimates.R:236](R/opal-estimates.R)) | Drop `if (all(active)) return(TRUE)` | **Survived (0 failures)** |
  | Suppress `estimates_no_se` when `not_pd` ([opal-estimates.R:249](R/opal-estimates.R)) | Drop `!not_pd` | Caught (1 failure) |
  | **Suppress `estimates_no_se` when `any(held)` & `none`** ([opal-estimates.R:208](R/opal-estimates.R)) | `none` instead of `none && !any(held)` | **Survived (0 failures)** |
  | **`not_pd` clause in `estimates_at_bound` text** ([opal-estimates.R:289](R/opal-estimates.R)) | Drop `if (not_pd)` branch | **Survived (0 failures)** |
  | **`n > 5L` `"and k more"` truncation** ([opal-estimates.R:280](R/opal-estimates.R)) | Drop `if (n > 5L)` | **Survived (0 failures)** |
  | `digits = 10` in bound text ([opal-estimates.R:272](R/opal-estimates.R)) | `digits = 6` | Caught (1 failure) |
  | Exact Hessian passed to `sdreport` ([opal-estimates.R:332](R/opal-estimates.R)) | `hessian.fixed = NULL` | Caught (1 failure) |
  | `.opal_at_fit()` state save/restore ([opal-estimates.R:340](R/opal-estimates.R)) | Skip save/restore | Caught (2 failures) |
  | **`isFALSE(positive_hessian)` in `summary()`** ([opal-object.R:1245](R/opal-object.R)) | `!isTRUE(...)` (differs on `NULL`) | **Survived (0 failures)** |

* **Suggested fix:** Add targeted tests in [test-estimates-no-se.R](tests/testthat/test-estimates-no-se.R) for: (1) a random-effect fit with a fixed parameter held at a bound (`not_pd == FALSE`, verifying random-effect SEs are `NA`); (2) an unchecked fit with a weakly active (`|g| <= 1e-3`) negative-curvature parameter parked at a bound; (3) all fixed parameters strictly active at bounds; (4) `any(held)` when raw `sdreport` has no finite SE (`cov.fixed[] <- NaN`); (5) `expect_match(text, "check the refit with opal_check()", fixed = TRUE)` when `not_pd && any(held)`; (6) `> 5` held parameters (`"and 2 more"`) and `summary()` on an errored `opal_check()` record (`positive_hessian = NULL`).

---

### [S6] `@param sdreport` in `man/opal_estimates.Rd` gives an outdated formula for `sdreport = NULL` and omits `FALSE`

* **Location:** [opal-estimates.R:64-67](R/opal-estimates.R), [opal_estimates.Rd:34-37](man/opal_estimates.Rd)
* **Status:** **Verified** (reproduced in R 4.6.2).
* **Concrete input and what happens:** `@param sdreport` states:
  > The `RTMB::sdreport()` of the fit, or `NULL` to compute it at the fit's estimates (`RTMB::sdreport(opal_rtmb(fit), par.fixed = fit$fit$opt$par)`).
  
  That parenthetical call omits `hessian.fixed` (so it uses `optimHess`, not `obj$he(par)`): on `no_se_obj(c("log_cpue_q", "log_cpue_omega"))` (`test-estimates-no-se.R:360`), `sdreport = NULL` returns all `NA`s with `opal_estimates_hessian`, whereas `RTMB::sdreport(opal_rtmb(fit), par.fixed = fit$fit$opt$par)` returns finite SEs; on `opaka_quickstart_fit.rds`, their SEs differ by up to `0.361%` (`par_sel[3]`). `@param sdreport` also omits `sdreport = FALSE` (no standard errors).
* **Suggested fix:** Document `FALSE` and note that `NULL` passes `[opal_check()]`'s Hessian (`hessian.fixed`, exact for fixed effects) to `RTMB::sdreport()`, then regenerate `man/opal_estimates.Rd`.

---

## Nits

### [N1] Undefined term `"parameters strictly held at a bound"` in `?opal_estimates`

* **Location:** [opal-estimates.R:81](R/opal-estimates.R), [opal_estimates.Rd:124](man/opal_estimates.Rd)
* **Status:** **Verified**.
* **What happens:** Bullet 1 says `"parameters strictly held at a bound are left out"` while bullet 2 says `"a parameter is held at a bound"`. Unlike `?opal_check`, `?opal_estimates` never explains that `"strictly held"` means held at a bound with `|gradient|` above `opal_check()`'s `gradient_tolerance` (`1e-3`).
* **Suggested fix:** Replace `"parameters strictly held at a bound"` with `"parameters held at a bound with a gradient above [opal_check()]'s tolerance"`.

### [N2] Singular/plural grammar `"All 1 standard errors are NA."` when `nrow(table) == 1L`

* **Location:** [opal-estimates.R:243](R/opal-estimates.R)
* **Status:** **Verified** (on 1-parameter `small_opal_object(FALSE)` at a bound).
* **What happens:** `.opal_estimates_inform_se()` always formats `sprintf("All %d standard errors are NA.", nrow(table))`, printing `"All 1 standard errors are NA."` on a 1-parameter fit while neighbouring sentences switch on `one <- n == 1L`.
* **Suggested fix:** Branch on `nrow(table) == 1L` (updating `dev/CONFIG-SPEC.md` 9.6 to match if changed).

### [N3] `.opal_at_fit()` sets `env$last.par.best` only, not `last.par` / `last.par1` / `last.par2`

* **Location:** [opal-estimates.R:340-348](R/opal-estimates.R) vs [opal-object.R:409-424](R/opal-object.R)
* **Status:** **Plausible** (verified by code comparison; default `random.start` reads `last.par.best`).
* **What happens:** `.opal_at_fit()` saves and restores all 6 `env` slots (`last.par`, `last.par1`, `last.par2`, `last.par.ok`, `last.par.best`, `value.best`), but before calling `f(obj)` updates only `env$last.par.best`. If a user passed `makeadfun_args = list(random.start = expression(last.par[random]))` and evaluated another point on the cached runtime, `sdreport()` would start its inner solve from that other point's `last.par`.
* **Suggested fix:** Also assign `fit$fit$last_par_best` to existing `last.par`, `last.par1`, and `last.par2` slots before `f(obj)`, as `.opal_runtime_reset_random()` does.

### [N4] No `NEWS.md` entry in the branch

* **Location:** [NEWS.md](NEWS.md), [CONTRIBUTING.md:62](.github/CONTRIBUTING.md)
* **Status:** **Verified** (`git diff --stat 59bd47ab...HEAD`).
* **What happens:** User-visible behaviour and exact-Hessian SE values change (`opal_estimates()`, `summary()`), with no `NEWS.md` entry yet (acceptable if stage-1a PRs batch `NEWS.md` at milestone release).
* **Suggested fix:** Add a `NEWS.md` entry now or track it for the milestone release notes.

---

## Design Questions (Non-Blocking)

1. **Standard errors at non-converged / early-stopped points or points outside bounds ([opal-estimates.R:192-203](R/opal-estimates.R), [bias-adjustment.R:234-238](R/bias-adjustment.R)):**
   * **Verified reproduction:** On `small_opal_object(random = FALSE)` stopped early with `control = list(iter.max = 1, eval.max = 2)`, `opal_check()` **fails** (`passes = FALSE`, `convergence = 1`), `log_B0` sits at `14.99965` rather than the MLE `14.5212`, and `opal_estimates()` silently returns `se = 101.36` (**3.3×** the true MLE SE of `30.30`) with no message because the local Hessian happens to be positive definite. Likewise, when `opt$par` is attached `5e-9` outside a lower bound with an inward gradient (`inside_bounds = FALSE`), `opal_check()` fails while `opal_estimates()` returns `se = 30.30` with no message.
   * Statistically, $H(\theta)^{-1}$ is a valid asymptotic covariance **only** at a stationary point ($\nabla \ell(\hat{\theta}) = 0$); `methot_taylor_ramp()` / `opal_bias_adjust()` ([bias-adjustment.R:237](R/bias-adjustment.R)) already refuses such fits (`"the fit has not converged ... so its standard errors are not valid"`). Should `opal_estimates()` also withhold SEs (or warn) when `max_gradient_kkt > gradient_tolerance` or `inside_bounds == FALSE`?
2. **Scope of failure reasons printed by `summary()` ([opal-object.R:1244-1264](R/opal-object.R), [CONFIG-SPEC.md:1769-1771](dev/CONFIG-SPEC.md)):**
   * Code and `CONFIG-SPEC.md` print only `"Hessian not positive definite"` and `"at bounds: ..."`, whereas the PR summary states `"`summary()` says why a fit check failed when the stored check knows it."` When a stored fit check failed on `convergence != 0`, `max_gradient_kkt > gradient_tolerance`, `inside_bounds == FALSE`, `valid_population == FALSE`, `biology$passes == FALSE`, or `record$error`, `print(fit)` still outputs bare `Fit check: failed  | MCMC check: not run` even though `fit$validation$fit` stores the exact failing metric(s).
3. **Printing both `parameter_values(...)` and `opal_update(...)` remedies in every `estimates_at_bound` message ([opal-estimates.R:285-289](R/opal-estimates.R)):**
   * A fisheries scientist using `opal_config()` gets low-level `map` / `lapply(fit$bounds, ...)` code they do not need, while an unconfigured legacy user sees `parameter_values(..., init = <the bound>, estimate = FALSE)` alongside an `(engine value -0.05)` that would be wrong if passed to `parameter_values()`. Selecting the branch that matches whether table-unit bounds are available would cut the message in half and prevent scale mix-ups.
4. **Two Hessian evaluations across `opal_fit()` + `opal_estimates()` ([opal-lifecycle.R:974](R/opal-lifecycle.R), [opal-estimates.R:330](R/opal-estimates.R)):**
   * **Verified cost:** `opal_fit(x)` (`check = TRUE, newton_steps = 0`) computes **1** Hessian inside `opal_check()`, and `opal_estimates(fit)` computes a **2nd** Hessian (`1` call to `.opal_fit_hessian()`) because `opal_check()` discards the matrix. On `io_yft_age_sf_fit.rds` (319 fixed parameters), `opal_estimates()` takes `26.19 s` (warm tape). Storing the engine-scale `se` vector (`sqrt(diag(solve(H)))`, ~2.5 KB for 319 parameters, `NA` when withheld) in `validation$fit$metrics` for fixed-effect fits would make `opal_estimates(checked_fit)` instantaneous without increasing `.rds` size.
5. **Near-singular Hessians accepted by `base::chol()` ([opal-lifecycle.R:746-754](R/opal-lifecycle.R)):**
   * `.opal_hessian_pd()` applies the `n * .Machine$double.eps * max(abs(values))` eigenvalue floor only when `chol()` fails (`test-hessian-pd.R:42-53`). A nearly flat parameter with tiny positive curvature (e.g. `1e-24`) passes `chol()` in both `opal_check()` and `opal_estimates()`, producing huge finite SEs (`~1e12`). Consistent between both functions, but worth noting.

---

## Quantitative & Area-by-Area Verification Summary

* **Area 4 (Refit advice & conditional SEs):** Verified across `B0`, multi-index `catchability`, `selectivity` (`l50`), mirrored selectivity (`by_mirror`), shared parameters (`share = "gill"`, when both shared targets are fixed), and 3 simultaneous parameters at bounds (`B0` + `catchability` + `l50`). In every case, refitted objectives matched the constrained fit within `8.5e-13`, and both the `parameter_values()` refit SEs and `opal_update()` map refit SEs matched our manual calculation $\sqrt{\operatorname{diag}(H_{\text{free,free}}^{-1})} \times |g'(\hat{\theta})|$ (with derivatives verified via `numDeriv::grad()`) to relative error `6.4e-10`–`1.1e-8`.
* **Area 5 (Numbers & BASE `59bd47ab` comparison):**
  * Fresh Opakapaka fit (`opal_fit(..., newton_steps = 5L)`): `objective`, `opt$par`, and `opal_report()$spawning_biomass_y` had **`0`** difference between `59bd47ab` and `8b4d69cf`.
  * Converged 28-parameter configured fixed-effect fit (`spec348_config()`): `opal_estimates()$se` matched manual $\sqrt{\operatorname{diag}(H^{-1})} \times |g'(\hat{\theta})|$ to `1.16e-9`.
  * Converged random-effect fit (`spec348_config()` with 16 random `rdev_y`): random-effect SEs matched $\sqrt{\operatorname{diag}(\text{jointPrecision}^{-1})}$ to `4.19e-16`.
  * Bundled `opaka_quickstart_fit.rds` (127 parameters): `estimate` identical to `59bd47ab`; HEAD `se` matched manual `sqrt(diag(solve(obj$he(par))))` with **`0`** difference, and differed from BASE's `optimHess` SEs by median `2.78e-7` (max `0.361%` at `par_sel[3]`, removing finite-difference step-size error).
  * Bundled `io_yft_age_sf_fit.rds` (319 parameters): `estimate` identical to `59bd47ab`; HEAD vs BASE `se` median relative diff `8.19e-7` (max `0.098%` at `par_sel[5]`).
* **Area 6 (Cost):**
  * Hessian evaluations: **1** in `opal_fit(check = TRUE, newton_steps = 0)` + **1** in `opal_estimates(fit)` = **2** total (0 in `opal_estimates()` when `sdreport` is supplied or `sdreport = FALSE`).
  * Warm-tape `opal_estimates()` wall time (HEAD `8b4d69cf` vs BASE `59bd47ab`):
    * `assessment_example.rds` (3 pars): `0.26 s` (HEAD)
    * `opaka_quickstart_fit.rds` (127 pars, 3 runs): `1.01, 1.02, 1.07 s` (HEAD) vs `1.23, 1.38, 0.95 s` (BASE)
    * `io_yft_age_sf_fit.rds` (319 pars): `26.19 s` (HEAD) vs `28.24 s` (BASE) — exact AD `obj$he()` is slightly faster than finite-difference `optimHess()`.
* **Area 7 (`test-outputs-by-name.R:496` change):** Justified. At the `iter.max = 2` point tested there (`random = FALSE`), `obj$he()` and `optimHess()` SEs differ by `1.71e-6`, exceeding the test's `tolerance = 1e-6` unless `expected` passes `hessian.fixed = .opal_fit_hessian(...)`.

---

## What Was Checked and Found Clean

* Requested test suite (`NOT_CRAN=true`, filter `^(estimates-no-se|outputs-by-name|spec-348-.*|converged-at-bounds)$`): **697 passed, 0 failed, 0 skipped** (`256.8 s`; `test-estimates-no-se.R` ran in `41.3 s`, within the 60 s per-file budget).
* Indefinite invertible Hessians, singular/flat Hessians (`log_wf_tau` without WF data), and nearly flat parameter pairs (`log_cpue_q` + `log_cpue_omega`, `log_k` + `log_L2`, `cpue_creep` + `log_cpue_q`) all withhold every fixed and random `se` and `se_method` with `opal_estimates_hessian`.
* Valid SEs are **not** withheld on good fits, on a single `NA` in a positive-definite fit (`cov.fixed[1, 1] <- NaN`), on parameters close to a bound (`1e-3` inside) but not held, or when `.opal_chol()` fails for numerical/BLAS reasons (the `eigen()` fallback in `.opal_hessian_pd()` confirms positive definiteness while `RTMB::sdreport()`'s `solve(hessian.fixed)` still computes exact `cov.fixed`).
* `opal_update()` on non-target fields (`control`, `phases`, `metadata`) preserves valid check records, while any scientific field update invalidates `identity$target` and clears stale fits/checks; tampered or stale `validation$fit` records are ignored by both `opal_estimates()` and `summary()`.
* `.opal_at_fit()` preserves `last.par.best` and `value.best` on the cached RTMB runtime when `opal_estimates()` evaluates at the stored optimum after user evaluations elsewhere.
* `man/summary.opal_obj.Rd` and `dev/CONFIG-SPEC.md` match the implemented `summary.opal_obj` / `print.summary.opal_obj` behaviour and condition classes (`opal_estimates_hessian`, `opal_estimates_at_bound`, `opal_estimates_no_se`).

## What Was Not Run

* Full `OPAL_EXTENDED_TESTS=true` suite (e.g. full refit of bundled `wcpo_bet` / `opal_baseline` from scratch), `R CMD check`, simulation self-tests (`OPAL_SELFTEST=true`), reference-library subprocess suite (`opal-0.2.1`), and Valgrind/hosted `benchmark.yaml` A/B workflows.

## System and R Version

* **OS:** Windows 11 x64 (build 26100), `x86_64-w64-mingw32/x64`
* **CPU:** Intel Core Ultra 9 185H (16 cores, 22 logical processors)
* **R:** `R version 4.6.2 (2026-10-29 ucrt)` (`%USERPROFILE%\AppData\Local\Programs\R\R-4.6.2\bin\Rscript.exe`), default BLAS / LAPACK `3.12.1`
* **Key packages (`renv.lock` restored):** `RTMB 2.0`, `TMB 1.9.25`, `RTMBdist 1.2.1`, `Matrix 1.7-6`, `renv 1.3.1`, `testthat` (edition 3)
