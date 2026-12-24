# Independent Second Review — Issue #393 (`6d0d2710...58750fe7`)

**Scope:** Diff `6d0d2710...58750fe727288927d649fd7f2c9ffcb42e7e5cca` on `fork/tmp-024-osa-index` for `opal` 0.2.4, run under **R 4.6.2**, **`RTMB` 2.0**, and **`TMB` 1.9.25** (exact `renv.lock` versions) on Windows 11.

**Summary:** **No blocking defects found.** All seven changes since `6d0d2710` are mathematically and statistically sound, all six intended decisions (`a`–`f`) were independently verified, and model numerics, reports, simulations, fixed-effect residuals, and stored fits from `v0.2.3` and `a582724a` are bit-for-bit unchanged. Mutation testing and adversarial edge sweeps surfaced **1 `should-fix`** (a test gap allowing a regression of commit `287b8461`'s `ystep = 0.3` fix to pass the entire suite), **3 `nit`s**, and **2 design questions**.

---

## Findings

### Blocking

None.

---

### Should-Fix

1. **Test suite does not catch reverting `ystep = 0.3` on curved index means ( nor negative-side curved outliers)**
   - **Location:** [test-osa-random-effects.R:762-765](tests/testthat/test-osa-random-effects.R#L762-L765) (covering [opal-residuals.R:390](R/opal-residuals.R#L390))
   - **Status:** **Verified** (reproduced via mutation test `M5b` and standalone script).
   - **Concrete input & what happens:** For `y ~ N(log(1 + exp(u)), 0.02^2)` with `u ~ N(0, 1)` at `y = 18.00360` (`z_exact = +18`) and `y = 22.00440` (`z_exact = +22`), `HEAD` (`ystep = 0.3`) returns `17.9998` and `21.9998`. Mutating `ystep = 0.3` back to `ystep = ytol / 300` (the fault described in the comment at [opal-residuals.R:357-359](R/opal-residuals.R#L357-L359)) causes the walks never to agree within `1e-3` (`last_z = 18.1187` and `22.0884`), returning `NA` with `reason = "non-finite residual"`. Yet `testthat::test_local(filter = "osa-random-effects")` passes 100% (even with `OPAL_EXTENDED_TESTS = "true"`), because `check(function(u) log(exp(u) + 1), ...)` only tests `at = c(-3, 2.2, 2.6, 3, 3.4, 4, 5, 6.6)` — neither reaching `18`/`22` on the right tail nor testing `y < 0` (`z < -2`, where `log(1 + exp(u)) > 0` bends sharply over width `0.02`) on the left tail.
   - **Suggested fix:** Add one larger right-tail point (e.g., `18` or `22`) and one negative `y` left-tail point (e.g., `y = -0.21034`, `z_exact = -12`) to `test_that("index residuals are right where the mean is curved in the random effect")` in [test-osa-random-effects.R:762](tests/testthat/test-osa-random-effects.R#L762).

---

### Nit

1. **Test suite does not exercise `row$lambda * gap` in the Dirichlet-multinomial walk length**
   - **Location:** [test-osa-random-effects.R:141](tests/testthat/test-osa-random-effects.R#L141) (covering [opal-residuals.R:486](R/opal-residuals.R#L486))
   - **Status:** **Verified** (reproduced via mutation test `M4c`).
   - **Concrete input & what happens:** Mutating `ytol <- max(ytol, 25 + row$lambda * gap, na.rm = TRUE)` to `25 + gap` survives all tests (`test-osa-random-effects.R` and `test-spec-osa-random-effects.R`, including extended tests) because `toy_osa()` hardcodes `lambda = 1` and all fit-level DM empty-bin tests use unit lambdas. On a 1-sample DM model with `observed = c(3L, 0L, 30L)`, shares proportional to `c(1, 1e-8, 1e-8)`, `concentration = 1`, `sd_u = 1e-6`, `lambda = 4`, and `seed = 1`, `HEAD` (`ytol = 87.29`) crosses the valley to count `30` and gives bin 2 residual `-0.4847` (`pnorm = 0.3139`, inside `[0, 0.5]`), whereas `25 + gap` (`ytol = 40.58`) stops at count `1`, misses the mass at count `30`, and returns the finite wrong value `+0.3262` (`pnorm = 0.6279`).
   - **Suggested fix:** Add a `lambda = 1` parameter to `toy_osa()` in [test-osa-random-effects.R:122](tests/testthat/test-osa-random-effects.R#L122) and add one check with `lambda = 4` on `c(3, 0, 30)` and shares `c(1, 1e-8, 1e-8)`.

2. **Fixed `index_shift <- 100` in `.opal_osa_index()` can land on zero if log-CPUE is near `-100`**
   - **Location:** [opal-residuals.R:382-384](R/opal-residuals.R#L382-L384)
   - **Status:** **Verified**.
   - **Concrete input & what happens:** `.opal_osa_index()` shifts `cpue_log_obs` and `cpue_log_mean` by `+100` so `TMB::oneStepPredict()`'s internal `mean <- integrate(function(x) exp(-(spline(x) - nll)) * x, ...)` does not cancel near `0`. With `y ~ N(-100 + u, 0.05^2)` and `u ~ N(0, 1)` (`cpue_pred = exp(-100)`), observations at `z_exact = ±8` (`y = -108.010` and `-91.990`) get `first = ±3.678`, enter the shifted retry loop where the shifted predictive mean is `-100 + 100 = 0`, fail `stats::integrate()` on `ytol >= 45`, and return `NA` with `reason = "non-finite residual"` (whereas `m0 = -99.99`, `-50`, and `0` return `±8.00000`). Practically unreachable in fisheries units (`exp(-100) ≈ 3.7e-44`), so strictly a nit.
   - **Suggested fix:** Make the shift scale-adaptive, e.g. `shift <- max(100, 100 - min(obj$env$obs$cpue_log_obs[subset], na.rm = TRUE))`, so all shifted log-indices and their predictive bulk remain well above `0`.

3. **Release note phrasing "the Dirichlet at least up to 7" overstates high-concentration behaviour**
   - **Location:** [NEWS.md:139-140](NEWS.md#L139-L140)
   - **Status:** **Verified**.
   - **Concrete input & what happens:** [NEWS.md:139-140](NEWS.md#L139-L140) states: *"Extreme outliers have a residual too: counts up to about 36 on either side, the Dirichlet at least up to 7."* At moderate concentrations (`theta <= 500`) Dirichlet outliers do reach `|z| > 7` (often up to ~40), whereas at high concentrations with random effects (`theta = 2000`, `10000`, `100000` with `u ~ N(0, 2^2)` on 10 simulated 3-bin samples), `1/20`, `1/20`, and `6/20` *ordinary* simulated bins (`|z_exact| < 2`) already fail integration and return `NA` with `.opal_osa_unknown` (as `?opal_osa` at [opal-residuals.R:244-246](R/opal-residuals.R#L244-L246) accurately notes).
   - **Suggested fix:** Qualify [NEWS.md:140](NEWS.md#L140) slightly, e.g., *"the Dirichlet up to about 7 where the integration succeeds (see below)"*.

---

## Design Questions (Never Blocking)

1. **Dirichlet `smallest < 1e-3` reason cutoff vs. `~1e-4` integration breakdown**
   - **Location:** [opal-residuals.R:465](R/opal-residuals.R#L465) and [opal-residuals.R:237-241](R/opal-residuals.R#L237-L241)
   - **Observation (verified):** Sweeping `alpha_1` from `1e-12` to `1e-2` (`probs = c(alpha_1, 0.5, 0.5)` normalized, `concentration = 1`, `sd_u = 1e-6`) confirmed `?opal_osa`'s statement that integration of ordinary/moderate shares fails below `~1e-4`: `alpha_1 <= 5e-5` gave `NA`, whereas `alpha_1 = 1e-4, 3e-4, 9e-4` succeeded cleanly (`z = 3.314, 2.993, 2.641` at `share = 0.01`, and `3.811, 3.530, 3.228` at `share = 0.50`). Because [opal-residuals.R:465](R/opal-residuals.R#L465) classifies any failed Dirichlet residual with `smallest < 1e-3` as `"expected share almost zero: residual cannot be calculated"` (excluded from `summary$failures`, and documented as saying *"nothing about whether the observation is unusual"*), an *extreme outlier* in a bin with `smallest` in `[1e-4, 1e-3)` is attributed to near-zero expected share rather than `"could not be calculated: an extreme outlier, or a failure of the integration"`. Is the `10x` margin (`1e-3` vs `1e-4`) intentional to allow for random-effect shifts between `last.par.best` and the OSA predictive state?

2. **Fallback on strongly curved index means when only the longest walks fail (`Decision f`)**
   - **Location:** [opal-residuals.R:403-404](R/opal-residuals.R#L403-L404)
   - **Observation (verified):** On `mean(u) = exp(0.3 * u)` with `u ~ N(0, 1)` and `sd = 0.05`, `z_exact = -20` and `+22` (as well as `±26..±36`, while `-24` and `+24` succeed) return `NA` with `"non-finite residual"` because `stats::integrate()` fails on the final walk (`z` is `NaN`, so `far <- is.finite(z) && abs(z) > 30` is `FALSE`), even though intermediate walks (`ytol = 150..340`) were finite and climbing monotonically past `15`. Per Decision `f`, this was not seen in `opal` models and is not a bug; if power-law CPUE (`log_cpue_omega > 0`) with large `sigma_R` ever hits this regime, keeping track of the largest finite intermediate walk could distinguish tail integration breakdown from an ordinary numerical failure.

---

## Verification of Intended Decisions (`a`–`f`)

- **Decision `a` (`method = "cdf"` rejected for index):** Confirmed exact numbers. For `y ~ N(u, sd^2)`, `u ~ N(0, 1)` at `z_exact = 0.50`, `RTMB::oneStepPredict(..., method = "cdf")` returned `+0.5190` (`sd = 0.50`), **`+0.7027`** (`sd = 0.20`), and **`+1.3434`** (`sd = 0.02`), whereas `.opal_osa_index()` (`method = "oneStepGeneric"`) returned **`+0.500003`**, **`+0.500003`**, and **`+0.500001`**. Rejecting `method = "cdf"` is statistically required.
- **Decision `b` (Dirichlet blank reason `"could not be calculated: an extreme outlier, or a failure of the integration"`):** Confirmed. `TMB::oneStepPredict()` catches any `integrate()` error inside `try()` and returns `NaN` for `nll`, `nlcdf.lower`, and `nlcdf.upper` alike, leaving no information to separate tail underflow (`|z| > ~7`) from narrow-peak quadrature failure at high concentration (`theta >= 2000`, `6/20` blanks at `theta = 100,000` on ordinary draws).
- **Decision `c` (Laplace approximation error vs. residual-code error):** Confirmed via an independent 1D Laplace implementation (`optimize()` + central-difference Hessian) alongside 200,001-point exact log-space quadrature on `N = 3000` / `theta = 3000` compositions with `sd_u = 3` and `6` (neighbouring bin logits varying with SD `1` and `2`). While `opal` differed from exact quadrature on bin 1 by `-0.0004` / `-0.0050` (multinomial), `-0.0018` / `-0.0108` (Dirichlet), and `-0.0020` / `-0.0109` (DM), `opal` agreed with our independent Laplace approximation to **`7.18e-9`** / **`1.80e-6`** (multinomial) and **`9.70e-6`** / **`2.11e-5`** (DM) — proving the entire ~`0.005`–`0.011` discrepancy is the Laplace approximation itself.
- **Decision `d` (inner optimisation failure in a sum):** Could not be triggered in any `opal` model tested (`opal_example_inputs`, `osa_random_object`, or custom multi-sample random-effect models).
- **Decision `e` (fractional multinomial counts rounded with `floor(count + 0.5)` and once-per-call message):** Verified consistent between `get_length_like()` / `get_weight_like()` (`size = sum(floor(input_flat + 0.5))`), `.opal_osa_composition()`, and fixed-effect `.opal_composition_pit()`, with raw unrounded observations preserved in the returned table and fitted likelihood.
- **Decision `f` (`exp(0.3 u)` blank as `"non-finite residual"`):** Verified (never produces a finite wrong value; see Design Question 2).

---

## What Was Checked and Found Clean

1. **Area 1 — Count & Dirichlet sweeps, range ends, short/long sum seam, and near-empty bins:**
   - Every possible count vector for `n = 1..10` fish across `3` and `4` bins (equal sample sizes, interleaved unequal sample sizes, 1-sample streams, and 2-bin / exhausted-tail 1-residual streams) matched independent log-space binomial and beta-binomial bounds at both ends (`u = 0` and `u = 1`) and under random draws (`max |p error| = 1.88e-11`, `max |z error| = 7.26e-11`).
   - `range = c(0, largest + 1)` with `maxit = largest + 1` in [opal-residuals.R:478](R/opal-residuals.R#L478) reaches the impossible count `largest + 1` (`-1e6` in `.opal_dcounts_osa()`) even when `q = 0` in the largest sample, preventing `TMB::oneStepPredict()` from counting `q = largest` into the upper tail.
   - Seam around `ytol = 25` (`|z| ≈ 6.7..7.5`) and `reach = 650` (`|z| ≈ 35.9`): zero discontinuities; `"extreme outlier"` triggers cleanly right above `log_ratio = 650` (`|z| ≈ 35.94`, matching `"beyond about 36"` in `?opal_osa` and `NEWS.md`).
   - Adversarial check of the DM `gap` bound when `last.par.best` shapes exceed pre-sample OSA shapes: verified both analytically and numerically (`Sample 1 = c(2000, 0, 0)`, `Sample 2 = c(0, 0, 100)`, `Sample 3 = c(0, 1000, 1000)`) that categorical likelihoods plateau once `1 - p(u) << 1 / N`, bounding shape shrinkage `d` well within the `exp(25)` margin (`z = -0.001006` vs full-walk `-0.001006`).
2. **Area 3 — Index tails (`-40` to `40`), switch at `2`, walk convergence, and `"about 31"` cutoff:**
   - **Can an extreme observation get `|first| <= 2`?** **No.** Across 1,384 points spanning `|z| ∈ [2.1, 500]` on linear (`sd = 0.02`), `log(1 + exp(u))` (`sd = 0.02`), and `exp(0.3 u)` (`sd = 0.05`), `|first|` was never `<= 2` (minimum `|first|` for `|z| >= 2.5` occurred at `|z| = 2.50`: `2.5000`, `2.5095`, `2.4994`; for large outliers `|first|` stays in `2.84..4.09` or `Inf`).
   - **Can two consecutive walks agree within `1e-3` on a wrong value?** **No.** Per-walk traces across `ytol = c(30, 45, 70, 100, 150, 225, 340, 500, 650)` showed premature walks advancing `|z|` by `1.8` to `5.1` per step (`>> 1e-3`) until reaching the bulk, after which consecutive walks agreed to `< 1e-4`.
   - **Is `"about 31"` right?** **Yes.** On both linear (`sd = 0.02, 0.20, 0.50`) and curved (`log(1 + exp(u)), sd = 0.02`) models, `|z| = 31.50` is finite and accurate (`max |err| = 8.4e-6` linear, `0.0012` curved), and `|z| >= 31.75` (`sqrt(2 * 500) ≈ 31.62`) is `NA` with the exact side (`far below` / `far above`).
3. **Area 4 & Area 5 — Error paths, `LANGUAGE=de`, RNG/options state, reasons, and `summary$failures`:**
   - Verified under `LANGUAGE=de` (German R error translations enabled) that all-failing streams and single-residual failing streams across CPUE and LF/WF (families 1, 2, 3) return `NA` with the right `reason`, emit zero `try()` messages to stderr (`show.error.messages = FALSE`), and still rethrow any genuine error (`conditionCall != quote(pred$nlcdf.lower)`), including errors during `MakeADFun` or on a retry walk.
   - Verified `options()`, `.opal_osa_scale$index_shift == 0`, and `.opal_osa_scale$logit == FALSE` are restored both on normal exit and on mid-walk error.
   - Verified `.Random.seed` remains absent when initially absent with `seed = 123L`, initializes validly when initially absent with `seed = NULL`, restores bit-for-bit under `RNGkind("L'Ecuyer-CMRG")`, and gives bit-for-bit identical residuals for repeated calls with the same seed.
   - Verified all 8 `reason` strings, singular/plural warning messages, `include == (reason == "")`, `summary$excluded`, and `summary$failures` (counting only `"non-finite residual"` and `.opal_osa_unknown`).
   - Verified `opal_globals()` covers every package function and non-function object (`codetools::findGlobals` transitive walk from `opal_model`, including `.opal_dcounts_osa` and `.opal_osa_scale`), and `.opal_say_once()` with `options(warn = 2)` stops every grid/profile fit rather than muffling warnings after the first (`test-fit-start-warnings.R`: 46/46 pass).
4. **Area 6 — Nothing else changes (`v0.2.3`, `a582724a`, `HEAD`):**
   - Across newly built fixed- and random-effect models for all 3 families and all committed `.rds` fixtures (`assessment_example.rds`, `io_yft_age_sf_fit.rds`, `opaka_quickstart_fit.rds`, `opal-obj-v1.rds`, plus negative payload checks on `mcmc_fit.rds` and `opaka_mcmc_fit.rds`), `fn`, `gr`, `opal_report()`, `simulate()` (fixed & random), and fixed-effect `opal_osa()` are **bit-for-bit identical** (`identical() == TRUE`) between `a582724a` and `HEAD`, and stored fits from `v0.2.3` and `a582724a` read identically in `HEAD`.
5. **Area 7 — Mutation testing:**
   - Tested 14 targeted mutations across [opal-residuals.R](R/opal-residuals.R), [model.R](R/model.R), and [bias-adjustment.R](R/bias-adjustment.R). **12 of 14 were caught** (`M1` `range = c(0, largest)`, `M2a` swallow real errors, `M2b` no catch on all-failed, `M3` single-tail `qnorm`, `M4a` no DM `gap`, `M4b` no `.opal_osa_beyond` retry, `M4d` drop `conditional` in count retry, `M5a` no `index_shift`, `M6a` flip outlier side, `M6b` omit `.opal_osa_unknown` from `failures`, `M7a` omit `.opal_osa_scale` from `opal_globals()`, `M7b` muffle repeated warnings under `warn = 2`); **2 survived** (`M5b` and `M4c`, reported above).
6. **Area 8 — Help & `NEWS.md` timing measurements (uncontested, 1 thread):**
   - On the **Dell Precision 3591 (Intel Core Ultra 9 185H)**, for the exact model named in `?opal_osa` and `NEWS.md` (`opal_example_inputs(family)` with 12 random `rdev_y`, 120 fish per sample, 96 composition residuals, `OMP/OPENBLAS/MKL_NUM_THREADS = 1`):
     - **Multinomial:** `8.64 s` on `HEAD` (`10.70 s` on `6d0d2710` with `ytol = 50`; `7.59 s` on `v0.2.3`) — cf. help's `16 s` (`15 s` before 0.2.4).
     - **Dirichlet-multinomial:** `16.05 s` on `HEAD` (`17.96 s` on `6d0d2710`; `8.67 s` on `v0.2.3`) — cf. help's `25 s` (`12 s` before 0.2.4).
     - **Dirichlet:** `65.05 s` on `HEAD` (`65.16 s` on `6d0d2710`; `10.39 s` on `v0.2.3`) — cf. help's `122 s` (`20 s` before 0.2.4).
     - Relative scaling across families and revisions closely matches the documented ratios (~1.7–1.9x faster single-core clock on this workstation than the reference machine).
   - Single CPUE outlier in the 12-random-deviation small model (`HEAD` vs `6d0d2710`):
     - Ordinary (`z = -0.25`, `1.81`): `1.10–1.41 s` (identical to `6d0d2710`).
     - `z = 2.40`: `1.30 s`; `z = 9.84`: `5.14 s` (`6d0d2710` gave wrong `3.96`); `z = 19.74`: `18.05 s` (`6d0d2710` gave wrong `3.94`); `z = 29.02`: `40.89 s` (`6d0d2710` gave wrong `3.54`); `z ≈ 36` (`NA`, `"extreme outlier"`): `35.67 s` — matching `"up to a minute in a small model"`.

---

## What the Sweeps Covered in Numbers

- **Small-sample exhaustive count sweeps (Multinomial & DM):** `10,366` samples (`28,000` active bin residuals × 3 evaluations `[lower, upper, random]` = `84,000` residual checks) across `n = 1..10` fish, `2`, `3`, and `4` bins, `theta ∈ {0.05, 0.2, 0.5, 1, 5, 25, 50}`, equal-size streams, interleaved unequal-size streams, 1-sample streams, and 1-residual streams.
- **Near-zero expected share count sweeps (`1e-15` to `1e-3` holding fish):** `15,435` active bin residuals across 7 start/middle/end/asymmetric empty-bin layouts, `eps ∈ {1e-15, 1e-12, 1e-9, 1e-6, 1e-3}`, `N ∈ {10, 50, 300}` fish, and `theta ∈ {0.01, 0.1, 1, 10, 100, 1000}`.
- **Short/long sum seam (`ytol = 25`) and `reach = 650` count sweeps:** `253` targeted tail bin residuals (`N` up to `1,050` fish).
- **Dirichlet sweeps:** `462` share × concentration grid residuals (`shares ∈ [1e-8, 1 - 1e-8]`, `theta ∈ [0.01, 10000]`), `40` near-zero expected share residuals (`alpha ∈ [1e-12, 1e-2]`), and `80` high-concentration random-effect simulated residuals (`theta ∈ {500, 2000, 10000, 100000}`).
- **Large-sample / strong-random-effect Laplace vs. exact quadrature (`N = 3000`, `theta = 3000`, `sd_u ∈ {3, 6}`):** `24` bin residuals compared against 200,001-point exact quadrature and independent 1D Laplace integration.
- **Index tail & switch sweeps:** `423` linear-mean points (`z ∈ [-40, 40]`, `sd ∈ {0.02, 0.20, 0.50}`), `67` curved `log(1 + exp(u))` points (`sd = 0.02`, `z ∈ [-40, 40]`), `17` curved `exp(0.3 u)` points (`sd = 0.05`), `70` `m0 ≈ -100` shift-boundary points, `72` per-`ytol` individual walk evaluations, and `1,384` `|first|` switch-threshold evaluations (`|z| ∈ [2.1, 500]`).
- **Package tests & mutations:** Full `test-osa-random-effects.R` (with `OPAL_EXTENDED_TESTS = "true"`), `test-spec-osa-random-effects.R`, `test-fit-start-warnings.R`, `test-model-weight-integration.R`, and `14` mutation runs.

---

## What Was Not Run

- Multi-hour random-effect `opal_osa()` runs on full assessment models (`opakapaka` with 43 random deviations / 1,197 composition residuals / up to 755 fish, `wcpo_bet`, `io_yft`).
- Simulation self-tests (`OPAL_SELFTEST = "true"`, calibrated 30-replicate fits) and Linux/Valgrind instruction benchmarks (`.github/workflows/benchmark.yaml`).
- Full `R CMD check` / Quarto vignette rebuilds (no exported function signatures or model contracts changed).
- Pull request text, issue #393 comments, or prior review notes in `opal-review-393` (deliberately not read before or during the review).

---

## System and Package Versions

- **Computer:** Dell Precision 3591, Intel Core Ultra 9 185H (16 cores, 22 logical processors), 64,981 MB RAM
- **OS:** Microsoft Windows 11 Enterprise 10.0.26100 (Build 26100, `x86_64-w64-mingw32`)
- **R:** `4.6.2 (2026-10-29)` (`$LOCALAPPDATA/Programs/R/R-4.6.2`)
- **RTMB:** `2.0` (locked via `renv.lock`, verified with `R_LIBS_USER` isolated from user library)
- **TMB:** `1.9.25` (locked via `renv.lock`, with `RTMBdist` `1.2.1` and `Matrix` `1.7-6`)
