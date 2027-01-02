# Independent Code Review: `opal_msy()` on `event_walk` (`f75f24de..9df11db6`, #312)

Reviewed commit `9df11db6` against base `f75f24de` using **R 4.6.2 (2026-10-29 ucrt)** without modifying the repository.

---

## Blocking

### 1. `.opal_equilibrium_maximum()` miscalculates or misses MSY when steepness is near `0.21` or when the yield curve has multiple peaks
- **Where:** `R/engine-equilibrium.R:267-276`
- **Status:** **Verified** (reproduced in R 4.6.2)
- **What happens:**
  1. **Low-$u$ optima / steepness at or near `0.21` (opal's default lower bound):** With default `n_grid = 41` and `u_max = 1`, `grid[2] = limit / 1600` (`0.000625 * limit`) and `grid[3] = 0.0025 * limit`. When $u_{\text{crash}}$ lies below or near `grid[2]`–`grid[3]`, `stats::optimise(yield, around, maximum = TRUE)` evaluates its initial golden-section points ($0.382 b$ and $0.618 b$) inside the extinct region where `yield == 0`. `Brent_fmin` sees `-0 <= -0` (`fu <= fx`) and **discards the left subinterval `[0, 0.382 b]` where the entire positive yield curve lives**, returning `top$objective = 0`:
     - **Failing input 1 (default `steepness` lower bound `0.21`):** Monthly `engine_config` (`dt = 1/12`, `n_age = 120`, `growth = c(L1 = 30, L2 = 80, k = 0.3, A1 = 1, A2 = 5)`) with `steepness = 0.21`. True MSY is **`10.83` at `u = 0.0002316`**, but `optimise()` on `c(0, grid[3])` discards `[0, 0.000955 * limit]` and falls back to `grid[2]`, reporting **`msy = 9.63` at `u = 0.0003128` (`resolved = TRUE`)** — **11.1% low on MSY and +35% off on `u_msy`**.
     - **Failing input 2 (`steepness` near `0.2`):** Quarterly `engine_config` (`dt = 0.25`, `n_age = 24`) with `steepness = 0.2005` (viable unfished stock, `R_tot(0) = 235.5`, true MSY = `0.565` at `u = 3.54e-5`), or annual `s301_config` with `steepness = 0.2001` (`B(0) = 660`, true MSY = `0.0399`). All non-zero grid points exceed $u_{\text{crash}}$, `optimise()` on `[0, grid[2]]` discards `[0, 0.382 * grid[2]]`, and `opal_msy()` falsely reports **`msy = 0, resolved = FALSE`** (`"Here no harvest rate has a yield that lasts"`).
  2. **Multimodal yield curves:** Despite the comment at `R/engine-equilibrium.R:254` (*"because a yield curve can have more than one top"*), `.opal_equilibrium_maximum()` only refines `best = which.max(value)` (one grid index), unlike 0.2.0's `opal_msy()` (`R/opal-reference-points.R:155-161`), which refines every local peak on the grid. Near `limit`, `seq(0, 1, 41)^2` has spacing `~0.05 * limit` (`grid[40] = 0.9506`, `grid[41] = 1.0000`):
     - **Failing input 3 (two fleets, default `n_grid = 41`, `u_max = 1`):** 15-age 2-fleet model (`M = 0.12`, `B0 = 1000`, `steepness = 0.999`, maturity/fecundity `0` at ages 1–2 and `1` at ages 3–15, weights `c(0.1, 55.9, 15, 16, 17, 18, 20, 25, 35, 50, 80, 150, 300, 600, 1000)`, fleet `"old"` selecting ages `4:15`, fleet `"young"` selecting age `2`, `pattern = c(1, 1)`). Peak 1 at `m = 0.0710` yields `6858.75`; Peak 2 at `m = 0.9877` yields **`6992.41`**. `.opal_equilibrium_maximum()` never refines `[grid[39], grid[41]]` and returns **`m = 0.07105`, `msy = 6858.75`** (`f_multiplier` off by **13.9x**, MSY low by `133.7 t`).
- **Suggested fix:**
  1. When `.opal_equilibrium_at(setup, 0 * pattern)` has positive recruitment (`sum(recruits) > 0`) and `value` hits `0` at `grid[2]` or `grid[3]`, bracket $u_{\text{crash}} = \sup\{m : Y(m) > 0\}$ by bisection first so `optimise()` runs on `[0, u_crash]` where $Y > 0$ rather than across a flat-zero tail.
  2. Refine **all** positive local peaks on `grid` (plus `[grid[n_grid - 1L], limit]` when `value[n_grid - 1L] > 0` and `value[n_grid] == 0`), and take the maximum across `0`, `limit`, the grid points, and all refined peaks.

---

### 2. When `biology_period` is omitted (or equals `period`), changing weight or growth within `period` is weighted by each fleet's harvest rates instead of averaged over the period's steps
- **Where:** `R/engine-equilibrium.R:44-56`
- **Status:** **Verified** (reproduced in R 4.6.2)
- **What happens:** `.opal_equilibrium_setup()` sets `own <- identical(sort(fished), sort(living))` (`TRUE` by default when `biology_period = NULL`, and also when `biology_period` explicitly equals `period`). When `own` is `TRUE`, `curve()` returns `curves[[what]][[r$biology[i]]][[r$selectivity[i]]]` (each removal row's own step biology), which `average()` weights by `r$rate[i] / sum(r$rate[i])`, whereas `M` and `spawning_potential` are step-averaged equally over `living` (`biology_in[[k]]`). This causes three problems:
  1. Weight-at-age (and length-based selectivity-at-age) is **not** averaged over the steps of `period` / `biology_period`, contradicting Intended #1, `R/opal-reference-points.R:19-20` (*"the time ... over which natural mortality, weight and spawning output are averaged"*), and `dev/ENGINE-SPEC.md:1953-1956`.
  2. Two fleets with **identical** selectivity fishing the **same** equilibrium population at the **same** instant receive different weights per fish if their historical catches occurred in different biology blocks of `period`.
  3. Changing `biology_period` by a single step flips `own` from `TRUE` to `FALSE`, creating a jump discontinuity in how biology is weighted.
- **Concrete failing input:** 5-year 2-fleet model (`s301_config(estimate = "B0", units = "t", fleets = c("a", "b"))`, both fleets with flat selectivity `1` at all 3 ages), with `weight = c(1, 3, 4)` in steps `1:3` and `weight = c(10, 30, 40)` in steps `4:5` (5-step mean: `c(4.6, 13.8, 18.4)`). Fleet `"a"` fishes in `1:3` and fleet `"b"` in `4:5`. Over `fished = 1:5, living = 1:5`, `.opal_equilibrium_setup()` gives fleet `"a"` `weight = c(1, 3, 4)` (`msy = 108.34 t` at `fleet_weights = c(1, 0)`) and fleet `"b"` `weight = c(10, 30, 40)` (`msy = 1083.45 t` at `fleet_weights = c(0, 1)` — **10x different MSY for identical selectivity on the same stock**).
- **Suggested fix:** Remove `own` completely: build `pairs` from `biology_in[[k]]$biology` × `unique(r$selectivity[r$slot == slots[k]])` and always average `curve()` over `biology_in[[k]]` with `b$weight`. This also simplifies `.opal_equilibrium_setup()` and stops computing unused `fished` biology curves when `!own`.

---

### 3. `r_msy` (and `.opal_equilibrium_at()$recruits`) omits `settlement$share`, misreporting recruitment whenever a settlement row has `share != 1`
- **Where:** `R/engine-equilibrium.R:215-217`, `R/opal-msy-v7.R:158`
- **Status:** **Verified** (reproduced in R 4.6.2)
- **What happens:** In `.opal_equilibrium_year()` (`R/engine-equilibrium.R:182`) and `.opal_walk()` (`R/engine-walk.R:328-329`), settlement row `i` adds `setup$share[[i]] * recruits[i]` fish to `N[1, ]`, which sums across partitions to `settlement$share[i] * recruits[i]` (matching `get_recruitment()` via `.opal_output_recruits()`). However, `.opal_equilibrium_at()` returns the unscaled curve evaluations `recruits`, and `.opal_msy_one()` computes `r_msy = sum(top$recruits)`.
- **Concrete failing input:** Take `names_parts()` (two sexes) and replace each step's single `all` settlement row (`share = 1`) with an identical split into two rows: `female` (`share = 0.5`) and `male` (`share = 0.5`). Population numbers, `msy = 288.1159`, and `b_msy = 345.051` are unchanged, but **`r_msy` doubles from `199.3564` to `398.7128`**.
- **Suggested fix:** Scale `recruits` by `vapply(setup$share, sum, 1)` (i.e. `setup$settlement$share * recruits`) in `.opal_equilibrium_at()` so `top$recruits` and `r_msy` report the actual recruits entering the stock.

---

## Should-Fix

### 4. When no harvest rate sustains the stock (`msy = 0, resolved = FALSE`), `u_msy`, `f_multiplier`, and `fleets$harvest_rate_msy` contain `grid_size`-dependent golden-section artifacts, and `print()` contradicts itself
- **Where:** `R/engine-equilibrium.R:274-275`, `R/opal-msy-v7.R:106-115`, `R/opal-msy-v7.R:158-167`
- **Status:** **Verified** (reproduced in R 4.6.2)
- **Concrete failing input & what happens:** Set `m <- eq_late(); m$inputs$constants$M[7:12] <- 5` so the stock cannot replace itself in `2004:2005` (`4:5`) even at `u = 0`. All 41 grid yields are `0` (`best = 1L`). `optimise(yield, c(0, grid[2]), maximum = TRUE)` walks to `grid[2] - tol` with `top$objective = 0`, and `if (top$objective >= value[best])` (`0 >= 0` is `TRUE`) chooses `m = top$maximum ≈ limit / (grid_size - 1)^2` instead of `0`:
  - With `grid_size = 41L`: `msy = 0, resolved = FALSE`, **`u_msy = 0.0006264, f_multiplier = 0.001184`**.
  - With `grid_size = 101L`: `msy = 0, resolved = FALSE`, **`u_msy = 0.0001002, f_multiplier = 0.0001894`**.
  - `print()` outputs **both** `"Harvest rates at MSY are 0.001184 times those of the period"` **and** `"Here no harvest rate has a yield that lasts"`.
- **Suggested fix:** Use strict `>` in `m <- if (top$objective > value[best]) top$maximum else grid[best]` so flat-zero intervals stay at `m = 0` (matching 0.2.0), and in `print.opal_msy_result()` omit `"Harvest rates at MSY are ... times"` when `!any(d$resolved | d$at_upper_bound)` (or set `u_msy` / `f_multiplier` to `NA_real_` when unresolved).

---

### 5. Help text falsely claims `"In decimals 2016.0 is the first quarter of 2016 only"`, and out-of-range decimal errors cite model years instead of calendar time
- **Where:** `R/opal-reference-points.R:84-86`, `man/opal_msy.Rd:128-129`, `R/opal-msy-v7.R:190-201`
- **Status:** **Verified** (reproduced in R 4.6.2)
- **Concrete failing inputs & what happens:**
  1. In R, `identical(2016.0, 2016)` is `TRUE`, and `.opal_period_steps()` checks `all(s == floor(s))` per element of `stretches`:
     - `.opal_period_steps(2016.0, quarters, "period")` returns `5:8` (**all 4 quarters** of 2016, not Q1 only);
     - `.opal_period_steps(c(2015.0, 2018.0), quarters, "period")` returns all `16` steps (`2015 Q1` to `2018 Q4`, not `2015 Q1` to `2018 Q1`);
     - `.opal_period_steps(list(2015.5, 2016.0), quarters, "period")` returns `c(3, 5, 6, 7, 8)` (`2015.5` is 1 quarter while `2016.0` expands to all 4 quarters). Also, when `year_start_month = 10`, `t = 2016.0` is `2016 step 2` (Jan–Mar), not step 1.
  2. On `.opal_calendar(2015, 2018, 0.25, year_start_month = 10)` (where steps run from `t_start = 2014.75` to `2018.75`), `.opal_period_steps(c(2015.0, 2018.8), oct_q, "period")` errors with:
     ``opal_msy(): `period` has 2015.0 to 2018.8, and the model runs from 2015 to 2018.``
     Comparing decimal calendar times (`2018.8`) to integer model years (`2015 to 2018`) makes `2018.8` appear in-range.
- **Suggested fix:** Clarify in `@section Which steps a period takes` that R does not distinguish `2016.0` from `2016`, so integer-valued numbers are whole model years unless paired in `c(a, b)` with a fractional number (and recommend the `data.frame(year, step_in_year)` form for Q1-to-Q1 spans). In `.opal_period_steps()`, show `min(steps$t_start)` and `max(steps$t_start + steps$dt)` in the error message when `!all(s == floor(s))`.

---

### 6. Zero selectivity across all ages (e.g. an extreme MCMC draw) leaks `"internal: no fleet of the pattern takes fish."`
- **Where:** `R/engine-equilibrium.R:257`, `R/opal-msy-v7.R:149-151`
- **Status:** **Verified** (reproduced in R 4.6.2)
- **Concrete failing input & what happens:** In `.opal_harvest_rate_removal()`, `u = catch / (V + 1e-6)` is `catch * 1e6 > 0` even when a fleet's selectivity curve underflows to `0` at every age (`V = 0`). With `s301_config` using `selectivity_age = "double_richards"` and `par_sel = c(100, -10, 0, -10, -10, 0)`, `pass$harvest_rate` is `c(4e7, 6e7, 8e7, 6e7, 2e7)`, so `sum(pattern) > 0` passes at `R/opal-msy-v7.R:149` and `.opal_equilibrium_maximum()` aborts with an unclassed `internal: no fleet of the pattern takes fish.` (Note also that `R/opal-reference-points.R:51-52` states *"Posterior calculations use each draw's own biology and do not discard invalid draws"* — 0.2.0 stops via `.opal_diagnose_report()`, whereas `.opal_msy_v7()` runs unchecked draws directly, which will also produce `NaN` at `h = 0.2` or spurious positive recruitment at `h < 0.2` if external unchecked draws are attached.)
- **Suggested fix:** Check `one$largest > 0` in `.opal_msy_one()` before calling `.opal_equilibrium_maximum()` and either record an unresolved row (`msy = 0, resolved = FALSE`) for draws or abort with a classed `msy_argument` error instead of `"internal: ..."`; guard `h <= 0.2` in `.opal_equilibrium_recruits()` or check draws consistently with `@details`.

---

### 7. `.opal_equilibrium_recruits()` checks `|new - R| <= 1e-12 * R0` on fallback fixed-point steps, terminating early with positive recruitment above $u_{\text{crash}}$
- **Where:** `R/engine-equilibrium.R:244-248`
- **Status:** **Verified** (reproduced in R 4.6.2)
- **Concrete failing input & what happens:** When `n > 1` (multi-settlement/seasonal models) and Newton overshoots below `0`, line 244 substitutes `new <- value` (`f(R)`), and line 245 still checks `done <- max(abs(new - R)) <= 1e-12 * curve$R0`. Near $u_{\text{crash}}$ where the spectral radius of $f'(0)$ is $1 - \epsilon$, $|f(R) - R| \approx \epsilon R \le 10^{-12} R_0$ holds while $R \approx (10^{-12} / \epsilon) R_0 \gg 10^{-9} R_0$. On the quarterly model (`dt = 0.25, n_age = 24`) with `steepness = 0.25` and Q1-only fishing (`u_crash ≈ 0.05818657`), `.opal_equilibrium_at()` gives `sum(recruits) = 0` at `u_crash + 1e-7`, then jumps back up to **`sum(recruits) = 3.15e-7 > 0`** at `u_crash + 1e-5` (early stop above crash).
- **Suggested fix:** Only allow `done = TRUE` on unclipped Newton steps (`newton_ok && max(abs(new - R)) <= 1e-12 * curve$R0`), or when `max(R) <= 1e-9 * curve$R0`.

---

### 8. Contradictory messages and invalid period suggestions on zero-catch / manual-weight periods
- **Where:** `R/opal-msy-v7.R:47-53`, `R/opal-msy-v7.R:243-259`, `R/opal-msy-v7.R:282-302`, `R/opal-msy-v7.R:332-349`
- **Status:** **Verified** (reproduced in R 4.6.2)
- **Concrete failing inputs & what happens:**
  1. **False message before abort when `period` has zero catch for all fleets** (e.g. terminal assessment year has survey observations only): Setting `catch = 0` in `2005` on `s301_config(..., fleets = c("a", "b"))` and calling `opal_msy(x)` first prints `"opal_msy(): 'a' and 'b' have no catch in period, so MSY is calculated without them."`, evaluates the walk/taped MCMC draws, and then aborts with `"opal_msy(): no fleet has a harvest rate above 0 in period."`
  2. **`.opal_msy_other_period()` recommends unfished zero-catch years:** `good <- setdiff(whole, gaps$year)` (`R/opal-msy-v7.R:335`) includes pre-fishery years with zero catch. With `catch = 0` in `2001` and a gap for `'b'` in `2004`, `opal_msy(x, period = list(2001, 2004))` advises `"To leave it out give, for example, period = 2001."` — and running `opal_msy(x, period = 2001)` immediately errors (`no fleet has a harvest rate above 0 in period`). With `period = c(2001, 2004)`, it advises `period = c(2001, 2003)`, including the unfished year `2001`.
  3. **Selectivity-change and incomplete-catch messages ignore `fleet_weights = 0`:** Passing `fleet_weights = c(a = 1, b = 0)` still triggers `msy_changes` and `msy_incomplete` for fleet `'b'`, even though `'b'` has zero share in MSY.
- **Suggested fix:** Check that at least one active fleet has `catch > 0` in `fished` before emitting `msy_no_catch` or evaluating draws; restrict `good` in `.opal_msy_other_period()` to years with catch; and filter `.opal_inform_msy_period()` / `.opal_inform_msy_incomplete()` to fleets with positive share (`weights$fleet[weights$weight > 0]` when `weights$weight` is given).

---

### 9. Test assertions that still pass when the code under test is broken
- **Where:** `tests/testthat/test-engine-equilibrium.R:78-87`, `tests/testthat/test-engine-equilibrium.R:115-122`, `tests/testthat/test-engine-equilibrium.R:141-165`, `tests/testthat/helper-equilibrium.R:52-66`
- **Status:** **Verified**
- **What happens:**
  1. **Line 117 (`rate <- c(0.5, 0.5, 0.1, 0.3, 0.2)` over `2003:2005`):** Both `mean(c(0.1, 0.3, 0.2))` and the final step `rate[5]` equal `0.2`, so replacing the period mean with `latest`'s rate still passes; and line 121 passes `rates = 0.2` explicitly to `.opal_equilibrium_at()`, which never reads `setup$removals$rate`.
  2. **Lines 78–87 (*"the times of events are those of the last step of each season"*):** Uses a 1-season annual model (so `max(fished)` instead of per-season `max` still passes) and only checks `at(4L) != at(5L)` rather than checking `at(5L)$spawning` against the exact mid-step value or `eq_long_run()`.
  3. **Lines 141–165 (`eq_late()`):** `eq_late()` only changes `M`; **no test in the suite changes `spawning_potential` (maturity/fecundity), `weight`, or `growth` over time**. Replacing `mean_of("spawning_potential", k)` at `R/engine-equilibrium.R:73` with `curves$biology[[1]]$spawning_potential`, or deleting the `biology_in[[k]]` weighting in `curve()` for `biology_period`, leaves all 585 tests passing.
- **Suggested fix:** Use rates whose mean differs from the last step (`c(0.5, 0.5, 0.1, 0.2, 0.6)`), test event-timing selection on a 2-season model against `eq_long_run()`, and vary `maturity` and `weight`/`growth` in `eq_late()`.

---

## Nits

### 10. Unused columns, duplicated `latest` lookup, and minor simplifications
- **Where:**
  - `R/engine-equilibrium.R:33-35`: `row = seq_len(nrow(r))` and `step = events$step[e]` in `r` are never read.
  - `R/opal-msy-v7.R:154-155`: `.opal_msy_one()` recomputes `latest` with a second idiom (`vapply(split(...), max, ...)`) and calls `.opal_record_in_year()` again after `.opal_equilibrium_setup()` already computed `latest` at `R/engine-equilibrium.R:27`.
  - `R/engine-equilibrium.R:256`: `.opal_equilibrium_maximum()` runs all survival, spawning, ageing, and settlement operations on an all-zero `N` array solely to compute `one$largest` (which depends only on `pattern` and `setup$selectivity` at removal events).
  - `R/opal-msy-v7.R:96`: `if (length(v) == 1L || anyNA(v)) return(shown(stats::median(v)))` relies on `median(..., na.rm = FALSE)` returning `NA` to dodge `quantile()`'s error on `NA`; `if (anyNA(v)) return("NA"); if (length(v) == 1L) return(shown(v))` is clearer.
  - `R/opal-msy-v7.R:159`: `depletion_msy = b_msy / pass$B0` assumes `pass$B0` is present; under `dev/ENGINE-SPEC.md R15` a stock-recruit form need not return `B0` (`R/opal-values-v7.R:72` falls back via `pass$B0 %||% pass$spawning_output_unfished[1L]`).
- **Status:** **Verified**

### 11. With `uncertainty = "mcmc"` and 3+ fleets (`fleet_weights = NULL`), `result$fleet_weights` need not sum to 1
- **Where:** `R/opal-msy-v7.R:55-68`
- **Status:** **Verified** (3-fleet MCMC run gave `sum(r$fleet_weights) = 1.001595`)
- **What happens:** `fleets$share` is the elementwise median across draws, which does not sum to 1 for $\ge 3$ fleets, and `fleet_weights = stats::setNames(fleets$share, fleets$fleet)` stores it unnormalised.
- **Suggested fix:** Note in `@return` that `fleets` medians (including `share` / `fleet_weights` and `yield`) are marginal medians across draws and need not sum to 1 or `median(draws$msy)`.

### 12. `.opal_catch_gaps()` keys by `step_in_year` only, missing incomplete sub-step catch pulses
- **Where:** `R/opal-msy-v7.R:307-328`
- **Status:** **Verified** (`timing(cfg, "catch", target = "a", fraction = c(0, 0.5), share = c(0.4, 0.6))` with the final `0.5` pulse dropped returns `0` rows from `.opal_catch_gaps()`)
- **What happens:** Once `#308` lifts `stage_catch_timing` for multiple pulses per step, a missing late-year pulse within an annual step leaves `k %in% at[r$fleet == fleet]` `TRUE` because the earlier pulse in that step had catch.
- **Suggested fix:** Group runs by `(step_in_year, signif(fraction, 12))` rather than `step_in_year` alone.

---

## Design Questions

1. **Fleet shares and `u_msy` "where selectivity is 1" when `max(selectivity_at_age) < 1`:**
   For dome-shaped selectivity at length mapped to age through the age-length key, `max(selectivity_at_age)` can be well below `1` (e.g. `0.4`), whereas an asymptotic fleet has `max(selectivity_at_age) = 1`. Defining `fleet_weights`, `share`, and `u_msy` on `u` (*"where selectivity is 1"*) matches 0.2.0 and is accurately documented, though it means `fleet_weights = c(0.5, 0.5)` gives the dome-shaped fleet `0.4x` the apical harvest rate at age of the asymptotic fleet, and `u_msy` can exceed `u_max`. Confirm this remains the intended scale for manual `fleet_weights`.
2. **`b_msy` and `resolved` when spawning is seasonal (stage 7+):**
   `b_msy` is read at the spawning record matching the model's terminal step (`R/opal-msy-v7.R:153-155`). If a later seasonal model has `spawning_potential == 0` in Q4 (the terminal step) and spawns only in Q2, `b_msy` will be `0`, setting `resolved = FALSE` (`msy > 0 && b_msy > 0 && !top$at_limit`) and printing `"no harvest rate has a yield that lasts"` despite positive `msy`. Worth deciding before stage 7 whether `b_msy` should fall back to the last positive spawning season of the year.

---

## Checked and Found Clean

- **Test suite:** `devtools::test(filter = "msy|equilibrium|reference-points|gate")` on R 4.6.2 passed all **585 assertions** (`0` failures, `0` warnings, `0` skips).
- **Equilibrium vs long run of `.opal_walk()`:** Verified agreement (`1e-12` to `1e-7`) across annual, `opakapaka`, `dt = 0.5`, `dt = 0.25` (4 settlements/year), two-sex/morph partitions (`names_parts()`), **October model-year start (`year_start_month = 10`) with `min_age = 0`** (`diff <= 1.5e-12`), **delayed settlement across step boundaries** including `period` in the first model year reading the step-0 initial spawning record (`diff <= 1.7e-13`), **multiple catch pulses in one step** (`fraction = c(0, 0.5)`, `diff = 0`), and plus-group closure `inflow / (1 - kept)` including `n_step >= n_age` and legacy `spawning_classes = "all"`.
- **Catch in numbers & yield units:** `biology()` requires `weight` or `length_weight`, and `.opal_equilibrium_curves()` sets `in_weight = TRUE`, so fleets with catch in `"numbers"` / `"1000s"` / `"n"` always contribute yield in model biomass units (`t`, `kg`, or `<mass_units> x <count_units>`).
- **Seasonal & selectivity-block averaging:** Each season averages over its own steps in `period` (`number_of_steps[[k]]`); fleets only appear in seasons where they fish; selectivity changes within a season are weighted by harvest rates so `rate * average("selectivity")` is the exact mean harvest rate at age (and `selected_weight` preserves R58 length-selected weight); missing seasons in `period` or `biology_period` error with `opal_msy_period`.
- **Manual `fleet_weights`, annual scaling, and 0.2.0 compatibility:** `msy` and `r_msy` are annual totals in sub-annual models; manual `fleet_weights` preserve each fleet's seasonal fishing pattern, set `draws$f_multiplier = NA_real_`, and report per-fleet factors in `fleets`; 0.2.0's `opal_msy()` behavior (`grid_size = 201L`, per-step units) is unchanged.
- **Deviations, bias adjustment, MCMC, and gate:** Equilibrium uses `stock_recruit` without recruitment deviations or bias adjustment, while `uncertainty = "mcmc"` evaluates each draw's historical pass with its own parameters, selectivity, biology, and stored `mcmc$bias_adjustment` (R35), using equal draw weights for `probability_below_bmsy`. `opal_msy` is wired into `.opal_engine_functions`, `print.opal_msy_result` is exported in `NAMESPACE`, profile `opal_point` objects are refused, and results are sealed via `.opal_store_derived()`.
