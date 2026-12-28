<!-- Gemini review of opal branch 307-reference-harness (0d096b8b), run by the user 2026-12-22; local paths shortened -->

# Code Review: PR Branch `fork/307-reference-harness` (`0d096b8b`, Issue #307)

## Blocking

### 1. `utils::install.packages()` in the stand-in child check fails unconditionally on Windows when `opal` is attached
- **Location:** [tests/testthat/test-reference-harness.R:710-713](tests/testthat/test-reference-harness.R#L710-L713)
- **Concrete failing input & what happens:** Run `Sys.setenv(NOT_CRAN = "true"); testthat::test_local(filter = "^reference")` (or `devtools::test()` / `R CMD check`) on Windows, with or without `OPAL_REFERENCE_LIBRARY` set. Both `pkgload::load_all()` (`test_local()`) and `library(opal)` ([tests/testthat.R:10](tests/testthat.R#L10)) attach `package:opal` on `search()`. On Windows only (`src/library/utils/R/windows/install.packages.R`), `utils::install.packages()` checks `search()` for `package:opal` in the calling session before inspecting `lib`, emits:
  ```text
  Warning: package 'opal' is in use and will not be installed
  ```
  and installs nothing into `library`. Line 712 (`reference_run(function() 1, library = library)`) then fails with `Error in benchmark_load(library): No installed opal package in library: ...` instead of reaching `reference_check_child()`.
- **Reproduced:** **Verified** on Windows (R 4.6.2): `[ FAIL 1 | WARN 1 | SKIP 3 | PASS 288 ]`.
- **Suggested fix:** Install the stand-in package in a subprocess where `opal` is not attached (for example `benchmark_child_process(function(src, lib) utils::install.packages(src, lib = lib, repos = NULL, type = "source", quiet = TRUE), list(source_dir, library))`, or `R --no-init-file CMD INSTALL` via `system2()` checking exit status `0L`). Verified on Windows that running `install.packages()` inside `callr::r()` produces the expected `"The reference child loaded opal 0.2.0 from ..."` error.

---

## Should-Fix

### 2. `dev/install-reference-library.R` invokes `R CMD INSTALL` without `--no-init-file` or `R_LIBS`, triggering `renv/activate.R` and losing `.libPaths()`
- **Location:** [dev/install-reference-library.R:69-71](dev/install-reference-library.R#L69-L71)
- **Concrete failing input & what happens:** Run `Rscript --no-init-file dev/install-reference-library.R ../opal-0.2.1-lib` from a fresh clone where dependencies (`RTMB`, `dplyr`, etc.) are installed in a user/system library rather than `./renv/library`, or call `install_reference_library()` from an R session with custom `.libPaths()`. Because line 69 calls `system2(file.path(R.home("bin"), "R"), c("CMD", "INSTALL", ...))` without `--no-init-file` and without `R_LIBS` set:
  1. Both the checkout root (`.`) and the unpacked `v0.2.1` archive (`scratch/opal`) contain `.Rprofile` (`source("renv/activate.R")`), whose sub-process bypass guard ([renv/activate.R:40-43](renv/activate.R#L40-L43): `!is.na(rlibs) && !is.na(rcmd)`) is `FALSE` when `R_LIBS` is unset.
  2. `R CMD INSTALL` runs `renv/activate.R`, downloads and installs `renv 1.3.1` into `./renv/library` inside the checkout (contrary to the header comment at lines 9–10), replaces `.libPaths()` with that unpopulated `renv` library, and aborts with:
     ```text
     ERROR: dependencies 'dplyr', 'forecast', 'ggplot2', 'ggridges', 'reshape2', 'rlang', 'RTMB', 'RTMBdist', 'scales', 'SparseNUTS' are not available for package 'opal'
     ```
  3. By contrast, `check_library_loads()` at [dev/install-reference-library.R:17-22](dev/install-reference-library.R#L17-L22) uses `benchmark_child_process()` (`libpath = .libPaths(), user_profile = FALSE`), so installation and load-checking disagree on both profiles and `.libPaths()`.
- **Reproduced:** **Verified** on Windows (R 4.6.2).
- **Suggested fix:** Mirror [.github/scripts/setup-r-env.R:47-53](.github/scripts/setup-r-env.R#L47-L53): set `R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep)` around the `R CMD INSTALL` call (restoring with `on.exit()`) and pass `"--no-init-file"` before `"CMD"` (`c("--no-init-file", "CMD", "INSTALL", "--no-docs", ...)`). Setting `R_LIBS` both forwards `.libPaths()` on all platforms and disables `renv/activate.R` inside `R CMD INSTALL` sub-processes; verified on Windows (exit code `0`, `./renv/library` not created).

### 3. `helper-reference.R` relies implicitly on `helper-skip.R` for `reference_tolerance()` and mishandles invalid `OPAL_REFERENCE_TOL`
- **Location:** [tests/testthat/helper-reference.R:562](tests/testthat/helper-reference.R#L562) (calling [tests/testthat/helper-skip.R:8-10](tests/testthat/helper-skip.R#L8-L10))
- **Concrete failing input & what happens:**
  1. Source `tests/testthat/helper-benchmark.R` and `tests/testthat/helper-reference.R` (the pair sourced in [dev/install-reference-library.R:11-12](dev/install-reference-library.R#L11-L12), [dev/update-reference-values.R:10-11](dev/update-reference-values.R#L10-L11), and [tests/testthat/helper-reference.R:89-91](tests/testthat/helper-reference.R#L89-L91)) without `helper-skip.R`, and call `expect_matches_reference(..., model = "opaka")` with no 0.2.1 library: fails with `Error: could not find function "reference_tolerance"`.
  2. With `helper-skip.R` loaded, `reference_tolerance()` is `as.numeric(Sys.getenv("OPAL_REFERENCE_TOL", "1e-6"))` without validation (unlike `benchmark_tolerance()` at [tests/testthat/helper-benchmark.R:814-820](tests/testthat/helper-benchmark.R#L814-L820)):
     - `OPAL_REFERENCE_TOL="-1"` is silently clamped to `0` by `pmax(reference_tolerances(tolerance, requested), -1)`, causing cross-platform stored comparisons to fail at `~1e-16` with no indication that `OPAL_REFERENCE_TOL` was invalid.
     - `OPAL_REFERENCE_TOL="abc"` (or `OPAL_REFERENCE_TOL=""` on POSIX, where `Sys.getenv` returns `""`) produces `NA_real_`, warns `NAs introduced by coercion`, and errors naming `` `tolerance` `` instead of `OPAL_REFERENCE_TOL`.
- **Reproduced:** **Verified** on R 4.6.2.
- **Suggested fix:** Define the stored-comparison floor directly in `helper-reference.R` (either fixed `1e-6` per design decision 1, or a validated reader that treats empty string as `"1e-6"` and errors naming `OPAL_REFERENCE_TOL` if non-finite or `< 0`).

### 4. `reference_compare(..., quantities = "all")` fails on matching `NULL` report elements
- **Location:** [tests/testthat/helper-reference.R:444-449](tests/testthat/helper-reference.R#L444-L449) (with [tests/testthat/helper-reference.R:428-430](tests/testthat/helper-reference.R#L428-L430))
- **Concrete failing input & what happens:**
  ```r
  rec <- list(opal_version = "0.2.1", par_names = "a",
              points = list(start = list(par = c(a = 1),
                                         values = list(objective = 1, gradient = 1, extra = NULL))))
  reference_compare(rec, rec, quantities = "all")
  ```
  Line 429 includes `"extra"` in `quantities` via `names(x$values)`, and line 444 tests presence with `is.null(b$values[[quantity]])` instead of `!quantity %in% names(b$values)`. Comparing `rec` with itself returns `pass = FALSE, note = "missing in reference"`.
- **Reproduced:** **Verified** on R 4.6.2 (none of the four bundled models currently emit a `NULL` `REPORT()` slot, so `test-reference-0.2.1.R` passes today, but any custom `read()` or future model returning `NULL` for an inactive slot hits this).
- **Suggested fix:** Check `!quantity %in% names(b$values)` and `!quantity %in% names(a$values)` at line 444 (`reference_compare_value(NULL, NULL, ...)` already returns `pass = TRUE` via `identical()`).

---

## Nits

### 5. `reference_check_child()` does not verify `RemoteSha` when `library` is passed explicitly to `reference_run()`
- **Location:** [tests/testthat/helper-reference.R:104-113](tests/testthat/helper-reference.R#L104-L113)
- **Concrete failing input & what happens:** Calling `reference_run(fun, library = lib)` directly with a `lib` containing a post-`v0.2.1` commit installed before the `0.2.2` version bump (`e0cba6f`) passes `reference_check_child(lib)` because `Version` is `"0.2.1"` and `RemoteSha` is only checked in `reference_library_problem()`, which `reference_run()` skips when `library` is supplied explicitly.
- **Reproduced:** **Plausible** (verified by code inspection and `git log e02006d0..e0cba6f -- DESCRIPTION`; default callers go through `reference_library()`, which does check `RemoteSha`).
- **Suggested fix:** Call `reference_library_problem(library)` inside `reference_check_child(library)` after checking the loaded namespace path and version.

### 6. `CONTRIBUTING.md` implies only Opakapaka has stored 0.2.1 fallback values
- **Location:** [.github/CONTRIBUTING.md:133-134](.github/CONTRIBUTING.md#L133-L134)
- **Concrete failing input & what happens:** Line 133 states *"Without the library, Opakapaka is compared with stored 0.2.1 values and every such test shows as skipped, with the reason."* In fact `_reference/opal-0.2.1.rds` stores all four bundled models, and running with `OPAL_EXTENDED_TESTS=true` and no library compares all four models against stored values (which is why [tests/testthat/test-reference-0.2.1.R:12](tests/testthat/test-reference-0.2.1.R#L12) explicitly skips the three heavy models under `R_COVR=true`).
- **Reproduced:** **Verified** against `_reference/opal-0.2.1.rds` and `helper-reference.R:545-570`.
- **Suggested fix:** Reword to *"Without the library, Opakapaka (and the three larger bundled models when `OPAL_EXTENDED_TESTS=true`) is compared with stored 0.2.1 values..."*.

### 7. Named `tolerance` typos with `quantities = "all"` are caught live but not in the stored-values fallback
- **Location:** [tests/testthat/helper-reference.R:561](tests/testthat/helper-reference.R#L561)
- **Concrete failing input & what happens:** `expect_matches_reference(current_opaka, model = "opaka", quantities = "all", tolerance = c(B_zero = 1e-3))` without the 0.2.1 library unions `names(tolerance)` into `requested` (`union(available, names(tolerance))`), leaving `B0` at `1e-6` without error locally, then failing in CI when the live library is present.
- **Reproduced:** **Plausible** (intentional trade-off so valid `report$*` names absent from `stored` do not error without the library).
- **Suggested fix:** Optional: inside `expect_record`, once `current` is evaluated, validate `names(tolerance)` against `union(available, names(current$points[[1L]]$values))`.

---

## Design Questions (Stage 1b / Coming Engine)

1. **Parameter transformations or count differences vs pure permutations:**
   [tests/testthat/helper-reference.R:227-260](tests/testthat/helper-reference.R#L227-L260) and [420-438](tests/testthat/helper-reference.R#L420-L438) support renaming and reordering `obj$par` via `par_names` and `index`, but require `length(obj$par)` to equal 0.2.1's active parameter count, map values solely by permutation (`own[index] <- par`), and enforce `identical(current$par_names, reference$par_names)` and `reference_same_par()`. Under [dev/DESIGN.md](dev/DESIGN.md#L738) (fishery-term units in configuration tables, adapter removed in Stage 1b), will the Stage 1b `obj$par` under the legacy preset always keep 0.2.1's exact active parameter count and parameter scales (e.g. per-step vs annual rates, selectivity parameter slots), or will `reference_record()` eventually need an optional `par_map(par)` / Jacobian hook (or an option in `reference_compare()` to compare reported trajectories at equivalent biological points when `par` scales differ)?
2. **Column-major array flattening vs chronological step order (`catch_predicted`):**
   Because `reference_compare_value()` compares `as.double()` vectors, multi-dimensional arrays must match 0.2.1's dimension order (`catch_pred_ysf[year, season, fishery]`, where `year` varies fastest and `season` second). All four currently bundled models have `n_season = 1` (quarterly models encode quarters as 256/268 pseudo-years), so `[step, fishery]` and `[year, season, fishery]` flatten identically on those four fixtures — *until* a model with `n_season > 1` is compared, where chronological `step` order (`season` fastest, `year` second) is transposed relative to `(year, season)`. Naming `catch_predicted`'s `(year, season, fishery)` order in [.github/CONTRIBUTING.md:137](.github/CONTRIBUTING.md#L137) (not only in the comment at `helper-reference.R:219`) would make this explicit for the Stage 1b reader author.
3. **`mutant_opaka()` in `test-reference-harness.R` is coupled to 0.2.0's internal AST:**
   [tests/testthat/test-reference-harness.R:75-100](tests/testthat/test-reference-harness.R#L75-L100) rewrites `number0_ysa[y + 1, 1, 1] <- ...` inside `asNamespace("opal")$do_dynamics` and asserts `stopifnot(edits == 1L)`. When Stage 1b replaces `do_dynamics` and drops `number0_ysa` (`N[age, p]` with no time axis), this harness self-test will break even if the new engine and reader are exact. Building `mutant_opaka()` from a small self-contained RTMB model function (or mutating the reader/record) would decouple the harness's own unit test from `R/` internals.

---

## Checked and Found Clean

- **Diff scope:** Only the 10 expected files changed against `origin/dev`; zero changes under `R/`.
- **Live 0.2.1 comparison on Windows (all four models):** With `OPAL_REFERENCE_LIBRARY`, `NOT_CRAN=true`, and `OPAL_EXTENDED_TESTS=true` (after bypassing Finding #2 with `RENV_CONFIG_AUTOLOADER_ENABLED=FALSE`), [tests/testthat/test-reference-0.2.1.R](tests/testthat/test-reference-0.2.1.R) passed bit-for-bit (`tolerance = 0`, `quantities = "all"`) across all four bundled models in 208.4 s (`opaka` 8.2 s, `io_yft` 62.6 s, `opal_baseline` 70.4 s, `wcpo_bet` 67.2 s). All four stored records in `_reference/opal-0.2.1.rds` (generated on `x86_64-conda-linux-gnu`) also matched live Windows 0.2.1 within `1e-6` ([tests/testthat/test-reference-harness.R:136](tests/testthat/test-reference-harness.R#L136), 106.0 s cold; 0 s extra in a combined `test_local()` run via `.reference_cache`).
- **Windows paths with spaces and installed HEAD isolation:** Verified `install_reference_library()` and `reference_run()` succeed when both `TEMP`/`TMPDIR` and the target `library` path contain spaces; verified that when HEAD (`opal 0.2.3`) is installed and attached in the parent's `.libPaths()`, the child still loads `0.2.1` from `OPAL_REFERENCE_LIBRARY` (`test-reference-0.2.1.R` passed).
- **Fork PR workflow ([.github/workflows/reference.yaml](.github/workflows/reference.yaml)):** Uses `pull_request` (never `pull_request_target`), `permissions: contents: read`, and `persist-credentials: false`. Verified anonymous shallow fetch (`git init` + `git fetch -q --depth 1 --no-tags https://github.com/N-DucharmeBarth-NOAA/opal.git e02006d04cbbada890f7998604c41b2588a0e879` with `credential.helper=`) succeeds with exit code `0` without adding objects or refs to the checkout. Under `setup-opal-env`, `renv` populates `${{ github.workspace }}/renv/library`, which `benchmark_child_process()` passes via `libpath = .libPaths()` with `user_profile = FALSE`. Zero-row runs and skipped tests fail the step, top-level `skip*` calls in `test-reference-*.R` are blocked by AST scan, and reference calls outside `test-reference-*.R` are rejected; expected wall time (~5 min + setup) fits comfortably inside `timeout-minutes: 60`.
- **False-pass & numerical design invariants:** Verified 1-ULP failure at `tolerance = 0`, max-reference-magnitude relative tolerance scaling, `NA`/`NaN`/`Inf`/`-Inf` kind-and-position matching, non-finite reference `objective` (even when excluded from `quantities`) and `gradient` failing, empty-comparison failure (`NROW(comparison) > 0L`), `par_names`/`index` permutation algebra (`obj$par[index]`, `own[index] <- par`, `gr[index]`), session-invariant `reference_inputs_hash()`, BLAS thread inheritance (`OMP_NUM_THREADS`, `OPENBLAS_NUM_THREADS`, `MKL_NUM_THREADS` including `NA` unsetting) in `reference_run()` while `benchmark_child_process()` keeps `"1"`, `R_COVR=true` skipping heavy models, and random-effect (`random = "rdev_y"`) `last.par` after `fn` + `gr` matching `last.par.best` and `RTMB::sdreport()` bit-for-bit (`max_diff = 0`).
- **Other `helper-benchmark.R` callers, CRAN mode, `R CMD build`, and leaks:** Verified `run_benchmarks()` and all `dev/*benchmark*.R` scripts keep identical `callr::r` arguments and single-thread settings; CRAN mode (`NOT_CRAN=false`, non-interactive) finishes in 3.3 s (`0` failures/errors, no models built); `R CMD build` packages `_reference/opal-0.2.1.rds` cleanly; `_test-times.csv` passes `test-test-times-report.R`; scratch directories are removed via `on.exit()`, no `R`/`Rscript`/`Rterm` child processes leak, and `reference_run()` mutates no environment variables; working tree left clean at `0d096b8b`.

## System Tested On
- **OS:** Windows (`x86_64-w64-mingw32/x64`, 64-bit, PowerShell)
- **R / Packages:** `R version 4.6.2 (2026-10-29 ucrt)`, `RTMB 2.0`, `TMB 1.9.27`, `callr 3.8.0`, `testthat 3.3.2`
