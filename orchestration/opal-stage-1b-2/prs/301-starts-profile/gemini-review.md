# Code Review: `36caeebe` (`82a526b7671a..36caeebe`, #301 part C1)

Reviewed against dev/DESIGN.md (sections 2, 6, 7), dev/ENGINE-SPEC.md (R1–R9, R33, R35, R48, R49, R51), and dev/CONFIG-SPEC.md, with reproductions and test suite run in R 4.6.2 (`[ FAIL 0 | WARN 7 | SKIP 2 | PASS 1527 ]`, where the 7 warnings are `waldo` deprecations in untouched `test-spec-301-estimates.R`).

---

## Blocking

### B1. Values outside an exact bound are silently clamped to the bound while reported under the supplied value, and can produce duplicate profile points
* **Location:** R/opal-sensitivity.R:291-303
* **Status:** Verified (R 4.6.2)
* **Failing input & what happens:**
  On a fit with exact lower bound `B0 >= 350` (as in `profile_config()`):
  ```r
  p <- opal_profile(fit, "B0", c(349.99, 350, 800))
  der <- opal_derived(p, "profile")
  der$table[, c("value", "objective", "delta")]
  exp(der$fits[[1]]$fit$parameters$log_B0)
  ```
  `is_bound <- function(limit) abs(values - limit) <= 5e-5 * abs(limit)` accepts any value within `5e-5 * |limit|` of either bound (`0.0175` at `350`; `50` at `upper = 1e6`; `1.79e5` at the default `upper = exp(22)`), and `pmin(pmax(engine, bounds[1L]), bounds[2L])` clamps `engine` onto the bound while keeping `values` unchanged:
  1. **Value held is not the value given:** For `349.99` (which is below the exact bound `350` and does not match `signif(350, 5)`), `opal_profile()` does not error; it holds `B0 = 350` (`engine_value = log(350)`) while recording `value = 349.99` in `table$value`, `components$value`, `plot_opal_profile()`, `pinned$at$value`, `print(point)` (`Held by a profile: B0 = 349.99`), and `init_from()`'s `init_from_held` message (while `init_from()` writes `350` into `cfg$parameters$init`).
  2. **Duplicate points:** Passing `c(349.99, 350, 800)` (or `c(350.12, 350.123456, 800)` when the bound is `350.123456`) passes `anyDuplicated(values)`, clamps both points to `bounds[1L]`, fits the identical model twice (`objective = 1.744695` at both rows), and creates a false flat spot on the profile.
* **Suggested fix:**
  Only treat an out-of-bounds input as the bound when it equals the 5-significant-digit printed bound (`abs(values - signif(limit, 5)) <= 1e-12 * pmax(1, abs(limit))`) or round-trips to the engine bound within floating-point tolerance (`abs(engine - bound) <= 1e-12 * pmax(1, abs(bound))`), so values outside an exact bound like `350` or `1e6` are rejected as `profile_values`. After snapping to `bounds`, reject if `anyDuplicated(engine_values)` (explaining that two supplied values resolve to the same bound), and consider recording `limits[...]` (the actual held natural value) or keeping `signif(limit, 5)` only when a rounded bound was snapped.

### B2. `opal_estimates()` crashes on a profile point of a random-effect model with no remaining fixed effects
* **Location:** R/opal-estimates.R:228 (exposed by R/opal-sensitivity.R:113-115 and R/opal-lifecycle.R:168-173)
* **Status:** Verified (R 4.6.2)
* **Failing input & what happens:**
  Fit a Laplace random-effect model whose only fixed effect is `"B0"`, profile `"B0"`, and call `opal_estimates()` on a point:
  ```r
  cfg <- s301_random(s301_lognormal(
    s301_config(estimate = c("B0", "recruitment_deviation"), rec_lambda = 1, preset = "legacy"),
    "B0", 800, 0.5))
  fit <- opal_fit(opal_obj(opal_setup(cfg, engine = "event_walk")), newton_steps = 0L)
  pt <- opal_derived(opal_profile(fit, "B0", 800), "profile")$fits[[1]]
  opal_estimates(pt)
  ```
  `.opal_attach_start()` produces a valid fitted point with `length(par) == 0L` and `length(pt$random) == 1L` (`opal_check(pt)` passes). In `opal_estimates(pt)`, `asked` is `TRUE` because `length(fit$random) > 0L`. `RTMB::sdreport()` succeeds, `summary(sdreport, "fixed")` returns a `0 x 2` matrix with `dimnames = NULL`, `nrow(est) == length(par)` is `0 == 0` (`TRUE`), and `se[] <- est[, "Std. Error"]` aborts with an uncaught base error:
  `Error in est[, "Std. Error"] : no 'dimnames' attribute for array`.
* **Suggested fix:**
  Guard fixed-effect SE extraction in R/opal-estimates.R:228 with `length(par) > 0L`:
  ```r
  if (length(par) && !ignored && !is.null(est) && nrow(est) == length(par)) se[] <- est[, "Std. Error"]
  ```

---

## Should-Fix

### S1. Stored points (`opal_point`) bypass `opal_stored_point` in `opal_compare(stored)` and in all gated functions
* **Location:** R/opal-compare.R:104-106, R/opal-gate.R:77-82, R/opal-gate.R:134-164
* **Status:** Verified (R 4.6.2)
* **Failing input & what happens:**
  With `stored <- x$derived$profile$result$fits[[1]]` on a model that the `0.2.0` engine can run:
  1. `opal_compare(stored)` (single argument, unlike two-argument `opal_compare(fit, p)` in tests/testthat/test-profile-v7.R:299): because `is.list(stored)` is `TRUE` and `!inherits(stored, "opal_obj")` is `TRUE`, `.opal_compare_inputs()` unpacks `stored` via `fits <- fits[[1L]]` as if it were a list of fits and fails with ``Error: `schema_version` is not an opal_obj.`` instead of `opal_stored_point`.
  2. Any gated function (`plot_cpue(stored)`, `opal_mcmc(stored)`, `opal_grid(stored)`, `opal_osa(stored)`, etc.): `.opal_find_new_engine()` matches `.opal_is_v7(unclass(stored))`, then `.opal_old_engine_runs()` passes `stored[["config"]]` (`NULL`) to `.opal_adapter(NULL)`, which errors inside `.opal_informing()` and returns `FALSE`. Instead of raising `opal_stored_point` (dev/CONFIG-SPEC.md:2663), it falsely tells the user: `"The engine of opal 0.2.0 cannot run this model, so plot_cpue() has to wait for a later version of opal."`
* **Suggested fix:**
  In `.opal_compare_inputs()`, change line 104 to `!inherits(fits[[1L]], c("opal_obj", "opal_point"))` (or call `.opal_refuse_point(fits[[1L]])` first). In `.opal_gate()`, detect any `opal_point` in `objects` (via a recursive search alongside `.opal_find_new_engine()`) and call `.opal_refuse_point()` before `.opal_gate_stop()`; also treat `is.null(cfg)` in `.opal_old_engine_runs()` as `NA` rather than `FALSE`.

### S2. 0.2.0-style `opal_profile()` calls that pass `element =` with an engine name hide the readable `opal_estimates()` name
* **Location:** R/opal-sensitivity.R:203-210
* **Status:** Verified (R 4.6.2)
* **Failing input & what happens:**
  In 0.2.0 scripts, profiling an element of a vector/matrix block uses `element =`:
  ```r
  opal_profile(fit, "rdev_y", c(-0.1, 0.1), element = 3)
  opal_profile(fit, "log_B0", 7, element = 1)
  ```
  Because `if (element_given)` runs before `.opal_fit_elements()` and `.opal_profile_no_name()`, both calls stop with the generic `element` error (`On the new engine 'parameter' names one estimate, for example "recruitment_deviation[2003]".`) without naming `'B0'` or the readable `recruitment_deviation[...]` / selectivity labels of the block the user asked for.
* **Suggested fix:**
  Move `if (element_given)` after `if (is.na(k)) problem(.opal_profile_no_name(label, e, estimated))` (so `"B0"` with `element = 1` still gives the `element` error, while `"log_B0"`, `"rdev_y"`, or `"par_sel"` with `element =` reports the readable `opal_estimates()` names).

### S3. `?opal_setup` falsely states that profiles, jitter, multistart, and all plots fail with `opal_engine_unsupported`
* **Location:** R/opal-setup.R:26-28, man/opal_setup.Rd:46-48
* **Status:** Verified
* **Failing input & what happens:**
  `?opal_setup` under **Two engines** still reads: *"Profiles, grids, jitter and multistart, MCMC, projections, most tables and all plots do not work on it yet: such a function stops with an error of class `opal_engine_unsupported`."* All four of `opal_profile()`, `plot_opal_profile()`, `opal_jitter()`, and `opal_multistart()` now work on `engine = "event_walk"`.
* **Suggested fix:**
  Update the roxygen block in R/opal-setup.R:20-28 and regenerate man/opal_setup.Rd.

### S4. `opal_profile()` prints `"There are ."` when no fixed-effect estimates remain on a profile point
* **Location:** R/opal-sensitivity.R:264-269
* **Status:** Verified (R 4.6.2)
* **Failing input & what happens:**
  On a 1-parameter model's profile point `pt <- opal_derived(opal_profile(fit1, "B0", 800), "profile")$fits[[1]]`:
  ```r
  opal_profile(pt, "foo", 1)
  ```
  `known` and `like` are both empty, `.opal_enumerate()` returns `""`, and the error message is:
  `opal_profile(): no estimate has the name 'foo'. There are . opal_estimates(x) has all.`
  (In addition, `opal_profile(pt, "log_B0", 7)` says `` `log_B0` is 'B0', not estimated in this fit `` rather than noting it is held by this point of a profile.)
* **Suggested fix:**
  When `!any(estimated)`, return a dedicated message (e.g. noting that no fixed-effect estimates remain in `x`, naming `.opal_held_text(x)` when `x` is a profile point).

### S5. `opal_profile_below_fit` advises `newton_steps` on random-effect models, where `opal_fit()` ignores it with a warning
* **Location:** R/opal-sensitivity.R:167-174
* **Status:** Verified (R 4.6.2)
* **Failing input & what happens:**
  On an unconverged Laplace random-effect fit (`loose_re <- opal_fit(x_re, control = list(iter.max = 1), n_passes = 1L)`), `opal_profile(loose_re, "B0", ...)` emits:
  `opal_profile(): at B0 = 936.02 the objective is 0.0045 below that of the fit, so the fit is not at its optimum. Fit the model again with more passes (n_passes) or with newton_steps.`
  Running `opal_fit(loose_re, newton_steps = 5)` warns: `` `newton_steps` is ignored for models with random effects; the last nlminb() pass is kept. `` (as man/opal_profile.Rd:85 notes).
* **Suggested fix:**
  Pass `random = length(x$random) > 0L` into `.opal_inform_profile()` and omit `` or with `newton_steps` `` when `random` is `TRUE` (updating dev/CONFIG-SPEC.md:2668).

### S6. Tests in `test-profile-v7.R` pass even when unit formatting is removed, and do not exercise `max_gradient_kkt > 1e-3`
* **Location:** tests/testthat/test-profile-v7.R:341-380
* **Status:** Verified (R 4.6.2)
* **Failing mutation & what happens:**
  1. Every fit profiled with `opal_profile()` in `test-profile-v7.R` uses `s301_config()`, where `B0` (custom fecundity), `catchability`, and `recruitment_deviation` all have `unit = NA_character_`. At lines 374–379, `plot_opal_profile()`'s unit label is tested only by mutating `shared$derived$profile$result$unit <- "t"` and mocking `opal_derived()`. Mocking `.opal_held_text()` to drop `at$unit` completely produces **0 failures** in `test-profile-v7.R`; likewise, dropping `unit` in `opal_profile()`'s `result`, `.opal_inform_profile()`, or `.opal_profile_values()`'s error messages is not caught by any end-to-end `opal_profile()` test.
  2. In lines 341–349 (`"a point passes only if each of its checks does"`), `passes` is tested with `convergence != 0` (`iter.max = 1` + `newton_steps = 5L`) and mocked `opal_diagnose()`, but never with `convergence == 0` and `max_gradient_kkt > 1e-3` (so deleting `kkt$max_gradient_kkt <= 1e-3` in R/opal-sensitivity.R:139 leaves `test-profile-v7.R` passing).
* **Suggested fix:**
  Profile at least one parameter with a real unit (e.g. `a:peak` in `"cm"`, or `B0` on a default-fecundity model where `unit == "t"`) and check `plot_opal_profile(x)$labels$x` without mocking `opal_derived()`, `print(point)`, `print(stored)`, `profile_below_fit`, and `profile_values`; and add a `passes == FALSE` case where `convergence == 0` with `max_gradient_kkt > 1e-3` (e.g. `control = list(rel.tol = 0.5)`).

---

## Nit

### N1. Minor differences on the default `0.2.0` engine: `summary(x)$held` element and invalid-argument error order in `opal_profile()`
* **Location:** R/opal-object.R:1468, R/opal-object.R:1429-1431, R/opal-sensitivity.R:86-90
* **Status:** Verified (R 4.6.2)
* **Failing input & what happens:**
  1. On a `0.2.0` `opal_obj`, `summary(x)` now contains an extra `held = NULL` slot (`"held" %in% names(summary(x))` changed from `FALSE` on `82a526b7671a` to `TRUE`), and `@return` in R/opal-object.R:1429-1431 does not document `held`. (`print(summary(x))` output is unchanged.)
  2. On `0.2.0`, `.opal_profile_element()` now runs before `.opal_validate_named_list(fit_args, "fit_args")` and the reserved-`fit_args` check, so `opal_profile(x_v6, "log_B0", -999, fit_args = list(check = TRUE))` throws the bounds error instead of `"Profile controls cannot override the model or checks."`
* **Suggested fix:**
  Only include `held` on v7 objects (or document `held` in `summary.opal_obj`), and validate `fit_args` before `.opal_profile_element()` / `.opal_profile_estimate()`.

### N2. `.opal_point_whole()` appends `<NA>` elements if `x` carries an extra top-level slot; duplicate `!length(object$par)` branch in `opal_profile()`
* **Location:** R/opal-pinned.R:89-93, R/opal-sensitivity.R:113-118
* **Status:** Verified (R 4.6.2)
* **Failing input & what happens:**
  1. `validate_opal_obj(x)` permits extra named top-level list slots (`setdiff(required, names(x))`). If `x$extra <- "ok"` is set after `x <- opal_profile(fit, "B0", 800)`, `validate_opal_obj(x)` passes, but `.opal_point_whole()` indexes `c(unclass(stored), unclass(x)[.opal_point_shared])[union(names(x), "pinned")]`, creating an `<NA>` slot on the returned point (`anyNA(names(pt)) == TRUE`) that then fails `validate_opal_obj(pt)`.
  2. In R/opal-sensitivity.R:113-118, `if (!length(object$par) && v7) .opal_attach_start(...) else if (!length(object$par)) opal_attach_fit(...)` can be a single `if (!length(object$par)) candidate <- .opal_attach_start(candidate, check = FALSE)`, since `.opal_check_estimates_any()` is a no-op on `!v7`.
* **Suggested fix:**
  Index `whole` by `intersect(union(names(x), "pinned"), names(whole))` in `.opal_point_whole()`, and collapse the two `!length(object$par)` branches in `opal_profile()`.

### N3. Minor message copyability and accuracy in `profile_failed`, `init_from_held`, and `opal_jitter()`
* **Location:** R/opal-sensitivity.R:162-165, R/init-from-names.R:126-133, R/opal-multistart.R:101-105, R/opal-multistart.R:160-164
* **Status:** Verified (R 4.6.2)
* **Failing input & what happens:**
  1. `opal_profile(fit, "B0", values, name = "b0")` when all values fail prints literal `opal_derived(x, name)$table` (unbound `name` if copied), even though `opal_profile()` has the actual string `name` (`"profile"` or `"b0"`).
  2. `init_from(cfg, point)` emits `init_from_held` saying *"That is now only a starting value: a row of `cfg` that is estimated will be estimated. To keep it, fix the row..."* even when the held row is already `estimate = FALSE` in `cfg`, or when `cfg` has no matching row at all (immediately followed by `init_from_no_rows` saying it was *not* carried over).
  3. On `event_walk`, `opal_jitter(x, 1, parameters = "rdev_y")` and `opal_jitter(x, 1, scale = c(rdev_y = 0.1))` say `"Unknown or fixed parameters ...: rdev_y."` without `.opal_former_name_text()` (``On the new engine `rdev_y` is `rdev_est`.``), unlike `opal_phases()`.
* **Suggested fix:**
  Interpolate the quoted `name` in `.opal_inform_profile()` (updating `CONFIG-SPEC.md:2667`), tailor `init_from_held` to rows actually placed onto `estimate == TRUE` rows in `cfg`, and append `if (.opal_is_v7(x)) .opal_former_name_text(unknown, par_names)` in `opal_jitter()` / `.opal_jitter_scale()`.

---

## Design Questions (Non-Blocking)

1. **Stage 11a partition selectivity offsets (`group != "all"`) in `.opal_row_elements()` and `.opal_profile_values()`** (dev/DESIGN.md sections 3 & 7; R/opal-names-v7.R:86-90, R/opal-sensitivity.R:278-280, R/opal-selectivity-units.R:353):
   `.opal_setup_check_selectivity()` notes that selectivity rows with `group != "all"` will be offsets in stage 11a rather than natural values on the base curve's `(mu, s)` / `log` / `logit` slot scale. `.opal_row_elements()` currently assigns the base slot's `kind`, `mu`, and `s` to all `parameter == "selectivity"` rows regardless of `group`, which `.opal_profile_values()` then passes to `.opal_sel_to_engine()`. When stage 11a adds female selectivity offsets, will offset rows get their own `kind` so `opal_estimates()` and `opal_profile()` convert them on the offset scale?
2. **`#303` (`opal_update(x, outputs = )`) vs `engine_inputs` in `.opal_identity_target_v7()`** (dev/ENGINE-SPEC.md R5, R6; R/opal-object-v7.R:91-99, R/opal-pinned.R:83):
   `opal_point` omits `config`, `engine_inputs`, and `configuration` so updates to `x` that preserve `identity` (such as `opal_update(x, outputs = )` in `#303`) propagate cleanly through `opal_derived()`. `.opal_identity_config()` already strips `outputs` before hashing, whereas `.opal_identity_target_v7()` hashes all of `x[["engine_inputs"]]`. When `#303` adds ADREPORT specifications into `engine_inputs`, will that slice of `engine_inputs` also be excluded from `.opal_identity_target_v7()` so `opal_update(x, outputs = )` does not invalidate stored profiles and point identities?
3. **Unmarked `point$config` when passed directly to `opal_setup(point$config)`** (dev/DESIGN.md section 2 principle 1; dev/ENGINE-SPEC.md R6, R9, R35):
   Keeping `point$config` identical to `fit$config` and recording what is held in `point$pinned` is necessary so `prior_mapped_only`, recruitment densities, and bias adjustments stay those of `fit`. `init_from()`, `opal_update()`, `validate_opal_obj()`, and `.opal_check_engine_inputs()` all explain this when given `point`, whereas `opal_setup(point$config)` or `summary(point$config)` treats `point$config` as the unpinned model without a note. Confirming that keeping `point$config` unmarked (`identical(point$config, fit$config)`) is intentional.

---

## Checked and Found Clean

* **Legacy-preset parity with `0.2.0` (intended #6):** Verified across `B0`, `catchability`, shared and unshared `recruitment_deviation` (with `prior_mapped_only` `TRUE` and `FALSE`), Laplace random-effect `recruitment_deviation` (both with other fixed effects and when `B0` is the sole fixed effect), half-year (`dt = 0.5`) rates (`growth_k`, `growth_k_cessation` in `1/yr`) and ages (`growth_t50` in `yr`), logistic selectivity (`b:l50`, `b:l95_minus_l50`), and double-normal selectivity (`a:peak`, `a:plateau_fraction`, `a:ascending_width`, `a:descending_width`); conditional objectives and deltas match `0.2.0` to `<= 1.4e-9` (`<= 5e-13` with Newton steps).
* **Priors, densities, and bias adjustments of pinned elements (intended #3; ENGINE-SPEC R9, R35):** Verified that `.opal_pin()` preserves `engine_inputs$priors`, `settlement$bias_adjustment`, and `deviation_map` from `fit`, so `delta == 0` at the MLE under `prior_mapped_only = TRUE` and when profiling a recruitment deviation across `0`.
* **Row-order invariance:** Shuffling `cfg$parameters` rows before `opal_setup()` yields identical `opal_profile()` objectives (`max diff == 0`) across scalar, shared, and indexed parameters.
* **Storage, identity, save/read, and name migration (intended #4; ENGINE-SPEC R5, R6):** Verified that stored points omit `config`, `engine_inputs`, and `configuration`; `opal_derived()` reconstructs valid `opal_obj`s; multiple named profiles on one object, sequential profiles of a point (`pinned$at` accumulating distinct `estimate` ids), failed points (`NULL` in `fits`), `opal_save()` / `opal_read(rebuild = TRUE)`, tampering with `pinned`, and `rdev_y` -> `rdev_est` migration in `.opal_obj_migrate()` all preserve identity and payload checksums.
* **Stale engine-input guard (intended #5; ENGINE-SPEC section 11):** Verified that `.opal_check_engine_inputs()` runs in `opal_profile()` before the first point, accepts signature changes whose rebuilt inputs agree (using `pinned$configured` for points), and rejects changed `constants`, `parameters`, `map`, or `bounds` with `opal_engine_inputs_changed`.
* **Engine readability (ENGINE-SPEC R4, R51):** No engine walk or likelihood files (`R/engine-*.R`, `R/model.R`) were modified.
* **`opal_jitter()` and `opal_multistart()`:** Verified bound clipping, RNG seed restoration, `around = "start"` vs `"fit"`, `rdev_y` -> `rdev_est` translation in `opal_fit(start = )`, and parity of `opal_multistart()` minima and objectives between engines.
