# Second Review of `299-engine-core` (`fa5f15cb..50122a44`)

Reviewed range: `fa5f15cb..50122a449f4fd944775c77728121774dd00dee9a` (32 commits, 22 files changed, `+2,048 / -175` lines). Working tree at `50122a449f4fd944775c77728121774dd00dee9a` left untouched.

---

## Findings

### Blocking

None.

---

### Should-fix

#### S1. Moving a selectivity curve off the fish lowers the total penalty and flips the gradient sign when $u_{\text{on}} > 13.8$ and $V \lesssim 10^{-23}$ (`verified`)

* **Location:** [engine-removal.R](R/engine-removal.R#L124-L129) (`.opal_whole_catch_rate()`), [engine-removal.R](R/engine-removal.R#L140-L149) (`.opal_lost_catch_penalty()`), and [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L774-L787).
* **Why it happens:** Both `.opal_whole_catch_rate()` and `.opal_lost_catch_penalty()` regularise at $10^{-24}$. For a single fleet with selectivity $s \cdot \text{shape}$ ($\max(\text{shape}) = 1$) and vulnerable stock $V = s V_{\text{on}}$,
  $$\text{demand}(s) = \frac{C s}{s V_{\text{on}} + 10^{-24}} = \frac{u_{\text{on}}}{1 + 10^{-24} / V}, \qquad u_{\text{on}} = \frac{C}{V_{\text{on}}}.$$
  Contrary to [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L785-L787) (*"For one fleet this demand depends on the shape of the curve and not on its height, so only the lost-catch term acts on the height, and it pushes back"*), $\text{demand}(s)$ collapses to `0` once $V \lesssim 10^{-24}$ while `lost_penalty` saturates at $(18 \ln 10 - 10^{-6})^2 / 0.001 = 1{,}717{,}814.90$. Differentiating with respect to $\log s$ at $V \approx 10^{-24}$ shows that the positive slope of the rate penalty outweighs the negative slope of `lost_penalty` whenever $u_{\text{on}} \gtrsim 13.8$ (creating a positive gradient pushing $s \to 0$ and a spurious minimum off all fish while the curve's derivative is still finite and nonzero), and for $u_{\text{on}} > 1 + 18 \ln 10 \approx 42.45$ the total penalty at $s = 0$ is **strictly lower** than on the fish ($s = 1$). Existing checks only tested $C \in \{120, 300, 1000\}$ on $100$ fish ($u_{\text{on}} \le 10 < 13.8$) and $s \ge 10^{-14}$ ([test-spec-299-lost-catch.R](tests/testthat/test-spec-299-lost-catch.R#L326-L344)).
* **Concrete failing input and what happens:**
  ```r
  opts <- list(penalty_reads = "largest_rate", cap_eps = 0.001, catch_penalty_eps = 0.001)
  N <- matrix(c(40, 30, 30), 3, 1); w <- c(1, 1, 1)

  # 1. Local reversal & spurious attraction to s -> 0 at catch = 2000 (u_on = 20):
  opal:::.opal_harvest_rate_removal(N, 2000, FALSE, list(rep(1e-25, 3)), w, NULL, opts)$penalty
  # [1] 1820045
  opal:::.opal_harvest_rate_removal(N, 2000, FALSE, list(rep(1e-27, 3)), w, NULL, opts)$penalty
  # [1] 1710595   (drops by 109,451 when moving further off the fish)
  tp <- RTMB::MakeTape(function(p) {
    s <- exp(p[1])
    opal:::.opal_harvest_rate_removal(N, 2000, FALSE, list(c(s, s, s)), w, NULL, opts)$penalty
  }, log(1e-26))
  c(tp$jacobian(log(1e-26)))
  # [1] +49256.62  (positive gradient wrt log(s): pushes selectivity toward 0!)

  # 2. Global penalty reduction off all fish at catch = 4300 (u_on = 43):
  opal:::.opal_harvest_rate_removal(N, 4300, FALSE, list(rep(1, 3)), w, NULL, opts)$penalty
  # [1] 1764084    (on the fish, s = 1)
  opal:::.opal_harvest_rate_removal(N, 4300, FALSE, list(rep(0, 3)), w, NULL, opts)$penalty
  # [1] 1717815    (strictly lower off all fish; also reproduced with sel_logistic at l50 = 160 cm)
  ```
* **Suggested fix:** Either use a smaller denominator guard in `.opal_whole_catch_rate()` than in `.opal_lost_catch_penalty()` / scale `lost_penalty` when `catch` is large, or explicitly state the $V \gg 10^{-24}$ / $u_{\text{on}} \lesssim 13.8$ regime in [engine-removal.R](R/engine-removal.R#L118-L123) and [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L774-L787) instead of claiming unconditionally that `demand` does not depend on height and moving off the fish never lowers the penalty. (For $V \ge 10^{-18}$, uniform down-scaling never lowers the penalty at any $u_{\text{on}}$.)

---

#### S2. `.opal_setup_check_terminal_mortality()` rejects a valid configuration with positive length-based `M` when `growth_variability = "cv"` extrapolates to a negative SD below `L1` (`verified`)

* **Location:** [opal-setup.R](R/opal-setup.R#L1303-L1318) interacting with [selectivity.R](R/selectivity.R#L266-L278) (`get_pla()`) and [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L1591).
* **Why it happens:** `opal_setup()` intentionally permits `growth_variability = "cv"` when `CV2 > CV1` extrapolates linearly to `sd_a[a] < 0` at young ages below `L1` ([ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L1591): *"The age-length key divides by its own sum, so the class gets the key of the SD without its sign ... Setup does not say so. As in 0.2.0."*). However, in `get_pla()` ([selectivity.R](R/selectivity.R#L273-L276)),
  `pla[, a] <- pla[, a] / (col_sum + 1e-12)`.
  When `sd_a[a] < 0`, `pnorm((edges - mu_a[a]) / sd_a[a])` decreases with `edges`, so `pla[, a] < 0` and `col_sum < 0`. When `mu_a[a]` is far enough outside the length grid that `-1e-12 < col_sum < 0`, `col_sum + 1e-12 > 0`, leaving `pla[, a]` **negative** instead of cancelling the sign. Averaging a strictly positive `M = 0.2` at length over `pla[, 1]` produces `m[1] = -4.37e-171 < 0`, so the new B1 check (`m < 0`) aborts `opal_setup()` blaming natural mortality (whereas `fa5f15cb` accepted the model and `.opal_engine()` runs cleanly with finite positive numbers).
* **Concrete failing input and what happens:**
  ```r
  bio <- opal::biology(
    natural_mortality = 0.2, n_age = 6,
    growth = c(L1 = 50, L2 = 70, k = 0.4, A1 = 3, A2 = 5),
    growth_variability = "cv", growth_cv = c(0.1, 0.3),
    maturity = c(age_50 = 2, age_95 = 4), fecundity = 1,
    length_weight = c(a = 1e-5, b = 3), steepness = 0.8
  )
  dat <- opal::opal_data(
    fleets = data.frame(fleet = "a", type = "fishery", units = "t"),
    catch = data.frame(fleet = "a", year = 2001:2003, value = 10, units = "t")
  )
  cfg <- opal::opal_config(dat, dt = 1, catch_method = "harvest_rate",
                           biology = bio, length_bins = c(start = 60, width = 10, count = 9))
  cfg <- opal::form(cfg, "selectivity_length", "a", "logistic")
  # Switch natural_mortality from age basis (6 classes) to length basis (9 bins, all M = 0.2):
  cfg$versions$basis[cfg$versions$quantity == "natural_mortality"] <- "length"
  m_rows <- which(cfg$parameters$quantity == "natural_mortality")
  extra <- cfg$parameters[rep(m_rows[1], 3), ]; extra$index <- 7:9
  cfg$parameters <- rbind(cfg$parameters, extra)

  opal::opal_setup(cfg)
  # Error in `opal_setup()`:
  # ! `opal_setup()` found 1 error:
  # * [setup_parameter_value] Natural mortality at age class 1 is -4.371183e-171;
  #   it has to be finite and not below 0.
  ```
* **Suggested fix:** Use `sqrt(sd_a[a]^2)` / `abs(sd_a[a])` in `get_pla()` (or refuse `sd_a <= 0` in `.opal_setup_check_biology()` with its own growth-CV diagnostic rather than misattributing a negative `get_pla()` column to natural mortality).

---

### Nit

#### N1. `.opal_lost_catch_penalty()` disagrees between numeric and taped evaluation when `catch` is an `advector` at `0` (`verified`)

* **Location:** [engine-removal.R](R/engine-removal.R#L143-L144).
* **Concrete failing input and what happens:**
  Line 144 skips the zero-catch guard whenever `inherits(catch, "advector")`:
  ```r
  opts <- list(penalty_reads = "largest_rate", cap_eps = 0.001, catch_penalty_eps = 0.001)
  tp <- RTMB::MakeTape(function(p) {
    opal:::.opal_harvest_rate_removal(matrix(100, 1, 1), p[2], FALSE, list(p[1]), 1, NULL, opts)$penalty
  }, c(1e-9, 10))
  c(tp(c(1e-9, 0)))
  # [1] 5749.897   (numeric call at catch = 0 returns 0)
  ```
  Safe in `.opal_engine()` today because `.opal_engine_catch()` drops `catch <= 0` and catch is data, but it breaks tape-vs-numeric equivalence for direct callers or future stages with parameterised/estimated catch (stage 9 `initial_catch`, catch observation error).
* **Suggested fix:** Multiply the per-fleet lost-catch term by a branchless positive-catch indicator when `inherits(catch, "advector")` (e.g. `(sign(catch) + abs(sign(catch))) / 2`, or document in the function header above line 17 that taped `catch` must be strictly `> 0`).

---

#### N2. `.opal_check_removal()` emits contradictory `"(<n> here), not <n>"` messages on container-type mismatches and accepts functions as scalars (`verified`)

* **Location:** [engine-removal.R](R/engine-removal.R#L43-L54).
* **Concrete failing input and what happens:**
  When `n_fleet = 2`, passing the right length in the wrong container type (`atomic` instead of `list`, or `list` instead of `atomic`), or passing a function for `cap`/`penalty`:
  ```r
  v <- list(numbers = matrix(10, 3, 1), catch_at_age = list(matrix(1, 3, 1), matrix(2, 3, 1)),
            harvest_rate = c(0.1, 0.2), cap = 1, penalty = 0, lost_penalty = c(0, 0))

  opal:::.opal_check_removal(modifyList(v, list(catch_at_age = c(10, 20))), 2L, c(3L, 1L))
  # Error: The function of a catch method returns `catch_at_age` with one element per fleet,
  #   in a list (2 here), not 2.

  opal:::.opal_check_removal(modifyList(v, list(harvest_rate = list(0.1, 0.2))), 2L, c(3L, 1L))
  # Error: The function of a catch method returns `harvest_rate` with one element per fleet
  #   (2 here), not 2.

  opal:::.opal_check_removal(modifyList(v, list(cap = function() {})), 2L, c(3L, 1L))
  # (no error: length(function() {}) == 1L and !is.list(function() {}) is TRUE)
  ```
* **Suggested fix:** Mirror `.opal_check_form_value()` ([engine-curves.R](R/engine-curves.R#L124-L137)): report `"a list"` / `"a vector"` instead of `length(...)` when the container check fails, and add `!is.function(x)` to `one()` and `at_age()`.

---

#### N3. Redundant guards left in `.opal_setup_check_shares()` after `50122a44` (`verified`)

* **Location:** [opal-setup.R](R/opal-setup.R#L1339) and [opal-setup.R](R/opal-setup.R#L1352).
* **What happens:**
  1. Line 1352 (`if (identical(r$parameter[1], "selectivity") && nrow(r) > 1L)`): since `50122a44` iterates only over `intersect(key, key[duplicated(key)])`, `nrow(r)` is always `>= 2L`, making `&& nrow(r) > 1L` dead code.
  2. Line 1339 (`if (!is.null(free) && !("estimate" %in% what) && all(r$estimate %in% TRUE))`): whenever `all(r$estimate %in% TRUE)` is true, `length(unique(r$estimate)) == 1L`, so `!("estimate" %in% what)` is always true (redundant). Conversely, `.opal_setup_free_phases()` already zeroes out `!est` rows (`free[!est, ] <- FALSE`), so fixed rows have identical all-`FALSE` phase patterns anyway.
* **Suggested fix:** Simplify line 1352 to `if (identical(r$parameter[1], "selectivity"))` and line 1339 to `if (!is.null(free) && all(r$estimate %in% TRUE))`.

---

#### N4. Surviving mutations (Attack 8) and hand-worked tests that catch them (`verified`)

We mutated the lines of [engine-removal.R](R/engine-removal.R), `.opal_engine_biology_at()` ([engine-inputs.R](R/engine-inputs.R#L258-L273)), the curve store ([engine-curves.R](R/engine-curves.R#L178-L341)), and the two loops of `.opal_setup_check_shares()` ([opal-setup.R](R/opal-setup.R#L1331-L1376)) one at a time against `testthat::test_local(filter = '^(engine-.*|spec-299-.*|opal-setup|opal-setup-catalogue)$')` (`NOT_CRAN=true`). Out of 100 single-line mutations, 74 were killed, 3 were the provably equivalent guards in N3, and **23 non-equivalent mutations survived**. Every hand-worked test below was verified in R 4.6.2 to pass on `50122a44` and fail under its mutation.

##### A. [engine-removal.R](R/engine-removal.R) (8 surviving mutations)

1. **[engine-removal.R](R/engine-removal.R#L38):** `if (is.list(taken)) names(taken)` -> `names(taken)` (a named atomic vector bypasses `missing` and crashes with `$ operator is invalid for atomic vectors`).
2. **[engine-removal.R](R/engine-removal.R#L43):** `at_age`: drop `!is.list(x) &&` (a list with `dim = shape` is accepted as `numbers` or `catch_at_age[[r]]`).
3. **[engine-removal.R](R/engine-removal.R#L44):** `one`: drop `!is.list(x) &&` (`cap = list(1)` or `penalty = list(0)` is accepted).
4. **[engine-removal.R](R/engine-removal.R#L45):** drop `|| !is.list(taken$catch_at_age)` (`catch_at_age = c(1, 2)` for 2 fleets falls through to line 57 instead of reporting `"in a list"`).
5. **[engine-removal.R](R/engine-removal.R#L48):** drop `|| is.list(taken$harvest_rate)` (`harvest_rate = list(0.1, 0.2)` passes `.opal_check_removal()`).
6. **[engine-removal.R](R/engine-removal.R#L52):** drop `|| is.list(taken$lost_penalty)` (`lost_penalty = list(0, 0)` passes `.opal_check_removal()`).
   ```r
   test_that(".opal_check_removal rejects non-lists and list-typed vectors/scalars", {
     bad_vec <- c(numbers = 1, catch_at_age = 2, harvest_rate = 3, cap = 4, penalty = 5)
     expect_error(.opal_check_removal(bad_vec, 1L, c(1L, 1L)), "returns a list with.*missing")
     v <- list(numbers = matrix(1, 3, 1), catch_at_age = list(matrix(1, 3, 1), matrix(1, 3, 1)),
               harvest_rate = c(0.1, 0.2), cap = 1, penalty = 0, lost_penalty = c(0, 0))
     expect_error(.opal_check_removal(modifyList(v, list(
       numbers = structure(as.list(1:3), dim = c(3L, 1L)))), 2L, c(3L, 1L)), "`numbers`")
     expect_error(.opal_check_removal(modifyList(v, list(cap = list(1))), 2L, c(3L, 1L)),
                  "`cap` and `penalty` as one value each")
     expect_error(.opal_check_removal(modifyList(v, list(catch_at_age = c(1, 2))), 2L, c(3L, 1L)),
                  "in a list")
     expect_error(.opal_check_removal(modifyList(v, list(harvest_rate = list(0.1, 0.2))), 2L, c(3L, 1L)),
                  "`harvest_rate` with one element per fleet")
     expect_error(.opal_check_removal(modifyList(v, list(lost_penalty = list(0, 0))), 2L, c(3L, 1L)),
                  "`lost_penalty` with one element per fleet")
   })
   ```
7. **[engine-removal.R](R/engine-removal.R#L126):** `.opal_whole_catch_rate()`: `V + 1e-24` -> `V + 1e-18` (or `V + 1e-30`) — survived all unit tests and the 150-start `nlminb` test because no test evaluates `catch > V` at $V \le 10^{-18}$ with nonzero `s`.
   ```r
   test_that(".opal_whole_catch_rate uses the 1e-24 guard at V = 1e-24", {
     opts <- list(penalty_reads = "largest_rate", cap_eps = 0.001, catch_penalty_eps = 0.001)
     # N = 100, catch = 300, s = 1e-26 => V = 1e-24, demand = 300e-26 / 2e-24 = 1.5
     r <- .opal_harvest_rate_removal(matrix(c(40, 30, 30), 3, 1), 300, FALSE,
                                     list(rep(1e-26, 3)), c(1, 1, 1), NULL, opts)
     expected <- 0.501^2 / 0.001 + (log((1e-24 + 1e-6) / 2e-24) - 1e-6)^2 / 0.001
     expect_equal(r$penalty, expected, tolerance = 1e-8)
   })
   ```
8. **[engine-removal.R](R/engine-removal.R#L161):** `.opal_catch_not_taken()`: `>` -> `>=` in `walk$catch_not_taken > tolerance * r$catch`.
   ```r
   test_that(".opal_catch_not_taken requires strictly more than tolerance * catch", {
     inputs <- list(events = data.frame(event = 1L, step = 1L),
                    removals = data.frame(event = 1L, fleet = "a", catch = 4))
     expect_identical(nrow(.opal_catch_not_taken(list(catch_not_taken = 1), inputs, tolerance = 0.25)), 0L)
   })
   ```

##### B. `.opal_engine_biology_at()` in [engine-inputs.R](R/engine-inputs.R#L258-L273) (2 surviving mutations)

9. **[engine-inputs.R](R/engine-inputs.R#L267):** removing `id <- matrix(id, nrow = length(step))` (when `nrow(inputs$biology) > 1L` and `length(step) == 1L`, `vapply(..., character(1))` drops dimensions and `id[, 1L]` errors; every existing test passes `length(step) == 0L` or `>= 2L`).
10. **[engine-inputs.R](R/engine-inputs.R#L271):** `b$biology[match(...)]` -> `seq_len(nrow(b))[match(...)]` (returning row index instead of `b$biology` ID).
   ```r
   test_that(".opal_engine_biology_at works for a single step and returns b$biology IDs", {
     e <- .opal_engine_inputs(engine_late_mortality())
     expect_identical(.opal_engine_biology_at(e, 4L), 2L)
     e$biology$biology <- c(10L, 20L)
     expect_identical(.opal_engine_biology_at(e, c(1L, 4L)), c(10L, 20L))
   })
   ```

##### C. Store of curves in [engine-curves.R](R/engine-curves.R#L178-L341) (3 surviving mutations)

11. **[engine-curves.R](R/engine-curves.R#L180-L181):** disabling `.opal_once()` caching (`if (is.null(kept[[key]])) kept[[key]] <<- value` -> `return(value)`) survives **every** test in the suite! In [test-engine-curves.R](tests/testthat/test-engine-curves.R#L112-L127), `engine_late_mortality()` has only one `growth`/`growth_variability` pair (`unique(first)` has length `1`), so `get_pla` is called once via `for (b in unique(first))` and `sel_logistic` is called once per fleet via `for (g in unique(first[used]))` **without `.opal_once()` ever hitting a cached key**.
12. **[engine-curves.R](R/engine-curves.R#L238-L239):** `once(paste("curve", row$length_weight), ...)` -> `once("curve lw", ...)` (no test has two `length_weight` versions).
13. **[engine-curves.R](R/engine-curves.R#L335-L336):** `.opal_engine_mortality_at_start()`: `} else if (!is.null(inputs$length_bins)) {` -> `} else if (FALSE) {` (no test checks an age-based `natural_mortality` form that reads `options$length`, e.g. Lorenzen $M(L)$, at `opal_setup()` time).
   ```r
   test_that(".opal_once caches across distinct keys, distinct length_weight versions stay separate, and M at start gets options$length", {
     # 11: Two growth variabilities => 2 keys, 2 length-selectivity versions; once() keeps sel_logistic at 2 calls (not 4).
     e <- .opal_engine_inputs(engine_late("growth_variability", c(0.2, 0.2)))
     n_sel <- 0L; orig_sel <- sel_logistic
     local_mocked_bindings(sel_logistic = function(...) { n_sel <<- n_sel + 1L; orig_sel(...) })
     .opal_engine_curves(e$parameters, e)
     expect_identical(n_sel, 2L)

     # 12: Two length_weight versions produce distinct weights at age.
     e_lw <- .opal_engine_inputs(engine_late("length_weight", c(2e-5, 3)))
     b_lw <- .opal_engine_curves(e_lw$parameters, e_lw)$biology
     expect_equal(b_lw[[2]]$weight, 2 * b_lw[[1]]$weight, tolerance = 1e-12)

     # 13: Age-based M form reading options$length receives mean length at age in .opal_engine_mortality_at_start().
     forms <- .opal_forms
     forms$natural_mortality$forms$by_len <- .opal_form_entry(
       "natural_mortality", engine = function(x, par, options) 10 / options$length)
     local_mocked_bindings(.opal_forms = forms)
     e_m <- .opal_engine_inputs(engine_config())
     e_m$versions$form[e_m$biology$natural_mortality] <- "by_len"
     L <- .opal_engine_curves(e_m$parameters, e_m)$biology[[1]]$length
     expect_equal(.opal_engine_mortality_at_start(e_m)[[1]], 10 / L, tolerance = 1e-12)
   })
   ```

##### D. Two share loops in `.opal_setup_check_shares()` ([opal-setup.R](R/opal-setup.R#L1331-L1376)) (10 surviving mutations in the 15-file filter)

14. **L1331:** `paste(s$quantity, s$parameter, s$share, sep = "\r")` -> omit `s$quantity` (falsely ties unestimated `selectivity_length` and `selectivity_age` rows in loop 1).
15. **L1332:** `intersect(key, key[duplicated(key)])` -> `rev(...)` (reverses issue order in loop 1).
16. **L1332:** `intersect(key, key[duplicated(key)])` -> `key[duplicated(key)]` (emits duplicate messages when 3+ rows share a conflicting label in loop 1).
17. **L1335:** omit `estimate = "estimate"` from `differ`.
18. **L1335:** omit `bounds = "lower"` from `differ`.
19. **L1336:** omit `transform = "transform"` from `differ`.
20. **L1336:** omit `random = "random"` from `differ`.
21. **L1365:** `est <- s[s$estimate %in% TRUE, , drop = FALSE]` -> `est <- s` (loop 2 falsely flags fixed rows sharing a label across quantities).
22. **L1367:** `ifelse(is.na(engine), paste(est$quantity, est$parameter), engine)` -> `est$parameter` (loop 2 falsely ties custom/unmapped parameters of the same name across different quantities).
23. **L1369:** `intersect(key, key[duplicated(key)])` -> `rev(...)` or `key[duplicated(key)]` (reverses order or duplicates messages for 3+ rows in loop 2).
   ```r
   test_that(".opal_setup_check_shares covers all differ columns, order, 3+ rows, and loop-2 guards", {
     collect <- function(cfg) {
       msgs <- character()
       .opal_setup_check_shares(cfg, function(id, text) msgs <<- c(msgs, text))
       msgs
     }
     # 14 & 21: Fixed selectivity_length + selectivity_age rows with the same label are allowed.
     cfg <- suppressMessages(form(engine_config(), "selectivity_age", "b", "logistic"))
     i1 <- which(cfg$parameters$quantity == "selectivity_length" & cfg$parameters$version == "a" & cfg$parameters$index == 1L)
     i2 <- which(cfg$parameters$quantity == "selectivity_age" & cfg$parameters$version == "b" & cfg$parameters$index == 1L)
     cfg$parameters$estimate[c(i1, i2)] <- FALSE
     cfg$parameters$share[c(i1, i2)] <- "fixed_lbl"
     expect_length(collect(cfg), 0L)

     # 15 & 16: First-appearance order and single message for 3+ rows in loop 1.
     cfg2 <- engine_config()
     rd <- which(cfg2$parameters$parameter == "recruitment_deviation")
     cfg2$parameters$share[rd[1:3]] <- "lbl_a"; cfg2$parameters$upper[rd[3]] <- 9
     cfg2$parameters$share[rd[4:5]] <- "lbl_b"; cfg2$parameters$upper[rd[5]] <- 9
     expect_identical(collect(cfg2), c(
       "Parameter 'recruitment_deviation' elements sharing 'lbl_a' differ in bounds.",
       "Parameter 'recruitment_deviation' elements sharing 'lbl_b' differ in bounds."))

     # 17, 18, 19, 20: estimate, lower, transform, and random conflicts.
     for (case in list(list("estimate", FALSE, "estimate"), list("lower", -9, "bounds"),
                       list("transform", "log", "transform"), list("random", TRUE, "random"))) {
       c_i <- engine_config()
       r2 <- which(c_i$parameters$parameter == "recruitment_deviation")[1:2]
       c_i$parameters$share[r2] <- "sh"; c_i$parameters[[case[[1]]]][r2[2]] <- case[[2]]
       expect_match(collect(c_i)[1], paste("differ in", case[[3]]))
     }

     # 22: Parameters with engine = NA in different quantities do not collide in loop 2.
     cfg_na <- engine_config()
     extra <- cfg_na$parameters[1:2, ]
     extra$quantity <- c("q_one", "q_two"); extra$parameter <- "custom_par"
     extra$estimate <- TRUE; extra$share <- "lbl"
     cfg_na$parameters <- rbind(cfg_na$parameters, extra)
     expect_length(collect(cfg_na), 0L)

     # 23: Loop 2 preserves label order and emits one message for 3+ rows.
     cfg_l2 <- suppressMessages(form(engine_config(), "selectivity_age", "b", "logistic"))
     s_l <- which(cfg_l2$parameters$quantity == "selectivity_length" & cfg_l2$parameters$estimate)
     s_a <- which(cfg_l2$parameters$quantity == "selectivity_age" & cfg_l2$parameters$estimate)
     dup <- cfg_l2$parameters[s_l[1], ]; dup$version <- "extra_v"
     cfg_l2$parameters <- rbind(cfg_l2$parameters, dup)
     s_l <- which(cfg_l2$parameters$quantity == "selectivity_length" & cfg_l2$parameters$estimate)
     cfg_l2$parameters$share[c(s_l[1], s_a[1], s_l[length(s_l)])] <- "tie_1"
     cfg_l2$parameters$share[c(s_l[2], s_a[2])] <- "tie_2"
     out_l2 <- collect(cfg_l2)
     expect_length(out_l2, 2L)
     expect_match(out_l2[1], "'tie_1'")
     expect_match(out_l2[2], "'tie_2'")
   })
   ```

---

## Design Questions

1. **Behavior of `demand` vs `lost_penalty` when $u_{\text{on}} > 13.8$ and $V \to 0$ (Finding S1 / `#351`):**
   If `#351` intends the lost-catch penalty to prevent an optimizer from escaping an infeasible-catch rate penalty even when initial catch is $> 14\times$ vulnerable biomass and selectivity starts or wanders below $10^{-23}$ (e.g. narrow double-normal or double-Richards tails before underflowing to exact `0`), keeping `demand` from collapsing before `lost_penalty` saturates (for example using `1e-30` or `0` when `catch == 0` in `.opal_whole_catch_rate()`, or weighting `lost_penalty` by $\max(1, \dots)$) would close that escape route. Conversely, if `nlminb()` gradient-scale considerations require `1e-24` in `.opal_whole_catch_rate()` as well, documenting that `demand` only stays flat down to $V \gg 10^{-24}$ avoids an inaccurate claim in [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L785-L787).
2. **Engine readability & forward-compatibility (`dev/DESIGN.md` principle 2 & section 7):**
   The decomposition of [engine-removal.R](R/engine-removal.R), [engine-curves.R](R/engine-curves.R), and [engine-walk.R](R/engine-walk.R) is notably clean, short, and readable in isolation without configuration vocabulary. One small forward-compatibility question for stage 11b (spatial areas): `lost_penalty` is per fleet-event row (`removals`), which generalizes directly to areas, whereas `.opal_whole_catch_rate()` adds `Reduce(`+`, missing)` into a single scalar `hmax` across all partitions — when stage 11b splits `cap` by area/shared-fish group ([ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L1588)), `.opal_whole_catch_rate()` will likewise need to group `missing` per area rather than summing across areas.

---

## What Was Checked and Found Clean

* **Required test suite (`NOT_CRAN=true`):** `testthat::test_local(filter = '^(engine-.*|spec-299-.*|opal-setup|opal-setup-catalogue)$')` passed with **`0` failures, `0` warnings, `2` skips (`OPAL_EXTENDED_TESTS`), and `20,738` passing assertions** in `618.6 s`.
* **Attack 1 (Threshold continuity & AD derivatives):** Analytical threshold $V^* = (10^{-6} - 10^{-24} e^{10^{-6}}) / \text{expm1}(10^{-6}) \approx 0.9999995000000832$. In IEEE-754 double precision, `(V + 1e-6)/(V + 1e-24)` near $\exp(10^{-6})$ steps by $2^{-52}$, straddling `excess = 0` between adjacent representable doubles `V_lo = 0.99999949984477932` (`excess = +1.8406e-16`, `penalty = 3.3879e-29`, `AD_gr = -3.6812e-19`, `AD_d2 = +2.0000e-9`) and `V_hi = 0.99999949984477943` (`excess = -3.7983e-17`, `penalty = 0`, `AD_gr = 0`, `AD_d2 = 0`). Evaluating `((ex + abs(ex)) / 2)^2 / 0.001` directly at exact `ex = 0` on RTMB tapes built at `-1`, `0`, and `+1` gives `val(0) = 0` and `gr(0) = 0` identically, with 2nd derivative jumping from `0` to `2000` (`2 / eps`) as specified. Values and AD gradients match cancellation-free `log1p(1e-6 / V) - 1e-6` and central differences across $V \in [10^{-24}, 2]$.
* **Attack 2 (Exact zero when feasible & bit-for-bit regression check vs `fa5f15cb`):**
  * Across all 4 bundled models (`opakapaka`, `io_yft`, `opal_baseline`, `wcpo_bet`) under both `legacy` and `default` presets: `lost_catch_penalty` is identically `0` everywhere; under `default` preset, taped `penalty` and its entire gradient vector are identically `0` (`max |gr| = 0`).
  * Comparing `50122a44` (`opal-review-299b`) against `fa5f15cb` (`opal-before-299b`) in separate R processes: `obj$fn(obj$par)` is **bit-for-bit `identical()`** (`|df| = 0`) across all 4 bundled models under both `legacy` and `default` presets (8/8). `obj$gr(obj$par)` is bit-for-bit `identical()` in all 4 `legacy` models and in `opakapaka`/`wcpo_bet` `default`, with max relative diff `7.48e-16` (`4.55e-13` abs) on `io_yft` `default` and `1.61e-16` (`4.44e-16` abs) on `opal_baseline` `default`.
  * Across 1,000 random multi-fleet, multi-partition removal events with $V \ge 1$ (including exact $V = 1$ and $1 + 10^{-15 \dots -6}$, 200 taped), `lost_penalty` and its AD Jacobian were identically `0` in all cases.
* **Attack 3 (Feasible cap behavior & `demand` bound):**
  * Across 5,000 random feasible multi-fleet events ($V \ge 1$): max penalty `0` for `hmax = 0.60`, `1.025e-89` for `hmax = 0.90`, `2.754e-46` for `hmax = 0.95`.
  * Across 25,000 random 1–4 fleet, 1–3 partition events spanning $V \in [0, 10^4]$: `min((demand - exact) / max(1, exact)) = -4.234e-16` (never below exact rate beyond 2 ULPs), and for 1 fleet `max |demand - exact| / max(1, exact) = 4.118e-16`.
* **Attack 4 (`catch_not_taken` reporting):** Independently recomputed `data_catch - sum(catch_at_age * w)` in plain R across multi-step, multi-pulse (`fraction = 0` and `0.5`), 3-fleet, 2-partition, step-changing-weight walks (in both weight and numbers; cap active only, fish not found only, and both simultaneously): max absolute discrepancy `0.000e+00`.
* **Attack 5 (Extremes & distant-tape consistency):** Across all 180 combinations of $V \in \{0, 10^{-300}, 10^{-24}, 10^{-12}, 10^{-6}, 0.5, V^*, 1, 100\}$, $\text{catch} \in \{0, 10^{-300}, 10^{-12}, 1, 10^8\}$, `n_age` $\in \{1, 3\}$, and `n_part` $\in \{1, 3\}$, plus a 4-fleet simultaneous extreme event: all numeric values and AD Jacobians were finite (`0` `NaN`/`Inf`), and evaluating a tape built at $s = 2$ across the threshold at $s \in \{0, 10^{-300}, 10^{-24}, 10^{-9}, 0.5, 2\}$ matched fresh tapes built at each target point to `0.000e+00` (for positive `catch`; see N1 for `advector` `catch = 0`).
* **Attack 6 (Memory commit `50122a44` vs `eb7f06df`):** Compared `50122a44` against a worktree at `eb7f06df` across `opal_setup()` on `opakapaka`, `io_yft`, `opal_baseline`, `swordfish`, `albacore`, an all-solo-label configuration, and `.opal_setup_check_shares()` tables combining 6 simultaneous faults, solo labels, and `NA` labels in both forward and reversed row orders: `identical()` was `TRUE` in all 12 cases (issues, texts, classes, counts, order, and full `opal_setup()` outputs).
* **Attack 7 (First-review fixes B1, S1–S6, N1–N5, D3):** Confirmed all 13 items are addressed; verified S1 partial-walk `NA` initialization works on RTMB's tape; proved all 5 `.opal_once()` key namespaces (`"growth <g>"`, `"at age <v> <g> <gv>"`, `"curve <v> <g>"`, `"curve <lw>"`, `"curve <s>"`) are mutually disjoint because `version` is a unique row index of `inputs$versions` (so `length_weight` and selectivity versions are disjoint, 2-token keys cannot collide with 3-token keys, and space-delimited integer/`NA` tuples are injective). Only B1 had the `get_pla()` negative-SD edge case reported in S2.

---

## What Was Not Run

* **`Rmpfr` arbitrary-precision arithmetic:** `Rmpfr` is not in `renv.lock` or local package caches; threshold values and derivatives in Attack 1 were verified instead against cancellation-free IEEE-754 rearrangements (`log1p(1e-6 / V) - 1e-6` and `expm1(1e-6)`) and central finite differences.
* **Extended / simulation / full-package suites outside the requested filter:** `OPAL_EXTENDED_TESTS=true` (the 2 skipped tests in `test-engine-equality.R` and `test-opal-setup.R`), `OPAL_SELFTEST=true`, `R CMD check`, external `v0.2.1` reference library comparisons, and Linux/Valgrind memory profiling.

---

## System and R Version

* **OS:** Windows 11 x64 (`build 26100`), platform `x86_64-w64-mingw32/x64`
* **R:** `R version 4.6.2 (2026-10-29 ucrt)`
* **Key packages (`renv` lockfile library):** `RTMB 2.0`, `TMB 1.9.25`, `Matrix 1.7.6`, `testthat` (restored via `.github/scripts/setup-r-env.R`)
