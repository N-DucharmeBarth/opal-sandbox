<!-- Gemini review of opal branch 357-raw-inputs-osa-include (a4654576), run by the user 2026-12-22; local paths shortened -->

# Code Review: `N-DucharmeBarth/opal` `357-raw-inputs-osa-include` (`a4654576` vs `origin/dev` `b69f483b`)

Environment: Windows, R 4.6.2 (`2026-10-29 ucrt`). `devtools::test(filter = "length-grid|osa|opal-setup|opal-baseline")` passed with `[ FAIL 0 | WARN 0 | SKIP 3 | PASS 1472 ]`. Note: no open PR object for `357-raw-inputs-osa-include` was visible on GitHub via the public API at review time; issues `#357` and `#349` were checked after completing all findings below.

---

## Findings

### Blocking

#### B1. `opal_from_legacy()` bypasses `.opal_fill_length_grid()` and only validates `data$len_mid` when already non-`NULL`, letting invalid, incomplete, or non-uniform length grids past `opal_from_legacy()` and `opal_setup()`
- **Location:** [R/opal-legacy.R:146-166](R/opal-legacy.R#L146-L166) (downstream at [R/opal-legacy.R:331-334](R/opal-legacy.R#L331-L334) and [R/opal-estimates.R:150-152](R/opal-estimates.R#L150-L152))
- **Concrete failing inputs and what happens:**
  `opal_from_legacy()` checks grid uniformity only inside `if (!is.null(data$len_mid))` and never checks `len_lower`, `len_upper`, or missing scalar grid definitions via `.opal_fill_length_grid()`. Lists without `len_mid` (which `#357` now supports for `opal_obj()`) break across four paths:
  1. **Non-uniform or shifted `len_lower` + `len_upper` with `len_mid` omitted:**
     ```r
     inputs <- opaka_quickstart_inputs()
     uneven <- inputs$data[setdiff(names(inputs$data), "len_mid")]
     uneven$len_upper[length(uneven$len_upper)] <- uneven$len_upper[length(uneven$len_upper)] + 10
     cfg <- opal_from_legacy(uneven, list(first_year = 1949, dt = 1),
                             inputs$parameters, inputs$map)
     setup <- opal_setup(cfg)
     obj <- opal_build(opal_obj(setup))
     rt <- opal_rtmb(obj)
     fit <- opal_attach_fit(obj, list(par = rt$par, objective = rt$fn(rt$par),
                                      convergence = 0L), check = FALSE)
     opal_estimates(fit, cfg, sdreport = FALSE)
     ```
     Whereas `uneven` *with* `len_mid` is rejected by `opal_from_legacy()` (`opal_legacy_not_imported`), `uneven` *without* `len_mid` imports silently, converts `par_sel` into natural units on the wrong uniform grid (`len_bin_start`, `len_bin_width`, `n_len`), stores `uneven`'s `len_lower`/`len_upper` in `cfg$legacy$derived`, and lets `opal_obj(setup)` fill `len_mid` from `uneven`'s edges. `opal_estimates(fit, cfg, sdreport = FALSE)` then errors with `opal_estimates_config: opal_estimates(): 'cfg' is not the configuration of this fit (the length bins differ)` on the very `cfg` that built `fit`. On a composition-free list (e.g., `wcpo_bet` with `len_lower <- seq(20, by = 2, length.out = 95)`, `len_upper <- len_lower + 2`, `len_mid = NULL`), `setup$inputs$data$len_lower` starts at `20` while `cfg$legacy` holds, then silently jumps to `10` whenever `cfg$legacy$derived` is recomputed (e.g., `cfg$legacy <- NULL` or editing `likelihood`/`length_weight`). The same silent recompute jump occurs even on a complete grid when `len_mid` matches the uniform midpoints while `len_lower` does not (such as `data$len_lower <- data$len_lower + 1` from [test-length-grid.R:182](tests/testthat/test-length-grid.R#L182)).
  2. **Partly given off-grid edge (`off` from [test-length-grid.R:147-148](tests/testthat/test-length-grid.R#L147-L148)):**
     ```r
     off <- inputs$data[setdiff(names(inputs$data), c("len_upper", "len_mid"))]
     off$len_lower <- off$len_lower + 1
     cfg <- opal_from_legacy(off, list(first_year = 1949, dt = 1),
                             inputs$parameters, inputs$map)
     setup <- opal_setup(cfg)   # passes with 0 setup errors
     opal_obj(setup)            # fails here with opal_data_length_grid
     ```
     Violates `opal_setup()`'s invariant ([test-opal-setup-fuzz.R:7-14](tests/testthat/test-opal-setup-fuzz.R#L7-L14)) that a passing `opal_setup(cfg)` never errors in `opal_obj(setup)`.
  3. **Disagreeing edges without `len_mid` (`long_upper` from [test-length-grid.R:165-166](tests/testthat/test-length-grid.R#L165-L166)):**
     ```r
     long_upper <- inputs$data[setdiff(names(inputs$data), "len_mid")]
     long_upper$len_upper <- c(long_upper$len_upper, 100)
     cfg <- opal_from_legacy(long_upper, list(first_year = 1949, dt = 1),
                             inputs$parameters, inputs$map)
     setup <- opal_setup(cfg)          # passes
     opal_build(opal_obj(setup))       # simpleError: object 'len_mid' not found
     ```
     Passes both `opal_from_legacy()` and `opal_setup()`, leaves `len_mid` unset in `opal_obj(setup)`, and crashes inside `opal_model()` with an unclassed `simpleError`.
  4. **Missing scalar grid definition (`n_len` or `len_bin_width`) without grid vectors:**
     ```r
     no_nlen <- inputs$data[setdiff(names(inputs$data),
                                    c("len_lower", "len_upper", "len_mid", "n_len"))]
     opal_from_legacy(no_nlen, list(first_year = 1949, dt = 1),
                      inputs$parameters, inputs$map)
     ```
     Throws an unclassed `simpleError` (`Error in 0:n_bin : argument of length 0` at [R/opal-legacy.R:334](R/opal-legacy.R#L334)); omitting `len_bin_width` throws `opal_legacy_argument: opal_from_legacy(): lf row 1 has 17 bins but its edges give -1` instead of `opal_data_length_grid`.
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** In `opal_from_legacy()` ([R/opal-legacy.R:146-166](R/opal-legacy.R#L146-L166)), compute `filled <- .opal_fill_length_grid(data)` on a temporary copy (leaving `data` unchanged for `cfg$legacy` so `wcpo_bet`'s `setup$inputs$data` stays `identical()` to `src$data`). Require valid `len_bin_start`, `len_bin_width > 0`, and integer-valued `n_len >= 1` (`legacy_not_imported` if a complete grid was supplied without them), then compare all three vectors in `filled[.opal_length_grid_names]` against `.opal_uniform_length_grid(data)` within `tolerance = 1e-8`, aborting with `legacy_not_imported` if any vector is `NULL` (disagreeing edges without `len_mid`) or differs from the uniform grid.

---

### Should-Fix

#### S1. `.opal_adapter_data()` calls `.opal_uniform_length_grid(data)` without an upstream `opal_setup()` check for `length_bin_*`, crashing `opal_setup()` with an unclassed `simpleError` + warning when a configuration has no length grid
- **Location:** [R/opal-legacy.R:1520-1522](R/opal-legacy.R#L1520-L1522), [R/length-grid.R:11-15](R/length-grid.R#L11-L15), and [R/opal-setup.R:795-816](R/opal-setup.R#L795-L816)
- **Concrete failing input and what happens:**
  `opal_config()` writes no `length_bin_*` settings when there are no length compositions and `biology` is not passed ([R/opal-config.R:186-187](R/opal-config.R#L186-L187)). If such a configuration uses age-based selectivity and age-based biology (including explicit `weight` at age), `opal_config(cfg0)` validates and every validation phase of `opal_setup()` passes (`setup_selectivity_no_grid` only checks `selectivity_length`; `.opal_setup_check_biology()` only checks `n_age`). Phase `"inputs"` then calls `.opal_adapter_data()` -> `.opal_uniform_length_grid(data)` with `data$n_len = NULL`, evaluating `seq_len(NULL)`:
  ```r
  bio <- biology(natural_mortality = 0.2, growth = c(L1 = 20, L2 = 80, k = 0.3, A1 = 1, A2 = 5),
                 growth_cv = c(0.1, 0.1), maturity = data.frame(age = 1:5, value = c(0, 0.5, 1, 1, 1)),
                 length_weight = c(a = 1e-5, b = 3), steepness = 0.8,
                 weight = data.frame(age = 1:5, value = 1:5), n_age = 5)
  dat <- opal_data(
    catch = data.frame(fleet = "f1", year = 2001:2005, value = rep(100, 5), units = "t"),
    indices = data.frame(index = "idx1", fleet = "f1", year = 2001:2005, month = 6,
                         value = c(1, 0.9, 1.1, 1.0, 0.95), sd_log = 0.2))
  cfg0 <- opal_config(dat, dt = 1, catch_method = "harvest_rate")
  cfg_b <- form(opal_config(dat, dt = 1, catch_method = "harvest_rate", biology = bio),
                "selectivity_age", form = "logistic")
  cfg0 <- setting(cfg0, "n_age", 5L)
  cfg0[c("versions", "version_map", "parameters")] <- cfg_b[c("versions", "version_map", "parameters")]
  opal_setup(cfg0)
  #> Error in seq_len(data$n_len) : argument must be coercible to non-negative integer
  #> In addition: Warning message:
  #> In seq_len(data$n_len) : first element used of 'length.out' argument
  ```
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Check in `.opal_setup_check_biology()` ([R/opal-setup.R:811-815](R/opal-setup.R#L811-L815)) or in the `"engine"` phase that `length_bin_count` is set for the 0.2.0 engine (`issue("setup_setting", ...)`), since `opal_model()` unconditionally evaluates `get_pla()` on the length grid ([R/length-grid.R:3-4](R/length-grid.R#L3-L4)), and call `.opal_fill_length_grid(data)` in `.opal_adapter_data()` as a classed backstop.

#### S2. `.opal_fill_length_grid()` compares `data[["n_len"]] == n` before checking that `n_len` is a scalar number
- **Location:** [R/length-grid.R:35-38](R/length-grid.R#L35-L38)
- **Concrete failing input and what happens:**
  In the `identical(absent, "len_mid")` branch, `(is.null(data[["n_len"]]) || isTRUE(all(data[["n_len"]] == n)))` runs before `number()` is defined at line 41:
  ```r
  ex <- opal_example_inputs()
  d <- ex$data[setdiff(names(ex$data), "len_mid")]
  d$lf_switch <- 0L; d$weight <- 1:5
  d$n_len <- identity
  opal_obj(d, ex$parameters, ex$map)
  #> Error in data[["n_len"]] == n :
  #>   comparison (==) is possible only for atomic and list types

  d$n_len <- numeric(0)
  !is.null(opal_obj(d, ex$parameters, ex$map)$data$len_mid)
  #> [1] TRUE   # vacuous all(logical(0)) == TRUE fills len_mid despite empty n_len
  ```
  `d$n_len <- list(3L)` and `d$n_len <- "3"` also evaluate to `TRUE` and fill `len_mid`.
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Hoist `number <- function(name) ...` above line 30 and check `(is.null(data[["n_len"]]) || (number("n_len") && data[["n_len"]] == n))` (plus `n >= 1L`).

#### S3. `?opal_osa` and `?opal_update` omit backward-compatibility notes for pre-0.2.4 stored objects (including bundled `assessment_example.rds`), and fit-clearing on `opal_update()` without `len_mid` is untested
- **Location:** [R/opal-residuals.R:180-188](R/opal-residuals.R#L180-L188) ([man/opal_osa.Rd:21-26](man/opal_osa.Rd#L21-L26)), [R/opal-lifecycle.R:21-23](R/opal-lifecycle.R#L21-L23) ([man/opal_update.Rd:51-53](man/opal_update.Rd#L51-L53)), and [tests/testthat/test-length-grid.R:169-175](tests/testthat/test-length-grid.R#L169-L175)
- **Concrete failing input and what happens:**
  1. `?opal_osa` now tells users: *"In the residual table, `include` is `TRUE` where the row ... has a residual, which is then finite ... Filter on `include` to count or plot residuals."* Running that exact recipe on the package's own bundled `inst/extdata/assessment_example.rds` (preserved unrefreshed per Design Decision 3):
     ```r
     sampled <- opal_read(system.file("extdata", "assessment_example.rds", package = "opal"))
     r <- opal_derived(sampled, "osa")$residuals
     nrow(r[r$include, ])              # 192
     sum(is.na(r$residual[r$include])) # 48 constrained final bins have NA residual
     ```
     Unlike `?opal_check` ([R/opal-lifecycle.R:794-795](R/opal-lifecycle.R#L794-L795)), `?opal_osa` does not note that OSA results saved before 0.2.4 keep the old sample-level `include` until `opal_osa()` is re-run.
  2. By Design Decision 5, supplying `opal_update(x, data = x$data)` on a pre-0.2.4 stored fit whose `x$data` lacked `len_mid` fills `len_mid`, changing `x$data` and clearing `x$fit`. `?opal_update` does not mention this, and [test-length-grid.R:174](tests/testthat/test-length-grid.R#L174) only tests `opal_update(x, data = given)` on disagreeing-edge lists where `len_mid` is *not* filled.
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Add one sentence to `@details` in `R/opal-residuals.R` noting that OSA results stored before 0.2.4 (including `assessment_example.rds`) keep the sample-level `include` until `opal_osa()` is run again (or filter with `is.finite(residual)` on older files). Note in `R/opal-lifecycle.R` (`?opal_update`) that filling `len_mid` clears a stored fit saved without it, and add a unit test for that case in `tests/testthat/test-length-grid.R`.

---

### Nits

#### N1. Unconditional `skip_if()` in `test-opal-setup.R` always fires in plain local runs with a stale pre-`#357` message
- **Location:** [tests/testthat/test-opal-setup.R:36-38](tests/testthat/test-opal-setup.R#L36-L38)
- **Concrete failing input and what happens:**
  `devtools::test(filter = "opal-setup")` always reports `Skipped tests: is.null(src$data$len_lower) && model == "wcpo_bet" is TRUE (1)` because `wcpo_bet_data$len_lower` is permanently `NULL` and `wcpo_bet`'s start is infeasible by design (as the updated comment on lines 36–37 explains).
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Wrap lines 39–43 in `if (model != "wcpo_bet") { ... }` instead of calling `skip_if()`.

#### N2. `?opaka_parameters` and `?opaka_data` still state that `opaka_parameters` is converted to `opal` conventions and ready as RTMB starting values, contradicting `?get_data`
- **Location:** [R/data.R:592-596](R/data.R#L592-L596), [R/data.R:652-653](R/data.R#L652-L653), and [R/data.R:440-445](R/data.R#L440-L445)
- **Concrete failing input and what happens:**
  `?get_data` ([R/get-data.R:34-36](R/get-data.R#L34-L36)) documents `"opakapaka"` as raw inputs that cannot be built as they are (`op <- get_data("opakapaka", include_parameters = TRUE); opal_build(opal_obj(op$data, op$parameters))` fails with `Prior name and parameter index disagree in prior 2.`, and `opaka_parameters$par_sel` holds SS3 natural-scale parameters including `-999` rather than `opal` real-line slots). Unlike `wcpo_bet_data` and `wcpo_bet_parameters`, `opaka_data` and `opaka_parameters` were not given a matching `@note` or `@seealso [opaka_quickstart_inputs()]`, and `?opaka_parameters` still says *"converted to opal conventions ... suitable as starting values for RTMB optimization"*.
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Add a `@note` and `[opaka_quickstart_inputs()]` cross-reference to `opaka_data` and `opaka_parameters` in `R/data.R` clarifying that `opaka_quickstart_inputs()` converts `par_sel`, `log_B0`, ages, compositions, and priors for `opal_obj()`.

#### N3. `\item{...}:` inside `\itemize{}` on modified lines in `?wcpo_bet_data` triggers `tools::checkRd()` "Lost braces" notes
- **Location:** [R/data.R:44-52](R/data.R#L44-L52) ([man/wcpo_bet_data.Rd:60-67](man/wcpo_bet_data.Rd#L60-L67))
- **Concrete failing input and what happens:**
  `tools::checkRd("man/wcpo_bet_data.Rd")` reports `checkRd: (-3) wcpo_bet_data.Rd:63: Lost braces` (`\item{fishery}:`) and `wcpo_bet_data.Rd:65: Lost braces` (`\item{units}:`) on the lines edited in this PR (along with the surrounding `\itemize` items), because `\itemize` items take no braced label in Rd.
- **Status:** Verified (reproduced in R 4.6.2).
- **Suggested fix:** Replace `\item{name}:` with `\item \code{name}:` (or switch `\itemize` to `\describe` with `\item{name}{...}`) in `R/data.R` and re-run `roxygen2::roxygenise()`.

#### N4. `opal_build()`'s `opal_data_length_grid` error branch on a stored, unbuilt object has no direct test
- **Location:** [tests/testthat/test-length-grid.R:87-127](tests/testthat/test-length-grid.R#L87-L127) (for [R/opal-object.R:852](R/opal-object.R#L852) and [man/opal_build.Rd:36-37](man/opal_build.Rd#L36-L37))
- **Concrete failing input and what happens:**
  `?opal_build` documents that a stored, unbuilt object without a length grid either gets it or raises `opal_data_length_grid` when built. `test-length-grid.R` tests filling a stored unbuilt object (lines 87–104) and tests `opal_data_length_grid` in `opal_obj()` and `opal_update()` (lines 106–127), but never exercises `opal_build()` / `opal_read(rebuild = TRUE)` on a stored unbuilt object with `no_width`.
- **Status:** Verified by inspection.
- **Suggested fix:** Add an assertion in `test-length-grid.R` saving a `stored` unbuilt object with `stored$data <- no_width` (and refreshed `stored$identity`), reading it back cleanly with `opal_read()`, and asserting `expect_error(opal_build(read), class = "opal_data_length_grid")`.

---

## Design Questions (Non-Blocking)

1. **Stage 1b models without length structure ([dev/DESIGN.md](dev/DESIGN.md#L286-L290) §5.5–5.6, §6 invariant 8, [dev/CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L476-L487) §5.2):**
   [R/length-grid.R:3-4](R/length-grid.R#L3-L4) notes that the 0.2.0 engine computes `pla` on `len_lower`/`len_upper` for every model, even when selectivity, weight, maturity, fecundity, and M are all at age and there are no compositions. When stage 1b replaces the adapter and computes only the biology/selectivity version pairs used by some event (`DESIGN.md` §5.5), will purely age-based configurations run without any length grid (retiring `data_length_grid` along with the 0.2.0 data-list interface so `CONFIG-SPEC.md` §5.2's *"Without length compositions no grid is written"* holds without inventing a length grid)?
2. **Mutating `x$data` vs resolving the default grid only in `.opal_runtime_data()` ([R/opal-object.R:50-58](R/opal-object.R#L50-L58), [R/opal-object.R:442](R/opal-object.R#L442)):**
   Writing `len_lower`, `len_upper`, and `len_mid` into `x$data` hashes them into `x$identity$target` (causing Design Decision 5's fit invalidation on `opal_update(x, data = x$data)` for pre-0.2.4 fits without `len_mid`, and leaving mixed `integer`/`double` storage modes when an integer `len_lower` is paired with filled `len_upper`/`len_mid`). Was persisting the filled vectors on `x$data` chosen specifically so post-hoc R helpers (`opal_estimates()`, `.opal_composition_native_edges()`) can read `x$data$len_mid` directly without a helper call?
3. **Diagnostic schema versioning for `x$derived` ([R/opal-posterior.R:1-25](R/opal-posterior.R#L1-L25)):**
   `.opal_store_derived()` writes `version = 1L`, which `opal_derived()` does not inspect, whereas `opal_check()` versions validation records via `.opal_validation_version` and reports older ones as `"stale"`. If derived diagnostic tables change semantics again (as `residuals$include` does here), would a per-analysis version check or `"stale"` indicator in `opal_derived()` be worthwhile?

---

## Checked and Found Clean

- **Objective preservation and backward build compatibility (Design Decisions 1 & 2):** Verified in R 4.6.2 that complete grids (including shifted/non-uniform ones disagreeing with `len_bin_*`) are untouched and reproduce `MakeADFun(cmb(opal_model, data), ...)` to `< 1e-12`; partly given uniform grids, non-uniform `(len_lower, len_upper)` without `len_mid`, `n_len = 1L` single-bin grids, and disagreeing edges without `len_mid` (with `weight` and `sel_fa_external` / age-based selectivity) all build with unchanged objectives.
- **Stored objects across lifecycle and sensitivity tools (Design Decisions 2 & 5):** Verified that `opal_read()` and `opal_read(rebuild = TRUE)` on a pre-0.2.4 stored fit lacking `len_mid` neither mutate `x$data` nor fail, and `opal_diagnose()`, `opal_osa()`, and `opal_profile()` (including `prior_mapped_only = TRUE` via `.opal_runtime_data()` at [R/opal-sensitivity.R:66](R/opal-sensitivity.R#L66)) succeed; `.resolve_bundled_model()` still identifies `wcpo_bet` after `opal_obj()` fills the length grid.
- **`opal_osa()` invariants, SDNR summary, and plots (`#349`, Design Decisions 3 & 4):** Verified across multinomial, Dirichlet, and Dirichlet-multinomial families, both fixed-effect PIT and RTMB marginal Laplace (`random = "rdev_y"`) paths, zero lambdas (CPUE, LF, WF), `removal_switch_f = 1`, zero sample sizes (`n = 0` and DM `n = 0.4` rounding to `n_int = 0`), 1-bin compositions (`minbin = maxbin = 1`), fractional multinomial counts `< 0.5` rounding to zero (`exhausted counts`), and mocked numerical failures (`Inf`/`NaN` in CPUE, LF, WF): `r$include` is strictly identical to `is.finite(r$residual)` and `r$reason == ""`, failed CPUE residuals are now normalised to `NA_real_` (fixing a pre-existing `Inf`/`NaN` leak when `!is.finite(residual)`), `plot_osa_sdnr()` / `plot_osa_residuals()` / `plot_composition()` are unchanged (`plot_osa_residuals()` filters on `is.finite(residual)` so pre-0.2.4 saved OSA tables still plot identically), and no unstated statistical approximations were introduced (Design Decision 6).
- **`?get_data` example and `wcpo_bet_data` documentation (`#357`):** Ran the `?get_data` example verbatim in R 4.6.2: the portion outside `\donttest{}` completes in 1.4 s, and `opal_build(x)` inside `\donttest{}` builds cleanly with finite objective (`5488707`) in ~20 s. Verified all 25 list element names of `wcpo_bet_data` and all 8 columns of `wcpo_bet_data$cpue_data` against `R/data.R`, and verified via `roxygen2::roxygenise()` that all modified `man/*.Rd` files are in sync with `R/*.R`.
- **Test revert sensitivity & repository state:** Verified that reverting any of the four `.opal_fill_length_grid()` call sites (`opal_obj`, `opal_update`, `.opal_build`, `.opal_runtime_data`) or either `opal_osa()` `include` assignment causes at least one test in `test-length-grid.R`, `test-osa-residuals.R`, or `test-spec-349-osa-include.R` to fail. Verified `opal-review-357` is clean at `a4654576`.
