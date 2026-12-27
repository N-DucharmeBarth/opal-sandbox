# Code Review: `409-len-mid-workspace` (`ca85ff29...bc6ecfb2`)

Environment: R 4.6.2 on Windows (`devtools::test(filter = "length-grid|opal-object|lifecycle|opal-io|weight|selectivity")`: **1063 passed, 0 failed, 0 warnings, 1 skipped**). All findings below were reproduced against commit `bc6ecfb2`.

---

## Blocking

None. No build, rebuild, simulation, MCMC, phased-fit, OSA, or projection path was found that can still silently read `len_mid` from `.GlobalEnv`, and sound older saved fits (`opal_fit` and `opal_obj`) whose length grid can be derived still rebuild and convert.

---

## Should-fix

### 1. `opal_profile()` swallows `opal_data_length_grid` into per-point rows instead of stopping (unless `prior_mapped_only = TRUE`)
- **Location:** [R/opal-sensitivity.R:45-110](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/opal-sensitivity.R#L45-L110)
- **Failing input & what happens:** Take a fitted `opal_obj` saved before #409 whose `data` has `len_lower` and `len_upper`, no `len_mid`, and an unusable `n_len` (e.g. `n_len = "17"`), read back with `opal_read(file)` (`rebuild = FALSE` by default):
  ```r
  inputs <- opaka_quickstart_inputs()
  x <- opal_obj(inputs$data, inputs$parameters, inputs$map)
  rt <- opal_rtmb(x)
  fit <- opal_attach_fit(x, list(par = rt$par, objective = as.numeric(rt$fn(rt$par)),
                                 convergence = 0L), check = FALSE)
  fit$data$len_mid <- NULL
  fit$data$n_len <- "17"
  fit <- opal:::.opal_obj_seal(fit)

  opal_profile(fit, "log_B0", fit$fit$opt$par[["log_B0"]] + c(-0.1, 0.1))
  ```
  `opal_build(fit)`, `opal_fit(fit)`, and `opal_multistart(fit, ...)` all stop with `opal_data_length_grid`, and `opal_profile()` **also** stops with `opal_data_length_grid` when `isTRUE(get_lambdas(x$data)$prior_mapped_only) && length(x$data$priors) > 0` (via `.opal_runtime_data()` at line 70). With default `prior_mapped_only = FALSE`, however, `opal_profile()` skips `.opal_runtime_data()`, enters the `for (i in seq_along(values))` `tryCatch` loop, catches `opal_data_length_grid` from `opal_build(candidate)` at each point, and returns an `opal_obj` with `passes = FALSE` rows instead of raising `opal_data_length_grid` (the same happens for a stored fit missing `len_lower`/`len_upper` from #357).
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Validate/fill the length grid once before the loop in `opal_profile()` right alongside `.opal_validate_catch_observations(x$data, "object")` ([R/opal-sensitivity.R:48](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/opal-sensitivity.R#L48)), e.g.:
  ```r
  .opal_require_len_mid(.opal_fill_length_grid(x$data))
  ```
  so every profile path fails up front with `opal_data_length_grid`, matching #338's rule in [CONFIG-SPEC.md:2622](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/dev/CONFIG-SPEC.md#L2622).

---

### 2. `.opal_uses_len_mid()` ignores `weight` and `sel_fa_external` supplied in `parameters`, refusing models that previously built cleanly without `len_mid`
- **Location:** [R/length-grid.R:87-91](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/length-grid.R#L87-L91) (and callers at [R/opal-object.R:459](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/opal-object.R#L459), [R/opal-lifecycle.R:48](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/opal-lifecycle.R#L48), [R/lambdas.R:173](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/lambdas.R#L173), [R/opal-fit.R:1061](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/opal-fit.R#L1061))
- **Failing input & what happens:** In [R/model.R:105](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/model.R#L105), `getAll(data, parameters, warn = FALSE)` binds both `data` and `parameters` into `opal_model()`'s local frame, and `resolve_bio_vector()` ([R/utils.R:24](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/utils.R#L24)) explicitly supports `vec` passed as an AD parameter inside `opal_model()`. When `weight` (or `sel_fa_external`) is supplied in `parameters` instead of `data`:
  ```r
  ex <- opal_example_inputs()
  d <- ex$data; d$len_mid <- NULL; d$n_len <- "3"; d$lf_switch <- 0L
  p <- ex$parameters; p$weight <- c(1, 2, 3, 4, 5)
  m <- ex$map; m$weight <- factor(rep(NA, 5))

  opal_obj(d, p, m)
  ```
  Before this branch (`ca85ff29`), `exists("weight", inherits = FALSE)` at [R/model.R:174](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/model.R#L174) was `TRUE`, `len_mid` was never read (even with `assign("len_mid", c(999, 999, 999), globalenv())`), and `opal_build(opal_obj(d, p, m))` returned the exact reference objective (`111.6151`). The same holds when `d$weight <- 1:5`, `d$sel_fa_external <- NULL`, and `p$sel_fa_external` holds the fixed array. On `bc6ecfb2`, `.opal_uses_len_mid(data)` inspects only `data` and refuses both inputs with `opal_data_length_grid`.
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Pass `parameters = NULL` to `.opal_uses_len_mid(data, parameters = NULL)` / `.opal_require_len_mid(data, parameters = NULL)`:
  ```r
  .opal_uses_len_mid <- function(data, parameters = NULL) {
    !any(c("weight") %in% c(names(data), names(parameters))) ||
      (is.null(data[["sel_fa_external"]]) && is.null(parameters[["sel_fa_external"]]) &&
         (is.null(data[["sel_basis_f"]]) || any(data[["sel_basis_f"]] %in% 1)))
  }
  ```
  Pass `parameters` at all four call sites (in `opal_update()`, evaluate `.opal_require_len_mid(x$data, x$parameters)` after both `data` and `parameters` updates have been applied so removing `weight` from `parameters` is also caught).

---

### 3. `$` partial matching on `data$sel_basis_f` in `get_selectivity()` disagrees with `data[["sel_basis_f"]]` in `.opal_uses_len_mid()`
- **Location:** [R/length-grid.R:90](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/length-grid.R#L90) vs [R/selectivity.R:347](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/selectivity.R#L347)
- **Failing input & what happens:** `get_selectivity()` reads `data$sel_basis_f` with `$` (partial matching), whereas `.opal_uses_len_mid()` reads `data[["sel_basis_f"]]` (exact matching). A hand-edited list with a longer prefix-matching name such as `sel_basis_fleet = c(2L, 2L)` (or `sel_basis_fishery = c(2L, 2L)`):
  ```r
  ex <- opal_example_inputs()
  d <- ex$data
  d$len_mid <- NULL; d$n_len <- "3"; d$lf_switch <- 0L
  d$weight <- c(1, 2, 3, 4, 5)
  d$sel_fa_external <- NULL
  d$sel_basis_fleet <- c(2L, 2L)

  opal_obj(d, ex$parameters, ex$map)
  ```
  Before this branch (`ca85ff29`), `get_selectivity()` partial-matched `data$sel_basis_f` to `c(2L, 2L)`, evaluated both curves on age without reading `len_mid` (even with `len_mid` poisoned in `globalenv()`), and gave the exact age-based objective (`337.418`). On `bc6ecfb2`, `data[["sel_basis_f"]]` is `NULL`, so `.opal_uses_len_mid()` returns `TRUE` and `opal_obj()` refuses the list with `opal_data_length_grid`. (Note the reverse direction is safe: if `data[["sel_basis_f"]]` is non-`NULL`, exact matching wins in `data$sel_basis_f` too, so partial matching cannot cause a workspace leak.)
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Keep the two lookups identical: either read `data$sel_basis_f` in `.opal_uses_len_mid()` so it reflects what `get_selectivity()` (and [R/opal-estimates.R:793](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/opal-estimates.R#L793), [R/opal-legacy.R:256](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/opal-legacy.R#L256)) actually reads on the v6 contract, or change `get_selectivity()` to `data[["sel_basis_f"]]` if partial matching on `sel_basis_f` is intentionally disallowed.

---

### 4. `.opal_build()` omits `.opal_require_len_mid()` when filling a stored unbuilt object's grid
- **Location:** [R/opal-object.R:1026](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/opal-object.R#L1026)
- **Failing input & what happens:** All other `.opal_fill_length_grid()` call sites in the object/fit workflow were wrapped in `.opal_require_len_mid()`, except `.opal_build()` line 1026 (`x$data <- .opal_fill_length_grid(x$data)`). For a stored, unbuilt `opal_obj` (`x$build` is `NULL`) whose `parameters` are unresolved (or whose `map`/`phases` fail checks on lines 1028–1055):
  ```r
  inputs <- opaka_quickstart_inputs()
  unbuilt <- opal_obj(inputs$data) # parameters = NULL, model = NULL
  unbuilt$data$len_mid <- NULL
  unbuilt$data$n_len <- "17"
  unbuilt <- opal:::.opal_obj_seal(unbuilt)

  opal_build(unbuilt)
  ```
  Whereas `opal_obj(unbuilt$data)` (and `opal_build()` when `len_lower` is also absent) stops immediately with classed `opal_data_length_grid`, `opal_build(unbuilt)` passes line 1026 and stops at line 1029 with unclassed `"Supply parameters or an explicit bundled 'model' configuration."` (or `opal_obj_index_q_length` / parameter / phase errors before `.opal_obj_make_runtime()` runs at line 1057).
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Update [R/opal-object.R:1026](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/opal-object.R#L1026) to `x$data <- .opal_require_len_mid(.opal_fill_length_grid(x$data))` (passing `x$parameters` as well if Finding 2 is adopted).

---

## Nit

### 5. `.opal_require_len_mid()` error text can contradict zero-length edges and mentions refitting on unfitted calls
- **Location:** [R/length-grid.R:98-102](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/length-grid.R#L98-L102)
- **Failing input & what happens:**
  1. With `d <- opaka_quickstart_inputs()$data; d$len_lower <- numeric(0); d$len_upper <- numeric(0); d$len_mid <- NULL; d$n_len <- 0L`, `opal_obj(d, ...)` aborts saying *"`len_lower`, `len_upper` and the number of bins `n_len` do not agree or are not numbers"*, even though all three are numeric and all have/specify length `0` (it failed because `.opal_length_grid_fields()` requires `n_len >= 1`). (Note also that if `n_len <- NULL` on the same zero-length edges, `.opal_fill_length_grid()` sets `len_mid = numeric(0)` and lets `opal_obj()` succeed, failing later inside `get_pla()` — still without touching workspace `len_mid`.)
  2. The final sentence *"A fit made with this list has to be made again."* is emitted unconditionally, including on `opal_obj(bad, ...)` and `opal_update(good, data = bad)` where no fit exists (contrast `.opal_validate_catch_observations()` in [R/opal-validation.R:296-309](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/opal-validation.R#L296-L309), which scopes recovery text by caller).
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Reword `"or are not numbers"` to `"or are not valid (at least 1 bin)"` (and optionally require `n >= 1L` at [R/length-grid.R:62](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/length-grid.R#L62) so `len_lower = numeric(0), len_upper = numeric(0), n_len = NULL` is caught here too), and include the `"A fit made with this list..."` sentence only when called from `rebuild_opal_object()` / fitted-object paths.

---

### 6. Catalogue row in `dev/CONFIG-SPEC.md` and `?rebuild_opal_object` omit legacy `opal_fit` rebuilds
- **Location:** [dev/CONFIG-SPEC.md:2625](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/dev/CONFIG-SPEC.md#L2625), [R/opal-fit.R:1022-1038](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/opal-fit.R#L1022-L1038) ([man/rebuild_opal_object.Rd](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/man/rebuild_opal_object.Rd))
- **Failing input & what happens:** Commit `fcf73ab6` added `.opal_require_len_mid()` (and `bc6ecfb2` added `.opal_fill_length_grid()`) to `rebuild_opal_object()`, so `rebuild_opal_object()`, `read_opal_fit(rebuild = TRUE)`, `opal_fit_object()`, `opal_fit_report()`, `update_opal_fit()`, `opal_from_fit()`, `opal_read()`, and `opal_save()` now fill the grid or raise `opal_data_length_grid` on legacy `opal_fit` objects. However, `data_length_grid` in `dev/CONFIG-SPEC.md:2625` still lists only *"a data list given to `opal_obj()` or `opal_update(data = )`, or held by a stored object that is built"* (compare `data_catch_invalid` at line 2622, which explicitly lists legacy `opal_fit` callers), and `?rebuild_opal_object` does not mention length-grid filling or `opal_data_length_grid` (unlike `?opal_obj`, `?opal_update`, and `?opal_build`).
- **Status:** Verified (by inspection of docs and commit diff).
- **Suggested fix:** Mention `rebuild_opal_object()` (and legacy `opal_fit` conversion/rebuild callers) in the `data_length_grid` row of `dev/CONFIG-SPEC.md` and add a sentence to `rebuild_opal_object()`'s `@details` roxygen block.

---

## Design Questions (Non-blocking, per `dev/DESIGN.md` §1–§2)

1. **Single source of truth for whether `len_mid` is needed ([dev/DESIGN.md](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/dev/DESIGN.md) §2 Principle 2 & §7):** Keeping validation out of `opal_model()` follows Principle 2 (*"Validation, defaults, unit conversion and legacy handling belong in setup"*), and `opal_model()` itself remains untouched (preserving its implementation checksum). At the same time, `.opal_uses_len_mid()` duplicates `opal_model()`'s and `get_selectivity()`'s branching rules in a second place, which is how Findings 2 and 3 arose and could drift again if any length-dependent biology or selectivity option is added before contract `v7` replaces the 0.2.0 list adapter ([R/engine-inputs.R:86-93](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/engine-inputs.R#L86-L93) already makes `length_bins = NULL` explicit in the new engine). Should `get_selectivity()` and `.opal_uses_len_mid()` share one small helper for resolving `sel_basis_f` until the 0.2.0 adapter is retired in stage 1b?
2. **Structural fix for workspace fallback (Intended #4 & [dev/DESIGN.md](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/dev/DESIGN.md) §5):** Because `opal_model`'s enclosing environment is `asNamespace("opal")`, whose parent chain reaches `.GlobalEnv`, any unbound symbol after `getAll(data, parameters)` resolves in `.GlobalEnv`. For the separate follow-up issue noted in Intended #4, evaluating the body (or binding `opal_globals()` + `data` + `parameters` in a child of `baseenv()` / `asNamespace("RTMB")` without `.GlobalEnv` on the search path) would close the entire class of workspace-capture bugs at once without per-field guards.

---

## What Was Checked and Found Clean

- **All `RTMB::MakeADFun` / runtime construction paths:** Checked `opal_obj()`, `opal_build()`, `opal_rtmb()` (including `simulate()`), `opal_fit()` (single-phase, multi-phase via `.opal_phase_runtime()`, and random-effect refit runtimes), `opal_attach_fit()`, `opal_mcmc()` (both Laplace and joint `random = NULL` rebuild at [R/opal-mcmc.R:124](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/opal-mcmc.R#L124)), `opal_jitter()`, `opal_multistart()`, `opal_grid()`, `opal_project()` / `project_dynamics()`, `opal_osa()`, `opal_data_weights()`, `opal_bias_adjust()`, `opal_msy()`, `opal_posterior()`, `opal_diagnose()`, `opal_report()`, `plot_*()`, `rebuild_opal_object()`, `opal_fit_object()`, `opal_from_fit()`, `opal_read()`, and `opal_save()`. Every runtime build routes through `.opal_runtime_data()` or `rebuild_opal_object()`, and session caches (`.opal_obj_cache`, `.opal_fit_runtime_cache`, `.opal_cache_state$checked`) never cache an unverified missing-`len_mid` runtime.
- **Exact negation of `.opal_uses_len_mid()` vs `opal_model()` for `data`-only inputs:** Verified that when `"weight" %in% names(data)` (including weight-at-age of length `n_age`, weight-at-length of length `n_len` resolved through `pla`, and `weight = NULL` which `getAll()` binds in `opal_model()`'s frame and `resolve_bio_vector()` rejects before `len_mid`) and either `!is.null(data[["sel_fa_external"]])` (2-D `[n_fishery, n_age]`, 3-D `[n_fishery, n_year, n_age]`, or invalid rank/season arrays which `opal_model()` stops on without reading `len_mid`) or `data[["sel_basis_f"]]` has no `1`s (`.validate_sel_basis()` rejects non-numeric, `NA`, wrong-length, or codes outside `{1, 2}`), `opal_model()` never evaluates `len_mid`. Also checked `n_fishery = 0`, which fails earlier with `` `n_fishery` must be a positive integer ``.
- **`n_len` and edge-vector edge cases in `.opal_fill_length_grid()`:** Checked `n_len` as `NA`, character (`"3"`), length-0, vector (`c(3, 3)`), non-integer (`2.5`), named scalar (`c(bins = 17L)`), and disagreeing with `length(len_lower)`, as well as non-uniform contiguous edges (`len_lower` + `len_upper` without `len_mid`), explicit `list(len_mid = NULL)` (`data["len_mid"] <- list(NULL)`), and `$` vs `[[` on `len_mid` / `len_mids` / `len_midpoints` (all grid lookups in [R/length-grid.R](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/R/length-grid.R) use exact `[[`, so a `len_mids` typo cannot spoof `data[["len_mid"]]`).
- **Legacy `opal_fit(data, obj, opt)` (Intended #3) and `#356` interaction:** Verified that `opal_fit(data, obj, opt)` accepts a user-built `obj` without checking `data`, `opal_fit_report()` works in-session (emitting `opal_fit_object_not_rebuilt` warning and falling back to `obj` when `map` fixes random deviations), and cross-session rebuilds (`rebuild_opal_object()`, `opal_from_fit()`, `opal_save()`) stop with `opal_data_length_grid`.
- **Bundled `.rds` fixtures and older saved fits (Intended #2):** Verified `opaka_quickstart_fit.rds`, `assessment_example.rds`, `io_yft_age_sf_fit.rds`, and `opal-obj-v1.rds`, plus synthetic 0.1.x/0.2.x `opal_fit` and `opal_obj` payloads with `len_mid` or all three grid vectors stripped.
- **Reversion check on new tests:** Verified that reverting each of the four production call sites (`opal_obj()`, `opal_update()`, `.opal_runtime_data()`, `rebuild_opal_object()`) individually causes at least one assertion in [tests/testthat/test-length-grid.R:289-363](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-409/tests/testthat/test-length-grid.R#L289-L363) to fail.
