# Independent Code Review: `opal` Issue #393 (`6d0d2710` vs `a582724a`) for Release 0.2.4

**Verdict:** Do **not** merge `6d0d2710` into 0.2.4 without fixing **two blocking defects** found below (a boundary bug at `obs == largest` that produces finite, normal-looking wrong count residuals without a warning, and an uncaught crash in `opal_osa()` when all active bins in a stream fail numerical integration). In addition, **do include a fix for random-effect CPUE outlier truncation in 0.2.4** (preferring `method = "cdf"`, or `ytol = 50` if `1e-5`-level continuity of ordinary CPUE residuals with 0.2.3 is required; see the CPUE section below).

The core mathematical redesign of #393—sequential binomial and beta-binomial conditionals with fixed sample size, exact unit-step evaluation (`adaptive = FALSE`), impossible-count log-penalty (`-1e6`), and sequential logit-Beta densities integrated on $(-\infty, \infty)$ without spline interpolation for the Dirichlet—is **statistically sound** and fixes the silent miscalibration present in `a582724a` (where 15-bin multinomial, Dirichlet, and Dirichlet-multinomial random-effect residuals missed exact CDF intervals by up to `0.131`, `Inf` with 16 failures, and `0.022`, respectively). None of the five intended design decisions is statistically wrong.

---

## Findings

### Blocking

#### 1. [R/opal-residuals.R:308](R/opal-residuals.R) — Discrete count residuals are finite and wrong (with no warning) whenever an observed bin count equals `largest`
- **Status:** **Verified** (reproduced on both `multinomial` and `Dirichlet-multinomial` fits; fix verified).
- **Concrete input and what happens:**
  Take `opal_example_inputs("multinomial", seed = 712)` (or `"Dirichlet-multinomial"` with `log_lf_tau = log(20)`), set `log_sigma_r = log(1e-6)` with `random = "rdev_y"`, and set all LF sample sizes to `1` fish (`lf_n_fi = list(rep(1, 12), rep(1, 12))`) with row 1 `c(1, 0, 0)` and row 2 `c(0, 1, 0)` (`seed = 42`):
  - **Row 1, bin 1** (`observed = 1` of `1`, `predicted = 0.1395`): the exact quantile residual must lie in $\Phi^{-1}([0.8605, 1]) = [1.0826, +\infty)$, but `opal_osa()` returns **`0.8076`** ($\Phi(z) = 0.7903$, outside support, no warning).
  - **Row 2, bin 2** (`observed = 1` of `1` fish left, conditional `prob = 0.5033`): the exact quantile residual must lie in $\Phi^{-1}([0.4967, 1]) = [-0.0083, +\infty)$, but `opal_osa()` returns **`-0.4520`** ($\Phi(z) = 0.3256$).
  - The defect is **not** limited to 1-fish samples: with `N = 5` across all rows (`Dirichlet-multinomial`, `log_lf_tau = log(30)`), row 2 `c(0, 5, 0)` (`5` of `5` remaining fish in bin 2!) gets a **negative** residual **`-0.3954`** instead of the exact **`+1.4286`** (for `multinomial`, **`1.7260`** instead of **`2.3557`**). Any bin in the largest sample of a stream that holds all `largest` fish (e.g. `c(120, 0, 0)` or `c(0, 120, 0)` when all samples have `N = 120`) triggers this bug.
- **Root cause:**
  `.opal_osa_composition()` passes `range = c(0, largest)` to `RTMB::oneStepPredict()`. Inside `TMB::tmbprofile()`, when `that == obs[index] == largest == parm.range[2]`, the first upward step (`xnext + that = largest + 1 > parm.range[2]`) breaks out of `evalAlongLine(h = 1)` immediately without evaluating `largest + 1`. Thus `spline.range[2]` equals `obs[index]`. Then `TMB::oneStepPredict()` computes the upper tail `F2` over `(obs[index] + 1):spline.range[2]`, which in R evaluates `(largest + 1):largest` = `c(largest + 1, largest)`—a **2-element descending sequence** that (1) adds `obs[index]` itself (`exp(0) = 1`) into the strict upper tail $P(Y > y_{\text{obs}})$ and (2) linearly extrapolates the cubic spline to `largest + 1` instead of evaluating `.opal_dcounts_osa()`'s `impossible = -1e6` penalty. Thus `F2 >= 1` instead of `0`, biassing `Fx = F1 / (F1 + F2)` strongly downward. Existing tests in [tests/testthat/test-osa-random-effects.R:217](tests/testthat/test-osa-random-effects.R) missed this because `sizes <- c(3, 400, 150, 1)` paired the `1`-fish sample with `largest = 400`.
- **Suggested fix:**
  In [R/opal-residuals.R:308](R/opal-residuals.R), extend the upper bound of `range` by 1 so `tmbprofile()` always takes one step past `largest` and hits `impossible = -1e6`:
  ```r
  args <- c(args, list(range = c(0, largest + 1), adaptive = FALSE, ytol = 50, maxit = largest + 1))
  ```
  (`maxit = largest + 1` remains sufficient because starting from `that >= 0` needs at most `largest + 1` upward unit steps to reach `largest + 1`, and at most `largest` downward unit steps to reach `0`.) Verified in-process: row 2 bin 2 for `N = 5` moves from `-0.3954` to the exact `+1.4286` (DM) and from `1.7260` to `+2.3557` (multinomial). Add an all-`N = 1` test and an `obs == largest` multi-fish test to [tests/testthat/test-osa-random-effects.R](tests/testthat/test-osa-random-effects.R).

---

#### 2. [R/opal-residuals.R:310](R/opal-residuals.R) (and [:327-329](R/opal-residuals.R)) — Uncaught error ``Error in pred$nlcdf.lower : $ operator is invalid for atomic vectors`` crashes `opal_osa()` when all active bins in a stream fail numerical integration
- **Status:** **Verified** (reproduced end-to-end on a converged `opal_fit()` object).
- **Concrete input and what happens:**
  Fit `opal_example_inputs("Dirichlet", seed = 712)` with `random = "rdev_y"`, `cpue_switch = 0L`, `wf_switch = 0L`, and 2 LF rows using a 2-bin scheme `lf_rebin_s = list(rbind(c(0, 0, 0), c(1, 1, 1)))` (`lf_n_fi = list(c(120, 120))`), so bin 1 receives only `lf_addtocomp = 1e-8` (concentration $\alpha_1 \approx 1.2 \times 10^{-6} < 10^{-4}$, the exact regime of Intended Decision #3). `opal_fit()` converges cleanly (`convergence = 0`), but `opal_osa(x)` **aborts with an uncaught error** instead of returning `NA` with `include = FALSE` and `reason = "non-finite residual"`:
  ```
  Error in pred$nlcdf.lower : $ operator is invalid for atomic vectors
  ```
  The same crash occurs whenever a stream has a single active bin/row (`length(subset) == 1L`, e.g. one 2-bin composition sample, one 1-fish sample `c(1, 0, 0)`, or one CPUE row) whose `oneStepGeneric` integration or slice fails, or whenever all `subset` elements in a stream return `NaN`.
- **Root cause:**
  Inside `TMB::oneStepPredict()`, `oneStepGeneric(k)` wraps its body in `try(...)` and returns scalar `NaN` (length 1, unnamed) on error, whereas a successful evaluation returns a length-4 vector `c(nll = ..., nlcdf.lower = ..., nlcdf.upper = ..., mean = ...)`. When at least one element of `subset` succeeds, `do.call("rbind", ...)` recycles `NaN` to 4 columns and `as.data.frame(pred)[ord, ]` stays a data frame. When **every** element of `subset` fails (including any single-element `subset` that fails), `do.call("rbind", ...)` produces an `m x 1` matrix; `as.data.frame(pred)[ord, ]` (missing `drop = FALSE` in TMB) drops the 1-column data frame to an atomic vector of `NaN`s, and `pred$nlcdf.lower` throws `$ operator is invalid for atomic vectors`.
- **Suggested fix:**
  Because this error inside `TMB::oneStepPredict()`'s `applyMethod()` occurs if and only if *every* element of `subset` already evaluated to `NaN`, catch it around `RTMB::oneStepPredict()` in `.opal_osa_composition()` ([R/opal-residuals.R:310](R/opal-residuals.R)) and the CPUE call ([R/opal-residuals.R:327-329](R/opal-residuals.R)) and return `rep(NaN, length(subset))`:
  ```r
  tryCatch(
    do.call(RTMB::oneStepPredict, args)$residual,
    error = function(e) {
      if (grepl("\\$ operator is invalid for atomic vectors", conditionMessage(e))) {
        return(rep(NaN, length(subset)))
      }
      stop(e)
    }
  )
  ```
  Downstream lines ([R/opal-residuals.R:333-335](R/opal-residuals.R), [:390-393](R/opal-residuals.R)) then mark all affected rows `NA` with `include = FALSE`, `reason = "non-finite residual"`, and emit the standard warning.

---

### Should-Fix

#### 3. [R/opal-residuals.R:220-228](R/opal-residuals.R) and [man/opal_osa.Rd:64-71](man/opal_osa.Rd) — `?opal_osa` misstates Dirichlet tail behaviour and omits Dirichlet's sample-size-independent quadrature cost
- **Status:** **Verified**.
- **Concrete input and what happens:**
  `?opal_osa` currently states:
  > *"In random-effect models each count is compared with the whole numbers from 0 to the fish left in its sample. ... RTMB evaluates the model for each of these numbers, unless its probability is negligible, so the time grows with the sample sizes and can be hours for a large model. RTMB gives no finite value for a residual above about 8 (reason `"non-finite residual"`), and one below about -9 can be more extreme than shown."*
  Two discrepancies with actual behaviour:
  1. **Lower-tail behaviour of Dirichlet vs counts:**
     - For **counts** (`multinomial` / `Dirichlet-multinomial`), `tmbprofile(ytol = 50)` indeed blanks above $\Phi^{-1}(1 - 2^{-53}) \approx 8.21$ and cuts off extreme negative values near `-9.8`: for `Binomial(200, 0.5)` (`sigma_r = 1e-6`), `q = 38` (exact `[-9.173, -9.014]`) gives `-9.039`, whereas `q = 30` (exact `[-10.479, -10.313]`) gives `-9.802` and `q = 0` (exact `<= -16.426`) gives `-9.820`.
     - For **Dirichlet** (`splineApprox = FALSE`, `range = c(-Inf, Inf)`), lower-tail residuals are **never** cut off to a less-extreme finite number; instead, **both** tails become blank (`NaN` -> `"non-finite residual"`) symmetrically beyond about `±7.25` to `±7.5`. Specifically, for `Beta(100, 100)` (`theta = 200`, `p = c(0.5, 0.25, 0.25)`), `exact_z = ±7.25` gives `-7.2500` and `+7.2501`, while `exact_z = ±7.50, ±8.0, -9.0, -10.0, -15.0` all fail `stats::integrate()` (`"maximum number of subdivisions reached"`) and return `NaN` (`"non-finite residual"`). (Also, as noted in Intended Decision #3, bins with concentration $\alpha \lesssim 10^{-4}$—specifically $\alpha \le 10^{-5}$ in our sweep—also blank via `NaN`, never returning a wrong finite number.)
  2. **Runtime of Dirichlet:**
     Help explains slowness only through sample-size summation for counts. For Dirichlet, `splineApprox = FALSE` runs three adaptive `stats::integrate()` quadrature loops over the Laplace objective per bin regardless of sample size. On `opal_example_inputs("Dirichlet")` (`N = 120`, 12 random `rdev_y`), LF-only (48 bins + 48 CPUE) jumped from **`9.97 s`** (`a582724a`) to **`86.55 s`** (`6d0d2710`, **8.7x** total and **~52x** on the composition step), and LF + WF (96 bins) took **`134.59 s`** vs **`15.24 s`** (multinomial) and **`35.50 s`** (Dirichlet-multinomial).
- **Suggested fix:**
  Distinguish counts from proportions in [R/opal-residuals.R:220-228](R/opal-residuals.R) and regenerate [man/opal_osa.Rd](man/opal_osa.Rd): state that count runtime scales with sample size (blank above ~8, cut off below ~-9.5), whereas Dirichlet integrates each logit-share density numerically on $(-\infty, \infty)$ without interpolation (costly even at moderate sample sizes, and blank with `"non-finite residual"` beyond about `±7.5` in either tail or when a bin's concentration is below about `1e-4`).

---

#### 4. [tests/testthat/test-osa-random-effects.R:47, 203-214](tests/testthat/test-osa-random-effects.R) and [R/osa-distributions.R:19, 78](R/osa-distributions.R) — Two targeted mutations (`round()` vs `floor(x + 0.5)`, and ignoring `attr(x@keep, "ord")`) pass the entire test suite undetected
- **Status:** **Verified** (8 mutations tested in isolated subprocesses against `test-osa-random-effects.R` and `test-osa-residuals.R`).
- **Concrete mutations and what happens:**
  Six mutations were caught (`adaptive = TRUE` / `range = c(0, Inf)` on counts; `splineApprox = TRUE` / `range = c(0, 1)` on Dirichlet; `total <- sum(x@x)` instead of fixed `size`; omitting `impossible * (1 - possible)` above `total`; omitting count rounding altogether in `.opal_osa_composition()`; reversing bin conditioning order `n:1`). However, **two mutations passed both test files completely**:
  1. **Half-up `.5` rounding (`3b_rounding_bankers_round`):** Replacing `floor(counts + 0.5)` with R's round-to-even `round(counts)` in [R/opal-residuals.R:303](R/opal-residuals.R) passes all tests, despite `?opal_osa` explicitly specifying `floor(count + 0.5)`. Why: `osa_random_object(1L, fractional = TRUE)` ([test-osa-random-effects.R:47](tests/testthat/test-osa-random-effects.R)) uses offsets `c(-0.4, 0.3, 0.1, -0.2)` and `0.2` (none is `.5`), and [test-osa-residuals.R:118](tests/testthat/test-osa-residuals.R) mocks `oneStepPredict()` on the latent path (with `.25` offsets).
  2. **Ignoring `attr(x@keep, "ord")` (`4b_bin_order_ignore_ord_attr`):** Deleting `order <- order(attr(x@keep, "ord"))` and the permutation of `x` and `weight`/`alpha` in both `.opal_dcounts_osa()` ([R/osa-distributions.R:19-21](R/osa-distributions.R)) and `.opal_ddirichlet()` ([R/osa-distributions.R:78-80](R/osa-distributions.R)) passes all tests, because every test passes `subset` in ascending within-sample bin order so `order(attr(x@keep, "ord"))` is always `1:n`.
- **Suggested fix:**
  1. Include an even-integer `+ 0.5` count (e.g. `2.5`, where `floor(2.5 + 0.5) == 3` differs from `round(2.5) == 2`) in `osa_random_object(1L, fractional = TRUE)` (ensuring `get_length_like()`'s `size` and `.opal_osa_composition()`'s `counts` both exercise `.5`).
  2. In [tests/testthat/test-osa-random-effects.R:276-291](tests/testthat/test-osa-random-effects.R) (and for `.opal_ddirichlet()`), add a check with a non-identity `attr(x@keep, "ord") <- c(1, 0, 2)` (or `RTMB::oneStepPredict(..., subset = c(2L, 1L))`) so `ord` permutation is directly tested.

---

### Nit

#### 5. [R/opal-residuals.R:310](R/opal-residuals.R) — Raw `Error in integrate(...)` messages print to `stderr` when Dirichlet bins blank
- **Status:** **Verified**.
- **Concrete input and what happens:**
  On any Dirichlet bin with concentration $\alpha \le 10^{-5}$ or $|z| \ge 7.5$ (e.g. `toy_osa` with `p1 = 1e-6, theta = 10`), `TMB::oneStepPredict()` executes `try({ ... integrate(...) ... })` without `silent = TRUE`, printing `Error in integrate(...) : roundoff error is detected in the extrapolation table` or `the integral is probably divergent` to `stderr()` before `opal_osa()` emits its own warning.
- **Suggested fix:**
  Temporarily set `old_opt <- options(show.error.messages = FALSE); on.exit(options(old_opt), add = TRUE)` around `do.call(RTMB::oneStepPredict, args)` in `.opal_osa_composition()` (with `tryCatch` re-signalling any real R error after restoring options).

#### 6. [R/osa-distributions.R:74-77](R/osa-distributions.R) — `.opal_ddirichlet()` lacks the `log = TRUE` and `ncol(x@keep) == 1L` checks of `.opal_ddirmult()`
- **Status:** **Plausible** (internal helper; not reachable through `opal_osa()`).
- **Concrete input and what happens:**
  Calling `.opal_ddirichlet(x_osa, alpha, log = FALSE)` while `.opal_osa_scale$logit` is `TRUE` (or with `method = "cdf"` where `ncol(x@keep) == 3L`) would return an unexponentiated log-density or silently ignore CDF indicator columns, unlike `.opal_ddirmult()` ([R/osa-distributions.R:36-37](R/osa-distributions.R)) and `.opal_dmultinom()` ([:43](R/osa-distributions.R)).
- **Suggested fix:**
  Add `if (!isTRUE(log)) stop("OSA requires log densities.")` and `if (ncol(x@keep) != 1L) stop("Dirichlet OSA requires method = 'oneStepGeneric'.")` at [R/osa-distributions.R:77](R/osa-distributions.R).

#### 7. [NEWS.md:129-130](NEWS.md) — Wording on what was wrong with Dirichlet in `< 0.2.4`
- **Status:** **Verified**.
- **Concrete text and what happens:**
  `NEWS.md` says *"Counts were compared with a range that did not stop at the fish left in the sample, and with interpolated probabilities. They are now compared with every whole number from 0 to the fish left. The Dirichlet had the same faults with proportions."* Before `6d0d2710`, `get_length_like()` / `get_weight_like()` called `RTMBdist::ddirichlet()` directly without sequential beta factorization (`x_i / sum(x_{i:k})`), so varying a single bin broke the simplex constraint and caused 16 non-finite failures on `osa_random_object(2L)` (more than just range/interpolation).
- **Suggested fix:**
  Clarify as: *"The Dirichlet was not split into sequential shares of the remaining proportion and used interpolated probabilities on `[0, 1]`; it now integrates the logit of each bin's remaining share."*

---

## Design Questions (Non-Blocking)

1. **Unneeded `mean` integral in `TMB::oneStepPredict()` for Dirichlet ([R/opal-residuals.R:300](R/opal-residuals.R)):**
   With `method = "oneStepGeneric", splineApprox = FALSE, range = c(-Inf, Inf)`, `TMB::oneStepPredict()` runs three `stats::integrate()` calls per bin: `F1` on $(-\infty, z_{\text{obs}}]$, `F2` on $[z_{\text{obs}}, \infty)$, and `mean` on $(-\infty, \infty)$ with integrand $x \exp(-(f(x) - \text{nll}))$. `opal_osa()` discards `mean`, yet `mean` adds ~33–50% to Dirichlet's runtime and is the sole integral that fails at $\alpha = 10^{-5}$ (`exact_z` = `2.45`–`3.70`) and at $|z| \in [7.5, 8.2]$. Worth considering for the new engine whether sequential `RTMB::dbeta` with `method = "cdf"` (if accurate for small $\alpha$) or bypassing `mean` can cut Dirichlet's cost by an order of magnitude.
2. **Wall-clock multiplier vs Intended Decision #4 (`~1.6x`):**
   On small samples (`osa_random_object`, sizes `4, 60, 20, 35`), total time across all three families is **1.75x** (`14.53 s` -> `25.49 s`), and count families alone are faster (`3.30 s` -> `3.04 s`; `4.80 s` -> `2.17 s`) because `impossible = -1e6` stops `tmbprofile()` right above `total`. However, at `N = 120` (`opal_example_inputs()`), `opal_osa()` takes **2.6x** for multinomial (`12.65 s` -> `33.26 s`), **3.6x** for Dirichlet-multinomial (`15.58 s` -> `56.27 s`), and **8.7x** for Dirichlet LF-only (`9.97 s` -> `86.55 s`). On Opakapaka with 43 random `rdev_y` (82 LF rows, sample sizes `24`–`755`, `1,197` active LF bins), retaping the 43-D sparse Hessian plus unit-step count evaluation runs into tens of minutes. Under the project rule (*statistical correctness before computational gains*), this is acceptable because `?opal_osa` explicitly warns that large models can take hours.
3. **Intended Decision #5 (mid-slice inner Newton failure in `opal` models):**
   Confirmed in `TMB::tmbprofile()`'s source that if `newobj$fn()` returned `NaN` part-way along a discrete slice (`splineApprox = TRUE`), `tmbprofile()` would break early, `splinefun()` would drop the `NaN` knot, and `oneStepGeneric()` would sum over the truncated `range(slice[[1]])`, yielding a finite wrong value without warning. We tried systematically to provoke this in valid `opal` models—high catch multipliers (`2x`–`15x`), depleted `B0` scans (`500`–`90,000`), narrow growth CVs (`0.01`–`0.08`), sharp age-1 selectivity, `lf_addtocomp = 0`, sample sizes up to `2,000`, and $\sigma_R \in [0.8, 1.4]$. Every configuration extreme enough to break inner Newton already failed `opal_build()`'s start check or `opal_attach_fit()`'s objective reproduction check; across all fits that converged and passed `opal_check()`, instrumented `TMB::tmbprofile()` recorded **`0` mid-slice `NaN`s**. We could not make Intended Decision #5 fail on a valid `opal` 0.2.4 model.

---

## Evaluation of the Second Fix (Review Area 8): Random-Effect CPUE (`cpue_log_obs`) Outlier Residuals

### 1. Reproduction on `HEAD` ([R/opal-residuals.R:327-329](R/opal-residuals.R), default `ytol = 10`)
Verified on `opal_example_inputs()` (`random = "rdev_y"`), both with nearly zero random-effect variance (`sigma_r = 1e-6`, where exact lognormal residuals are known analytically) and with strong random recruitment (`sigma_r = 0.8`, checked against independent 4,001-point quadrature of `opal_model()`). On `HEAD`, `opal_osa()` emits **no warning** and returns severely truncated, non-monotonic values near `±3.3` to `±4.0` for all outliers $|z| \ge 4$:

| Exact $z$ ($\sigma_R = 10^{-6}$) | `HEAD` (default `ytol = 10`) | Proposed `ytol = 50` | `splineApprox = FALSE` | Alternative `method = "cdf"` |
|---:|---:|---:|---:|---:|
| `-10.50` | *(~ -3.95)* | `-9.20309` *(cut off)* | *(exact)* | `-10.50000` |
| `-10.00` | `-3.95210` | `-9.45620` *(cut off)* | `-10.00000` | `-10.00000` |
| `-9.50` | *(~ -3.96)* | `-9.44856` *(cut off)* | *(exact)* | `-9.50000` |
| `-9.25` | *(~ -3.96)* | `-9.24999` | *(exact)* | `-9.25000` |
| `-8.00` | `-3.69466` | `-8.00000` | `-8.00000` | `-8.00000` |
| `-6.00` | `-3.32445` | `-6.00000` | `-6.00000` | `-6.00000` |
| `-5.00` | `-3.83869` | `-5.00000` | `-5.00000` | `-5.00000` |
| `-3.00` to `+3.00` | exact to `7.6e-6` | exact to `8.0e-11` | exact to `8.0e-11` | exact to `8.0e-11` |
| `+5.00` | `+3.83869` | `+5.00000` | `+5.00000` | `+5.00000` |
| `+6.00` | `+3.32445` | `+6.00000` | `+6.00000` | `+6.00000` |
| `+7.50` | *(~ +3.5)* | `+7.49973` | `+7.49973` | `+7.49973` |
| `+8.00` | `+3.69466` | `+7.99157` | `+7.99157` | `+7.99157` |
| `+8.25` .. `+10.0` | `+3.84` .. `+3.96` | `Inf` $\to$ `NA` (blank) | `Inf` $\to$ `NA` (blank) | `NaN` $\to$ `NA` (blank) |

With strong random recruitment ($\sigma_R = 0.8$, 1D active `rdev_y[2]` vs 4,001-point quadrature):
- Exact quadrature `+6.0227` and `-6.6847` come out on `HEAD` as **`+3.2981`** and **`-3.2751`** with no warning.
- Both `ytol = 50` (`+6.0264`, `-6.6815`) and `method = "cdf"` (`+6.0263`, `-6.6814`) match exact quadrature to **`0.003`–`0.004`** (pure Laplace error).

### 2. Answers on `ytol = 50`
- **Which values become exact:** Residuals from **`-9.25` to `+8.00`** (at `+8.00`, IEEE-754 cancellation in `1 / (1 + exp(nlcdf.lower - nlcdf.upper))` leaves `7.9916`; up to `+7.50` it is within `3e-4`).
- **From where are they blank (and where cut off):** Above **`+8.21`** ($\Phi^{-1}(1 - 2^{-53}) = 8.2095$), `oneStepPredict()` returns `Inf`, which `opal_osa()` turns into `NA` (`include = FALSE, reason = "non-finite residual"`) with a warning. Below **`-9.25`**, however, `ytol = 50` is **not** blank: it silently cuts off around **`-9.2` to `-9.46`** (same behaviour as count compositions).
- **Do ordinary residuals stay the same:** Yes, to **`7.6e-6`–`8.3e-6`** (`max |z_ytol50 - z_default| = 8.30e-6` across all 48 CPUE observations of `opal_example_inputs()` with 12 active random `rdev_y`, and `2.00e-6` vs `splineApprox = FALSE`).
- **Time cost:** **3.8x slower** on the CPUE step (`8.50 s` median $\to$ **`32.39 s`** median across 3 runs on the 48 CPUE observations of `opal_example_inputs()`), because `tmbprofile()` marches out to $\Delta\text{NLL} = 50$ ($\pm 10\sigma$) on both sides of *every* CPUE observation.

### 3. Is there a better cure?
**Yes: `method = "cdf"`** (`RTMB::oneStepPredict(obj, observation.name = "cpue_log_obs", method = "cdf", discrete = FALSE, subset = which(include), seed = NULL, trace = FALSE)`).
- `get_cpue_like()` ([R/likelihoods.R:98](R/likelihoods.R)) uses `RTMB::dnorm()`, whose S4 `"osa"` method natively provides exact C++ log-normal-CDF indicators (`nlcdf.lower`, `nlcdf.upper`). Because $\Phi(z)$ and $1 - \Phi(z)$ are strictly log-concave on $(-\infty, \infty)$, Laplace integration of the conditional CDF requires **only 3 inner solves per CPUE observation** instead of ~25–60 profile evaluations:
  - **Accuracy:** Exact all the way down to **`-37.5`** in the lower tail (no `-9.45` cutoff!) and up to **`+8.00`** in the upper tail (`NaN` $\to$ blank with warning above `+8.21`), and matches exact quadrature at $\sigma_R = 0.8$ just as closely as `ytol = 50` (`max diff = 2.22e-4` across the 48 ordinary CPUE rows of `opal_example_inputs()`, which is pure difference between two valid Laplace approximations). Moreover, `cdf` always returns a 3-element named vector, so it is immune to Finding 2's 1-column `as.data.frame` crash.
  - **Speed:** **`0.53 s` median** on `opal_example_inputs()` (48 CPUE rows)—**16x faster** than current `HEAD` (`8.50 s`) and **61x faster** than `ytol = 50` (`32.39 s`).

### 4. Plain recommendation for Release 0.2.4
**Put a CPUE fix into 0.2.4—do not ship 0.2.4 with `HEAD`'s `ytol = 10` CPUE truncation.** Silently compressing a `6 SD` or `8 SD` index outlier to `3.3`–`3.7` without warning violates the project's statistical-correctness rule on the primary index diagnostic, and [NEWS.md:125-126](NEWS.md) would otherwise reassure users that random-effect index residuals need not be recomputed when outliers were in fact wrong.
- **First choice:** Switch `cpue_log_obs` to **`method = "cdf"`** (faster by `16x`, exact on both tails, no spline/`ytol` tuning) and update `NEWS.md` to note that random-effect CPUE residuals also change (~`2e-4` for ordinary points; outliers above ~`4` were previously truncated near `3.3`–`4.0`).
- **Second choice:** If keeping ordinary random-effect CPUE residuals within `1e-5` of 0.2.3 is required for a maintenance point release, **add `ytol = 50`** (plus the Finding 2 `tryCatch` guard) and note in `?opal_osa` and `NEWS.md` that CPUE outliers in random-effect fits were previously cut off above ~`4` and now match exact values in `[-9.25, +8]`, blanking above ~`8.2` and cutting off below ~`-9.5`.

---

## Summary of Clean Checks, Unrun Items, and Environment

### Checked and Found Clean
- **Exact sequential distributions (Review Area 1, outside the `obs == largest` boundary of Finding 1):** Verified against an independent first-principles Binomial / Beta-Binomial / Beta evaluator (without using `.opal_composition_pit()` or `opal` test helpers) across all three likelihoods with $\sigma_R = 10^{-6}$:
  - Empty first, middle, and last bins, plus exhausted suffix bins (`reason = "exhausted counts"`, `include = FALSE`) and final bin (`reason = "constrained final bin"`, `include = FALSE`).
  - Samples of 1 fish when `< largest`, samples of thousands (`N = 2,500`, `3,000`, and Dirichlet $\theta$ up to `50,000`), and mixed sample sizes (`1, 12, 40, 500, 2500, 3000`) in one fit (`max_err_u <= 3.7e-23` for counts; `max_err_z < 1e-3` for Dirichlet away from the `8.21` machine ceiling).
  - Fractional multinomial counts: half-up `floor(x + 0.5)` rounding, rows whose fractional counts all round to `0` (`c(0.2, 0.2, 0.2)` $\to$ `"exhausted counts"`), single rounding message per `opal_osa()` call, unrounded `observed` column preserved in output, and verified with $\sigma_R = 0.8$ that while LF is rounded for LF OSA, WF remains unrounded as fitted (`max |diff| = 0.0369` vs pre-rounded WF).
  - Multiple fisheries with different `minbin`/`maxbin`, custom `prep_lf_data()` uneven bin schemes (`lf_scheme`), interleaved fishery input row order (Fishery 2 before Fishery 1), LF + WF together, and `lambda = 0` fisheries (`include = FALSE, reason = "lambda = 0"` without disturbing active fisheries).
  - `lf_addtocomp = 0` with zero predicted bin probabilities: `opal_build()` rejects AD `0 * log(0)` (`NaN` gradient) before `opal_osa()` can run.
- **Real random effects (Review Area 2):**
  - Fitted `opal_example_inputs()` with 12 random `rdev_y` (`bias_adj_y = 1`) across all three families (`failures = 0`).
  - Checked `opal_osa()` on `opal_obj` models with active random `rdev_y` ($\sigma_R = 0.6$–$1.0$, where random effects shift predictive CDFs by `0.225`–`0.303` relative to fixed `rdev_y = 0`) against our own 1,001–4,001-point numerical quadrature of `opal_model()`: max distance outside independent quadrature bounds was **`0.000`** (multinomial), **`0.000`** (Dirichlet-multinomial), and **`4.23e-4`** (Dirichlet Laplace error).
  - Simulation calibration via `opal_rtmb(x)$simulate()` on `opal_example_inputs()` with 12 random `rdev_y` ($\sigma_R = 0.4$), both at true parameters and refitted MLEs:
    - Multinomial: `mean = 0.0199` (`SE = 0.0295`), `sd = 0.9909` (`SE = 0.0208`), KS `p = 0.223` (`n = 1,152`); refitted `mean = 0.0126`, `sd = 0.9944`, KS `p = 0.639` (`n = 576`).
    - Dirichlet: `mean = 0.0526` (`SE = 0.0589`), `sd = 0.9429` (`SE = 0.0417`), KS `p = 0.755` (`n = 288`); refitted `mean = 0.0473`, `sd = 0.9424`, KS `p = 0.788` (`n = 288`).
    - Dirichlet-multinomial: `mean = 0.0166` (`SE = 0.0295`), `sd = 0.9982` (`SE = 0.0208`), KS `p = 0.681` (`n = 1,152`); refitted `mean = 0.0451`, `sd = 1.0068`, KS `p = 0.272` (`n = 576`).
- **Bit-identical invariance outside random-effect composition OSA (Review Area 3):**
  - Compared `a582724a` (`lib-base`) and `6d0d2710` (`lib-head`) in separate R subprocesses via `identical(serialize(x, NULL), serialize(y, NULL))`: unfitted and fitted objectives (`fn`), gradients (`gr`), `REPORT()` outputs, `nlminb` optima (`opt$par`, `opt$objective`, `last_par_best`), `simulate()` draws, CPUE OSA residuals (both fixed- and random-effect), and all fixed-effect OSA residuals (all 3 families + bundled `opaka_quickstart_fit.rds`) are **bit-identical**.
  - `.opal_osa_scale$logit` is restored via `on.exit()` (`FALSE` after `opal_osa()`), and `opal_globals()` exports `.opal_ddirichlet` for MCMC workers ([R/model.R:77](R/model.R)).
- **Stored fits and line endings on Windows (Review Area 4):**
  - Installed `v0.2.3`, `a582724a`, and `6d0d2710` from both pure-LF and pure-CRLF source trees on Windows into 6 isolated libraries, saved both `opal_obj` (`opal_save()`) and legacy `opal_fit` (`save_opal_fit()`) files from `v0.2.3` (LF & CRLF, signature `aa398708a97d185c3bed357074a7b8bc`) and `a582724a` (LF & CRLF, signature `4b96f17387d3a12be2fff771344c4d7f`), and read all of them under both `head_lf` and `head_crlf` (`rebuild = FALSE`, `rebuild = TRUE`, and `read_opal_fit()`): **zero model-code / checksum warnings**. [tests/testthat/test-model-signature.R](tests/testthat/test-model-signature.R) (which also tests Linux LF `assessment_example.rds`) passed all 20 expectations.
- **Seed determinism and RNG restoration (Review Area 5):**
  - Same `seed` reproduces identical residuals; different seeds differ on discrete families; caller's `.Random.seed` is restored bit-identically when previously set and remains absent (`exists(".Random.seed") == FALSE`) when previously unset; `seed = NULL` advances `.Random.seed`.
  - Existing suites `test-osa-random-effects.R`, `test-osa-residuals.R`, `test-spec-349-osa-include.R`, and `test-model-signature.R` all pass on `6d0d2710`.

### Not Run
- Full 1,197-bin `opal_osa()` completion on Opakapaka with 43 random `rdev_y` and full 26,435-bin IO YFT random-effect `opal_osa()` (cancelled the Opakapaka full probe after >9.5 min of 43-D `spHess` retaping/profiling; verified timing and scaling on `opal_example_inputs()` and `osa_random_object()` instead).
- Full `R CMD check` / non-OSA package-wide `devtools::test()` and `OPAL_SELFTEST` simulation suite, and hosted Ubuntu `benchmark.yaml` Valgrind / A/B workflows.
- Any pull request text, GitHub issue #393 thread, or external devlog notes (intentionally unread per instructions to keep findings independent).

### System and R Version
- **OS & CPU:** Windows 10 x64 (build 26100), `x86_64-w64-mingw32`, Intel Core Ultra 9 185H
- **R:** `R version 4.6.2 (2026-10-29 ucrt)` (`%USERPROFILE%\AppData\Local\Programs\R\R-4.6.2`)
- **Key packages:** `RTMB 3.0`, `TMB 1.9.27`, `RTMBdist 1.2.1`, `Matrix 1.7-6`, `SparseNUTS 1.0.2`, `testthat 3.3.2`
- **Repository state:** `opal-review-393` detached at `6d0d2710` (compared against `a582724a` and `v0.2.3` `898a3853`), clean working tree.
