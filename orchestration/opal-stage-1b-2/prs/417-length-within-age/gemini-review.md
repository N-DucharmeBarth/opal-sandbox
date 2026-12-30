# Code Review: `417-length-within-age` (`c71174c9...27a2ffba`)

Reviewed commit `27a2ffba` against base `c71174c9` with R 4.6.2 (`devtools::test(filter = "length-within-age|engine|spec-299|spec-300")`: 23,223 passed, 0 failed, 6 extended-only skipped).

---

## Blocking

### 1. [R/engine-curves.R:313-314](R/engine-curves.R#L313-L314) (and [dev/ENGINE-SPEC.md:590-592](dev/ENGINE-SPEC.md#L590-L592)) — Dividing `selected` by `mean_weight + 1e-30` cancels the on-grid share `colSums(growth$key)` and introduces a `1 / 1e-30` AD derivative singularity

- **Status:** Verified (R 4.6.2).
- **What happens & concrete failing inputs:**
  `get_pla()` ([R/selectivity.R:275](R/selectivity.R#L275)) divides each column $a$ by `col_sum + 1e-12`, so an age class with probability mass $P_a$ on the length grid has column sum $K_a = \sum_l \text{key}[l, a] = P_a / (P_a + 10^{-12}) \in [0, 1)$. Every other age curve (`selectivity[a]`, `"average"` selected weight, and `"selected"` with `"relationship"` or `"age"` alone) retains this factor $K_a$. When both `row$weight` ($W$) and `row$length_weight` ($w$) are present, `.opal_engine_selected_weight()` computes `selected * weight / (mean_weight + 1e-30)`:
  $$\text{sel\_w}[a] = \frac{K_a \, \overline{sw}_a \, W[a]}{K_a \, \bar{w}_a + 10^{-30}},$$
  which cancels $K_a$ whenever $K_a \bar{w}_a \gg 10^{-30}$ and gives $x / (x + 10^{-30})$ slope $10^{30}$ at $x = 0$. Two failures result:
  1. **AD gradient explosion up to `3.82e+24` below the length grid:** Take the test setup in [tests/testthat/test-engine-length-within-age.R:73-95](tests/testthat/test-engine-length-within-age.R#L73-L95) (`within_age_inputs` with `weight` at age `c(0.5, 1, 2, 3, 4, 5)` and bins below `length_1 + 10` dropped, so `length_1 = 20`, `lower[1] = 30`), free the growth parameters (`e$map <- list()`), and set `log_CV1 = log_CV2 = log(0.06)` ($z = 8.33$) or `log(0.05)` ($z = 10$). In double precision `1 - pnorm(z)` rounds to `0` (`sum(key[, 1]) == 0`, `sel_w[1] == 0`), **but** `RTMB::pnorm(z)` retains its analytical derivative `-dnorm(z) != 0`, which `1 / (0 + 1e-30)` multiplies by $10^{30}$:
     - `CV = 0.06` ($z = 8.33$): `o$gr(o$par)["log_L1"] = 3.821e+24` vs central finite difference `59.98`.
     - `CV = 0.05` ($z = 10.0$): `o$gr(o$par)["log_L1"] = 1.074e+18` vs central finite difference `83.13`.
     - `CV = 0.04` ($z = 12.5$): `o$gr(o$par)["log_L1"] = 8.269e+05` vs central finite difference `124.34`.
     - Across the 1-ULP `pnorm` boundary ($z = 8.29 \to 8.30$), `sel_w[1]` also jumps discontinuously from full `s[1] * W[1]` to `0`.
  2. **Phantom vulnerable biomass and broken flat-curve invariance above the length grid:** In `s58_case("both")` with `biology = list(list(L1 = 20, L2 = 150, k = 0.5, sd = 5, a = 2e-5, b = 3))`, `edges = c(0, 30, 60, 80, 100)` ($z = -10$ for age 3), flat selectivity `net = eye = c(1, 1, 1, 1)`, `initial_f = NULL`, and `catch = 500` in weight: `pnorm(-10) = 7.62e-24` does not underflow, so `sum(key[, 3]) = 7.62e-12` and `sel = c(1, 1, 7.62e-12)`. Under `"average"`, `sel_w = c(0.9, 3.5, 5.33e-11)` and index `V = 370`; under `"selected"`, $K_3$ cancels, giving `sel_w = c(0.9, 3.5, 7)` and **`V = 1070`** (breaking R58's flat-curve equality). Removing `catch = 500` reports `catch = 500` taken (`cap = 1`, `penalty = 0`) while only removing `sum(catch_at_age[[1]] * W) = 172.9` weight units of fish from `N` (`327.1` weight units of catch vanish without removing fish).
- **Suggested fix:** Multiply by the on-grid share `share = colSums(growth$key)` (scaling $w[l]$ by $W[a]$ over the conditional on-grid mean weight `mean_weight / share`), together with the unit-scaled guard from Finding 2:
  ```r
  share <- .opal_engine_at_age(growth$key, rep(1, nrow(growth$key)))
  mean_weight <- .opal_engine_mean_at_age(version, of_length, row, growth, once)
  share * selected * weight / (mean_weight + 1e-30 * mean(of_length))
  ```
  Because $\frac{d}{dx}\!\left(\frac{x^2}{x + c}\right) = 1 - \frac{c^2}{(x + c)^2} \in [0, 1)$ for all $x \ge 0, c > 0$, both the value and AD gradient go smoothly to `0` at $K_a = 0$ (verified: `gr["log_L1"] = 83.13041` vs `fd = 83.13041` at `CV = 0.05`, `59.47` vs `59.98` at `CV = 0.06`, and `V = 370`, `catch = 369.7435` under both `"selected"` and `"average"` on the flat curve). Update R58 in [dev/ENGINE-SPEC.md:591](dev/ENGINE-SPEC.md#L591) accordingly, and multiply `by_hand` by `colSums(key)` in [tests/testthat/test-engine-length-within-age.R:61](tests/testthat/test-engine-length-within-age.R#L61) and [tests/testthat/test-engine-length-within-age.R:146-147](tests/testthat/test-engine-length-within-age.R#L146-L147) (where `1 / (1 + 1e-12)` otherwise differs by `1e-12 > 1e-14`).

---

## Should-fix

### 2. [R/engine-curves.R:314](R/engine-curves.R#L314) — Unscaled `1e-30` added to `mean_weight` makes `selected_weight` depend on `mass_units` (`kg` vs `t`)

- **Status:** Verified (R 4.6.2).
- **Concrete failing input & what happens:**
  `mean_weight` is in `mass_units`, whereas `1e-30` is dimensionless. In `s58_case("both")` with `biology = list(list(L1 = 20, L2 = 168, k = 0.5, sd = 5, a = 2e-5, b = 3))`, `edges = c(0, 30, 60, 80, 100)` ($z = -13.6$), `at_length = c(0.2, 0.5, 0.8, 1)`, `weight_at_age = c(0.9, 3.5, 7)`, and `catch = 100` in kilograms vs the identical physical model in tonnes (`a = 2e-8`, `weight_at_age = c(0.9, 3.5, 7) * 1e-3`, `catch = 0.1`), `sel_w[3]` in kg-equivalents drops $34\times$ from `6.768 kg` to `0.199 kg` (`1000 * 1.985e-4 t`) and the harvest rate `u` triples from `0.1015` to `0.3046`. (The same difference arises between `mass_units = "kg", count_units = "1000s"` and `mass_units = "t", count_units = "n"`, where model biomass is in tonnes for both.)
- **Suggested fix:** Scale the guard by `mean(of_length)`: `mean_weight + 1e-30 * mean(of_length)` (verified in R 4.6.2: `sel_w[3]` in kg and `1000 * sel_w[3]` in tonnes both equal `1.168125e-29`).

### 3. [tests/testthat/test-engine-length-within-age.R:73-96](tests/testthat/test-engine-length-within-age.R#L73-L96) — Off-grid test passes despite Finding 1 because growth is fixed in `e$map`, `CV = 0.01` underflows `dnorm(50)` to `0`, and `o$gr()` is not compared with finite differences

- **Status:** Verified (R 4.6.2).
- **Concrete failing input & what happens:**
  In `test_that("an age class without fish on the length bins stays at 0 with a weight at age")`, `within_age_inputs()` keeps the default `e$map`, which holds `log_L1`, `log_L2`, `log_k`, `log_CV1`, and `log_CV2` fixed (`NA`). Thus `growth$key` and `mean_weight` are plain R constants (never taped) in `o <- .opal_engine_object(e, ...)`. Even with `e$map <- list()`, `CV = 0.01` puts the first bin edge at $z = +50$ SDs where `dnorm(50) == 0` in IEEE double precision, and `expect_true(all(is.finite(o$gr(o$par))))` still passes when `gr` is `3.82e+24`.
- **Suggested fix:** Set `e$map <- list()`, test `CV = 0.05`–`0.06` ($z \in [8.3, 10]$, where `1 - pnorm(z) == 0` in the forward pass while `dnorm(z) > 0` on the tape) as well as an age class above the upper bin edge ($z = -10$, where `0 < sum(key[, a]) < 1`), check flat-curve equality there, and compare `o$gr(o$par)` against central finite differences.

### 4. [dev/ENGINE-SPEC.md:598-600](dev/ENGINE-SPEC.md#L598-L600) — Rule R58 states without preset qualification that accumulators of fleets with selectivity at length hold numbers before selectivity

- **Status:** Verified (spec vs code and tests).
- **Concrete failing input & what happens:**
  Surrounding bullets in R58 explicitly state `under both` / `under both values`, while lines 598–600 say: *"An accumulator of a fleet with selectivity at length holds numbers at age before selectivity (times the harvest rate, when catch-weighted), and its curve multiplies the product with the key, before rebinning. One of any other fleet holds selected numbers."* On `s58_model(s58_hand(), "average")`, fleet `net` selects at length, yet `selectivity_at_length[[s]]` is `NULL` ([R/engine-curves.R:358-360](R/engine-curves.R#L358-L360)) and `.opal_walk()` stores **selected** numbers (`N * sel` and `u * sel * N`), matching section 4.2 ([dev/ENGINE-SPEC.md:730](dev/ENGINE-SPEC.md#L730)) and [tests/testthat/test-spec-length-within-age.R:153-157](tests/testthat/test-spec-length-within-age.R#L153-L157).
- **Suggested fix:** Qualify [dev/ENGINE-SPEC.md:598](dev/ENGINE-SPEC.md#L598) with *"Under `"selected"`, an accumulator of a fleet with selectivity at length holds numbers at age before selectivity..."*.

---

## Nit

### 5. [dev/ENGINE-SPEC.md:994-996](dev/ENGINE-SPEC.md#L994-L996) — Removal check prose omits `available`

- **Status:** Verified (spec vs code).
- **Concrete failing input & what happens:**
  The table at [dev/ENGINE-SPEC.md:986-987](dev/ENGINE-SPEC.md#L986-L987) adds `available` and `catch`, and `.opal_check_removal()` ([R/engine-removal.R:61-72](R/engine-removal.R#L61-L72)) rejects `available[[2]] <- c(1, 1, 1)` when `dim(N)` is `c(3L, 1L)`, but line 995 still reads *"that `numbers` and each `catch_at_age` have the dimensions of `N`"*.
- **Suggested fix:** Change line 995 to *"that `numbers` and each `catch_at_age` and `available` have the dimensions of `N`"*.

### 6. [dev/ENGINE-SPEC.md:625](dev/ENGINE-SPEC.md#L625) vs [R/engine-likelihood.R:325-335](R/engine-likelihood.R#L325-L335) — Internal error for mixed selectivity versions on one accumulator is bypassed when `walk$selectivity_at_length` is all `NULL`

- **Status:** Verified (code inspection).
- **Concrete failing input & what happens:**
  With `walk <- list(selectivity_at_length = list(NULL, NULL, NULL))`, `accumulators = data.frame(accumulator = 3L, selectivity = NA_integer_)`, and `removals = data.frame(selectivity = c(3L, 1L), accumulator = c(3L, 3L))`, `.opal_accumulator_curves()` returns `list()` on line 326 without raising the internal error promised unconditionally in [dev/ENGINE-SPEC.md:625](dev/ENGINE-SPEC.md#L625).
- **Suggested fix:** Either qualify [dev/ENGINE-SPEC.md:625](dev/ENGINE-SPEC.md#L625) (*"when a curve at length is kept"*) or run the `length(s) > 1L` check before the early return.

### 7. [R/engine-curves.R:234-240](R/engine-curves.R#L234-L240) — `length_weight` cached per `(version, row$growth)` instead of once per `version` (R15)

- **Status:** Verified (code inspection).
- **Concrete failing input & what happens:**
  When `inputs$biology` has two growth versions (`growth = 1L, 2L`) sharing one `length_weight` version (`length_weight = 1L`), `.opal_engine_quantity_curve()` keys `once()` by `paste("curve", version, row$growth)` and evaluates `.opal_length_weight()` twice, although `length_weight` only reads `inputs$length_bins$mid` ([R/opal-forms.R:65](R/opal-forms.R#L65)) and was previously cached under `paste("curve", row$length_weight)`.
- **Suggested fix:** Omit `row$growth` from the cache key when `v$quantity == "length_weight"`.

### 8. [tests/testthat/test-engine-length-within-age.R:169-183](tests/testthat/test-engine-length-within-age.R#L169-L183) — Conditional `if (any(start))` guard around the only `w$vulnerable` check, plus misplaced mid-year comment

- **Status:** Verified (R 4.6.2).
- **Concrete failing input & what happens:**
  Line 169 comments `# The mid-year index sees what is left at half of the step` above harvest-rate checks where all 5 index events are actually at `fraction = 0` (`all(start)` is `TRUE`), while lines 179–183 guard the `w$vulnerable` assertion behind `if (any(start))`. If `engine_config()`'s index fraction changed to mid-year, `any(start)` would become `FALSE` and the test would silently skip checking `w$vulnerable`.
- **Suggested fix:** Assert `expect_true(all(start))` (or test `w$vulnerable` at the index's actual event fraction) without `if (any(start))`, and remove or move the stale comment on line 169.

---

## Design Questions (Non-blocking)

1. **Catch-weighted accumulators when biology varies within a step (stage 5/6; [dev/DESIGN.md:382-386](dev/DESIGN.md#L382-L386), [dev/ENGINE-SPEC.md:622-627](dev/ENGINE-SPEC.md#L622-L627)):**
   In stage 1b every event of a step uses start-of-step biology, so summing `available = u * N` across pulses in one `[age, partition]` accumulator and multiplying afterward by `(key %*% sum_p u_p N_p) * s` is exact (including when weight-at-age or the cap differs by pulse). Once stage 5/6 allows within-step growth (`biology_timing = "exact"` or `"interpolated"`, keys $K_1 \neq K_2$ across pulses), accumulating $u_1 N_1 + u_2 N_2$ before selectivity and applying $K_{\text{obs}}$ afterward weights pulse $p$ by $u_p \text{sel}_{b_{\text{obs}}}$ rather than its actual catch in numbers $u_p \text{sel}_{b_p}$ (e.g., an age class with $\text{sel}_{b_1}[a] = 0$ in pulse 1 contributes positive pulse-1 fish if it grows into $\text{sel}_{b_{\text{obs}}}[a] > 0$ by observation time), and cannot represent `length_time = "pulse"` ($\sum_p s \cdot (K_p \, u_p N_p)$). Stage 5/6 will need either one accumulator per `(fleet, step, biology)` or accumulation at length.
2. **Harvest cap at age vs share removed of a length bin (intended item 2; [dev/ENGINE-SPEC.md:603-605](dev/ENGINE-SPEC.md#L603-L605), [dev/ENGINE-SPEC.md:1827](dev/ENGINE-SPEC.md#L1827)):**
   Agree with intended items 2 and 3: because the state is `N[age, partition]` without growth morphs, capping `max(H)` at age guarantees `N > 0` and finite likelihoods/gradients without letting high selectivity in a nearly empty tail bin cut feasible catch. One downstream consequence to note for `#311` (`get_*()` / plots): when `u * max(s) > 1` while `u * max(sel) < 0.96` (as in [tests/testthat/test-spec-length-within-age.R:167](tests/testthat/test-spec-length-within-age.R#L167)), predicted catch-at-length in the peak bin exceeds pre-pulse `key %*% N` in that bin.
3. **Continuous F (`"continuous"`, stage 10) and combined age-and-length selectivity (stage 5) in `.opal_removal_method()` ([dev/ENGINE-SPEC.md:972-992](dev/ENGINE-SPEC.md#L972-L992)):**
   Defining `available` by `catch_at_age = available * selectivity` works cleanly for instantaneous pulses (`u * N`) and for `s299_baranov` under age-level total mortality $Z_a = M_a + F \, \text{sel}[a]$. When stage 5 introduces multiplicative `sel_age[a] * s_len[l]` ([dev/DESIGN.md:332-335](dev/DESIGN.md#L332-L335)), compositions will need `available` multiplied by `sel_age[a]` (before `key`), with only `s_len[l]` applied after `key`.

---

## Checked and Found Clean

- **Intended behavior (items 1–5):**
  1. `options$length_within_age` (`"selected"` by default, `"average"` under `preset = "legacy"`, [R/engine-inputs.R:121-122](R/engine-inputs.R#L121-L122)) has no user setting; `R4` is respected (no preset checks in engine code); `selectivity_age` leaves `selectivity_at_length[[s]]` `NULL` and is identical under both presets.
  2. `.opal_harvest_cap()`, `.opal_whole_catch_rate()`, and `.opal_lost_catch_penalty()` read `H` at age and `V` (with `selected_weight` in `V`), matching R26–R29 and R53; `taken$catch` reports `u * cap * V` so `catch_not_taken` uses selected weight rather than mean age weight.
  3. Survivors `N * (1 - H * cap)` and `.opal_initial_state()` retain the age's length distribution `key[, a]`.
  4. Weight at length (`basis == "length"`) is used unscaled even beside a `length_weight` relationship; `W` alone falls back to `selectivity * weight` while lengths still follow `s[l]`.
  5. `.opal_composition_binned()` multiplies `curves[[accumulator[j]]]` once after summing `key %*% numbers` across partitions, disables the `rebin %*% K` constant-key shortcut when `curved` is `TRUE`, and batches curved and uncurved accumulators separately.
- **Hand-worked formulas & multi-pulse / cap / zero-catch / rebinning / likelihood cases (verified in R 4.6.2):**
  - Verified two-pulse catch-weighted compositions where pulse 1 is uncapped (`cap = 1`) and pulse 2 is capped (`cap = 0.7848`): engine proportions match hand-computed `s * (key %*% (u_1 N_1 + u_2 * cap_2 * N_2))` to `1.8e-15`.
  - Verified steps without catch (`snapshot` under default preset, all-zero accumulator -> uniform guard under legacy), weight compositions via `rebin`, `tails = "accumulate"` and `"truncate"`, and multinomial, Dirichlet, and unrounded Dirichlet-multinomial likelihoods.
- **Residuals, simulation, and Laplace random effects (verified in R 4.6.2):**
  - Verified `simulate()` and `.opal_engine_composition_residuals()` (including with `random = "rdev_y"`, `dirichlet_multinomial`, `tails = "truncate"`, and year/fleet subsetting): `.opal_composition_expected()` indexes `walk$compositions` and `.opal_accumulator_curves()` by accumulator ID so subsetted residual records align cleanly.
- **AD safety and gradients (verified in R 4.6.2):**
  - No branches on `advector` values; all `N * ...` products keep `N` on the left so `[age, partition]` dimensions are preserved on the tape; `ADoverload("[<-")` and `ADoverload("c")` are present in every modified function that assigns or concatenates taped values.
  - Verified AD gradients against central finite differences when only survey `par_sel` is taped (with `N` and `key` plain numeric matrices, max diff `3.8e-8`), and when `log_L1`, `log_L2`, `log_k`, `log_SD1`, `log_SD2`, `lw_a`, `lw_b`, `weight`, `par_sel`, `log_B0`, and `rdev_y` are all simultaneously on the tape (max relative error `1.1e-6`).
- **Legacy preset exactness against base `c71174c9` and 0.2.0 (R50, verified in R 4.6.2):**
  - Evaluated `opakapaka`, `io_yft`, `opal_baseline`, and `wcpo_bet` at both starting and perturbed parameter vectors on `27a2ffba` vs `c71174c9`: relative objective difference is `0` on all 8 evaluations, term differences `<= 3.9e-15`, and max relative gradient difference `<= 2.0e-12` (from `(N * sel) * w` vs `N * (sel * w)` associativity).
- **Readability (R51) & repository state:**
  - The factorisation into `.opal_engine_selectivity_curve()`, `.opal_engine_selected_weight()`, `.opal_accumulator_curves()`, and `taken$available` / `taken$catch` is concise and readable. `opal-review-length` remains clean at detached `27a2ffba`.
