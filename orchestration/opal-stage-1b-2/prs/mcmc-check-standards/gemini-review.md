# Code Review: `tmp-mcmc-check-standards` (`0d78cec3..a9cd67b6`)

Reviewed against R 4.6.2 (`devtools::test(filter = "mcmc|opal-object|biological-validation")` ran: 1,077 passed, 5 skipped, 2 warnings from `posterior` ESS capping at `test-mcmc-draws-v7.R:251`, and 1 expected local-dev failure at `test-mcmc-processes-v7.R:77` because `pkgload::load_all()` is not `.libPaths()`). Working tree left clean at `a9cd67b6`.

---

## Findings

### Blocking

#### B1. `NA` in `ess_tail` (or `ess_bulk`) with finite `rhat` fails `opal_check(scope = "mcmc")` without naming a reason — and suppresses reporting of finite ESS failures on other series
- **Location:** `opal-mcmc-check.R:81-91`, `opal-mcmc-check.R:155-182`
- **Reproduction:** **Verified** (R 4.6.2).
- **Failing input & what happens:**
  When $\ge 95\%$ of draws of a parameter or derived quantity equal its extreme (so the 5% or 95% quantile indicator `I(x <= q)` is constant across all draws, e.g. a lightly fished step's depletion near 1, a capped quantity, or a parameter moving in only a few percent of draws), `posterior::summarise_draws()` returns a **finite** `rhat` (e.g. `0.999 <= 1.01`) and **finite** `ess_bulk` (e.g. `1873 >= 400`), while `ess_tail` is `NA`:
  ```r
  x <- s301_object(mcmc_config())
  m <- mock_opal_sampler(s301_quiet(opal_rtmb(x)), chains = 4L, num_samples = 500L)
  set.seed(42)
  vals <- matrix(0, 510, 4)
  for (ch in 1:4) vals[sample(11:510, 10), ch] <- rnorm(10, -0.01, 0.001)
  m$samples[, , "log_cpue_q"] <- vals
  y <- opal_attach_mcmc(x, m)
  ```
  1. `.opal_chains_within()` rightly returns `FALSE` (`all(is.finite(numbers))` is `FALSE`).
  2. In `.opal_mcmc_failed_text()`, `is.na(m$parameters$rhat)` and `is.na(m$quantities$rhat)` are all `FALSE`, so `.opal_no_rhat_text()` returns `NULL` and `broken` is empty. `.opal_chains_worst()` computes `ess <- pmin(ess_bulk, ess_tail)` (which has `NA` for `log_cpue_q`) and selects `low <- order(ess, na.last = FALSE)[1L]`, so `worst$min_ess` is `NA_real_`. Line 175 then evaluates `isTRUE(worst$min_ess < limits$min_ess)` = `isTRUE(NA < 400)` = `FALSE`.
  3. **Outcome 1 (silent reason):** `opal_check()` warns only `"The mcmc check failed; results are retained."` with no explanation, while `print(y)` shows `Smallest effective sample size: not known ('cpue:catchability'), limit 400`.
  4. **Outcome 2 (masks finite ESS failures):** Repeating the same with `chains = 2L, num_samples = 120L` (where every other parameter has finite ESS ~`197`–`271 < 400` and `log_cpue_q` has `ess_bulk = 74, ess_tail = NA`), `order(ess, na.last = FALSE)[1L]` still puts `NA` first (`worst$min_ess = NA`), completely omitting `"effective sample size down to ..."` from the failure message.
- **Suggested fix:**
  In `.opal_mcmc_failed_text()`, explicitly report any parameter or finite quantity whose `ess_bulk` or `ess_tail` is `NA` despite finite `rhat` (e.g. `effective sample size is not known ('%s')`), and exclude `NA`-ESS rows when computing `worst$min_ess` for the numeric `< limits$min_ess` clause so finite low-ESS series are still reported.

---

#### B2. Chains stuck at different values (2 chains, or 4 chains split 2-and-2) and short runs get `rhat = NA` from `posterior::rhat()`, producing false failure messages (`"too few iterations"` on 500-iteration runs; `"is not finite in every draw"` on finite quantities) and dropping stuck quantities from `summary()`
- **Location:** `opal-mcmc-check.R:59-91`, `opal-mcmc-check.R:140-182`
- **Reproduction:** **Verified** (R 4.6.2).
- **Failing input & what happens:**
  `posterior::rhat(x)` returns `max(rhat_unfolded, rhat_folded)` with `na.rm = FALSE`. When 2 chains are stuck at $a \ne b$, or 4 chains are stuck 2-and-2 at `c(a, a, b, b)`, `rhat_unfolded` is `Inf`, whereas the folded draws $|x - \text{median}(x)|$ equal $|a - b|/2$ everywhere (unless `(a + b) / 2` happens to differ by 1 ULP from one side, as with `0.1` and `0.2`), making `rhat_folded = NA` and therefore **`posterior::rhat() = NA`** (while `ess_bulk` and `ess_tail` are `~2.17` or `~4.35`). Likewise, when `m$iter < 4` (e.g. `iter = 2`), `rhat` is `NA` on every finite parameter and quantity.
  ```r
  x <- s301_object(mcmc_config())
  m <- mock_opal_sampler(s301_quiet(opal_rtmb(x)), chains = 2L, num_samples = 500L)
  m$samples[, 1, "log_B0"] <- log(650)
  m$samples[, 2, "log_B0"] <- log(670)
  for (nm in grep("^rdev", dimnames(m$samples)[[3]], value = TRUE)) m$samples[, , nm] <- 0
  y <- opal_attach_mcmc(x, m)
  ```
  Because the code assumes `is.na(p$rhat)` with `diff(range) > 0` means too few iterations and `is.na(q$rhat)` means non-finite draws:
  1. **False parameter reason:** `.opal_no_rhat_text()` warns **`'B0' has too few iterations for an R-hat`** on a **500-iteration** run whose chains are stuck at `650` and `670`. (Same for 4 chains stuck at `c(1, 1, 2, 2)`.)
  2. **False quantity reason (`"not finite"`):** Every draw of `spawning_biomass[2002]` is finite (~`571` and ~`591`), yet `is.na(m$quantities$rhat)` is `TRUE`, so `.opal_mcmc_failed_text()` warns **`'spawning_biomass[2002]' is not finite in every draw`**. The same false clause (`'spawning_biomass[2001]' is not finite in every draw`) is already emitted on `few` (`iter = 2`) at `test-mcmc-draws-chosen.R:79-80`, where `expect_match(..., "the same in every draw|too few")` only matched the prefix.
  3. **Stuck quantities omitted from `summary()`:** `.opal_chains_worst()` filters `q <- q[!is.na(q$rhat), ]` (line 84), hiding any finite quantity whose `rhat` is `NA` even when its `ess_bulk` is `2`.
- **Suggested fix:**
  - Record finiteness explicitly in `.opal_quantity_diagnostics()`, e.g. `finite <- apply(is.finite(draws), 3L, all)` (stored as a logical column `finite` or kept distinct from `is.na(rhat)`): only report `"'%s' is not finite in every draw"` and drop from `.opal_chains_worst()` when `!finite`.
  - When `draws` has `iter >= 4` and `chains >= 2`, if `is.na(rhat)` for a finite non-constant series whose unfolded rank R-hat is `Inf` (zero within-split-chain variance, positive between-chain variance), set `rhat <- Inf` in `.opal_draw_diagnostics()` (matching `rep(1:4, each = 100)`), or check `m$iter < 4L` explicitly in `.opal_no_rhat_text()` before claiming `"too few iterations"` and report stuck chains otherwise.

---

### Should-Fix

#### S1. `.opal_warn_draws_chosen()` prints a self-contradictory message when earlier draws fail the new check for a reason other than `min_ess` / `max_rhat`
- **Location:** `opal-mcmc-check.R:125-136`
- **Reproduction:** **Verified** (R 4.6.2).
- **Failing input & what happens:**
  Suppose `old` passed an earlier-version check (`m$quantities` is `NULL`) with `min_ess = 565, max_rhat = 1.01` where `min(parameters ESS) = 640` and `min(quantities ESS) = 490`, and the user runs a new `opal_mcmc()` with the **identical** `min_ess = 565, max_rhat = 1.01` that also fails:
  ```r
  x0 <- s301_object(mcmc_config(), engine = "0.2.0")
  old <- mcmc_quiet(x0, sampler = mock_opal_sampler, seed = 12, num_samples = 200L)
  rec <- old$validation$mcmc
  rec$metrics$quantities <- NULL
  rec$settings$min_ess <- 565
  rec$payload_id <- opal:::.opal_obj_hash(rec[setdiff(names(rec), "payload_id")])
  old$validation$mcmc <- rec
  old <- opal:::.opal_obj_seal(old)
  opal_mcmc(old, sampler = mock_opal_sampler, seed = 5, chains = 2,
            num_samples = 20L, check_args = list(min_ess = 565, max_rhat = 1.01))
  ```
  `.opal_warn_draws_chosen()` warns:
  > `The object has the new draws now. The earlier ones passed their check with min_ess = 565 and max_rhat = 1.01, but not with the limits of this one, and are in \`mcmc_history\`, as its last element.`

  The same contradiction occurs on a current-version object when `old` passed with looser `penalty_tolerance` or `catch_tolerance` and the new run uses identical `min_ess` and `max_rhat` with stricter biological tolerances.
- **Suggested fix:**
  Pass `x$validation$mcmc$settings` into `.opal_warn_draws_chosen()`: when `is.null(old$validation$mcmc$metrics$quantities)` and `min_ess`/`max_rhat` were already met by `old$validation$mcmc$metrics$parameters`, say that the earlier check was of the parameters only (not spawning biomass and depletion); when `penalty_tolerance` or `catch_tolerance` tightened while `min_ess`/`max_rhat` did not, say `"the tolerances of this one"` (or name the changed tolerance).

---

#### S2. `.opal_rhat_text()` subtracts `1e-6` before `ceiling()`, printing `"R-hat up to 1.010 ('...'), above 1.01"` for `1.01 < rhat <= 1.01 + 1e-9`
- **Location:** `opal-mcmc-check.R:97-99`
- **Reproduction:** **Verified** (R 4.6.2).
- **Failing input & what happens:**
  For `rhat <- 1.01 + 5e-10`, `.opal_chains_within()` returns `FALSE` (`rhat <= 1.01` is `FALSE`) and `.opal_mcmc_failed_text()` enters `worst$max_rhat > limits$max_rhat`, but `.opal_rhat_text(1.01 + 5e-10)` computes `ceiling((1.01 + 5e-10) * 1e3 - 1e-6) / 1e3 = ceiling(1009.9999995) / 1e3 = 1.010`, producing:
  ```
  The chains: R-hat up to 1.010 ('B0'), above 1.01.
  ```
  — the exact contradiction the comment on line 93 (`so that 399.6 is not "400, below 400"`) intended to avoid. (Similarly, if a user sets `max_rhat = 1.0055` with >3 decimals and `rhat = 1.0056`, 3-decimal formatting cannot separate them unless precision adapts to `limits$max_rhat`.)
- **Suggested fix:**
  Floating-point representation error in `rhat * 1e3` near `1` is at most $\sim 10^{-12}$ (`1.01 * 1e3 == 1010` is exact in IEEE-754). Replace `- 1e-6` with `- 1e-12` (or `signif(rhat * 1e3, 15)`), or use `max(3L, ...)` decimals when `limits$max_rhat` has finer precision.

---

#### S3. `.opal_draws_pass()` re-evaluates every draw via `opal_check()` (~23 minutes on `opal_baseline` on `0.2.0`) before checking whether stored `m$parameters` already fail the new `max_rhat` / `min_ess`
- **Location:** `opal-mcmc-check.R:107-118`
- **Reproduction:** **Verified** (R 4.6.2).
- **Failing input & what happens:**
  On `opal_baseline` (`0.2.0` engine, 280 quarterly steps, 4 chains $\times$ 500 draws = 2,000 draws), `opal_check(x, "mcmc")` takes **1,403.85 s (23.4 min)** (and **453.4 s** on `event_walk` when draws fall back to the numeric pass). If `old` has a pre-branch check (`is.null(m$quantities)` is `TRUE`, e.g. `min_ess = 100`, parameter ESS = `180`) or different `penalty_tolerance` / `catch_tolerance`, and a new run with default `min_ess = 400` fails, line 112 triggers `do.call(opal_check, ...)` **before** line 116 checks `.opal_chains_within(m$parameters, settings$max_rhat, settings$min_ess)` — spending 23 minutes re-running all 2,000 draws when `m$parameters` already rules `old` out in `< 1 ms`.
  Also, if `.opal_draws_pass(x, settings)` is ever called with `settings$stop_on_failure = TRUE`, `do.call(opal_check, ...)` throws an error instead of returning `FALSE`.
- **Suggested fix:**
  Move `.opal_chains_within(m$parameters, settings$max_rhat, settings$min_ess)` (and, when `!is.null(m$quantities)`, `.opal_chains_within(m$quantities, settings$max_rhat, settings$min_ess)`) **above** the `do.call(opal_check, ...)` branch so failing stored diagnostics short-circuit immediately, and pass `stop_on_failure = FALSE` when calling `opal_check()`.

---

#### S4. Biology-tolerance test for `.opal_draws_pass()` passes even if tolerance re-checking is deleted
- **Location:** `test-mcmc-draws-chosen.R:40-44`
- **Reproduction:** **Verified** (R 4.6.2).
- **Failing input & what happens:**
  ```r
  # With other tolerances of biology the earlier draws are judged again.
  strict <- utils::modifyList(first$validation$mcmc$settings, list(catch_tolerance = 1e-5))
  expect_true(.opal_draws_pass(first, strict))
  expect_false(.opal_draws_pass(first, utils::modifyList(strict, list(min_ess = 400))))
  ```
  `first` was checked at `catch_tolerance = 1e-6` (`1e-5` is looser, and `first`'s catch error is `~0`), while line 43 fails because `min_ess = 400` exceeds `first`'s 240 total draws — **not** because of `catch_tolerance`. Deleting `|| !identical(record$settings[tolerances], settings[tolerances])` from `opal-mcmc-check.R:112` leaves both assertions (and the entire test suite) green.
- **Suggested fix:**
  Construct an object with a small positive harvest penalty or relative catch error (e.g. `~1e-7`) that passes `opal_check(..., penalty_tolerance = 1e-4)` and assert `expect_false(.opal_draws_pass(x, modifyList(x$validation$mcmc$settings, list(penalty_tolerance = 1e-10))))` with `min_ess` and `max_rhat` unchanged.

---

### Nit

#### N1. Second `.opal_draw_diagnostics()` call doubles unmuffled `posterior` `"The ESS has been capped to avoid unstable estimates."` warnings on small/1-chain draw sets
- **Location:** `opal-mcmc-check.R:7-10`, `test-mcmc-draws-v7.R:251`
- **Reproduction:** **Verified** (R 4.6.2; accounts for both `WARN`s in the test run).
- **Failing input & what happens:**
  On short or single-chain imported matrices (e.g. `y <- mcmc_attach(x, mcmc_draws(x, n = 40L)); opal_check(y, "mcmc")`), `posterior` emits `"The ESS has been capped to avoid unstable estimates."` once for `parameters` and a second time for `quantities`. Since `opal_check()` already diagnoses and warns on low ESS and single-chain imports, these raw `posterior` warnings add noise.
- **Suggested fix:**
  Muffle `"The ESS has been capped to avoid unstable estimates"` via `withCallingHandlers()` inside `.opal_draw_diagnostics()`.

---

#### N2. `.opal_quantity_reader()` on `event_walk` builds the full 14-column output table and recomputes `step_in_year` unnecessarily
- **Location:** `opal-mcmc-check.R:45-52`
- **Reproduction:** **Verified** (equivalent output).
- **Failing input & what happens:**
  `keys(pass)` is only called once per check so there is no performance issue, but it ignores `pass` except to run `.opal_output_table(cfg, inputs, pass)` (computing values, partition columns, and units only to keep `c("quantity", "year", "step", "t")`), and `in_year[out$step - steps$step[1L] + 1L]` simplifies to `(out$step - 1L) %% per_year + 1L` (matching `.opal_calendar()` in `opal-calendar.R:70`).
- **Suggested fix:**
  Optional: build `keys` directly from `.opal_output_times(inputs$outputs[[1L]], inputs)` repeated across `.opal_checked_quantities` (no `pass` argument needed), or keep `.opal_output_table()` as-is for guaranteed column parity with `opal_posterior()`.

---

## Design Questions (Non-Blocking)

1. **Pre-branch `opal_validation_v3` records in `opal_grid_draws()` and after `.opal_draws_pass()`:**
   Keeping `.opal_validation_version` at `"opal_validation_v3"` (`opal-validation.R:2`) lets stored objects like `assessment_example.rds` keep `summary(old)$checks$mcmc == "passed"` while `print(old)` notes `limit 100` and `"These are of the parameters only, not of spawning biomass and depletion."` Two knock-on effects worth confirming:
   - `opal_grid_draws()` (`opal-sensitivity.R:708`) gates on `identical(summary(x)$checks$mcmc, "passed")`, so a saved grid checked before this branch (`min_ess = 100`, parameters only) will still be accepted for ensemble draws without re-checking quantities or `min_ess = 400` (contrast `assessment-tools.qmd:150-151`: *"Old validation records become stale when the validation contract changes"*).
   - When `.opal_draws_pass(old, settings)` re-runs `opal_check()` on a pre-branch `old` and `old` **passes** the new limits, `again$validation$mcmc` is discarded (`opal-mcmc-check.R:113-114`), so `selected` keeps the old parameter-only record (and re-runs `opal_check()` from scratch if another subsequent run fails).
2. **Legacy `0.2.0` objects with `data$n_season > 1` (built without `opal_setup()`):**
   Seasonal models built via `opal_setup(cfg, engine = "0.2.0")` map each step to a `0.2.0` `"year"`, so `spawning_biomass_y` and both depletions are checked at every seasonal step. Raw `0.2.0` data lists with `n_season > 1` only compute `spawning_biomass_y` at `s = 1` of each year (`dynamics.R:251-325`). If raw `n_season > 1` lists remain supported on `0.2.0`, the `"at every time step"` wording in `opal-lifecycle.R:1006-1007` strictly applies to `event_walk` and `opal_setup()` models.

---

## Checked and Found Clean

- **Default & custom `min_ess` (Decision 1):** `formals(opal_check)$min_ess` is `400`, propagated cleanly through `opal_mcmc()`, `opal_attach_mcmc()`, `opal_bias_adjust()` (`bias-adjustment.R:385`), and `summary()$mcmc$diagnostics$limits`.
- **Series alignment, draw order, warmup, thinning, and 1-chain imports (Decision 2):**
  - `.opal_posterior_context()` (`iteration` fastest, then `chain`) matches `array(values[, sampled], c(nrow(values) / chains, chains, nrow(keys)))` in `.opal_quantity_diagnostics()` and `posterior::summarise_draws()` on both `"0.2.0"` and `"event_walk"`, independent of `x$config$outputs$adreport`.
  - Constant series (e.g. unfished `static_depletion` at $t_1$ differing by $\sim 10^{-16}$ between taped and plain passes, or models where only `catchability` is estimated so **0** quantities vary) leave out constant series cleanly without dimension-drop errors (`apply(array(..., c(iter, chains, 0)), 3L, all)` returns `logical(0)` on R 4.6.2).
  - Warmup slicing (`seq.int(m$warmup + 1L, dim(m$samples)[1L])`), `SparseNUTS` `thin > 1` (`warmup + iter == dim(samples)[1L] == nrow(sampler_params[[c]])`), 1-chain runs (`"only one chain"`), parameter-only matrix imports (`sampler_diagnostics_known = FALSE`), random effects (joint vs `laplace = TRUE`, where `metrics$quantities` is `NULL` and `parameters_only = TRUE`), and profile-pinned points all work as intended.
  - Parameter and seasonal quantity labels (`B0`, `cpue:catchability`, `spawning_biomass[2001, step 2]`, plus terminal step wrap-around to `[last_year + 1, step 1]`) match `opal_estimates()` and `opal_posterior()`.
- **`summary()` and `print()` output (Decision 3):** Both passing and failing current checks expose `min_ess`, `min_ess_of`, `max_rhat`, `max_rhat_of`, `divergences`, `treedepth_hits`, `limits`, and `parameters_only`, while unchecked or stale records return `diagnostics = NULL` and pre-branch `summary.opal_obj` objects without `diagnostics` still print cleanly.
- **No management quantities leaked (Decision 4):** Checked `x$validation$mcmc$metrics$parameters`, `metrics$quantities`, `summary(x)`, `print(x)`, and all MCMC check warnings/errors: no values of spawning biomass, `B0`, or depletion are stored in the MCMC check metrics or shown in messages/prints (only parameter bound values in `.opal_at_bounds_warning()`, as permitted).
- **Draw retention & `mcmc_history` integrity (Decision 5):** Verified across passing, failing, unchecked (`check = FALSE`), and sampler-error runs that no draws are lost, `status` (`"not_selected"`, `"previous"`, `"error"`), `derived` scoping (`scope == "fit"` preserved; stale posterior analyses cleared when draws change and kept when rejected), `opal_save()` / `opal_read()` checksums, and legacy `opal_from_fit()` conversions (no spurious warning when `old$mcmc` is `NULL`) all behave cleanly.
- **Memory & scaling on large models:** On `opal_baseline` (280 steps, 294 parameters, 807 sampled quantity series, 2,000 draws), `.opal_quantity_diagnostics()` adds ~6.6 s and keeps `values` to ~13 MB (~300–350 MB total Vcells peak).
