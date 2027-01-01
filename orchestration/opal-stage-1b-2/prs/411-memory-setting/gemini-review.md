# Code Review: `#411` (`f45de1b1..e86f91af`, `tmp-411-memory-setting`)

Reviewed commit `e86f91af` against `f45de1b1` using **R 4.6.2** on Windows (`devtools::test(filter = "save-memory|runtime|mcmc|names-models")`: 644 passed, 0 failed, 7 skipped; branch left untouched).

---

## Blocking

### 1. `opal_mcmc()` under `options(opal.save_memory = FALSE)` tapes two unused uncompressed Laplace Hessians during joint sampling (`laplace = FALSE`) and holds two extra copies in the parent process during marginal sampling (`laplace = TRUE`)
- **Location:** `R/opal-mcmc.R:156`, `R/opal-mcmc.R:169`, `R/opal-mcmc.R:189-192` (`R/opal-mcmc.R:156,169,191`)
- **Concrete failing input & what happens:**
  1. **Joint MCMC (`laplace = FALSE`, the default):** Fit a random-effect model with default `opal.save_memory = TRUE`, set `options(opal.save_memory = FALSE)`, and run joint MCMC (`opal_mcmc(fit, ...)`):
     ```r
     fit <- opal_fit(x)
     options(opal.save_memory = FALSE)
     opal_mcmc(fit, chains = 1, cores = 1, num_warmup = 5, num_samples = 5, check = FALSE)
     ```
     Joint MCMC does not use the Laplace approximation or `spHess` at all—line 191 overwrites `object` with `.opal_make_tape(x, parameters, x$map, random = NULL, silent = TRUE)`. However, before `args$laplace` is checked:
     - Line 156 (`x <- opal_build(x)`) sees that `.opal_obj_runtime_id(x)` under `save_memory = FALSE` is not in `.opal_cache_state$checked`, so it calls `opal_rtmb(x)`—taping **uncompressed `spHess` #1** and caching it in `.opal_obj_cache`.
     - Line 169 (`object <- opal_rtmb(x, fresh = TRUE)`) ignores that cached runtime and tapes **uncompressed `spHess` #2**.
     - `opal_memory_estimate` is emitted (*"...a fit of this model will need about ... GB..."*), and on a large model (e.g., Indian Ocean yellowfin, ~56 GB per uncompressed Hessian) `opal_mcmc(fit)` (`laplace = FALSE`) aborts with `opal_hessian_taping` (`std::bad_alloc`) before reaching line 191, even though joint NUTS needs no random-effect Hessian.
  2. **Marginal MCMC (`laplace = TRUE`, the documented reason in `?opal_fit` to set `options(opal.save_memory = FALSE)`):** Following the exact workflow recommended in `?opal_fit` (`fit <- opal_fit(x)` under `TRUE`, then `options(opal.save_memory = FALSE); opal_mcmc(fit, laplace = TRUE, metric = "unit", chains = 4, cores = 4)`), lines 156 and 169 tape **two** uncompressed Laplace Hessians in the parent R process and hold both live in RAM (one in `.opal_obj_cache`, one in `object` / `globals2$obj2`) throughout `StanEstimators::stan_sample()` while the 4 worker processes each allocate their own—6 uncompressed Hessians in RAM instead of the 4 implied by `man/opal_mcmc.Rd:73-76`.
- **Status:** **Verified** (reproduced in R 4.6.2: `taped_with()` recorded `c(0, 0)` in the parent process for both `laplace = FALSE` and `laplace = TRUE`, and mocking `std::bad_alloc` in `.opal_runtime_tape_hessian` aborted joint `opal_mcmc(fit)` with `opal_hessian_taping`).
- **Suggested fix:** Parse `args` (`laplace`, counts, `.opal_check_installed()`) before building an evaluation runtime. When `random && !isTRUE(args$laplace)`, build only the joint fixed-effect tape (`random = NULL`) from `x$fit$parameters` (when `x` is already fitted, after `opal_build(x)` only if `is.null(x$build)`—or check `x` without taping an uncompressed `spHess` that won't be used). When `isTRUE(args$laplace)`, avoid building and retaining two separate uncompressed runtimes in the parent process.

---

## Should-fix

### 2. Random-effect blocks whose elements are all fixed in `map` (`length(x$random) > 0` but `!.opal_obj_has_random(x)`) are treated as having random effects
- **Location:** `R/opal-object.R:178`, `R/opal-object-v7.R:366`, `R/opal-object-v7.R:409` (`R/opal-object.R:178`, `R/opal-object-v7.R:366,409`)
- **Concrete failing input & what happens:**
  ```r
  cfg <- s301_random(mcmc_config(preset = "legacy"))
  cfg <- parameter_values(cfg, "recruitment_deviation", estimate = FALSE)
  x <- opal_obj(opal_setup(cfg, engine = "event_walk"))
  ```
  Here `x$random` is `"rdev_est"` (`length(x$random) == 1L`), while `x$map$rdev_est` is all `NA` (`.opal_obj_has_random(x)` is `FALSE`, and TMB drops `rdev_est` so `opal_rtmb(x)$env$random` is `NULL`—there is no random-effect Hessian). Because `.opal_obj_runtime_id()` checks `length(x$random)` and `.opal_make_tape_v7()` checks `!length(random)`:
  1. `withr::with_options(list(opal.save_memory = NA), opal_rtmb(x, fresh = TRUE))` throws `opal_memory_option`, violating `CONFIG-SPEC.md` and the invariant tested at `test-save-memory.R:216-217` (*"A model without random effects does not use it"*).
  2. `.opal_obj_runtime_id(x)` hashes `save_memory`, producing different cache keys under `TRUE` and `FALSE` and caching duplicate fixed-effect runtimes.
  3. With `options(opal.save_memory = FALSE)`, `.opal_make_tape_v7()` calls `.opal_message_memory(object)` with `n = length(object$env$random) = 0`, materializing `RTMB::GetTape(object)$data.frame()` only to multiply by `0` (and emitting `"with its 0 random effects..."` if `limit < 0`).
- **Status:** **Verified** (reproduced all three behaviors in R 4.6.2).
- **Suggested fix:** Check `.opal_obj_has_random(x)` in `.opal_obj_runtime_id(x)`, check whether any element of `random` is unmapped in `.opal_make_tape_v7()` (`has_random <- any(vapply(random, function(p) is.null(map[[p]]) || any(!is.na(map[[p]])), TRUE))`), and restore `if (!n) return(invisible(NULL))` at the top of `.opal_message_memory()`.

### 3. `.opal_message_memory()` deduplicates by `paste(operations, n)` instead of model identity, and records `key` before `.opal_cache_limit()`
- **Location:** `R/opal-object-v7.R:371`, `R/opal-object-v7.R:408-416` (`R/opal-object-v7.R:371,408-416`)
- **Concrete failing input & what happens:**
  1. **Message suppressed on distinct models ("not at all"):** Build two distinct models with different data and priors in the same session:
     ```r
     cfg_a <- s301_random(s301_lognormal(s301_config(value = c(1.3, 1.1, 0.9, 0.8, 1.0),
       estimate = c("B0", "catchability", "recruitment_deviation"), rec_lambda = 1), "B0", 800, 0.5))
     cfg_b <- s301_random(s301_lognormal(s301_config(value = c(2.1, 1.8, 1.4, 0.9, 0.6),
       estimate = c("B0", "catchability", "recruitment_deviation"), rec_lambda = 1), "B0", 1200, 0.4))
     ```
     `x_a$identity$target` and `x_b$identity$target` differ, yet both have `operations = 397` and `n = 5` (`key = "397 5"`), so `x_b` gets **no `opal_memory_estimate` message** (violating Intended #5: *"once for each model and session"*). Similarly, in `opal_grid()` across index weights `c(0.5, 1, 2)`, `lambda = 0.5` (`"402 5"`) and `lambda = 1` (`"397 5"`, TMBad constant-folds `1 * x`) both message, whereas `lambda = 2` (`"402 5"`) is skipped.
  2. **Message repeated when profiling a fitted model ("too often"), and `GetTape()$data.frame()` run on every rebuild:** Fitting `x_a` records `"397 5"`, then `opal_profile(fit_a, "B0", c(600, 700, 800))` pins `B0` in `map`, changing `operations` to `315` (`"315 5"`) and emitting `opal_memory_estimate` again (and once more for each profiled parameter with a different op count). Moreover, because `key` requires `operations`, `RTMB::GetTape(object)$data.frame()` (~2.1 MB / 75,701 rows on Opakapaka; ~872k rows on IO-YFT) is constructed on **every** tape build under `opal.save_memory = FALSE` (e.g., 20+ times in `opal_multistart()`) before checking `memory_said`.
  3. **`memory_said` mutated before `.opal_cache_limit()`:** Line 414 appends `key` to `.opal_cache_state$memory_said` before `kept <- .opal_cache_limit()` on line 415. Calling `opal_rtmb(x_a, fresh = TRUE)` while `options(opal.runtime_cache_size = -1)` errors on line 415 *after* recording `"397 5"`, permanently silencing `opal_memory_estimate` for `x_a` after `opal.runtime_cache_size` is corrected.
- **Status:** **Verified** (all three cases reproduced in R 4.6.2).
- **Suggested fix:** Pass the unpinned model identity from `.opal_make_tape_v7(x, ...)` to `.opal_message_memory(object, id = ...)` (using `x$identity$target` when `is.null(x$pinned)`, or the base model's identity without `pinned` so profiling a fitted model does not re-emit). Check `if (id %in% .opal_cache_state$memory_said) return(invisible(NULL))` **before** calling `RTMB::GetTape(object)$data.frame()`, and append `id` to `memory_said` only **after** `kept <- .opal_cache_limit()` succeeds.

### 4. `opal_check(fit, "fit")` swallows `opal_memory_option` inside `tryCatch()` and overwrites a valid fit's check with `passes = FALSE`
- **Location:** `R/opal-validation.R:698-700`, `R/opal-validation.R:795-797`, `R/opal-object-v7.R:394-396` (`R/opal-validation.R:698-700,795-797`)
- **Concrete failing input & what happens:**
  ```r
  fit <- opal_fit(memory_model())
  options(opal.save_memory = 0)  # e.g. using 0/1 like TMB::config()
  chk <- opal_check(fit, "fit")
  ```
  Inside `opal_check()`, `opal_rtmb(x, fresh = TRUE)` runs inside `tryCatch(..., error = function(e) list(passes = FALSE, ...))`. Instead of raising `opal_memory_option`, `opal_check()` emits a plain warning (`"The fit check failed; results are retained. The option 'opal.save_memory' must be TRUE or FALSE."`) and replaces `chk$validation$fit` with `passes = FALSE, status = "check failed"`.
- **Status:** **Verified** (reproduced in R 4.6.2).
- **Suggested fix:** Validate `.opal_save_memory()` (when `.opal_is_v7(x) && .opal_obj_has_random(x)`) before entering `tryCatch()` in `opal_check()`—just as `.opal_check_engine_inputs(x)` is already called at `R/opal-validation.R:690-691` (*"# Before the check, in which an error only fails it"*), or rethrow `opal_memory_option` in the error handler.

### 5. Several assertions in `test-save-memory.R` pass vacuously if the code under test fails or is omitted
- **Location:** `tests/testthat/test-save-memory.R:47-61`, `tests/testthat/test-save-memory.R:105-116`, `tests/testthat/test-save-memory.R:126-137`, `tests/testthat/test-save-memory.R:171-185` (`tests/testthat/test-save-memory.R:47-61,105-116,126-137,171-185`)
- **Concrete failing inputs & what happens:**
  1. **Lines 47–61 (`"every way to a runtime follows the option: fit, starts, reading, phases (#411)"`):** `memory_model()` has `phases = NULL`, so phased fits (`opal_phases()`) are never tested despite the title, nor is `opal_profile()`. In addition, lines 53–54 assert `expect_true(all(taped_with(...) == save))` without `expect_gt(length(...), 0L)`: in R, `all(numeric(0) == save)` is `TRUE`, so a code path that taped nothing (or reused a stale runtime) passes silently.
  2. **Lines 105–116 (`"the checkpoints of a grid are the same with and without it"`):** `opal_grid()` catches scenario errors internally into `summary$error` without throwing or writing files. With `.opal_grid_read` mocked to `stop("Invalid grid checkpoint!")`, `taped_with(grid())` still has length `0L` and `list.files(folder)` still equals `files`—the test passes 100% while `summary$reused` is `FALSE`.
  3. **Lines 176–177 & 184–185:** `try(opal_rtmb(...), silent = TRUE)` followed only by `expect_false("message" %in% order)` passes if `opal_rtmb()` errors before reaching `.opal_message_memory()`.
  4. **Lines 126–137:** Always skips under `devtools::test()` because `pkgload::load_all()` is not `.libPaths()`, and tests `.opal_compressed(now)` in isolation rather than deserializing `.opal_laplace_run(x, runtime, ...)$obj` and verifying `TMB:::sparseHessianFun` sees `save_memory`.
- **Status:** **Verified** (confirmed in R 4.6.2, including mocking `.opal_grid_read` to error and observing Test 5 pass).
- **Suggested fix:** Add a multi-phase `opal_phases()` fit and `opal_profile()` to Test 2; require `length(seen) > 0L` in `taped_with()` helper or at lines 53–54; assert `expect_true(g$summary$reused)` and `expect_true(is.na(g$summary$error))` in Test 5; replace `try(..., silent = TRUE)` at lines 176 and 184 with `expect_no_error(...)` (and `expect_identical(order, "tape")` at line 177); and test `unserialize(serialize(.opal_laplace_run(...)$obj, NULL))` under opposite session `TMB::config()` values without needing `opal` installed.

---

## Nits

### 6. Custom `sampler` functions in `opal_mcmc(..., sampler = fn, laplace = TRUE)` do not get `.opal_compressed`-wrapped `fn`/`gr`
- **Location:** `R/opal-mcmc.R:231-232`, `R/opal-mcmc.R:327-328`, `R/opal-mcmc.R:340` (`R/opal-mcmc.R:231,328,340`)
- **Concrete failing input & what happens:** Calling `opal_mcmc(fit, sampler = custom_parallel_sampler, laplace = TRUE, metric = "unit")` under default `opal.save_memory = TRUE` skips `.opal_laplace_run()` because `snuts` is `FALSE`. When `obj` is serialized to a worker process where RTMB's `tmbad.sparse_hessian_compress` defaults to `0`, `retape()` / `sparseHessianFun()` builds an uncompressed Hessian (`0` instead of `1`). Also, `.opal_compressed()` is slightly misnamed now that `save_memory = FALSE` wraps for *uncompressed* taping.
- **Status:** **Verified** (reproduced via `unserialize(serialize(custom_obj, NULL))` with `TMB:::sparseHessianFun` inspection in R 4.6.2).
- **Suggested fix:** Wrap `object[c("fn", "gr")] <- lapply(object[c("fn", "gr")], .opal_compressed)` whenever `.opal_is_v7(x) && random && isTRUE(args$laplace)` (before `if (snuts && isTRUE(args$laplace))`), and consider renaming `.opal_compressed` to `.opal_with_saved_memory` or `.opal_wrap_tape_settings`.

### 7. 0.2.0 `opal_hessian_taping` advice assumes `cfg` exists and states `"whose engine saves it by itself"` even when `opal.save_memory = FALSE`
- **Location:** `R/opal-object.R:1080-1084` (`R/opal-object.R:1080-1084`)
- **Concrete failing input & what happens:**
  1. For a 0.2.0 data-list user (`x <- opal_obj(inputs$data, inputs$parameters, inputs$map, random = "rdev_y")`), copying `opal_setup(cfg, engine = "event_walk")` fails because there is no `cfg` object without `opal_from_legacy()`.
  2. If `options(opal.save_memory = FALSE)` is already active in the session, `"whose engine saves it by itself"` is inaccurate—switching to `engine = "event_walk"` will also tape uncompressed unless `opal.save_memory` is `TRUE` (or unset).
- **Status:** **Plausible** (verified by inspection of `.opal_save_memory_advice()`).
- **Suggested fix:** Mention *"with a configuration `cfg`, `opal_setup(cfg, engine = \"event_walk\")` saves it by default"* (and if `isFALSE(getOption("opal.save_memory"))`, note to reset `options(opal.save_memory = TRUE)`).

### 8. Help text in `?opal_fit` ("Memory with random effects") has two phrasing traps for stock assessment scientists
- **Location:** `R/opal-fit.R:486-496`, `man/opal_fit.Rd:110-120` (`R/opal-fit.R:486-496`, `man/opal_fit.Rd:110-120`)
- **Concrete misreadings:**
  1. *"Without it a fit takes about 750 bytes for each operation of the model and random effect"* reads in English as additive (`750 * (operations + n)`, kilobytes) rather than multiplicative (`750 * operations * n`), and assessment scientists do not know what an AD tape "operation" count is (~75,000 for Opakapaka, ~870,000 for Indian Ocean yellowfin).
  2. *"Long chains with `laplace = TRUE` can gain: one of 150 iterations took 58 minutes instead of 72, with 3.2 GB instead of 0.7"* does not note (or cross-reference `[opal_mcmc()]`) that `laplace = TRUE` omits random-effect draws and therefore never passes `opal_check()` and cannot be used with `opal_posterior()` or projections; an assessment scientist reading `?opal_fit` alone may turn on `laplace = TRUE` + `opal.save_memory = FALSE` expecting usable assessment posteriors. ("one of 150 iterations" is also slightly elliptical for "one chain of 150 iterations on that model".)
- **Status:** **Plausible** (documentation clarity).
- **Suggested fix:** Write *"about 750 bytes per tape operation per random effect (for instance, Opakapaka has about 75,000 operations)"* and add *"(`laplace = TRUE` samples fixed effects only; see `[opal_mcmc()]`)"*, plus *"one chain of 150 iterations on that model"*.

### 9. Internal residual helpers in `R/engine-*.R` build random-effect tapes outside `.opal_with_tape_settings()`
- **Location:** `R/engine-objective.R:93`, `R/engine-likelihood.R:658`, `R/engine-predict.R:163`, `R/engine-predict.R:236`
- **Concrete failing input & what happens:** Calling `.opal_index_residuals()` or `.opal_engine_composition_residuals()` on a random-effect model calls `.opal_engine_object(..., silent = TRUE)` / `RTMB::MakeADFun(..., silent = TRUE)` directly without `.opal_with_tape_settings()`, bypassing `opal.save_memory` compression and leaving `TMB::config(DLL = "RTMB")` (`trace.atomic`, `trace.optimize`, `trace.parallel`) mutated from `1` to `0` (contrary to `dev/ENGINE-SPEC.md` R8). Currently gated from exported `opal_osa()` until `#312`.
- **Status:** **Plausible / Gated** (verified call graph; no exported entry point reaches them until `#312`).
- **Suggested fix:** Wrap those `MakeADFun` / `.opal_engine_object` calls (or `.opal_engine_object` itself) in `.opal_with_tape_settings()`.

---

## Design Questions (never blocking)

1. **Should `.opal_warn_chains_failed()` (`R/opal-mcmc.R:306-316`) mention `options(opal.save_memory = TRUE)` when parallel Laplace chains fail while `opal.save_memory` is `FALSE`?** When parallel worker chains OOM while taping an uncompressed Hessian inside `StanEstimators::stan_sample()`, SparseNUTS collapses the failure to `"Failed to run parallel chains..."` and `.opal_warn_chains_failed()` advises `cores = 1, or fewer cores`, without reminding the user that `opal.save_memory` is `FALSE` (whereas `options(opal.save_memory = TRUE)` cuts memory ~5× while keeping all cores).
2. **Context of `opal_memory_estimate` when triggered outside `opal_fit()`:** By design (Intended #5), `.opal_message_memory()` always states *"a fit of this model will need about {x} GB... options(opal.save_memory = TRUE) saves most of it"* (`3 × 250` bytes). When a user follows `?opal_fit`—fitting under `TRUE` and setting `options(opal.save_memory = FALSE)` specifically for `opal_mcmc(..., laplace = TRUE)`—that message still speaks about a fit and advises turning `opal.save_memory` back on. Is that uniform wording preferred over tailoring or keeping it as-is?

---

## Checked and Found Clean

- **0.2.0 engine bit-for-bit preservation (Intended #1):** Verified across the diff that no code path of the `0.2.0` engine (`!.opal_is_v7(x)`) changes objective, gradient, optimiser path, cache key, or `TMB::config()` state; only `.opal_stop_hessian()` on a double taping failure now emits classed `opal_hessian_taping` with advice when `tmbad.sparse_hessian_compress == 0`.
- **Default on & numerical agreement on `event_walk` (Intended #1, #3):** Verified `getOption("opal.save_memory", TRUE)` defaults to compression (`1L`) regardless of `TMB::config(DLL = "RTMB")$tmbad.sparse_hessian_compress`, and verified objective (`< 1e-12`), gradient (`< 1e-9`), and fitted parameters/objective agree to rounding between `TRUE` and `FALSE`.
- **Session-only option; excluded from object, identity, saved RDS, and grid checkpoints (Intended #2):** Verified `.opal_identity_target_v7()`, `opal_obj` fields, `opal_save()`/`opal_read()`, and `opal_grid()` checkpoint keys exclude `opal.save_memory`, while `.opal_obj_runtime_id()` includes `save_memory` for v7 models with random effects so cached runtimes built under one setting are never silently reused under the other (`opal_build()`, `opal_rtmb()`, `opal_fit()`, `opal_multistart()`, `opal_profile()`, `opal_read(rebuild = TRUE)`).
- **Propagation to parallel Laplace MCMC worker processes (Intended #2, #4):** Verified in R 4.6.2 by serializing/deserializing `.opal_laplace_run()`'s objective (`unserialize(serialize(run$obj, NULL))`) after `fn(init)` sets `L.created.by.newton` (matching `SparseNUTS::sample_snuts()`'s pre-check) and hooking `TMB:::sparseHessianFun`: child evaluations force `retape(FALSE)` and `spHess` under the parent session's captured `save_memory` (`1` when `TRUE`, `0` when `FALSE`), and restore the worker's `TMB::config(DLL = "RTMB")` afterwards.
- **Restoration of `TMB::config(DLL = "RTMB")` (Intended #4):** Verified across `opal_build()`, `opal_rtmb()`, `opal_fit()`, `opal_multistart()`, `opal_profile()`, `opal_grid()`, `opal_check()`, `opal_diagnose()`, and error paths inside `.opal_with_tape_settings()` / `.opal_compressed()` that all `TMB::config(DLL = "RTMB")` entries (including `trace.*` mutated by `MakeADFun(silent = TRUE)`) are restored via `on.exit()`.
- **Memory formula, threshold, cache-limit phrasing, and copy-pasteable calls (Intended #5, #6):** Verified `3 * 250 * operations * n / 1e9` against `limit = 4`, grammar across `opal.runtime_cache_size` (`0`, `1`, `3`, `Inf`), copy-paste execution of `options(opal.save_memory = TRUE)` / `options(opal.save_memory = FALSE)` / `TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")`, and the measured figures in `man/opal_fit.Rd` (4.4 GB vs 0.8 GB; 58 min vs 72 min and 3.2 GB vs 0.7 GB).
