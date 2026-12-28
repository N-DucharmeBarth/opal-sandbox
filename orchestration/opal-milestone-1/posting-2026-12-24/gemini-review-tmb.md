# Technical Review of `kaskr/adcomp` Bug Report Draft

Reviewed draft: `orchestration/opal-milestone-1/posting-2026-12-24/issue-tmb.md` (`ref = claude/opal-milestone-1-orchestrator`).  
Primary check environment: **R 4.6.2**, **TMB 1.9.25**, **RTMB 2.0** (in an isolated temporary library), plus cross-checks against current CRAN (**TMB 1.9.27**, **RTMB 3.0**) and `kaskr/adcomp` / `kaskr/RTMB` `master` as of 2026-12-24.

---

## Ranked Findings

### Must Change Before Posting

#### M1. Example 2's stated cause (*"chosen because its inner problem is awkward: two modes"*) is false — the `NaN` at 9 is an IEEE-754 `0 * (-Inf)` Hessian underflow on the *disabled* second observation, and `1.547` is itself far from the true residual (`1.305`)

- **What we ran:**
  1. Instrumented `oneStepGeneric()` and replayed the `evalAlongLine()` walk for observation 1 (`k = 1`, where `_RTMB_keep_ = c(1, 0)`) with `newobj$env$inner.control$trace <- TRUE`, then inspected `newobj$env$f(..., order = 0)`, `order = 1`, and `newobj$env$spHess(..., random = TRUE)` at the point where `y[1] = 9` returns `NaN`.
  2. Ran the **exact same two-mode model** with a single observation (`y <- 3`, `u = 1`) and with a slightly shifted prior (`y <- c(3, 3)`, `dnorm(p$u, 1e-5, 1)`).
  3. Computed the exact marginal predictive distribution of \(Y_1\) without `oneStepPredict()`: since \(u_1 \sim \mathcal{N}(0,1)\), \(u_1^2 \sim \chi^2_1 = \text{Gamma}(\text{shape}=1/2, \text{scale}=2)\), so \(Y_1 \sim \text{NegBin}(\text{size}=1/2, \text{prob}=1/3)\) in closed form (confirmed against `integrate()` quadrature to `2.2e-16`), and compared it with analytical 1-mode and 2-mode Laplace approximations.
  4. Checked observation 2 (`$residual[2]`) on the same `oneStepPredict()` call.

- **What we got:**
  - **Why `y[1] = 9` is `NaN`:** For observation 1 (`y[1] = 9`), the inner objective in \(u_1\) is \(\frac{3}{2}u_1^2 - 9\log(u_1^2)\), whose Hessian \(3 + 18/u_1^2 > 3\) is strictly positive definite everywhere on \(u_1 \neq 0\). Inner Newton **succeeds** and converges to the exact mode \(u_1^* = \sqrt{6} = 2.449490\) (`grad[1] = -8.88e-16`, `spHess[1, 1] = 6`).  
    Meanwhile, observation 2 (`y[2] = 3`) is disabled via `dGenericOSA`: `dpois(3, u[2]^2, log = TRUE) * keep[2]` with `keep[2] = 0`. With `y[2]` disabled, `u[2]`'s objective is just the prior \(\frac{1}{2}u_2^2\) (mode `0`). Because `evalAlongLine()` sets `random.start <- expression(last.par[random])`, damped Newton shrinks `u[2]` by \(\approx 10^{-13}\) on each slice step (`3, 4, 4.5, 5, ..., 8.5, 9`), reaching `u[2] = 2.051902e-159` at `y[1] = 9`:
    ```text
    u[2]^2 = 4.210304e-318   # nonzero subnormal -> joint f = 7.513869, grad = (-8.88e-16, 2.05e-159)
    u[2]^4 = 0               # underflows to 0 in d^2/d(lambda)^2 log dpois(3, lambda) = -3/lambda^2
    spHess(random = TRUE) = matrix(c(6, 0, 0, NaN), 2, 2)
    ```
    In `spHess[2, 2]`, `(-Inf) * 0` produces `NaN`, so the Laplace log-determinant is `NaN`.
  - **Proof that bimodality is not the cause:**
    - Single observation `y <- 3` (identical two-mode inner problem): 0 `NaN`s, walk continues to `25.5`, residual `= 1.547192`.
    - Two observations `y <- c(3, 3)` with `dnorm(p$u, 1e-5, 1)` (still two modes): `u[2]` converges to `1e-5`, 0 `NaN`s, walk continues to `25.5`, residual `= 1.547185`.
    - Why `range = c(0, 60), splineApprox = FALSE` did not return `NaN` at `9`: without `tmbprofile()`, `random.start` stays `last.par.best[random]` (`u[2] = 1.414e-12`) on every `y` evaluation instead of warm-starting across steps to `10^-159`.
  - **True residual vs `1.547`:**
    | Calculation for `y[1] = 3` (`U[1] = 0.2875775`) | `P(Y1 = 0)` | `Fx` | `px` | `residual[1]` |
    |---|---:|---:|---:|---:|
    | Exact (`dnbinom(k, 0.5, 1/3)` / quadrature) | `0.577350` | `0.9194838` | `0.0534584` | **`1.3053335`** |
    | Analytical 2-mode Laplace (both \(\pm\sqrt{2k/3}\)) | `0.570958` | `0.9197254` | `0.0536012` | `1.3065128` |
    | `oneStepPredict(..., range=c(0,60), splineApprox=FALSE)` (1-mode Laplace) | `0.726891` | `0.9489008` | `0.0341201` | **`1.5471684`** |
    | `oneStepPredict(..., range=c(0,Inf))` (truncated at 9) | — | `0.9518476` | `0.0342260` | **`1.5718298`** |

    Because \(k = 0\) has a **single** Gaussian mode at `0` while every \(k \ge 1\) has **two** symmetric modes \(\pm\sqrt{2k/3}\) of which TMB's Laplace approximation captures only one, `1.547` misses half the probability mass of every \(k \ge 1\) and is off from the true residual (`1.305`) by **`+0.242`** — nearly 10× larger than the `0.025` truncation error! (In addition, observation 1 mutates `newobj$env$last.par.best` to `u[2] = 1.414e-12`, trapping observation 2 at `nll = 132.82`, `px = 9.7e-57`.)

- **Suggested wording:** Keep Example 2 as an unforced case if desired, but state the true mechanism and clarify that `1.547` is the untruncated Laplace value:
  > It can also happen without forcing. Here, while profiling the first observation, warm-starting shrinks `u[2]` (whose observation is multiplied by `keep[2] = 0`) toward its prior mode `0` until `u[2]^4` underflows to `0` at `y[1] = 9`, giving `0 * (-Inf) = NaN` in the Laplace Hessian so the walk stops at 9:
  > ```r
  > ...
  > ```
  > Without early stopping (`range = c(0, 60), splineApprox = FALSE`), the Laplace residual is 1.547 (note the exact non-Laplace residual here is 1.305 because the posterior for `y >= 1` is bimodal).

---

#### M2. The closing paragraph makes three inaccurate claims about support boundaries (`Gamma`, `Binomial`, and whether setting `range` makes the warning go away)

Draft text:
> *"We suggest a warning and not `NaN` in the result, because the walk also ends this way when it correctly reaches the edge of the support: it warns for gamma observations with the default `range`, and for binomial counts with `range = c(0, Inf)`. There the user can set `range`, and the warning goes away."*

- **What we ran:** Tested the proposed warning in a copy of `oneStepPredict()` across `Gamma` (`shape = 0.5, 1, 2, 5`), `Poisson`, `Binomial(20)`, and `Beta` with default `range = c(-Inf, Inf)`, `range = c(0, Inf)`, and exact support `range` (`c(0, 20)`, `c(0, 1)`), including small Gamma observations (`y = c(1e-4, 1.6e-3, 0.5)` with `shape = 2` and `range = c(0, Inf)`).

- **What we got:**
  1. **When `range` is wider than the support, the walk does *not* "correctly reach the edge of the support" — the resulting residuals are corrupted too:**  
     Because `evalAlongLine()` steps *past* the boundary, records `(x_out, NaN)`, and `spline.range <- range(slice[[1]])` includes `x_out`, `oneStepGeneric()` integrates extrapolated spline density **outside the support**:
     - `Gamma(shape = 1)` (`y = c(0.8, 1.5, 2.3)`): with default `range = c(-Inf, Inf)`, the walk stops at `-1.1967` and integrates positive extrapolated density over `[-1.1967, 0]`, giving residuals **`1.80355, 2.27368, 3.11262`** instead of **`0.03338, 0.67637, 1.05618`** (`range = c(0, Inf)`).
     - `Poisson` (`y = c(1, 3, 6)`): with default `range = c(-Inf, Inf)`, the walk stops at `-1` (`Observation 2: integration stopped at -1...`) and sums `grid = -1:obs`, shifting residual 2 from **`0.44614`** (`range = c(0, Inf)`) to **`0.48101`**.
     So warning on out-of-support walks is not a nuisance side-effect on a valid calculation — those residuals are wrong until `range` is set!
  2. **For Binomial counts with `range = c(0, Inf)`, it usually does *not* warn:**  
     For `y = c(4, 10, 18)` (`u ~ N(0, 0.5^2)`) and even `y = c(15, 18)` (`u ~ N(1.5, 0.5^2)`), `range = c(0, Inf)` produces **0 warnings**. Because `dbinom()` evaluates `lgamma(20 - y + 1)` at fractional `y` (`20.25, 20.5, ..., 20.99609`), the NLL rises smoothly past `ytol = 10` before `y` ever reaches `21`. It only warns when a step lands directly on `>= 21` (e.g. `y = c(10, 20)`, where `20 + 1 = 21` warns `stopped at 21`).
  3. **Setting `range = c(0, Inf)` on Gamma does *not* guarantee the warning goes away:**  
     `evalAlongLine()` treats `parm.range` as closed (`xnext + that < parm.range[1]`), whereas `Gamma(shape != 1)` has an **open** boundary at `0` (`dgamma(0, shape = 2, ..., log = TRUE) = -Inf`, which yields `NaN` in Laplace). With `y = c(1e-4, 1.6e-3, 0.5)` and **`range = c(0, Inf)`**, observation 1 steps `1e-4 - 1e-4 = 0` (`0 < 0` is `FALSE`) and **still warns**:
     `Observation 1: integration stopped at 0, where the objective is not finite.`

- **Suggested wording (paired with M3 below):**
  > We suggest a warning rather than returning `NaN`, and only when the `NaN` lies strictly inside `range`. When `range` is left at its default `c(-Inf, Inf)` for non-negative data (such as gamma or Poisson observations), the walk steps past `0` into negative values where the objective is `NaN`, and `spline.range` then extrapolates across that point; a warning prompts the user to set `range`. Checking `slice[[1]] > range[1] & slice[[1]] < range[2]` avoids warning when a continuous walk lands directly on an open boundary endpoint such as `0` with `range = c(0, Inf)`.

---

#### M3. Exclude `range` endpoints in the proposed warning condition so open-boundary distributions (`Gamma` with `range = c(0, Inf)`, `Beta` with `range = c(0, 1)`) do not false-warn when `range` *is* set

- **What we ran:** Tested the draft's proposed `if (anyNA(slice[[2]]))` vs checking `bad <- is.na(slice[[2]]) & slice[[1]] > range[1] & slice[[1]] < range[2]` across Example 1, Example 2, Normal + `NaN`, Gamma (`y = 1e-4` with `range = c(0, Inf)` and `y = c(0.8, 1.5, 2.3)` with default `range`), Poisson, Binomial, and Beta.
- **What we got:**
  - Draft's `anyNA(slice[[2]])` false-warns on `Gamma(shape = 2)` at `y = 1e-4` even when the user correctly sets `range = c(0, Inf)`, because `slice[[1]]` hits `0 == range[1]`.
  - Filtering to `bad <- is.na(slice[[2]]) & slice[[1]] > range[1] & slice[[1]] < range[2]` still warns on Example 1 (`7` inside `[0, 20]`), Example 2 (`9` inside `[0, Inf)`), continuous Normal + `NaN` (`-1.2383` inside `(-Inf, Inf)`), Gamma/Poisson/Beta with default `range = c(-Inf, Inf)`, and Binomial(`20`) with `y = 20, range = c(0, Inf)` (`21` inside `[0, Inf)`), while producing **0 warnings** when `range = c(0, Inf)` / `c(0, 20)` / `c(0, 1)` is properly specified.
- **Suggested code:**
  ```r
  bad <- is.na(slice[[2]]) & slice[[1]] > range[1] & slice[[1]] < range[2]
  if (any(bad))
      warning("Observation ", index, ": integration stopped at ",
              paste(slice[[1]][bad], collapse = " and "),
              ", where the objective is not finite.", call. = FALSE)
  ```
  *(Note on alternative repairs — Question 6: do **not** blindly drop `NA` rows from `slice` before `spline.range <- range(slice[[1]])` in the continuous case without modifying `tmbprofile()`: for `Gamma(2)` at `y = 1e-4` with `h = 1e-4`, `slice` has only `1e-4` and `0 (NaN)`, so dropping `0` collapses `spline.range[1]` to `obs[1] = 1e-4`, making `F1 = 0` and `residual = -Inf`! A deeper fix in `tmbprofile()` would halve `h` before breaking on `NA` when `adaptive = TRUE`, or check whether the joint NLL `newobj$env$f(..., order = 0)` is finite at `last.par` to distinguish a Laplace failure from a domain boundary, but the guarded warning above is the safest minimal non-breaking change.)*

---

### Should Change

#### S1. *"RTMB uses a copy of the same function"* is inaccurate at the source level, and CRAN is now at TMB 1.9.27 / RTMB 3.0

- **What we ran:** Inspected `RTMB/R/osa.R`, `RTMB:::TMB_patch`, and `RTMB/R/zzz.R` in RTMB 2.0, RTMB 3.0, and `kaskr/RTMB` `master`; also tested replacing `TMB::oneStepPredict` vs `TMB::tmbprofile` in `namespace:TMB` at runtime before calling `RTMB::oneStepPredict()`.
- **What we got:**
  - `kaskr/RTMB` does **not** maintain a separate source copy of `oneStepPredict()`. Instead, top-level code in `RTMB/R/osa.R` (lines 1–5) creates `oneStepPredict_patch <- TMB_patch(TMB::oneStepPredict, ...)` **when `RTMB` is built/installed**, cloning `TMB::oneStepPredict` and rebinding `MakeADFun` in a child environment of `namespace:TMB`.
  - **Release implication:** A fix in `TMB::oneStepPredict()` requires **no code change in `kaskr/RTMB`**, *but* because `TMB_patch()` runs at `RTMB` build time (not `.onLoad()`), updating `TMB` alone does **not** update an already-installed `RTMB` or a pre-built CRAN `RTMB` binary (`RTMB` must be reinstalled from source after updating `TMB`, or rebuilt/released on CRAN). By contrast, `tmbprofile` is resolved dynamically in `namespace:TMB` at call time, so any change in `TMB::tmbprofile()` reaches `RTMB` users immediately when `TMB` is updated.
  - Also, **TMB 1.9.27** (2026-12-09) and **RTMB 3.0** (2026-12-11) are currently on CRAN; we confirmed the exact same behavior and numbers on both.
- **Suggested wording:**
  > Checked with TMB 1.9.25 / RTMB 2.0 and TMB 1.9.27 / RTMB 3.0 on R 4.6.2 (x86_64 Windows). (`RTMB` wraps `TMB::oneStepPredict()` at build time via `TMB_patch()`, so a change in `TMB::oneStepPredict()` is picked up when `RTMB` is reinstalled from source or rebuilt.)

---

#### S2. Cut or trim the unverifiable "180 models" sentence

Draft text:
> *"We tried 180 small state-space and mixed models (12 kinds) with ordinary inner problems; 162 gave residuals, and none of these stopped early where it mattered (within 6 log units of the starting value)."*

- **Why it should change:**
  1. None of the numbers (`180`, `12 kinds`, `162`, `6 log units` vs `ytol = 10`) can be checked from the issue text, and *"162 gave residuals"* begs distracting questions (why did 18 fail?).
  2. Worse, it contrasts *"with ordinary inner problems"* against Example 2's supposed *"awkward: two modes"* inner problem — which was not why Example 2 stopped (see **M1**).
- **Suggested wording:** Delete the sentence, or shorten to one qualitative clause:
  > In our testing across common state-space and mixed models, early stopping inside the valid support was rare.

---

#### S3. Tighten two small details in Example 1 and the `splinefun()` explanation (`stopped at 7` vs `8 or less`, and extrapolation vs omitted tail)

- **What we ran:** Inspected `slice` and `spline(0:20)` in Example 1 (`fail = TRUE`).
- **What we got:**
  - In Example 1 (`fail = TRUE`), `nll` is indeed `NaN` for integers `0..8` (`<= 8`). However, when walking down from `y[2] = 10`, step 1 evaluates `y[2] = 9` (`|4.720154 - 4.671252| = 0.0489 < ystep/4 = 0.125`), so `evalAlongLine()` **doubles `h` from `-1` to `-2`** and jumps from `9` directly to **`7`**, skipping `8`. Thus `slice[[1]]` starts at `7` (`slice[[2]] = NaN`), the proposed warning prints `stopped at 7` (not `8`), `splinefun()` fits `[9, 20]` and **extrapolates over both `7` and `8`** (`spline(8) = 4.8648` vs true `4.8684`), and **`0..6` are omitted from the sum altogether**.
  - Saying *"extrapolates over it, so the point where the walk stopped is no longer visible"* slightly obscures that the main error (`-0.2821266` vs `-0.0938557`) comes from **omitting `[0, 6]`** (because `spline.range` is `[7, 20]` instead of `[0, 20]`), while `[7, 8]` uses extrapolated spline values.
- **Suggested wording:**
  - In Example 1 prose (optional clarification so `stopped at 7` doesn't surprise readers): *"...when the second count is 8 or less (the adaptive step jumps from 9 to 7 and stops there)."*
  - In *Where it comes from*:
    > `oneStepGeneric()` in `oneStepPredict()` then fits a spline to the slice. `splinefun()` drops the `NaN` point, while `range(slice[[1]])` still includes it, so the integral extrapolates up to the point where the walk stopped and omits everything beyond it:

---

### Nits

#### N1. *"non-finite"* vs `NA` / `NaN`
- **What we checked:** In `evalAlongLine()`, `if (is.na(ynext))` is `TRUE` for `NA` and `NaN` (and R errors caught by `try()` in `tmbprofile()`, which become `NA`), **not** for `+Inf` or `-Inf` (`is.na(Inf)` is `FALSE` in R; `Inf` instead triggers `abs(ynext - yinit) > ytol`, stays in `slice[[2]]`, errors in `splinefun()`, and makes `oneStepGeneric()` return `NaN` rather than silently truncating).
- **Suggested wording:** Where precision matters (title or first sentence of *Where it comes from*), prefer `NaN` / `NA` (as in paragraph 3, *"If the objective is `NaN`..."*) rather than *"non-finite"*, or keep *"not finite"* in the user-facing warning message where `slice[[2]]` is already known to satisfy `is.na()`.

#### N2. Example 2 relies on `library(RTMB)` from Example 1, and Example 1 accesses internal slot `y@x` on `kaskr/adcomp`
- **What we ran:**
  1. Ran Example 2 alone in a fresh session without Example 1 -> `Error in OBS(y) : could not find function "OBS"`.
  2. Compiled a pure C++ `TMB` version of Example 1 (`DATA_VECTOR(y); DATA_VECTOR_INDICATOR(keep, y); if (fail) nll += Type(1e-9) * sqrt(y(1) - Type(8.5));`).
- **What we got:** Pure C++ `TMB` gives identical 10-digit outputs (`-0.0938556959`, `-0.2821265798`, `NaN`) without needing `inherits(y, "osa")` or `y@x[2]`. Using `RTMB` in an `adcomp` issue is completely fine for Kasper Kristensen (maintainer of both) and much faster to paste than C++, **provided** `RTMB` is loaded; adding `library(RTMB)` (or keeping both snippets clearly sequential) ensures Example 2 cannot fail if pasted standalone.

#### N3. Suppress `obj$fn()` console noise or leave as-is, and use `call. = FALSE` in `warning()`
- **What we got:** In Example 2, top-level `obj$fn()` prints `[1] 7.216395` + `attr(,"logarithm") [1] TRUE` (`invisible(obj$fn())` silences it if cleaner output is desired). Without `call. = FALSE`, `warning()` prints `Warning in FUN(X[[i]], ...) : Observation 2: ...` (exposing internal `lapply` frame `FUN(X[[i]], ...)`).

#### N4. Include OS/platform in the version line
- **Why:** Subnormal underflow thresholds (relevant to Example 2) can change under non-default compiler flags (`-ffast-math` / flush-to-zero on some Linux builds). Adding `(Windows x86_64)` or `sessionInfo()` platform string takes 3 words and removes ambiguity.

---

## Checklist Summary (Items 1–8)

1. **Exact reproduction & Laplace comparison:**
   - Running both code blocks verbatim, one after the other in a fresh `--vanilla` R 4.6.2 session with TMB 1.9.25 and RTMB 2.0, reproduces every comment number (`-0.0938557`, `-0.2821266`, `NaN`; `1.57183`, `1.547`) with **zero warnings, zero messages, and zero stdout** from `oneStepPredict()`.
   - **Example 1 exact vs Laplace:** Exact numerical integration over \(u \sim \mathcal{N}(0,1)\) gives **`-0.0938556422`**. Pure Laplace (`splineApprox = FALSE`) gives **`-0.0938630979`**, so the Laplace error is **`-7.46e-6`**; `splineApprox = TRUE` shifts it by **`+7.40e-6`** to **`-0.0938556959`** (`-5.37e-8` from exact).
   - **Example 2 exact vs Laplace:** Exact residual (`NegBin(0.5, 1/3)` and quadrature) is **`1.3053335`**, whereas untruncated `oneStepPredict(..., splineApprox = FALSE)` is **`1.5471684`** — a **`+0.2418`** error almost entirely (`99.5%`) due to unimodal Laplace missing the second mode for \(y_1 \ge 1\) while \(y_1 = 0\) is unimodal (see **M1**).
2. **Forced example fairness:**
   - `1e-9 * sqrt(y@x[2] - 8.5)` leaves `obj$fn()` bit-for-bit unchanged (`4.671252229592108`), produces `NaN` for `y[2] %in% 0:8` (`<= 8`), and changes `nll` for `y[2] %in% 9:20` by only `7.07e-10` to `3.39e-9` with zero gradient/Hessian wrt `u` (and cancels out completely for `k = 1`). Fair as a synthetic ground-truth check; pure C++ `TMB` avoids `inherits(y, "osa")` / `y@x[2]` at the cost of compilation boilerplate, and `Gamma(shape = 1)` with default `range` is an even simpler natural support-mismatch case.
3. **Second example diagnosis:** Stops at `9` with `NaN`, **not** because of inner-optimisation failure, non-PD curvature in `u[1]`, or two modes, **but** because `u[2]^4` underflows to `0` on the disabled observation (`keep[2] = 0`), causing `0 * (-Inf) = NaN` in `spHess[2, 2]` (see **M1**).
4. **Source quotes & `splinefun()`:** Both code quotes match `TMB/R/tmbprofile.R` (lines 166–169) and `TMB/R/validation.R` (lines 475–476) **word-for-word** in TMB 1.9.25, TMB 1.9.27, and `kaskr/adcomp` `master` (`c14dd5c3`). `stats::splinefun()` calls `regularize.values()`, which drops `NA`/`NaN` in `y`, while `range(slice[[1]])` retains the `NaN` location (see **S3**).
5. **RTMB copy & release propagation:** `RTMB` wraps `TMB::oneStepPredict` at package build time via `TMB_patch()` (`RTMB/R/osa.R` lines 1–5); a fix in `TMB::oneStepPredict()` needs no source edit in `RTMB` but requires reinstalling/rebuilding `RTMB`, whereas a fix in `TMB::tmbprofile()` takes effect immediately on updating `TMB` (see **S1**).
6. **Proposed warning & better repair:** Warns in Example 1, Example 2, and continuous Normal + `NaN`, changing **zero** residuals (`identical()` is `TRUE` across all tested cases). In ordinary use with default `range = c(-Inf, Inf)`, it warns on Gamma, Beta, and near-zero Poisson (where residuals *are* biased without `range`), rarely on Binomial with `range = c(0, Inf)`, and **can still false-warn on Gamma even with `range = c(0, Inf)`** when a step hits exact `0` — fixed by excluding `range` endpoints (see **M2**, **M3**).
7. **Upstream status:** Searched open/closed issues, PRs, commit logs on `TMB/R/validation.R`, `TMB/R/tmbprofile.R`, `RTMB/R/osa.R`, and `NEWS` in both `kaskr/adcomp` and `kaskr/RTMB`. **Not previously reported and not repaired** (related historical commits: `0af6cda4` / `#137` in 2015 added the `is.na(ynext)` break; `35a27eac` in 2023 added `ties = mean`; open `adcomp#366` and `RTMB#105` are unrelated).
8. **Overstated / missing items:** Example 2's explanation (**M1**), the closing boundary paragraph (**M2**), the unverifiable 180-models sentence (**S2**), and platform/version currency (**S1**, **N4**).

---

## Checked and Found Correct

- The core bug mechanism in `TMB::tmbprofile(..., slice = TRUE)` + `TMB::oneStepPredict(..., method = "oneStepGeneric", splineApprox = TRUE)` is real, reproducible, unreported, and still present on `kaskr/adcomp` `master` and `kaskr/RTMB` `master`.
- All five numerical outputs in the draft comments (`-0.0938557`, `-0.2821266`, `NaN`, `1.57183`, `1.547`) match R's output in a fresh session, with no warning or message in the truncated cases.
- Both quoted source blocks from `evalAlongLine()` and `oneStepGeneric()` are exact word-for-word matches to TMB 1.9.25 and current `kaskr/adcomp` `master`.
- `stats::splinefun()` drops `NaN` values via `regularize.values(..., na.rm = TRUE)` while `spline.range <- range(slice[[1]])` still includes the `x` value where `slice[[2]]` was `NaN`.
- Adding the warning before `splinefun()` leaves all computed residuals bit-for-bit unchanged.

---

## Could Not Check

- **The "180 small state-space and mixed models (12 kinds)" benchmark** (`162 gave residuals`, `none of these stopped early where it mattered (within 6 log units of the starting value)`): the model definitions, data/seeds, and failure criteria are not in the draft and cannot be reproduced from the text alone.

---

## R and Package Versions Used

- **Primary verification session (exact versions requested, via isolated temporary library):**
  - **R:** `R version 4.6.2 (2026-10-29 ucrt)` at `~/AppData/Local/Programs/R/R-4.6.2/bin/Rscript.exe` (`--vanilla`)
  - **Platform:** `x86_64-w64-mingw32/x64`, Windows 11 x64 (build 26100), Rtools45 (`g++ 14.3.0`)
  - **Packages:** `TMB 1.9.25`, `RTMB 2.0`, `Matrix 1.7-6`, `Rcpp 1.1.2`, `RcppEigen 0.5.0.1.1`, `MASS 7.3-66`
- **Additional cross-check against current CRAN & upstream `master`:**
  - **CRAN installed library:** `TMB 1.9.27` (2026-12-09), `RTMB 3.0` (2026-12-11) on `R 4.6.2`
  - **GitHub `master`:** `kaskr/adcomp` at `c14dd5c3` and `kaskr/RTMB` at `6acaffe8`
