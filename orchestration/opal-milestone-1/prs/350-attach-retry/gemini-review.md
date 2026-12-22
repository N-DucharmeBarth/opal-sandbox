<!-- Gemini review of opal PR 355, run by the user 2026-12-22; local paths shortened -->

# Code Review: `N-DucharmeBarth-NOAA/opal#355` (`350-attach-retry`)

**Branch:** `fork/350-attach-retry` (`3dd4f8a3`) against `origin/dev` (`b69f483b`)  
**Environment:** Windows, R 4.6.2 (`2026-10-29 ucrt`), `devtools::test(filter = "attach-random-start|multistart|opal-compare|attach")` passed (`309` expectations, `0` failures, `0` warnings, `0` skips).

---

## Summary

No **blocking** bugs were found on the primary `opal_fit()` workflow: a successful first attach is bit-for-bit identical to `dev`, runtime construction errors propagate without retrying, the failed attempt's environment is finalized by `gc()` before the second runtime is taped, and retried fits survive `opal_save()` / `opal_read(rebuild = TRUE)` / `opal_check()` / `opal_report()` via the conditional modes stored in `fit$parameters`.

There are **4 should-fix** issues (a crash and wrong `FALSE`-vs-`NA` result in `opal_compare()` on custom `opal_attach_fit()` diagnostics; ignored custom `makeadfun_args$random.start` expressions on retry; non-evaluation errors inside `attach_runtime()` triggering a bogus retry; and test runtime / unmocked coverage / `_test-times.csv` gaps) and **4 nits**, followed by **3 design questions**.

---

## Blocking

None.

---

## Should-Fix

### SF1. `opal_compare(what = "diagnostics")` errors on atomic custom `optimisation` / `attach` entries and returns `FALSE` instead of `NA` for `opal_attach_fit()` fits

- **Location:** [opal-compare.R:90-92](R/opal-compare.R#L90-L92) (and [opal-compare.R:66-69](R/opal-compare.R#L66-L69), [opal-compare.R:159-162](R/opal-compare.R#L159-L162))
- **Failing input and what happens:**
  1. **Crash on atomic custom diagnostics:** `opal_attach_fit()` accepts any named portable list in `diagnostics` (see `#226`, [test-opal-compare.R:270-291](tests/testthat/test-opal-compare.R#L270-L291)). Passing an atomic `attach` or `optimisation` entry:
     ```r
     x <- opal_build(small_opal_object())
     rt <- opal_rtmb(x, fresh = TRUE)
     opt <- list(par = rt$par, objective = as.numeric(rt$fn(rt$par)), convergence = 0L)
     att <- opal_attach_fit(x, opt, check = FALSE,
       diagnostics = list(optimisation = list(elapsed = 12.5, attach = "external")))
     opal_compare(a = att, what = "diagnostics")
     ```
     crashes with `Error in o$attach$retried : $ operator is invalid for atomic vectors` (and `diagnostics = list(optimisation = "custom")` crashes at `o$n_passes` with `$ operator is invalid for atomic vectors`).
  2. **`FALSE` instead of `NA` for `opal_attach_fit()` custom diagnostics:** On the documented custom-optimiser pattern `opal_attach_fit(x, opt, check = FALSE, diagnostics = list(optimisation = list(optimiser = "custom", elapsed = 12.5)))` ([test-attach-diagnostics.R:11-15](tests/testthat/test-attach-diagnostics.R#L11-L15)), every other `opal_fit()`-only column (`n_passes`, `newton_steps`, `max_gradient_opt`, `max_gradient_kkt`, `n_kkt_masked`, `fn_evals`, `gr_evals`) is `NA` because `n_kkt_masked` guards on `!is.null(o$max_gradient_kkt)` ([opal-compare.R:84](R/opal-compare.R#L84)). Because `attach_retried` checks only `if (is.null(o)) NA else isTRUE(o$attach$retried)`, it returns `FALSE` instead of `NA`, contradicting `?opal_compare` (*"Values a fit does not have, e.g. without Newton steps or attached with `opal_attach_fit()`, are `NA`"*).
- **Reproduced:** **Verified** in R 4.6.2.
- **Suggested fix:** Guard `records` against non-list `optimisation` (`if (is.list(o)) o else NULL`) as `.opal_elapsed()` does for `elapsed`, and return `NA` for `attach_retried` unless `o` came from `opal_fit()` (`!is.null(o$n_passes)`) or carries an explicit logical `o$attach$retried`:
  ```r
  records <- lapply(fits, function(fit) {
    o <- fit$fit$diagnostics$optimisation
    if (is.list(o)) o else NULL
  })
  ...
  attach_retried = vapply(records, function(o) {
    if (is.list(o$attach) && is.logical(o$attach$retried)) {
      .opal_scalar(o$attach$retried, NA)
    } else if (!is.null(o$n_passes)) {
      FALSE
    } else {
      NA
    }
  }, logical(1)),
  ```

---

### SF2. Retry ignores `makeadfun_args = list(random.start = ...)` expressions other than `last.par.best` / `last.par`

- **Location:** [opal-lifecycle.R:164-169](R/opal-lifecycle.R#L164-L169) (compare `.opal_runtime_reset_random()` at [opal-object.R:535-547](R/opal-object.R#L535-L547))
- **Failing input and what happens:** `TMB::MakeADFun()` starts each inner optimisation from `eval(random.start)` inside `object$env$ff()`. `opal_obj()` allows `random.start` in `makeadfun_args` (e.g. `expression(last.par1[random])`, `expression(last.par2[random])`, or `expression(par[random])`). `build_runtime(start)` updates only `last.par.best[random]` and `last.par[random]`, leaving `last.par1[random]`, `last.par2[random]`, and `par[random]` at the configured random effects (`0`) and `last.par.ok` at `NULL`:
  ```r
  x <- opal_build(opal_obj(d, p, m, random = "rdev_y",
    makeadfun_args = list(random.start = expression(last.par1[random]))))
  ```
  When the first attach fails, `opal_fit()` emits `"Retrying from the fitted random effects."`, builds `second`, and then evaluates `eval(second$env$random.start)` -> `c(0, 0, ...)`, re-running the exact same failed start from configured random effects instead of from `random_start`. Also, `stopifnot(length(start) == length(random))` at line 166 runs only *after* a first-attempt failure, so a bad `random_start` stays silent whenever the first attach succeeds.
- **Reproduced:** **Verified** in R 4.6.2 (`eval(second$env$random.start, second$env)` evaluated to `c(0, 0)` on the retry attempt).
- **Suggested fix:** Check `random_start` once right after `first <- build_runtime()` (`stopifnot(is.numeric(random_start), length(random_start) == length(first$env$random), all(is.finite(random_start)))`), and in `build_runtime(start)` mirror `.opal_runtime_reset_random()` by updating `env$par[random] <- start`, `env$last.par.best[random] <- start`, `env$last.par[random] <- start`, and (when present in `env`) `env$last.par1[random] <- start`, `env$last.par2[random] <- start`, and `env$last.par.ok <- env$par`.

---

### SF3. Non-evaluation errors inside `attach_runtime()` trigger the retry, build a second runtime, and mark `attach_retried = TRUE`

- **Location:** [opal-lifecycle.R:175-203](R/opal-lifecycle.R#L175-L203), [opal-fit.R:646-702](R/opal-fit.R#L646-L702)
- **Failing input and what happens:** Design decision 4 and the comment at [opal-lifecycle.R:146-147](R/opal-lifecycle.R#L146-L147) specify that *only* an attach evaluation error at `opt$par` (`R/opal-fit.R:684-702`) is retried. However, `attach_runtime()` wraps the entire legacy `opal_fit(data = x$data, obj = object, opt = opt, ...)` constructor inside `tryCatch(..., error = ...)`, including input checks on `opt` (`opt$par`, `opt$objective`, `opt$convergence`), layout, bounds (`opt$par` outside `bounds`), and portability.
  ```r
  x <- opal_build(small_opal_object(TRUE))
  opt_inf <- list(par = opal_rtmb(x)$par, objective = Inf, convergence = 1L)
  opal:::.opal_attach_fit(x, opt_inf, check = FALSE, random_start = c(0, 0))
  # Note: stats::nlminb(c(log_B0 = 15), function(p) NaN, function(p) 0) returns
  # opt$objective = Inf, convergence = 0L without throwing.
  ```
  `attach_runtime(first)` stops at [opal-fit.R:652](R/opal-fit.R#L652) (`` "`opt$objective` must be one finite numeric value." ``) before `first$fn(opt$par)` is ever called. `.opal_attach_fit()` catches that validation error, emits `opal_fit_attach_retry` (`"The final attach from the configured random effects failed: `opt$objective` must be one finite numeric value. Retrying from the fitted random effects."`), calls `gc()`, tapes a second sparse-Hessian runtime, fails with the same validation error, and in `opal_multistart()` sets `table$attach_retried = TRUE`.
- **Reproduced:** **Verified** in R 4.6.2.
- **Suggested fix:** Either validate `opt` (or check `is.finite(opt$objective)` and `all(is.finite(opt$par))`) before `first <- build_runtime()`, or give the evaluation-check errors in [opal-fit.R:685-702](R/opal-fit.R#L685-L702) (plus any error thrown inside `obj$fn(opt$par)`) a dedicated condition class (e.g. `opal_attach_eval_error`) and catch only that class in `.opal_attach_fit()`.

---

### SF4. `test-attach-random-start.R` takes 165 s locally (11 Opakapaka Hessian tapes), mocks out `first$fn()` in every retry test, skips `check = TRUE` / I/O, and is absent from `_test-times.csv`

- **Location:** [test-attach-random-start.R:1-144](tests/testthat/test-attach-random-start.R#L1-L144), [_test-times.csv:1-92](tests/testthat/_test-times.csv#L1-L92)
- **Failing input and what happens:**
  1. **Test runtime and missing `_test-times.csv` entry:** The first two `test_that()` blocks ([test-attach-random-start.R:1-59](tests/testthat/test-attach-random-start.R#L1-L59)) build full Opakapaka random-effect runtimes (`rdev_y` random, 44 latent variables) and tape its sparse Hessian **11 times** across the two tests, taking **165.4 s** in R 4.6.2 (vs 103.8 s for all of `test-opal-compare.R` and 41.2 s for `test-multistart.R` on the same machine), even though Test 1 mocks `opal_fit` and uses nothing specific to Opakapaka. In addition, `test-attach-random-start.R` was not added to `tests/testthat/_test-times.csv` (see [.github/CONTRIBUTING.md:82](.github/CONTRIBUTING.md#L82)).
  2. **Mocking before `first$fn(opt$par)` and `check = FALSE` everywhere:** Every retry test ([test-attach-random-start.R:22](tests/testthat/test-attach-random-start.R#L22), [:73](tests/testthat/test-attach-random-start.R#L73), [:118](tests/testthat/test-attach-random-start.R#L118), [:137](tests/testthat/test-attach-random-start.R#L137)) aborts in a mocked `opal_fit` *before* calling `original(...)`, and every test sets `check = FALSE`. Consequently, no test in the suite ever executes a real failed `first$fn(opt$par)` inner solve, `R/opal-fit.R:685-695`, `opal_check()` on a retried fit, `opal_save()` / `opal_read(rebuild = TRUE)` on a retried fit, or `opal_attach_fit()` failing to re-attach a retried fit.
- **Reproduced:** **Verified** in R 4.6.2. An unmocked 2-year `small_opal_object(TRUE)` with high year-2 catch and `makeadfun_args = list(inner.control = list(mgcmax = ...))` genuinely fails `first$fn(opt$par)` at `rdev_y = 0`, succeeds on the retry with `check = TRUE`, round-trips `opal_save()` + `opal_clear_cache()` + `opal_read(rebuild = TRUE)`, and errors on `opal_attach_fit()` in ~3 s total.
- **Suggested fix:** Use `small_opal_object(TRUE)` (or one shared cached build) in Tests 1–2 to cut file wall time from ~165 s to <10 s, add one unmocked end-to-end retry test covering `check = TRUE`, `opal_save()` / `opal_read(rebuild = TRUE)`, and `opal_attach_fit()`, and add `test-attach-random-start.R` to `tests/testthat/_test-times.csv`.

---

## Nits

### N1. Multi-line first-attempt errors (such as `.opal_blas_note()`) are stripped in the stored record but left unstripped in the retry message and duplicated in the double-failure error

- **Location:** [opal-lifecycle.R:189-201](R/opal-lifecycle.R#L189-L201) (compare [opal-lifecycle.R:206](R/opal-lifecycle.R#L206))
- **Failing input and what happens:** When `first$fn(opt$par)` returns `NaN` on a machine with a faulty BLAS library, [opal-fit.R:690](R/opal-fit.R#L690) appends `\nThe BLAS library gives wrong results on this machine ...` via `.opal_blas_note()`. Line 206 strips `\n.*` for `diagnostics$optimisation$attach$error`, but lines 190–191 splice the multi-line `retried` into `message_text` before `" Retrying from the fitted random effects."`, and if the second attempt also fails, lines 198–200 embed the multi-line BLAS paragraph inside `(...)` *and* append `conditionMessage(e2)` (repeating the entire BLAS paragraph a second time).
- **Reproduced:** **Verified** in R 4.6.2.
- **Suggested fix:** Compute `first_line <- trimws(strsplit(retried, "\n", fixed = TRUE)[[1L]][1L])` once and use `first_line` in `message_text`, in the double-failure `stop(...)` (`conditionMessage(e2)` already carries any trailing BLAS note), and in `diagnostics$optimisation$attach$error`.

---

### N2. Bare `gc()` prints to `stdout` when `options(verbose = TRUE)` is set

- **Location:** [opal-lifecycle.R:195](R/opal-lifecycle.R#L195)
- **Failing input and what happens:** Under `options(verbose = TRUE)`, `opal_fit(x, verbose = 0L)` and `opal_multistart()` print `Garbage collection ... Ncells / Vcells` to `stdout` during a retry because `gc()` defaults to `verbose = getOption("verbose")`. Every other internal `gc()` call in the package ([opal-cache.R:152](R/opal-cache.R#L152), [opal-object.R:572](R/opal-object.R#L572), [opal-object.R:757](R/opal-object.R#L757)) uses `gc(verbose = FALSE)`.
- **Reproduced:** **Verified** in R 4.6.2.
- **Suggested fix:** Replace `gc()` with `gc(verbose = FALSE)`.

---

### N3. Extra `.opal_obj_compatible()` checksum warning on retry for saved objects with a modified model signature

- **Location:** [opal-lifecycle.R:196](R/opal-lifecycle.R#L196) -> [opal-object.R:301-303](R/opal-object.R#L301-L303)
- **Failing input and what happens:** Fitting a saved `opal_obj` whose `model$signature` differs from the current `opal_model` checksum emits `"The model implementation checksum differs from the saved object."` once per runtime build (`3` times without retry, `4` times with retry in a fresh session). The PR description notes that first-attempt warnings can appear twice after a retry; `opal_multistart()` already deduplicates `table$warning` via `unique(run$warnings)`.
- **Reproduced:** **Verified** in R 4.6.2.
- **Suggested fix:** Optional—`build_runtime()` already ran `.opal_obj_compatible(x)` on `first`, so `second <- build_runtime(random_start)` could muffle that specific duplicate checksum warning if desired.

---

### N4. Minor documentation gaps in `?opal_fit`, `?opal_attach_fit`, and PR description class name

- **Location:** [opal-fit.R:493-509](R/opal-fit.R#L493-L509), [opal-lifecycle.R:111-113](R/opal-lifecycle.R#L111-L113) ([opal_fit.Rd:143-159](man/opal_fit.Rd#L143-L159), [opal_attach_fit.Rd:21-25](man/opal_attach_fit.Rd#L21-L25))
- **Failing input and what happens:**
  1. `?opal_fit` documents `assessment$fit$diagnostics$optimisation$attach` (`retried`, `error`), without stating that `attach` is `NULL` (absent) when no retry occurred—so `if (fit$fit$diagnostics$optimisation$attach$retried)` throws `argument is of length zero` on unretried fits.
  2. The field lists for `diagnostics$optimisation` at [opal-fit.R:502-509](R/opal-fit.R#L502-L509) and [opal-lifecycle.R:111-113](R/opal-lifecycle.R#L111-L113) list `start` and `newton` ("when they apply") without `attach`.
  3. The PR description body writes `classed message (fit_attach_retry: ...)`; the internal `.opal_inform()` ID is `"fit_attach_retry"`, while the S3 condition class callers catch is `opal_fit_attach_retry` (which `?opal_fit` documents accurately).
- **Reproduced:** **Verified** against source and `.Rd` files.
- **Suggested fix:** State in `?opal_fit` that `attach` is `NULL` unless a retry occurred (use `isTRUE(...$attach$retried)`), add `attach` to both `optimisation` field summaries, and use `opal_fit_attach_retry` when copying the PR's `NEWS` note into a release `NEWS.md`.

---

## Design Questions (Non-Blocking)

1. **Refitting or jittering around a retried fit ([opal-lifecycle.R:244-249](R/opal-lifecycle.R#L244-L249), [opal-fit.R:490-500](R/opal-fit.R#L490-L500)):**  
   Under `#261`, refitting an already-fitted random-effect object (`opal_fit(fit, n_passes = 1L)` as in the Quickstart's refine loop, or `opal_multistart(fit, opal_jitter(fit, around = "fit"))` where `starts$start` is `fit$fit$opt$par`) starts `nlminb()` at `fit$fit$opt$par` on a runtime whose inner Laplace solves start from `fit$parameters` (`rdev = 0`). On an unmocked retried fit (verified in R 4.6.2), both calls fail immediately at iteration 0 with `"NA/NaN gradient evaluation"`, because `(opt$par, rdev = 0)` is the exact point that failed the first attach. `?opal_attach_fit` warns that a retried fit may not re-attach with `opal_attach_fit()`, whereas `?opal_fit` does not warn that refitting/jittering around a retried fit from its stored optimum has the same consequence unless `parameters` are updated first (e.g. `opal_update(fit, parameters = fit$fit$parameters)` or `init_from(cfg, fit)`). Should `?opal_fit` document this, or should a continuation refit (`start = NULL` on a retried fit) emit a hint if iteration 0 fails?

2. **`opal_multistart()` representative selection and `minima` columns when only some starts at a minimum retried ([opal-multistart.R:471-508](R/opal-multistart.R#L471-L508)):**  
   Two starts converging to the same minimum within `tolerance` can stop ~`1e-6` apart in `opt$par` near the boundary of the inner solver's basin from `rdev = 0`, so one attaches cleanly (`attach_retried = FALSE`) while the other retries (`attach_retried = TRUE`, path-dependent `last_par_best`). `.opal_multistart_minima()` and `.opal_multistart_best()` pick strictly by `which.min(table$objective)` and `minima` does not include `attach_retried`. Is purely objective-ordered selection intended here, or should `minima` surface `attach_retried` (or prefer a non-retried start among ties within numerical noise)?

3. **Catalogue of fit-time condition classes (`dev/CONFIG-SPEC.md` §9, `dev/DESIGN.md` §2 & §7):**  
   `CONFIG-SPEC.md` §9 catalogues every `opal_setup()` / verb / data condition ID (`opal_<id>`), enforced by `test-opal-setup-catalogue.R`. Fit-time classed conditions (`opal_converged_at_bounds`, `opal_posterior_at_bounds`, and now `opal_fit_attach_retry`) live outside that catalogue. As stages 1b–3 add engine/fitting diagnostics, would a small fit-condition table in `dev/` help keep condition classes discoverable and tested uniformly?

---

## What Was Checked and Found Clean

- **Design decision 1 (bit-identical non-retry path & `#261`):** Verified that when `attach_runtime(first)` succeeds, `first` is built and evaluated identically to `origin/dev`; `last_par_best`, `opt`, and `identity` match bit-for-bit, `diagnostics$optimisation$attach` remains `NULL`, and all `#261` tests in `test-random-effect-validation.R` pass.
- **Design decision 2 (runtime construction outside retry):** Verified that `first <- build_runtime()` runs before `tryCatch`, so `.opal_refit_runtime()` / Hessian-taping errors propagate untouched; `second <- build_runtime(random_start)` is also outside the inner `tryCatch`, so a second-build construction failure is not misreported as a second attach evaluation failure.
- **Memory & runtime cache hygiene:** Verified with `reg.finalizer()` on `first$env` in R 4.6.2 that `first <<- NULL; gc()` inside the `tryCatch` error handler finalizes `first$env` *before* `second` is constructed. Verified `.opal_cache_suspended()` restores `.opal_cache_state$suspended` via `on.exit()` on error without polluting or evicting entries in `.opal_obj_cache` or `.opal_fit_runtime_cache` (`test-runtime-cache.R` passes).
- **Persistence and downstream readers on a real retried fit:** Verified in R 4.6.2 on an unmocked retried fit that `opal_save()` + `opal_clear_cache()` + `opal_read(rebuild = TRUE)` succeeds because `.opal_obj_make_runtime()` initializes from `x$fit$parameters` (which `second$env$parList(opt$par)` populated with the fitted conditional modes), and that `opal_report()`, `opal_check()`, `opal_diagnose()`, `summary()`, `print()`, `opal_phase_records()`, `init_from()`, and `opal_mcmc()` all read the stored modes cleanly without re-triggering the `rdev = 0` failure.
- **Pre-PR stored fits & legacy imports:** Verified `opal_compare(what = "diagnostics")` on bundled pre-PR fits (`assessment_example.rds`, `io_yft_age_sf_fit.rds` -> `attach_retried = FALSE`; legacy `opaka_quickstart_fit.rds` without `optimisation` -> `attach_retried = NA`), all-mapped random-effect blocks (`length(x$random) > 0` with `length(object$env$random) == 0` -> `random_start = NULL`, no retry), and fixed-effect fits (`random_start = NULL`).
- **Forward-compatibility (`dev/DESIGN.md` §5–7 & `dev/CONFIG-SPEC.md`):** Verified `.opal_optimise_attach()` and `.opal_attach_fit()` index `object$env$random` generically without assuming `rdev_y`, zero initial values, single partitions, annual steps, or a specific catch/selectivity formulation.
- **Roxygen / `.Rd` sync and `NEWS.md` convention:** Verified all four modified `.Rd` files match their Roxygen blocks and confirmed from `git log origin/dev -- NEWS.md` that `NEWS.md` entries are batched at release rather than per-PR on `dev`.
