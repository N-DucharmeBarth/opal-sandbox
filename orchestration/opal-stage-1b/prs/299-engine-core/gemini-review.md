# Independent Code Review: `fork/299-engine-core` (`6985d453`)

Reviewed `fork/299-engine-core` (`HEAD` = `6985d4535878501c50949d1a9cbd5c1c6e69f51f`) against its base `3069dc76` (part 2 of `#298`, 25 files changed, `+4,649 / -130` lines) and [ENGINE-SPEC.md](dev/ENGINE-SPEC.md). The population dynamics equations, smooth cap, smooth floors, AD tape invariance, Laplace random-effects gradients, and `0.2.0` legacy equivalence are mathematically sound and match an independent plain-R implementation to machine precision (`7.10e-16` max relative difference across 60 randomized multi-fleet/multi-pulse/multi-partition configurations).

One defect is **blocking** (`opal_setup()` now accepts a zero single-value `natural_mortality` with `basis = NA`, causing division by zero / `NaN` in `.opal_survivorship()`), six are **should-fix** (partial-walk `vulnerable`/`spawning_output` corruption, silent `.opal_catch_not_taken()` on `keep_history = FALSE`, incomplete structural checks on catch-method and form return values, uncached per-row biology curves vs R15, and 34 mutations in the engine/curve code not caught by standalone hand-worked tests), and five are **nits** (zero-total spawning output error text, missing `rdev` row guard before `#361`, citations in file headers / Section 14, and two misleading comments).

---

## Blocking Findings

### B1. `opal_setup()` skips terminal-mortality validation for single-value `natural_mortality` (`basis = NA`), allowing `M = 0` and `NaN` survivorship
* **Location**: [opal-setup.R:1303-1325](R/opal-setup.R#L1303-L1325) (with `#299`'s single-value rule in [engine-curves.R:77-80](R/engine-curves.R#L77-L80) and plus-group division in [engine-walk.R:54](R/engine-walk.R#L54))
* **Status**: `verified`
* **Failing input and what happens**:
  `#299` updated `opal_setup()`'s start-value growth checks to call `.opal_engine_growth_at_start()`, and enabled single-value biological vectors with `basis = NA` holding at every age (`.opal_vector_at()`, tested in [test-engine-curves.R:245-258](tests/testthat/test-engine-curves.R#L245-L258)). However, `.opal_setup_check_terminal_mortality()` still indexes raw `m[n_age]` directly (`if (!identical(engine$versions$basis[version], "length")) return(m[n_age])`). When `natural_mortality` has a single row (`index = 1`, `basis = NA`, `n_age = 6`) with `init = 0`:
  ```r
  cfg <- engine_config(engine_biology(natural_mortality = 0.2))
  is_m <- cfg$parameters$quantity == "natural_mortality"
  cfg$parameters <- cfg$parameters[!(is_m & cfg$parameters$index > 1), ]
  cfg$parameters$init[cfg$parameters$quantity == "natural_mortality"] <- 0
  cfg$versions$basis[cfg$versions$quantity == "natural_mortality"] <- NA

  s <- opal_setup(cfg) # Succeeds silently with 0 errors!
  e <- opal:::.opal_engine_inputs(s$config)
  w <- opal:::.opal_engine(e$parameters, e, keep_history = TRUE)
  ```
  Because `length(m) == 1L` and `n_age == 6L`, `m[n_age]` evaluates to `NA_real_`, line 1319 (`if (is.na(m) || ...) next`) skips the check, `opal_setup()` passes without error, and `.opal_engine()` divides by `1 - exp(-0) = 0` at the plus group in `.opal_survivorship()`, yielding `R0 = 0`, `numbers_end = NaN` at every age, and `spawning_output = c(NaN, NaN, ...)`. (The same `m[n_age]` indexing also silently returns `NA` for any non-vector `natural_mortality` form whose parameter is not stored in `M` of length `n_age`.)
* **Suggested fix**: Evaluate `natural_mortality` at age at the starting values through `.opal_engine_curves()` (or `.opal_engine_biology_at_age()` for that biology row) and check `natural_mortality[n_age]`, matching how `.opal_engine_growth_at_start()` replaced manual growth evaluation in `opal_setup()`.

---

## Should-Fix Findings

### S1. Partial-step `.opal_walk()` corrupts or drops `vulnerable` (`NULL` or shifted indices) and zeroes unwalked `recruits`
* **Location**: [engine-walk.R:205](R/engine-walk.R#L205), [engine-walk.R:214-215](R/engine-walk.R#L214-L215), [engine-walk.R:229-233](R/engine-walk.R#L229-L233), [engine-walk.R:277-278](R/engine-walk.R#L277-L278)
* **Status**: `verified`
* **Failing input and what happens**:
  `.opal_walk()` is documented and tested to run subsets of `events` step-by-step from `state` (R22 / R46; [test-engine-walk.R:394-411](tests/testthat/test-engine-walk.R#L394-L411), where `nrow(index_records) == 0L` hid the bug). When `nrow(inputs$index_records) > 0L`:
  ```r
  ev <- walk_events(2, within = list(
    list(list(kind = "index", fraction = 0, ref = 1L)),
    list(list(kind = "index", fraction = 0, ref = 2L))))
  m <- walk_model(ev, index = data.frame(selectivity = c(1L, 1L), in_weight = c(FALSE, FALSE)))
  curves <- m$curves
  init <- opal:::.opal_initial_state(m$inputs$parameters, m$inputs, curves)
  mult <- opal:::.opal_recruitment_multiplier(m$inputs$parameters, m$inputs)

  w0 <- opal:::.opal_walk(init$state, ev[ev$step == 0L, ], m$inputs, curves, init$stock_recruit, mult)
  w1 <- opal:::.opal_walk(w0$state,   ev[ev$step == 1L, ], m$inputs, curves, init$stock_recruit, mult)
  w2 <- opal:::.opal_walk(w1$state,   ev[ev$step == 2L, ], m$inputs, curves, init$stock_recruit, mult,
                          keep_history = TRUE)
  ```
  1. `w0$vulnerable` is `NULL` (not `numeric()`), because `vulnerable` is `list(NULL, NULL)` (`length(vulnerable) == 2L`), so `if (length(vulnerable)) do.call(c, vulnerable) else numeric()` runs `do.call(c, list(NULL, NULL))` -> `NULL`.
  2. `w2$vulnerable` has `vulnerable[[1]] == NULL` and `vulnerable[[2]] == 100 + 1e-6`; `do.call(c, vulnerable)` silently drops `NULL` and returns a length-1 vector `100.000001` at index `1` instead of index `2`! (The same `do.call(c, SB)` index shift occurs if `state$spawning_output` has unpopulated leading slots.)
  3. `w2$recruits` is `c(0, 100)`: unwalked step 1 is reported as `0` (`numeric(nrow(settlement))` at line 214) rather than `NA_real_`, inconsistent with `harvest_rate`, `catch`, and `catch_not_taken`, which use `rep(NA_real_, n)` for unwalked rows ([engine-walk.R:305](R/engine-walk.R#L305)).
* **Suggested fix**: Either carry `vulnerable` in `state` like `SB` or initialize unwalked entries of `vulnerable` (and `kept$recruits` / `kept$recruits_unfished` in `keep_history = TRUE`) with `NA_real_` (using `ADoverload("[<-")` on a preallocated vector or replacing `NULL` slots with `NA_real_` before `do.call(c, ...)`).

### S2. `.opal_catch_not_taken()` silently returns 0 rows when given default `.opal_engine()` output (`keep_history = FALSE`)
* **Location**: [engine-removal.R:91-103](R/engine-removal.R#L91-L103)
* **Status**: `verified`
* **Failing input and what happens**:
  `.opal_engine()` defaults to `keep_history = FALSE`, in which `walk$catch_not_taken` is `NULL`. Passing that result to `.opal_catch_not_taken()` does not error; `which(NULL > tolerance * r$catch)` evaluates to `integer(0)` and returns an empty 0-row data frame, silently reporting that all catch was taken even when the cap cut most of the catch:
  ```r
  ev <- walk_events(1, within = list(list(list(kind = "removal", fraction = 0))))
  m <- walk_model(ev, removals = data.frame(
    event = ev$event[ev$kind == "removal"], catch = 5000,
    in_weight = FALSE, selectivity = 1L, accumulator = NA_integer_))
  w_tape <- walk_run(m, keep_history = FALSE)
  nrow(opal:::.opal_catch_not_taken(w_tape, m$inputs))
  # Returns 0L (whereas keep_history = TRUE reports not_taken = 4900.098)!
  ```
* **Suggested fix**: Guard at the top of `.opal_catch_not_taken()`:
  ```r
  if (is.null(walk$catch_not_taken)) {
    stop("internal: `.opal_catch_not_taken()` needs a walk with `keep_history = TRUE`.",
         call. = FALSE)
  }
  ```

### S3. `.opal_check_removal()` only runs on the first removal event and misses array/element lengths (allowing silent R recycling into `compositions`)
* **Location**: [engine-walk.R:201](R/engine-walk.R#L201), [engine-walk.R:248-249](R/engine-walk.R#L248-L249), [engine-removal.R:30-45](R/engine-removal.R#L30-L45)
* **Status**: `verified`
* **Failing input and what happens**:
  1. **Checked only on event 1 (`if (!checked)`)**: When removal event 1 has 1 fleet and removal event 2 has 2 fleets, a custom/future catch method that always returns length-1 `catch_at_age` and `harvest_rate` passes `.opal_check_removal(taken, 1L)` on event 1, **completes without error on the tape (`keep_history = FALSE`)** if fleet 2 has `accumulator = NA`, and crashes with `Error in taken$catch_at_age[[position[i]]] : subscript out of bounds` in `.opal_walk_history()` when `keep_history = TRUE`:
     ```r
     ev <- walk_events(2, within = list(
       list(list(kind = "removal", fraction = 0)),
       list(list(kind = "removal", fraction = 0))))
     r_ev <- ev$event[ev$kind == "removal"]
     m <- walk_model(ev, removals = data.frame(
       event = c(r_ev[1], r_ev[2], r_ev[2]), catch = c(10, 10, 10),
       in_weight = FALSE, selectivity = 1L, accumulator = NA_integer_))
     bad_rem <- function(N, catch, ...) {
       list(numbers = N, catch_at_age = list(0 * N), harvest_rate = 0.1, cap = 1, penalty = 0)
     }
     walk_run(m, keep_history = FALSE, removal = bad_rem) # Succeeds silently!
     walk_run(m, keep_history = TRUE,  removal = bad_rem) # Crashes: subscript out of bounds
     ```
  2. **Silent R recycling in `catch_at_age[[i]]` and unvalidated shapes**: `.opal_check_removal()` does not check `identical(dim(taken$numbers), dim(N))`, `all(vapply(taken$catch_at_age, function(x) identical(dim(x), dim(N)), TRUE))`, `length(taken$cap) == 1L`, or `length(taken$penalty) == 1L` (none of which touch AD values). Verified:
     - Returning `catch_at_age = list(5)` (scalar per fleet) when `accumulator = 1L` passes `.opal_check_removal()` and **silently recycles `5` into every age and partition** of `compositions[[1]]` (`matrix(5, 3, 1)`), the same R recycling trap `#299` closed for form curves.
     - Returning a length-2 `penalty = c(0, 0)` makes `walk$penalty` a length-2 vector on the tape (`keep_history = FALSE`) and crashes `vapply(..., 1, "penalty")` in `.opal_walk_history()`.
     - Returning a vector `as.vector(N)` for `taken$numbers` passes `.opal_check_removal()` and crashes later inside `.opal_walk_ageing()` with `incorrect number of subscripts on matrix`.
* **Suggested fix**: Run `.opal_check_removal(taken, length(k), dim(N))` on every removal event (the check is pure R metadata—5 integer/dim comparisons, negligible cost and zero AD operations) and verify `identical(dim(taken$numbers), dim_N)`, `identical(dim(taken$catch_at_age[[i]]), dim_N)`, `length(taken$cap) == 1L`, and `length(taken$penalty) == 1L`.

### S4. `.opal_engine_selectivity()` crashes on 0-parameter forms, and `.opal_check_form_value()` lets column matrices and malformed `stock_recruit` / `growth` components slip through
* **Location**: [engine-curves.R:124-147](R/engine-curves.R#L124-L147), [engine-curves.R:216-218](R/engine-curves.R#L216-L218)
* **Status**: `verified`
* **Failing input and what happens**:
  1. **Zero-parameter / option-only selectivity form**: In `.opal_engine_selectivity()`, lines 216–217 unconditionally index `values$par[[1]]`:
     ```r
     y <- if (length(values$options)) f(x, values$par[[1]], values$options) else
       f(x, values$par[[1]])
     ```
     For a selectivity form with no estimated parameters (e.g., knife-edge selectivity controlled only by `options = list(cutoff = 30)`, or constant full selectivity `parameters = character()`), `values$par` is `list()`, so evaluating `par` inside `f` throws `Error in values$par[[1]] : subscript out of bounds`.
  2. **`n x 1` matrix from a curve function**: If a user form computes a curve via matrix multiplication (e.g. `B %*% par`, returning a `6 x 1` matrix), `is.list(value)` is `FALSE` and `length(value) == 6L`, so `.opal_check_form_value()` accepts it. It runs cleanly on 1-partition models and then fails with `Error in N * curves$selectivity[[b]][[...]] : non-conformable arrays` as soon as `n_partition >= 2` (`dim(N) = c(6, 2)` vs `dim(sel) = c(6, 1)`).
  3. **`stock_recruit` and `growth` inner types/lengths**:
     - A `stock_recruit` form returning `list(R0 = c(100, 200), recruits = function(SB) SB, equilibrium = function(phi) 100)` passes `.opal_check_form_value()` and silently corrupts or crashes `.opal_initial_state()` (`Error in N[1, ] <- N[1, ] + recruits : number of items to replace is not a multiple of replacement length` when `recruits(SB)` returns length > 1, or `attempt to apply non-function` if `recruits` is numeric).
     - A `growth` form returning `length = as.list(1:6)` or `reference_length = list(c(10, 20), 50)` passes `.opal_check_form_value()` because `length(as.list(1:6)) == 6L` and `length(reference_length) == 2L`.
* **Suggested fix**:
  - In `.opal_engine_selectivity()`, use `par <- if (length(values$par)) values$par[[1]] else numeric()`.
  - In `.opal_check_form_value()`, reject non-`NULL` `dim(value)` (unless `[n_age, n_partition]` matrices are explicitly intended and checked), verify `!is.list(value$length)` and `all(lengths(value$reference_age) == 1L)` / `all(lengths(value$reference_length) == 1L)` for `growth`, and verify `length(value$R0) == 1L`, `is.function(value$recruits)`, and `is.function(value$equilibrium)` for `stock_recruit` (plus `length == 1L` where `equilibrium` and `recruits` are called).

### S5. `.opal_engine_curves()` recomputes unchanged biological and length-selectivity curves across `biology` rows (violating R15)
* **Location**: [engine-curves.R:256-267](R/engine-curves.R#L256-L267) vs [ENGINE-SPEC.md:386-391](dev/ENGINE-SPEC.md#L386-L391) (Rule R15)
* **Status**: `verified`
* **Failing input and what happens**:
  Rule R15 specifies: *"A curve is computed once per version and looked up by row, never copied per step or per fleet."* While `get_pla()` is cached per distinct `(growth, growth_variability)` pair (`same_growth`), `.opal_engine_biology_at_age()` is called independently for every row of `inputs$biology`:
  1. On `e <- .opal_engine_inputs(engine_late_mortality())` (`nrow(e$biology) == 2L`, where only `natural_mortality` changes in step 3 while `length_weight`, `maturity`, and `fecundity` keep a single version), tracing `.opal_length_weight` and `.opal_vector_at` shows `.opal_length_weight` is called **2 times** for the single `length_weight` version and `.opal_vector_at` is called **6 times** for 4 biological versions (`maturity` and `fecundity` evaluated twice each).
  2. On `e <- .opal_engine_inputs(engine_late("growth_variability", c(0.2, 0.2)))` (1 `growth` version, 2 `growth_variability` versions, 1 `selectivity_age` or `selectivity_length` version), `first` has 2 entries, so `.opal_engine_selectivity()` evaluates `sel_logistic(mid, par)` **twice** for the same selectivity version (and even evaluates `selectivity_age` twice, though `selectivity_age` does not depend on `key` at all!).
* **Suggested fix**: Cache biological curves at age by `(version, key_id)` (where `key_id` is `NA` when `basis != "length"` and has no `options$length` dependency, or `first[b]` otherwise), cache `selectivity_age` once per `version`, and evaluate `selectivity_length` on `mid` once per `version` before multiplying by each used `key`.

### S6. 30 mutations survive all test files and 4 more are caught only by `0.2.0`'s `get_growth()` (`Review Area 4 & Area 6`)
* **Location**: [test-engine-curves.R](tests/testthat/test-engine-curves.R), [test-engine-removal.R](tests/testthat/test-engine-removal.R), [test-engine-walk.R](tests/testthat/test-engine-walk.R), [test-spec-299-cap.R](tests/testthat/test-spec-299-cap.R), [test-spec-299-engine.R](tests/testthat/test-spec-299-engine.R)
* **Status**: `verified`
* **Failing input and what happens**:
  Out of **135 single-operator mutations** tested across the 5 engine/spec test files:
  - **99** were killed by standalone tests.
  - **4** (`C05, C08, C12, C14`) were caught **only** by [test-engine-curves.R:51-69](tests/testthat/test-engine-curves.R#L51-L69), which compares Richards, growth cessation, and `ss3_approximation` directly against `0.2.0`'s `get_growth()` (calling the exact same `.growth_*()` helpers).
  - **2** (`I04, I05`) survived all 5 engine/spec files (though they **are** caught by `test-engine-inputs.R` and `test-engine-records.R`).
  - **30** survived **all** engine, spec, and table test files (`0` failures anywhere), most notably **all 10 mutations (`C42, C43, C44, W43, W45, W46, W49, W50, W58, I02`) that hardcode `biology = 1L`** for selectivity, weight, or spawning potential—because `engine_late_mortality()` only varies `natural_mortality` across steps, leaving `growth`, `weight`, and `spawning_potential` identical between biology rows 1 and 2.
  - In addition (`Review Area 6`), [test-spec-299-cap.R:326](tests/testthat/test-spec-299-cap.R#L326) computes `demand` from the engine's own `r$harvest_rate / r$cap`, and [test-spec-299-cap.R:342-343](tests/testthat/test-spec-299-cap.R#L342-L343) computes `left_over` from the engine's own `r$numbers[, 1, 1:2]` and `r$cap` without checking step 2's numbers or `r$cap[2]` by hand.
* **Suggested fix**: Add the four hand-worked `test_that()` blocks in the **Mutation Testing Details** section below (verified in R 4.6.2 to pass on `HEAD` and kill **36 / 36** of the surviving and `0.2.0`-only mutations), and replace `r$numbers` / `r$cap` in [test-spec-299-cap.R:326-344](tests/testthat/test-spec-299-cap.R#L326-L344) with hand-calculated `V` and `s299c_cap(hmax)`.

---

## Nits

### N1. `.opal_engine_youngest_spawning()` gives a misleading error (or returns `0` under `"all"`) when spawning potential is zero at every age
* **Location**: [engine-inputs.R:506-521](R/engine-inputs.R#L506-L521)
* **Status**: `verified`
* **Failing input and what happens**:
  `biology(maturity = data.frame(age = 1:6, value = c(0, 0, 0, 1, 1, 1)), fecundity = data.frame(age = 1:6, value = c(1, 1, 1, 0, 0, 0)))` passes `biology()` and `opal_setup()` because neither vector is all zero, yet their product `spawning_potential` is `0` at every age (`sum(output) == 0`). `.opal_engine_youngest_spawning()` evaluates `!(0 > 0)` -> `TRUE` and aborts with *"No age class but the youngest has spawning output..."* even though the youngest class also has zero spawning output; under `spawning_classes == "all"`, line 507 returns `0` before checking `sum(output) > 0`, leaving `.opal_beverton_holt()` to divide `B0 / 0 = Inf` (`NaN` recruits).
* **Suggested fix**: Check `if (!(sum(output) > 0))` first (under both `spawning_classes` settings) with a message that spawning output per recruit is zero at every age.

### N2. `.opal_engine_deviation_map()` leaves `column = NA` when a `recruitment_deviation` row is omitted
* **Location**: [engine-records.R:501-508](R/engine-records.R#L501-L508) and [engine-walk.R:139](R/engine-walk.R#L139)
* **Status**: `verified`
* **Failing input and what happens**:
  When `cfg$parameters` omits a `recruitment_deviation` row for one step (a table state explicitly tested in `test-engine-records.R:996-1007`, producing `deviation_map$entries$column = c(NA, 1:4)`), `.opal_recruitment_multiplier()` evaluates `parameters$rdev_y[m$column]`, turning that step's recruitment and all later numbers into `NA`. By contrast, omitting `!is.na(pos)` entries from `deviation_map$entries` (as R33 specifies for zero rows of $M$) already works cleanly in `.opal_recruitment_multiplier()` because `factor(m$row, seq_along(r0))` sums empty groups to `0`.
* **Suggested fix**: Filter `keep <- !is.na(pos)` when building `deviation_map$entries` in `.opal_engine_deviation_map()` (until `#361` replaces the identity map).

### N3. Citations in new file headers and `dev/ENGINE-SPEC.md` Section 14 have two inaccuracies and two omissions (`Review Area 10`)
* **Location**: [engine-curves.R:15-19](R/engine-curves.R#L15-L19), [engine-walk.R:16](R/engine-walk.R#L16), [ENGINE-SPEC.md:1532-1574](dev/ENGINE-SPEC.md#L1532-L1574)
* **Status**: `verified`
* **Details**:
  1. [engine-curves.R:19](R/engine-curves.R#L19) cites `MULTIFAN-CL (Fournier et al. 1990)`. Fournier, Sibert, Majkowski & Hampton (1990, *CJFAS* 47:301–317) is **MULTIFAN** (length-frequency mixture analysis without catch-at-length dynamics); **MULTIFAN-CL** is Fournier, Hampton & Sibert (1998, *CJFAS* 55:2105–2116). Neither paper is listed in the bibliography of [ENGINE-SPEC.md:1532-1574](dev/ENGINE-SPEC.md#L1532-L1574), even though row `R34` of Section 14's table and [engine-walk.R:16](R/engine-walk.R#L16) also cite MULTIFAN-CL.
  2. [engine-curves.R:15-16](R/engine-curves.R#L15-L16) attributes `SD at age (CV_Growth_Pattern 0 and 2)` to `SS_biofxn.tpl`; in Stock Synthesis, `CV_Growth_Pattern` 0 and 2 (and the `A1`/`A2` clamping) are in `SS_ALK.tpl` (`SS_Label_Info_16.5.2--16.5.4`, as [growth.R:454-473](R/growth.R#L454-L473) cites), while `SS_biofxn.tpl` holds `GrowthModel`.
  3. [ENGINE-SPEC.md:1544](dev/ENGINE-SPEC.md#L1544) (`Kim, K. (2026). Fisheries Research 303, 107890. doi:10.1016/j.fishres.2026.107890.`) is real, accurate, and matches the smooth harvest-rate feasibility hinge, but is the only reference in Section 14 missing its article title (*"Parameterisation and feasibility treatment in a Bayesian stock assessment model fitted with Hamiltonian Monte Carlo"*).
* **Suggested fix**: Cite `Fournier, Hampton and Sibert (1998)` for MULTIFAN-CL and add it to Section 14, mention `SS_ALK.tpl` alongside `SS_biofxn.tpl` in `R/engine-curves.R`, and add the title to Kim (2026) in `dev/ENGINE-SPEC.md`.

### N4. Two comments slightly misstate `cap == 1` and legacy `spawning_output` timing (`Review Area 9`)
* **Location**: [engine-removal.R:21-22](R/engine-removal.R#L21-L22), [ENGINE-SPEC.md:743](dev/ENGINE-SPEC.md#L743), [engine-walk.R:19-20](R/engine-walk.R#L19-L20)
* **Status**: `verified`
* **Details**:
  1. [engine-removal.R:21](R/engine-removal.R#L21) says `cap (1: all the catch is taken)` (and [ENGINE-SPEC.md:743](dev/ENGINE-SPEC.md#L743) says `1 when all the catch is taken`), whereas lines 93–94 of the same file note that when vulnerable biomass is near `0`, the `1e-6` denominator leaves catch untaken even while `cap == 1`. Saying `(1: not cut by the cap)` avoids contradicting R53.
  2. [engine-walk.R:19-20](R/engine-walk.R#L19-L20) describes `spawning_output` as `(element k: the start of step k)`. Under `spawning_classes = "from_second"` the two coincide because age class 1 does not spawn, but under the `legacy` preset (`spawning_classes = "all"`), `spawning_output[k]` for $k \ge 2$ is recorded at `(step = k - 1, fraction = 1)` after ageing and **before settlement** (age class 1 empty), whereas `numbers[, , k]` at the start of step $k$ includes settled age-1 recruits.

### N5. Hardcoded error text when `n_age < 2`
* **Location**: [engine-inputs.R:24-26](R/engine-inputs.R#L24-L26)
* **Status**: `verified`
* **Failing input and what happens**: If `cfg$settings` has `n_age = 0`, `.opal_engine_inputs(cfg)` aborts with `"Setting 'n_age' is 1. The engine needs at least two age classes."` because `"1"` is hardcoded when checking `< 2`.
* **Suggested fix**: Use `sprintf("Setting 'n_age' is %s. ...", format(.opal_setting(cfg, "n_age")))`.

---

## Mutation Testing Details (`Review Area 4`)

We ran **135 single-operator mutations** on an isolated copy across [test-engine-curves.R](tests/testthat/test-engine-curves.R), [test-engine-removal.R](tests/testthat/test-engine-removal.R), [test-engine-walk.R](tests/testthat/test-engine-walk.R), [test-spec-299-cap.R](tests/testthat/test-spec-299-cap.R), and [test-spec-299-engine.R](tests/testthat/test-spec-299-engine.R) (`46` in `R/engine-curves.R`, `25` in `R/engine-removal.R`, `58` in `R/engine-walk.R`, and `6` in the `#299` additions to `R/engine-inputs.R` / `R/engine-records.R`).

* **Killed by standalone tests in those 5 files**: **99 / 135** (including **24 / 25** in `R/engine-removal.R`—every cap, hinge, penalty, multi-fleet `H`, partition `max(H)`, `1e-6`, `in_weight`, and tolerance operator!).
* **Caught in `test-engine-inputs.R` / `test-engine-records.R` (survived the 5 walk/curve files)**: **2 / 135** (`I04` at [engine-inputs.R:470](R/engine-inputs.R#L470) and `I05` at [engine-records.R:313](R/engine-records.R#L313)).
* **Caught ONLY by `0.2.0`'s `get_growth()`**: **4 / 135** (`C05, C08, C12, C14`).
* **Survived ALL test files (`0` failures anywhere)**: **30 / 135**.

### Complete Table of Uncaught & `0.2.0`-Only Mutations

| ID | File & Line | Operator Mutation (`target` -> `replacement`) | Status in PR Suite | Caught by New Test |
|---|---|---|---|---|
| `C04` | [engine-curves.R:36](R/engine-curves.R#L36) | `min_age = x[1]` -> `min_age = 1L` in `.opal_growth_von_bertalanffy` | Survived all (`wide <- vb(0:4, ...)` only checked clamped `sd[c(1,4,5)]`) | Test 1 |
| `C05` | [engine-curves.R:38](R/engine-curves.R#L38) | `options$plus_group == "ss3_approximation"` -> `FALSE` | Caught **only** by `get_growth()` | Test 1 |
| `C08` | [engine-curves.R:46](R/engine-curves.R#L46) | `b = par$richards_b` -> `b = 1` in `.opal_growth_richards` | Caught **only** by `get_growth()` | Test 1 |
| `C09` | [engine-curves.R:46](R/engine-curves.R#L46) | `min_age = x[1]` -> `min_age = 1L` in `.opal_growth_richards` | Survived all | Test 1 |
| `C10` | [engine-curves.R:47](R/engine-curves.R#L47) | `reference_age = list(par$A1, par$A2)` -> `list(1, 2)` in Richards | Survived all | Test 1 |
| `C11` | [engine-curves.R:47](R/engine-curves.R#L47) | `reference_length = list(L1, L2)` -> `list(L2, L1)` in Richards | Survived all | Test 1 |
| `C12` | [engine-curves.R:53](R/engine-curves.R#L53) | `exp(par$log_L0)` -> `par$log_L0` in `.opal_growth_cessation` | Caught **only** by `get_growth()` | Test 1 |
| `C13` | [engine-curves.R:54](R/engine-curves.R#L54) | `min_age = x[1]` -> `min_age = 1L` in `.opal_growth_cessation` | Survived all | Test 1 |
| `C14` | [engine-curves.R:55](R/engine-curves.R#L55) | `age_offset = par$growth_age_offset %||% 0` -> `0` | Caught only in `get_growth()` block (directional `expect_gt` only) | Test 1 |
| `C15` | [engine-curves.R:57](R/engine-curves.R#L57) | `length[match(par$A1, x)]` -> `length[par$A1]` (and `A2`) in Cessation | Survived all | Test 1 |
| `C16` | [engine-curves.R:56](R/engine-curves.R#L56) | `reference_age = list(par$A1, par$A2)` -> `list(1, 2)` in Cessation | Survived all | Test 1 |
| `C32` | [engine-curves.R:167](R/engine-curves.R#L167) | `plus_group = o$growth_plus_group` -> `"none"` in `.opal_engine_growth_at_age` | Survived all | Test 1 |
| `C33` | [engine-curves.R:169](R/engine-curves.R#L169) | `age = age, reference_age = g$reference_age` -> `NULL` in `.opal_engine_growth_at_age` | Survived all (no `"sd"` variability model run through `.opal_engine_curves()`) | Test 1 |
| `C27` | [engine-curves.R:109](R/engine-curves.R#L109) | `rows[order(rows$index), , drop = FALSE]` -> `rows` in `.opal_engine_version_values` | Survived all | Test 2 |
| `C29` | [engine-curves.R:117](R/engine-curves.R#L117) | `names(value) %in% names(...$options)` -> `rep(FALSE, length(value))` | Survived all (no stage-1a form has `options` rows) | Test 2 |
| `C30` | [engine-curves.R:156](R/engine-curves.R#L156) | Omit `values$options` in `.opal_engine_curve` | Survived all | Test 2 |
| `C34` | [engine-curves.R:177](R/engine-curves.R#L177) | `o$first_age + seq_len(o$n_age) - 1` -> `seq_len(o$n_age)` in `.opal_engine_biology_at_age` | Survived all (`.opal_vector_at` ignores `x` values) | Test 2 |
| `C35` | [engine-curves.R:185](R/engine-curves.R#L185) | `list(length = growth$length)` -> `list(length = NULL)` in `.opal_engine_biology_at_age` | Survived all (`.opal_vector_at` ignores `options$length`) | Test 2 |
| `C40` | [engine-curves.R:217](R/engine-curves.R#L217) | Never pass `values$options` in `.opal_engine_selectivity` | Survived all | Test 2 |
| `C42` | [engine-curves.R:233](R/engine-curves.R#L233) | `e$biology[match(inputs$removals$event, e$event)]` -> `rep(1L, ...)` | Survived all | Test 3 |
| `C43` | [engine-curves.R:233](R/engine-curves.R#L233) | `snapshot$biology` -> `rep(1L, nrow(snapshot))` | Survived all | Test 3 |
| `C44` | [engine-curves.R:234](R/engine-curves.R#L234) | `index$biology` -> `rep(1L, nrow(index))` | Survived all | Test 3 |
| `W43` | [engine-walk.R:226](R/engine-walk.R#L226) | `biology$spawning_potential` -> `curves$biology[[1L]]$spawning_potential` | Survived all | Test 3 |
| `W45` | [engine-walk.R:230](R/engine-walk.R#L230) | `curves$selectivity[[b]]` -> `curves$selectivity[[1L]]` in `index` | Survived all | Test 3 |
| `W46` | [engine-walk.R:231](R/engine-walk.R#L231) | `biology$weight` -> `curves$biology[[1L]]$weight` in `index` | Survived all | Test 3 |
| `W49` | [engine-walk.R:236](R/engine-walk.R#L236) | `curves$selectivity[[b]]` -> `curves$selectivity[[1L]]` in `snapshot` | Survived all | Test 3 |
| `W50` | [engine-walk.R:242](R/engine-walk.R#L242) | `curves$selectivity[[b]]` & `biology$weight` -> `[[1L]]` in `removal` | Survived all | Test 3 |
| `W58` | [engine-walk.R:309](R/engine-walk.R#L309) | `b <- events$biology[...]` -> `b <- 1L` in `.opal_walk_history` | Survived all | Test 3 |
| `I01` | [engine-inputs.R:520](R/engine-inputs.R#L520) | `sum(output[1L, ])` -> `output[1L, 1L]` in `.opal_engine_youngest_spawning` | Survived all | Test 3 |
| `I02` | [engine-inputs.R:510](R/engine-inputs.R#L510) | `.opal_engine_first_biology(...)` -> `nrow(inputs$biology)` in `.opal_engine_youngest_spawning` | Survived all | Test 3 |
| `R25` | [engine-removal.R:101](R/engine-removal.R#L101) | `events$step[match(r$event[k], events$event)]` -> `events$step[r$event[k]]` | Survived all | Test 4 |
| `W19` | [engine-walk.R:106](R/engine-walk.R#L106) | `log_F[r$initial_f[i]]` -> `log_F[i]` in `.opal_initial_state` | Survived all (fails with `NA` on legacy model with 1 fleet with `initial_f` + 1 without!) | Test 4 |
| `W27` | [engine-walk.R:121](R/engine-walk.R#L121) | `init_rdev_a[ages$deviation]` -> `init_rdev_a[seq_len(nrow(ages))]` | Survived all | Test 4 |
| `W56` | [engine-walk.R:266](R/engine-walk.R#L266) | `k <- settlement$spawning_record[i]` -> `k <- length(SB)` | Survived all (no walk test has recruitment lag $\ge 2$ steps!) | Test 4 |
| `I04` | [engine-inputs.R:470](R/engine-inputs.R#L470) | Step `1L` -> `nrow(inputs$steps)` in `.opal_engine_initial_removals` | Caught in `test-engine-inputs.R` (survived 5 walk/curve files) | Test 4 |
| `I05` | [engine-records.R:313](R/engine-records.R#L313) | `records$step[k]` -> `rep(1L, length(k))` in `.opal_engine_accumulators` | Caught in `test-engine-records.R` (survived 5 walk/curve files) | Test 4 |

### Verified Hand-Worked Tests Catching All 36 Mutations
All four tests below were executed in R 4.6.2: **0 failures on `HEAD`, 36 / 36 mutations killed**.

```r
# Test 1 (kills C04, C05, C08, C09, C10, C11, C12, C13, C14, C15, C16, C32, C33)
test_that("Richards, cessation, plus-group length, first_growth_age and SD clamping equal hand calculations", {
  process <- function(q, f) .opal_form_function(q, f, "engine")

  # VB at x = 2:3 with A1 = 2, A2 = 4, L1 = 20, L2 = 80, k = log(2), and ss3_approximation:
  # Linf = 20 + 60 / (3/4) = 100; unadjusted lengths at ages 2, 3 are 20, 60;
  # plus-group at max_age = 3 averages 60 + (j / 3) * 40 with weights q^j, q = exp(-0.2).
  cfg_vb <- engine_config(engine_biology(
    n_age = 2, growth = c(L1 = 20, L2 = 80, k = log(2), A1 = 1, A2 = 2),
    maturity = data.frame(age = 1:2, value = c(0, 1))))
  e_vb <- .opal_engine_inputs(cfg_vb)
  e_vb$options$first_growth_age <- 2
  e_vb$options$growth_plus_group <- "ss3_approximation"
  e_vb$constants$A1 <- 2
  e_vb$constants$A2 <- 4
  q <- exp(-0.2)
  j <- 0:3
  L_plus <- sum(q^j * (60 + (j / 3) * 40)) / sum(q^j)
  expect_equal(.opal_engine_curves(e_vb$parameters, e_vb)$biology[[1]]$length,
               c(20, L_plus), tolerance = 1e-12)

  # Richards (b = 2) at x = 2:6 with A1 = 3, A2 = 5, L1 = 40, L2 = 50, k = log(2):
  # L(a)^2 = 1600 + 900 * (1 - 2^-(a - 3)) / (3/4) = 1600 + 1200 * (1 - 2^(3 - a))
  # => L = c(20, 40, sqrt(2200), 50, sqrt(2650)).
  cfg_rich <- engine_config(engine_biology(
    n_age = 5, growth_form = "richards",
    growth = c(L1 = 40, L2 = 50, k = log(2), b = 2, A1 = 2, A2 = 4),
    growth_variability = "sd", growth_cv = c(0.1, 0.1),
    maturity = data.frame(age = 1:5, value = c(0, 0, 1, 1, 1))))
  e_rich <- .opal_engine_inputs(cfg_rich)
  e_rich$options$first_growth_age <- 2
  e_rich$constants$A1 <- 3
  e_rich$constants$A2 <- 5
  e_rich$parameters$log_SD1 <- log(2)
  e_rich$parameters$log_SD2 <- log(8)
  b_rich <- .opal_engine_curves(e_rich$parameters, e_rich)$biology[[1]]
  L_rich <- c(20, 40, sqrt(2200), 50, sqrt(2650))
  expect_equal(b_rich$length, L_rich, tolerance = 1e-12)
  expect_equal(b_rich$sd, c(2, 2, 2 + 6 * (sqrt(2200) - 40) / 10, 8, 8), tolerance = 1e-12)

  cfg_rich_cv <- engine_config(engine_biology(
    n_age = 5, growth_form = "richards",
    growth = c(L1 = 40, L2 = 50, k = log(2), b = 2, A1 = 2, A2 = 4),
    growth_variability = "cv", growth_cv = c(0.1, 0.2),
    maturity = data.frame(age = 1:5, value = c(0, 0, 1, 1, 1))))
  e_rich_cv <- .opal_engine_inputs(cfg_rich_cv)
  e_rich_cv$options$first_growth_age <- 2
  e_rich_cv$constants$A1 <- 3
  e_rich_cv$constants$A2 <- 5
  expect_equal(.opal_engine_curves(e_rich_cv$parameters, e_rich_cv)$biology[[1]]$sd,
               L_rich * (0.1 + 0.1 * (L_rich - 40) / 10), tolerance = 1e-12)

  # Growth cessation at x = 2:5 with A1 = 3, A2 = 4, L0 = 15, rmax = 10 * log(2),
  # k_gc = log(2), t50 = 2, age_offset = -1 => t = 1:4, rmax / k_gc = 10:
  # L(t) = 15 + 10 * (log(5/4) - log(2^(t - 2) + 1)) + 10 * log(2) * t
  #      = 15 + 10 * log(c(5/3, 5/2, 10/3, 4)).
  par_gc <- list(A1 = 3, A2 = 4, log_L0 = log(15), log_rmax = log(10 * log(2)),
                 log_k_gc = log(log(2)), t50_gc = 2, growth_age_offset = -1)
  g_gc <- process("growth", "cessation")(2:5, par_gc, list(first_age = 1, plus_group = "none"))
  L_gc <- 15 + 10 * log(c(5 / 3, 5 / 2, 10 / 3, 4))
  expect_equal(g_gc$length, L_gc, tolerance = 1e-12)
  expect_identical(g_gc$reference_age, list(3, 4))
  expect_equal(g_gc$reference_length, list(L_gc[2], L_gc[3]), tolerance = 1e-12)
})

# Test 2 (kills C27, C29, C30, C34, C35, C40)
test_that("version_values order, form options and biological curve arguments equal hand calculations", {
  e <- .opal_engine_inputs(engine_config_at_age())
  v_m <- which(e$versions$quantity == "natural_mortality")
  e$constants$M <- 0.1 * (1:6)
  m_rows <- which(e$version_values$version == v_m)
  e$version_values[m_rows, ] <- e$version_values[rev(m_rows), ]
  expect_equal(.opal_engine_curves(e$parameters, e)$biology[[1]]$natural_mortality, 0.1 * (1:6))

  cfg2 <- engine_config()
  cfg2$settings$value[[which(cfg2$settings$setting == "min_age")]] <- 2
  e2 <- .opal_engine_inputs(cfg2)
  forms <- .opal_forms
  forms$natural_mortality$forms$lorenzen <- .opal_form_entry(
    "1a", list(m_ref = list()), options = list(power = list()),
    engine = function(x, par, options) {
      stopifnot(!("power" %in% names(par)))
      par$m_ref * x + 0.01 * options$length * options$power
    })
  forms$selectivity_age$forms$step_opt <- .opal_form_entry(
    "1a", list(selectivity = list()), options = list(cutoff = list()),
    engine = function(x, par, options) as.numeric(x >= options$cutoff) * par[1])
  local_mocked_bindings(.opal_forms = forms)

  vm <- which(e2$versions$quantity == "natural_mortality")
  e2$versions$form[vm] <- "lorenzen"
  e2$parameters$m_ref <- 0.1
  e2$constants$power <- 2
  e2$version_values <- rbind(
    e2$version_values[e2$version_values$version != vm, ],
    data.frame(version = vm, index = c(1L, 1L), parameter = c("m_ref", "power"), position = c(1L, 1L)))

  vs <- which(e2$versions$quantity == "selectivity_length")[1]
  e2$versions$quantity[vs] <- "selectivity_age"
  e2$versions$form[vs] <- "step_opt"
  e2$versions$basis[vs] <- "age"
  e2$parameters$sel_p <- 0.8
  e2$constants$cutoff <- 5
  e2$version_values <- rbind(
    e2$version_values[e2$version_values$version != vs, ],
    data.frame(version = vs, index = c(1L, 1L), parameter = c("sel_p", "cutoff"), position = c(1L, 1L)))

  curves <- .opal_engine_curves(e2$parameters, e2)
  L_expected <- curves$biology[[1]]$length
  expect_equal(curves$biology[[1]]$natural_mortality, 0.1 * (2:7) + 0.02 * L_expected, tolerance = 1e-12)
  expect_equal(curves$selectivity[[1]][[vs]], c(0, 0, 0, 0.8, 0.8, 0.8))
})

# Test 3 (kills C42, C43, C44, W43, W45, W46, W49, W50, W58, I01, I02)
test_that("step-specific biology (growth, weight, spawning potential) governs curves and every walk event", {
  # Bins [0, 50], [50, 100] (midpoints 25, 75), 3 ages, M = log(2), B0 = 150, h = 0.6.
  # Biology 1 (steps 0-1): lengths in [15, 35] with SD = 0.01 => 100% in bin 1 (sel = 0),
  #   weight = (1, 2, 3), sp = (0.3, 1, 2) (0 at age 1 under "from_second", so R0 = 100).
  # Biology 2 (step 2): lengths in [65, 85] with SD = 0.01 => 100% in bin 2 (sel = 1),
  #   weight = (10, 20, 30), sp = (0, 10, 20).
  ev <- walk_events(2, within = list(
    NULL,
    list(list(kind = "index", fraction = 0, ref = 1L),
         list(kind = "snapshot", fraction = 0, ref = 1L),
         list(kind = "removal", fraction = 0))))
  ev$biology[ev$step == 2L] <- 2L
  rem_ev <- ev$event[ev$step == 2L & ev$kind == "removal"]
  m <- walk_model(
    ev,
    removals = data.frame(event = rem_ev, catch = 700, in_weight = TRUE, selectivity = 2L, accumulator = NA_integer_),
    index = data.frame(selectivity = 12L, in_weight = TRUE),
    n_accumulator = 1L)

  e <- m$inputs
  e$accumulators$selectivity <- 11L
  e$length_bins <- list(lower = c(0, 50), upper = c(50, 100), mid = c(25, 75))
  e$options <- utils::modifyList(e$options, list(
    first_age = 1, first_growth_age = 1, growth_plus_group = "none", spawning_classes = "from_second"))
  e$versions <- data.frame(
    version = 1:12,
    quantity = c("stock_recruit", "selectivity_length", "growth", "growth", "growth_variability",
                 "weight", "weight", "spawning_potential", "spawning_potential", "natural_mortality",
                 "selectivity_length", "selectivity_length"),
    form = c("beverton_holt", "logistic", "von_bertalanffy", "von_bertalanffy", "sd",
             "vector", "vector", "vector", "vector", "vector", "logistic", "logistic"),
    basis = c(NA, "length", NA, NA, NA, "age", "age", "age", "age", "age", "length", "length"),
    name = paste0("v", 1:12))
  e$biology <- data.frame(
    biology = 1:2, partition_set = 1L,
    growth = c(3L, 4L), growth_variability = c(5L, 5L),
    length_weight = c(NA_integer_, NA_integer_), weight = c(6L, 7L),
    natural_mortality = c(10L, 10L), maturity = NA_integer_, fecundity = NA_integer_,
    sex_ratio = NA_integer_, spawning_potential = c(8L, 9L))
  e$parameters <- utils::modifyList(e$parameters, list(
    par_sel = c(0, log(0.01), 0, 0, 50, 25),
    log_L1 = log(c(15, 65)), log_L2 = log(c(35, 85)), log_k = rep(log(log(2)), 2),
    log_SD1 = log(0.01), log_SD2 = log(0.01)))
  e$constants <- list(A1 = c(1, 1), A2 = c(3, 3), w = c(1, 2, 3, 10, 20, 30),
                      sp = c(0.3, 1, 2, 0, 10, 20), M = rep(log(2), 3))
  e$version_values <- rbind(
    data.frame(version = 1L, index = 1L, parameter = c("log_B0", "log_h", "log_sigma_r"), position = 1L),
    data.frame(version = 2L, index = 1:6, parameter = "par_sel", position = 1:6),
    data.frame(version = 3L, index = 1L, parameter = c("log_L1", "log_L2", "log_k", "A1", "A2"), position = 1L),
    data.frame(version = 4L, index = 1L, parameter = c("log_L1", "log_L2", "log_k", "A1", "A2"), position = 2L),
    data.frame(version = 5L, index = 1L, parameter = c("log_SD1", "log_SD2"), position = 1L),
    data.frame(version = 6L, index = 1:3, parameter = "w", position = 1:3),
    data.frame(version = 7L, index = 1:3, parameter = "w", position = 4:6),
    data.frame(version = 8L, index = 1:3, parameter = "sp", position = 1:3),
    data.frame(version = 9L, index = 1:3, parameter = "sp", position = 4:6),
    data.frame(version = 10L, index = 1:3, parameter = "M", position = 1:3),
    data.frame(version = 11L, index = 1:6, parameter = "par_sel", position = 1:6),
    data.frame(version = 12L, index = 1:6, parameter = "par_sel", position = 1:6))

  # With 2 equal partitions in biology 1: L0 = 0.5 * (1, 0.5, 0.5) each, output = 0.5 * (0.3, 0.5, 1) each => 0.3 / 1.8 = 1/6.
  e_2p <- e
  e_2p$partitions <- data.frame(partition = 1:2)
  e_2p$partition_sets <- list(all = 1:2)
  expect_equal(.opal_engine_youngest_spawning(e_2p), 1 / 6, tolerance = 1e-12)

  # Start of step 2 has N = (100, 50, 50); in biology 2: V = 100*10 + 50*20 + 50*30 = 3500,
  # catch = 700 removes 20%, survival halves to (40, 20, 20), ageing gives (0, 40, 40), SB[3] = 10*40 + 20*40 = 1200.
  out <- .opal_engine(e$parameters, e, keep_history = TRUE)
  expect_equal(out$vulnerable, 3500 + 1e-6, tolerance = 1e-9)
  expect_equal(as.vector(out$compositions[[1]]), c(100, 50, 50), tolerance = 1e-9)
  expect_equal(out$catch, 700 * 3500 / (3500 + 1e-6), tolerance = 1e-9)
  expect_equal(out$spawning_output[3], 1200, tolerance = 1e-6)
})

# Test 4 (kills R25, W19, W27, W56, I04, I05)
test_that("initial_f source/step-1 selectivity, reordered initial_ages, lag-2 spawning_record, partial-walk catch_not_taken and snapshot block selectivity equal hand calculations", {
  d <- engine_data(years = 2001:2003, fleets = c("a", "b"), month = 6L)
  d$catch <- d$catch[!(d$catch$fleet == "a" & d$catch$year == 2003), ]
  make_cfg <- function(preset) {
    cfg <- engine_config(data = d, preset = preset)
    cfg <- engine_quiet(form(cfg, "selectivity_age", form = "logistic"))
    cfg <- engine_quiet(vary(cfg, "selectivity_age", "a", by_blocks(2003)))
    engine_quiet(initial_state(cfg, initial_f = c(a = log(2))))
  }

  e_leg <- .opal_engine_inputs(make_cfg("legacy"))
  v_a1 <- e_leg$initial_removals$selectivity[e_leg$initial_removals$fleet == "a"]
  v_a2 <- setdiff(e_leg$versions$version[e_leg$versions$quantity == "selectivity_age"],
                  c(v_a1, e_leg$initial_removals$selectivity[e_leg$initial_removals$fleet == "b"]))
  pos_a1 <- e_leg$version_values$position[e_leg$version_values$version == v_a1][1:2]
  pos_a2 <- e_leg$version_values$position[e_leg$version_values$version == v_a2][1:2]
  e_leg$parameters$par_sel[pos_a1] <- c(-50, -5) # block 1: sel = 1
  e_leg$parameters$par_sel[pos_a2] <- c(50, -5)  # block 2: sel = 0
  out_leg <- .opal_engine(e_leg$parameters, e_leg, keep_history = TRUE)
  sel_b1 <- out_leg$selectivity[[1]][[e_leg$initial_removals$selectivity[2]]][1]
  expect_equal(out_leg$numbers[2, 1, 1] / out_leg$numbers[1, 1, 1],
               exp(-0.2) * (1 - 0.5 - (1 - exp(-1e-8)) * sel_b1), tolerance = 1e-12)

  e_def <- .opal_engine_inputs(make_cfg("default"))
  e_def$parameters$par_sel[pos_a1] <- c(-50, -5)
  e_def$parameters$par_sel[pos_a2] <- c(50, -5)
  snap_ev <- e_def$events[e_def$events$kind == "snapshot" & e_def$events$step == 3L, ]
  snap_acc <- snap_ev$ref[e_def$accumulators$fleet[snap_ev$ref] == "a"]
  out_def <- .opal_engine(e_def$parameters, e_def, keep_history = FALSE)
  expect_equal(as.vector(out_def$compositions[[snap_acc]]), rep(0, 6), tolerance = 1e-12)

  ev2 <- walk_events(2, within = list(list(list(kind = "removal", fraction = 0)),
                                      list(list(kind = "removal", fraction = 0))))
  r_ev <- ev2$event[ev2$kind == "removal"]
  m2 <- walk_model(
    ev2,
    removals = data.frame(event = r_ev, catch = c(80, 1000), in_weight = FALSE, selectivity = 1L, accumulator = NA_integer_),
    initial_deviation = c(log(2), log(3)), bias = 0)
  m2$inputs$parameters$log_sigma_r <- 0
  m2$inputs$initial_ages <- data.frame(age_class = c(2L, 3L), deviation = c(2L, 1L), bias_adjustment = 0)
  m2$inputs$settlement$spawning_record <- c(1L, 1L)
  out2 <- walk_run(m2, keep_history = TRUE)
  expect_equal(as.vector(out2$numbers[, 1, 1]), c(100, 150, 100), tolerance = 1e-12)
  expect_equal(out2$recruits, rep(120 * 350 / (30 + 350), 2), tolerance = 1e-12)

  st1 <- .opal_initial_state(m2$inputs$parameters, m2$inputs, m2$curves)
  mult <- .opal_recruitment_multiplier(m2$inputs$parameters, m2$inputs)
  w_step1 <- .opal_walk(st1$state, ev2[ev2$step <= 1L, ], m2$inputs, m2$curves, st1$stock_recruit, mult)
  ev_only2 <- ev2[ev2$step == 2L, ]
  m2_sub <- m2$inputs
  m2_sub$events <- ev_only2
  w_step2 <- .opal_walk(w_step1$state, ev_only2, m2_sub, m2$curves, st1$stock_recruit, mult, keep_history = TRUE)
  expect_identical(.opal_catch_not_taken(w_step2, m2_sub)$step, 2L)
})
```

---

## Design Questions (`Review Area 5` & `#305` / `#384`)

Writing five user-defined forms (dome selectivity, Lorenzen length/age `natural_mortality`, Gompertz `growth`, Ricker `stock_recruit`, and Pope/Baranov `removal` method) strictly from [ENGINE-SPEC.md](dev/ENGINE-SPEC.md) and the header of [opal-forms.R:15-70](R/opal-forms.R#L15-L70) surfaced four design questions for `#305` / `#384`:

1. **`dt` scaling for custom form parameters**: [engine-curves.R:11](R/engine-curves.R#L11) states *"Ages are in steps and rates per step"*, which holds for built-in parameters listed in `.opal_parameter_spec`. However, unlisted parameters declared on a form go through `.opal_unlisted_parameter()` ([opal-forms.R:291-297](R/opal-forms.R#L291-L297)), which hardcodes `scale = "none"`, and `.opal_form_entry()` has `transform` but no `scale` (`"rate"` / `"age"`). Should `.opal_form_entry()` accept `scale = c(...)` so custom rates and ages are converted by `dt` like built-in ones?
2. **Length-dependent `natural_mortality` without length bins**: The table in [opal-forms.R:57-59](R/opal-forms.R#L57-L59) notes `options$length` is *"mean length at age; NULL without length bins"*. Because [engine-curves.R:249](R/engine-curves.R#L249) skips `.opal_engine_growth_at_age()` whenever `is.null(inputs$length_bins)`, an age-only model that still has `growth` rows cannot use a Lorenzen `M(L_a)` form (evaluating `par$m_ref / options$length` fails with *"has to return ... 6 points, not 0"*). Should `.opal_form_entry()` have a `needs_growth = TRUE` flag (or compute `growth$length` whenever `row$growth` is not `NA`)?
3. **Standardized vs natural `par` in selectivity forms**: The header of [opal-forms.R:45-47](R/opal-forms.R#L45-L47) says `par` for selectivity is *"the vector of the slots"*, without mentioning that for slotted selectivity forms `par` has `(mu, sd)` appended at `par[nrow(slots) + 1:2]` (`.opal_sel_to_engine()`), whereas non-slotted selectivity forms receive raw `par`. Documenting that convention in `R/opal-forms.R` (or passing `grid` in `options` under `#305`) would remove the only thing a form author currently has to guess.
4. **Pre-existing `0 / 0` (`NaN`) in `sel_double_normal()` when `peak == x[1]`**: Inherited from `0.2.0` (`R/selectivity.R:219, 226`), when `peak` equals `x[1]`—which `.opal_start_double_normal()` itself produces if a fleet's observed composition mode falls in the first bin—`t1min` is `1` and `(t1 - t1min) / (1 - t1min)` evaluates `0 / 0 = NaN` at every bin/age. Worth addressing in stage 5 (`#305`).

---

## What Was Checked and Found Clean

1. **PR test suite**: All 11 test files in the prompt filter ran with `NOT_CRAN=true` and `OPAL_EXTENDED_TESTS=true`: **`7,971` passed, `0` failed, `0` warnings, `0` skipped** (`402.1 s`).
2. **Independent plain-R engine (`Review Area 1`)**: Implemented a standalone plain-R engine directly from `dev/ENGINE-SPEC.md` Sections 3.3, 4, and 5 without copying engine code, and compared all 23 output fields (`numbers`, `numbers_unfished`, `numbers_end`, `numbers_unfished_end`, `spawning_output`, `spawning_output_unfished`, `recruits`, `recruits_unfished`, `vulnerable`, `compositions`, `catch_at_age`, `harvest_rate`, `catch`, `catch_not_taken`, `cap`, `removal_penalty`, `initial_penalty`, `penalty`, `B0`, `R0`, `alpha`, `beta`, `sigma_r`) across **60 randomized complex models** (`dt` in `{1, 0.25, 1/12}`, `min_age` in `{0, dt, 2*dt}`, VB + K-multipliers + `ss3_approximation`, Richards, growth cessation, `"cv"` and `"sd"` variability, vectors at age and length, `default` vs `legacy` youngest class, multi-fleet multi-pulse removals, mid-step indices and snapshots, partial and high `initial_f`, `init_rdev_a`, non-identity `deviation_map`, 2 partitions with unequal shares, catch in weight and numbers, cap active, and near-zero vulnerable fish): **max relative difference = `7.10e-16`**.
3. **Equality with `0.2.0` (`Review Area 2`)**: Verified all four bundled models (`opakapaka`, `io_yft`, `opal_baseline`, plus `engine-equality` suite) and custom multi-fleet legacy models (weight + numbers fisheries, survey without `initial_f`, positive youngest maturity, `sex_ratio = 0.5`, `ss3_approximation`, explicit `spawning_potential`, `weight` at length, samples in steps without catch) at start values and full-vector random perturbations: max value diff `<= 3.19e-15`, max gradient diff `<= 1.24e-14`.
4. **AD safety, tape reuse, central differences & Laplace (`Review Area 3`)**:
   - Audited every `if`, `switch`, `which`, `match`, `order`, and subscript in `R/engine-curves.R`, `R/engine-removal.R`, and `R/engine-walk.R`: zero branches or indices depend on AD values (`max(H)` uses `RTMB`'s taped pairwise `max`, `.opal_harvest_cap()` uses `logspace_add`, `.opal_catch_penalty()` uses `posfun`, `.opal_smooth_floor()` uses `(abs(d) +- d)/2`).
   - Verified that a **single tape** recorded at benign parameters (`cap == 1`, floors inactive) gives **`0.00e+00`** objective and gradient difference against fresh tapes rebuilt at distant points where (a) the cap binds (`cap = 0.1055`) and selectivity shifts the peak age class, (b) fish are nearly gone (`1e-6` denominator active), and (c) `initial_f` triggers both smooth equilibrium floors; also put `M`, `lw_a`, `lw_b`, and `maturity` onto the tape (`0.00e+00` tape-reuse diff) and verified all gradients against central finite differences (`<= 1.81e-6` max relative diff).
   - Verified `RTMB::MakeADFun(..., random = c("rdev_y", "init_rdev_a"))` Laplace marginal objective and gradient reuse across benign, cap-binding, and post-excursion points (`<= 1.72e-12` vs fresh `MakeADFun`, `<= 1.87e-6` vs outer central differences).
5. **Final commit & regression check vs `3069dc76` (`Review Areas 6 & 7`)**:
   - Verified `git show 6985d453`: touches only `tests/testthat/helper-spec-299.R` and `tests/testthat/test-spec-299-cap.R` and changes nothing outside the `1e-6` harvest-rate denominator effect on `catch_not_taken`.
   - Compared `opal_setup()`, `opal_obj()`, messages, warnings, `fn`, and `gr` in separate R processes between worktree `3069dc76` and `HEAD` (`6985d453`) across `opakapaka`, `io_yft`, `opal_baseline`, Swordfish, Albacore, VB + K-multipliers, Richards, Cessation + SD, and at-age-no-grid: **`0` difference** on every valid `n_age >= 2` configuration (only `n_age = 1` now stops cleanly in `opal_setup()` as intended, plus `B1` above).
6. **Table invariance (`Review Area 8`)**: Verified shuffled configuration/data row orders across selectivity blocks, multi-pulse catches, composition samples in steps without catch, and fleets with and without `initial_f` under both `default` and `legacy` presets: bit-identical engine tables and outputs.
7. **Readability (`Review Area 9`)**: Aside from `N4`, `R/engine-curves.R`, `R/engine-removal.R`, and `R/engine-walk.R` read cleanly alongside `dev/ENGINE-SPEC.md`, with concise functions and no dead code.

## What Was Not Run

* Test files outside the 11-file engine/setup/registry filter (e.g., MCMC / Stan / full package `R CMD check` suites unrelated to `#299`).
* Multi-area movement, partition-specific biology (`stage 11a`), interval Baranov/Pope catch solvers in production (`stage 8`), and likelihood components (`#300`), which are not part of `#299`.

## System and R Version

* **OS**: Windows 11 x64 (build 26100), `x86_64-w64-mingw32`
* **R**: `R version 4.6.2 (2026-10-29 ucrt)` (`%USERPROFILE%\AppData\Local\Programs\R\R-4.6.2\bin\Rscript.exe`)
* **Key packages** (from project `renv.lock`): `RTMB 3.0`, `TMB 1.9.27`, `testthat 3.3.2`, `pkgload 1.5.3`
* **Reviewed commit**: `6985d4535878501c50949d1a9cbd5c1c6e69f51f` (stacked on `3069dc76`; working tree clean and unmodified)
