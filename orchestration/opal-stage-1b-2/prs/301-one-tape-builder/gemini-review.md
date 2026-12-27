# Code Review: `301-one-tape-builder` (`ca85ff29...03ba3807`)

**Summary:** The production refactoring across [opal-object.R](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-object.R#L490-L521), [opal-phases.R](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-phases.R#L306-L308), and [opal-mcmc.R](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-mcmc.R#L121-L125) is exact: there are **no blocking findings** and no change in numerical results, messages, errors, classes, or memory retention. Two `should-fix` gaps and one `nit` in the new regression tests ([test-make-tape.R](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/tests/testthat/test-make-tape.R)) leave swapped/dropped arguments in `.opal_phase_runtime()` and `.opal_make_tape()` undetected.

All checks and reproductions below were run on **R 4.6.2** (`2026-10-29 ucrt`). The filtered test suite (`make-tape|phase|mcmc|opal-object|attach|prior|random`) passed (`PASS 2726 | FAIL 0 | WARN 0 | SKIP 4`).

---

## Findings

### Blocking

None.

---

### Should-Fix

#### 1. Swapping `random = character()` to `random = x$random` in `.opal_phase_runtime()` passes all tests
- **Location:** [test-make-tape.R:26-27](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/tests/testthat/test-make-tape.R#L26-L27) (covering [opal-phases.R:306-308](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-phases.R#L306-L308))
- **Status:** **Verified** (reproduced in R 4.6.2)
- **Concrete failing input & what happens:**
  Mutate `.opal_phase_runtime()` to pass `random = x$random` instead of `random = character()`:
  ```r
  assignInNamespace(".opal_phase_runtime", function(x, parameters, map) {
    opal:::.opal_make_tape(x, parameters, map, random = x$random, silent = TRUE)
  }, ns = "opal")
  ```
  On `x <- small_opal_object(random = TRUE)` with `rdev_y` free in `map` (the exact call in `test-make-tape.R:26`, and the exact mode stage 1b `#281` introduces when random-effect blocks are estimated as penalised fixed effects in earlier phases), `.opal_phase_runtime(x, x$parameters, x$map)` now builds a Laplace tape (`phase$env$random` is `2:3` and `names(phase$par)` is `"log_B0"`) instead of a fixed-effect tape (`phase$env$random` is `NULL` and `names(phase$par)` is `c("log_B0", "rdev_y", "rdev_y")`).
  - [test-make-tape.R](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/tests/testthat/test-make-tape.R#L23-L36) passes (12/12) because line 35 checks `expect_length(captured$random, 0L)` on the MCMC tape, while lines 26–27 only check `phase$env$inner.control$maxit` and never check `phase$env$random`.
  - [test-opal-phases.R](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/tests/testthat/test-opal-phases.R) **also** passes (430/430, 0 failures) because `.opal_phase_sets()` ([opal-phases.R:151-158](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-phases.R#L151-L158)) currently forces `rdev_y` to all `NA` in earlier phase maps, and `TMB::MakeADFun()` automatically drops completely `NA`-mapped blocks from `random`.
- **Suggested fix:** Assert on line 27 of [test-make-tape.R](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/tests/testthat/test-make-tape.R#L25-L28) that the object's tape has random effects while the phase tape has none and exposes `rdev_y` in `phase$par`:
  ```r
  rt <- opal_rtmb(x)
  expect_gt(length(rt$env$random), 0L)
  expect_identical(rt$env$inner.control$maxit, 7)
  phase <- opal:::.opal_phase_runtime(x, x$parameters, x$map)
  expect_length(phase$env$random, 0L)
  expect_true("rdev_y" %in% names(phase$par))
  expect_identical(phase$env$inner.control$maxit, 7)
  ```

#### 2. Joint MCMC start-at-fit guard checks `max(moved) > 0.01` rather than `min(moved)`, masking near-zero random-effect movement in the fixture
- **Location:** [test-make-tape.R:39-56](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/tests/testthat/test-make-tape.R#L39-L56)
- **Status:** **Verified** (reproduced in R 4.6.2)
- **Concrete failing input & what happens:**
  In the third test (`the joint MCMC tape of a fitted object starts at the fit, not at the start values`), `x <- opal_fit(small_opal_object(random = TRUE), check = FALSE)` produces:
  - `x$parameters$log_B0 = 15`, `x$fit$parameters$log_B0 = 14.40003` (`moved["log_B0"] = 0.5999678`)
  - `x$parameters$rdev_y = c(0, 0)`, `x$fit$parameters$rdev_y = c(3.422969e-05, 0.000000e+00)` (`moved["rdev_y"] = 3.422969e-05`, and element 2 is literally `0`).
  Because line 55 checks `expect_gt(max(moved), 0.01)` instead of `expect_gt(min(moved), 0.01)`, the non-confusion guard only verifies that `log_B0` moved: `rdev_y`—the random-effect block for which the joint MCMC branch in [opal-mcmc.R:121-125](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-mcmc.R#L121-L125) exists—moved 290× less than `0.01`, and `rdev_y[2]` did not move at all (`x$fit$parameters$rdev_y[2] == x$parameters$rdev_y[2] == 0`). In addition, `start[names(start) == name]` only inspects active elements, not elements fixed by `x$map` inside `obj$env$parList(start)`.
- **Suggested fix:** Give the test's CPUE series enough contrast that `rdev_y` moves materially (e.g. `data$cpue_data$value <- c(1.35, 0.72)`, which moves `log_B0` by `~1.1` and `rdev_y` by `~0.12` in R 4.6.2), assert `expect_gt(min(moved), 0.01)` so every block in `estimated` is verified away from its start value, and optionally fix one element of `rdev_y` at a non-zero value in `x$map` and compare `obj$env$parList(par = obj$env$last.par.best)` against `x$fit$parameters`.

---

### Nit

#### 3. `fixed_deviations = FALSE` on phase/MCMC tapes and `silent` forwarding in `.opal_make_tape()` have no test coverage
- **Location:** [opal-object.R:490-498](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-object.R#L490-L498), [test-make-tape.R:23-36](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/tests/testthat/test-make-tape.R#L23-L36)
- **Status:** **Verified** (reproduced in R 4.6.2)
- **Concrete failing input & what happens:**
  1. Mutating `.opal_make_tape()` to ignore its `fixed_deviations` argument and always run `data$fixed_deviations <- .opal_fixed_deviations(...)` (which drops a pre-existing `x$data$fixed_deviations` when `.opal_fixed_deviations()` returns `NULL`, violating the contract documented at [opal-object.R:485-487](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-object.R#L485-L487)) produces **0 failures** across `test-make-tape.R`, `test-simulate-random-effects.R`, and `test-lambdas.R` (whereas forcing `fixed_deviations = FALSE` fails 5 expectations in `test-simulate-random-effects.R`).
  2. Mutating `.opal_make_tape()` to hardcode `silent = TRUE` or `silent = FALSE` (ignoring its `silent` argument) produces **0 failures** in `test-make-tape.R`, and `opal_build(..., silent = FALSE)` / `.opal_obj_make_runtime(..., silent = FALSE)` does not appear anywhere in `tests/`.
- **Suggested fix:** In [test-make-tape.R](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/tests/testthat/test-make-tape.R), check `expect_false(opal:::.opal_obj_make_runtime(x, silent = FALSE, check = FALSE)$env$silent)` alongside `expect_true(phase$env$silent)`, and verify on an object with a sentinel `data$fixed_deviations` (or a mapped-off random deviation) that `environment(attr(obj$env$data, "func"))$d$fixed_deviations` is updated on `opal_rtmb(x)` and left untouched on `.opal_phase_runtime()` and `opal_mcmc()`.

---

## Design Questions (Non-Blocking)

1. **Normalising empty `random` (`character(0)` vs `NULL`) when `#301` wires in the new engine ([opal-object.R:490-498](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-object.R#L490-L498), [opal-phases.R:307](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-phases.R#L307), [opal-mcmc.R:124](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-mcmc.R#L124), [engine-walk.R:357](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/engine-walk.R#L357); [DESIGN.md §2 Principle 2](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/dev/DESIGN.md#L118-L149)):**
   Keeping `random` unchanged per caller (`character(0)` on fixed-effect runtimes and phase tapes, `NULL` on the joint MCMC tape) was right for this behaviour-preserving step because `TMB::MakeADFun()` branches on `!is.null(random)` rather than `length(random) > 0L`: passing `character(0)` sets `env$skipFixedEffects = TRUE`, `env$type = c("ADFun", "Fun", "ADGrad")`, and tapes a second higher-order gradient tape (`env$ADGrad`) that is never used without random effects. On Opakapaka (`opaka_quickstart_inputs()`), `random = character()` takes **0.56 s** vs **0.35 s** for `random = NULL` (~37% faster build, identical `fn`, `gr`, and `he`). Note that `.opal_engine_object()` in [engine-walk.R:357](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/engine-walk.R#L357) already writes `random = if (length(random)) random`. When `#301` switches `.opal_make_tape()` to the new engine, should `.opal_make_tape()` also normalise `random = if (length(random)) random`?

2. **Distinguishing phase tapes from joint MCMC tapes for `ENGINE-SPEC` R9 / R35 ([ENGINE-SPEC.md §2 R8–R9](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/dev/ENGINE-SPEC.md#L151-L162), [§7 R35](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/dev/ENGINE-SPEC.md#L1089-L1135)):**
   Under R9 and R35, recruitment bias adjustment `b` and the deviation map depend not only on the object's map (`x$map`, which `.opal_make_tape()` already uses for `prior_mapped_only`), but also on the tape's **estimation mode**: joint MCMC (`opal_mcmc()`, where `random = NULL` yet deviations are sampled so R35 requires `b = 1`) vs an earlier phase (`random = character()`, where deviations are held or, under `#281`, penalised fixed effects). Rather than growing boolean flags alongside `fixed_deviations = FALSE` (or relying on `is.null(random)` vs `is.character(random)`), would an explicit `purpose = c("runtime", "phase", "mcmc")` argument on `.opal_make_tape()` be cleaner once `#301` and `#361` connect?

---

## Checked and Found Clean

1. **Intended decisions respected:**
   - `rebuild_opal_object()` in [opal-fit.R:1039-1074](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-fit.R#L1039-L1074) is completely untouched.
   - `prior_mapped_only` weights in `.opal_make_tape()` ([opal-object.R:492](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-object.R#L492)) resolve against `x$map`, never `map`; `opal_profile()`'s pre-resolved `opal_mapped_only_resolved` attribute ([lambdas.R:175](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/lambdas.R#L175), [opal-sensitivity.R:70](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-sensitivity.R#L70)) is preserved.
   - `fixed_deviations` ([opal-object.R:490-495](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-object.R#L490-L495)) defaults to `FALSE` and is set to `TRUE` only in `.opal_obj_make_runtime()` ([opal-object.R:520-521](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-object.R#L520-L521)).
2. **Exact equivalence of all three tapes before (`ca85ff29`) and after (`03ba3807`):**
   - Verified in R 4.6.2 across unfitted and fitted fixed-effect and random-effect models, partially fixed `rdev_y` (`factor(c(1, NA))`), completely mapped-off `rdev_y` (`factor(c(NA, NA))`) with `random = "rdev_y"`, phases mapping off an entire parameter block (`par_sel` and `rdev_y`), `prior_mapped_only = TRUE`, `silent = FALSE` and `silent = TRUE`, and `makeadfun_args` (`inner.control`, `intern = FALSE`): `par`, `fn()`, `gr()`, `report()`, `RTMB::sdreport()` (`ADREPORT`), `simulate()` (seeded), `env$obs` (`OBS` marking), `env$random`, `env$.random`, `env$last.par`, `env$last.par.best`, `env$inner.control`, `env$intern`, and `env$silent` are all `identical()`.
3. **Closure environments, argument evaluation timing, and global RTMB/TMB state:**
   - `cmb(opal_model, data)` ([functions.R:12](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/functions.R#L12)) still has `parent.env = namespace:opal` and binds only `f` and `d` (both forced during `MakeADFun()` taping, clearing R's promise `PRENV`), so `.opal_make_tape()`'s call frame (`x`) is never retained by the returned tape. Verified in R 4.6.2 by attaching a 10 MB raw vector to `x$provenance$metadata`: `length(serialize(tape, NULL))` is byte-for-byte identical before and after (`3,762,870` bytes) and an environment graph walk confirms `x` is unreachable.
   - `get_lambdas(x$data)` and `.opal_validate_priors(parameters, x$data$priors)` in `.opal_obj_make_runtime()` ([opal-object.R:518-519](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/R/opal-object.R#L518-L519)) still run in the same order before `.opal_make_tape()`.
   - `RTMB::TapeConfig()` is unchanged across builds; `TMB::config(DLL = "RTMB")` changes only in `TMB::MakeADFun(..., silent = TRUE)`'s own `trace.*` flags, identically before and after.
4. **MCMC and phase edge cases:**
   - Unfitted and fitted `opal_mcmc()` with random effects, partially fixed `rdev_y`, tied `rdev_y`, and completely mapped-off `rdev_y`; `opal_attach_mcmc()` rejects a dropped `map` on the joint MCMC tape (`Stored MCMC parameter names do not match the active or complete model layout`), and [test-lambdas.R:280-293](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-301a/tests/testthat/test-lambdas.R#L280-L293) already covers `prior_mapped_only = TRUE` on the joint MCMC tape.
