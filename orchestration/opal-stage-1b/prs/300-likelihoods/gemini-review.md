# Independent Code Review: `fork/300-likelihoods` (Issue `#300`)

**Reviewed commit:** `3db7469eb2d0844f46ff7efc0d9e429d532dff19` (stacked on `#299` / PR 414 at `38afc87e`)
**Summary:** **0 blocking**, **2 should-fix**, **4 nit** (including **6 verified surviving mutations** with hand-worked tests), and **3 design questions**. The branch was left untouched (`git status` clean at `3db7469e`).

---

## Findings

### Blocking

None.

---

### Should-Fix

#### SF-1 (`verified`) — Random-effects composition residuals evaluate auxiliary `p` once at `parameters` (full-data smoothed random effects) instead of at the one-step-ahead conditional mode
* **Location:** [engine-likelihood.R:522-533](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-likelihood.R#L522-L533) (`.opal_engine_composition_residuals`), [engine-likelihood.R:474-478](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-likelihood.R#L474-L478) (`.opal_composition_residuals`), [engine-predict.R:209-219](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-predict.R#L209-L219) (`.opal_logits`), [engine-predict.R:250-255](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-predict.R#L250-L255) (`.opal_predict_compositions`), and [engine-predict.R:267-276](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-predict.R#L267-L276) (`.opal_count_walk`).
* **What happens:** `.opal_engine_composition_residuals()` computes `walk <- .opal_engine(parameters, inputs)` and `p` **once** at the caller-supplied `parameters` (which after fitting holds the **smoothed** random effects conditioned on *all* past and future observations — or `0` if called at starting parameters), rather than at the one-step-ahead (OSA) random effects conditioned only on observations before the current sample/bin. Four auxiliary quantities depend on this single `p`:
  1. the Dirichlet `< 1e-4` concentration gate (`r$n * theta * p < 1e-4`),
  2. the logit integration step scale `by` in `.opal_logits()`,
  3. the `< 1e-3` failure classification in `.opal_predict_compositions()`, and
  4. the Dirichlet-multinomial bimodal valley reach `ytol = 25 + log(left / (4 * theta * max(p_b, p_>b)))` in `.opal_count_walk()`.
* **Concrete failing inputs (both `verified`):**
  1. **Good ordinary residual falsely blanked (and converse) on a standard `opal_config()` passing `opal_setup()`:**
     Take a 3-year (`2001:2003`), 3-age (`L1 = 15, L2 = 35, k = 5, growth_cv = c(0.04, 0.04)`, length bins `c(10, 20, 30, 40)`) model with random recruitment (`sigma_r = 1.5`) and two Dirichlet length-composition surveys (`theta = 1`, `add_to_comp = 0`): survey `a` with logistic selectivity at age and survey `b` with `double_normal` selectivity at length (`final_selectivity` near `1e-4` on large fish).
     * In `2002` month 2 (`a`), observed counts `c(2, 49, 49)` give an OSA conditional mean for `rdev_y[1]` of `-1.692` prior to `b`'s `2002` month 6 sample `c(18, 1, 1)`. At that OSA state, bin 2 of `b` has **true OSA expected concentration `0.1026`** (`> 1000` times above `1e-4`) and **exact numerical-integration OSA residual `+0.0802`**.
     * Adding a **future** `2003` month 2 sample on `a` (`c(10, 9900, 90)`) pulls the full-data smoothed mode `obj$env$parList()$rdev_y[1]` to `+6.262`, where `n * theta * p_smooth[2] = 2.50e-5 < 1e-4`.
     * Calling `.opal_engine_composition_residuals(e, .opal_engine_objective, obj$env$parList())` **blanks** `2002` survey `b` bin 2 (`residual = NA, include = FALSE, reason = "concentration below 1e-4"`) solely because of future 2003 data, violating OSA causality and blanking an ordinary `+0.0802` residual. Reversing the 2002 and 2003 observations produces the converse: smoothed concentration exceeds `1e-4` while true OSA concentration before bin 2 is `< 1e-4`, letting an `add_to_comp`-dominated bin pass unblanked.
  2. **Finite, ordinary-looking, wrong-sign Dirichlet-multinomial RE residual:**
     When smoothed `p` has moderate shares in bins 2 and 3 while `p(u)` at the OSA conditional mode puts nearly all mass in bin 1 so the conditional Beta-binomial shapes $a(u), b(u) \ll e^{-25}$ (reproduced with 3 samples on $u \sim \mathcal{N}(0, 3^2)$: `S1 = Multinomial(970, 15, 15)` on $\propto (e^u, 1, 1)$, `S2 = DM(90, 0, 10)` with `theta = 1` on $\propto (e^{11 u}, 1, 1)$, `S3 = Multinomial(30, 485, 485)` on $\propto (1, e^{-u}, e^{-u})$), smoothed $\hat{u} = 0.671$ gives a short `ytol` (`~ 35`), whereas given `(S1, X_{2,1} = 90)` we have $u \mid \text{past} \approx 3.85$ and $X_{2,2} \mid \text{past}$ has mass `0.5` at `0` and `0.5` at `10` separated by a valley of depth `> 40 > ytol`. `tmbprofile()` stops at `count = 1`, misses the `0.5` upper mass at `count = 10` (`pmax(below, above) < ytol`, so `.opal_predict_counts()` does not retry with `.opal_reach`), and returns **`residual = +0.9619` (`include = TRUE, reason = ""`) where `-0.2122` is exact** (any exact residual for `X = 0` when $P(X = 0) = 0.5$ must be $\le 0$). *(Note: on current linear recruitment dynamics where log-numbers scale as $1 \cdot \text{rdev}$, overcoming the `25` margin in `.opal_count_walk()` requires $|\hat{u}_{\text{smooth}} - \hat{u}_{\text{OSA}}| > 25$, whereas Case 1 has no `25` margin and triggers on a standard `opal_config()` at `sigma_r = 1.5`.)*
* **Suggested fix:** For random-effects models (`length(inputs$random) > 0`), evaluate `p` for each record $s$ at the inner Laplace mode $\hat{u}_{<s}$ conditioned only on observations prior to `obs_start[s]` (or, if keeping one `MakeADFun`, obtain $\hat{u}_{<s}$ per record before computing `empty`, `logit$by`, and `ytol`).

---

#### SF-2 (`verified`) — `setup_dirichlet_zero` in `opal_setup()` aborts a `default`-preset `tails = "truncate"` model that has a finite objective and gradient today on `38afc87e`
* **Location:** [engine-records.R:220-235](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-records.R#L220-L235) (`.opal_engine_observed`), [engine-records.R:265-270](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-records.R#L265-L270) (`.opal_engine_message_empty`), and [opal-setup.R:138-149](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/opal-setup.R#L138-L149) (`opal_setup`).
* **Concrete failing input & what happens:**
  Build a `default`-preset `opal_config()` on bins `seq(10, 100, by = 10)` with a single length sample `count = c(5, 0, 10, 12, 15, 10, 8, 4, 2)` and:
  ```r
  cfg <- weights(cfg, "length_composition",
                 distribution = "dirichlet", add_to_comp = 0,
                 min_size = 20, max_size = 70, tails = "truncate")
  ```
  * **On `38afc87e` (before `#300`):** `s <- opal_setup(cfg)` succeeds (with the existing `setup_truncate_tails` warning), and `m <- opal_rtmb(opal_build(opal_obj(s)))` evaluates cleanly with **finite objective `-23.69405` and all-finite gradient**, because the 0.2.0 engine (`prep_lf_data()`) pools observed counts outside `min_size`..`max_size` into the end bins even under `tails = "truncate"` (`5 + 0 = 5 > 0` in bin `[20, 30)`).
  * **On `3db7469e` (`HEAD`):** `opal_setup(cfg)` runs `.opal_engine_inputs(cfg)`, which under the `default` preset drops fish outside `[20, 70]`, sees `0` in `[20, 30)`, and **aborts `opal_setup(cfg)` with `opal_setup_dirichlet_zero`** — even though `opal_setup()` models still execute on the 0.2.0 engine until `#301`.
  * *(Related Review Area 9 note, also `verified`:)* When `setup$inputs` is `NULL` (`setup_new_engine_only`, e.g. mortality at length with `n_bins == n_age`), [opal-setup.R:138](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/opal-setup.R#L138) (`if (!is.null(inputs)) invokeRestart("muffleMessage")`) does **not** muffle `setup_dirichlet_empty`, `setup_composition_snapshot`, or `setup_composition_outside`, so those three messages already reach users on `HEAD` for new-engine-only configurations.
* **Suggested fix:** Either hold back `opal_setup_dirichlet_zero` in [opal-setup.R:139-149](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/opal-setup.R#L139-L149) until `#301` whenever `!is.null(inputs)` and 0.2.0's `inputs$data$lf_obs_prop` / `wf_obs_prop` have no zeros, or note explicitly in the PR/NEWS that `setup_dirichlet_zero` already enforces `#380`'s `default`-preset tail truncation at setup time.

---

### Nit

#### N-1 (`verified`) — Six code mutations survive the full test suite (`OPAL_EXTENDED_TESTS = "true"`)
We ran targeted single-change mutations across `R/engine-likelihood.R`, `R/engine-objective.R`, `R/engine-predict.R`, and `R/engine-inputs.R` against `test-engine-likelihood.R`, `test-engine-objective.R`, `test-engine-predict.R`, `test-spec-300-likelihoods.R`, `test-engine-inputs.R`, `test-opal-setup.R`, and `test-opal-setup-catalogue.R` with `NOT_CRAN = "true"` and `OPAL_EXTENDED_TESTS = "true"`. Six non-equivalent mutations survived with **0 test failures** (and for each one below we verified in R that the hand-worked test passes on `HEAD` and fails on the mutant, without comparing against 0.2.0):

1. **Aliased simulation probabilities `p_draw()` across distributions sharing an accumulator (`M1`):**
   * **Mutation ([engine-likelihood.R:319](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-likelihood.R#L319)):**
     `same <- .opal_key(id, sprintf("%.17g", records$constant), records$constant_form, added)` → drop `added`.
   * **Effect:** Two records in the same step/fleet/scheme with `add_to_comp = 0.2` (`default` preset) where record 1 is `"dirichlet_multinomial"` (`added = FALSE`, draws from `p_added`) and record 2 is `"multinomial"` (`added = TRUE`, draws from `p_plain` per R54) share one entry, so `simulate()` draws record 2 from `p_added` instead of `p_plain`.
   * **Hand-worked test (`verified`):** For 3 bins with plain prediction `p_plain` (summing to 1) and `a = 0.2`, `p_added = (p_plain + 0.2) / 1.6`. With `n = 100` and `theta = 1e6` on record 1 (DM) and `multinomial` on record 2 sharing `(accumulator = 1, biology = 1, scheme = 1)`, 500 simulations must have sample mean `100 * p_added` on record 1 and `100 * p_plain` on record 2 (e.g. for `y = c(6, 3, 1)`, bin 1 means `50` vs `60`; mutant gives `50` for both).

2. **Missing `"and the weight"` wording in `osa_sample_below_one` (`M2`):**
   * **Mutation ([engine-likelihood.R:453](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-likelihood.R#L453)):**
     `if (weight) ", var_adjust and the weight" else " and var_adjust"` → `if (FALSE) ...`.
   * **Hand-worked test (`verified`):** Two multinomial length samples with `n = c(2, 1.4)` and `lambda = c(0.3, 1)` have effective fish `0.6` (`< 1`) and `1.4` (`>= 1`); `0.6 / (0.6 + 1.4) = 30%`. Assert message matches `"after n_cap, var_adjust and the weight) have no residual: 1 of 2 length samples, 30% of the sample size"` (`test-spec-300-likelihoods.R:1210` only matched `"1 of 1 length samples"`).

3. **Spurious `"0 of 0 weight samples"` in `osa_sample_below_one` (`M3`):**
   * **Mutation ([engine-likelihood.R:445](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-likelihood.R#L445)):**
     `if (any(counted & k))` → `if (any(k))` in `.opal_message_small_samples()`.
   * **Hand-worked test (`verified`):** Record 1 is a `"length"` `"multinomial"` sample with `n = 0.5` (`counted = TRUE, small = TRUE`); record 2 is a `"weight"` `"dirichlet"` sample with `n = 10` (`counted = FALSE`). Assert message matches `"have no residual: 1 of 1 length samples, 100%"` and `!grepl("weight", msg)` (mutant prints `"1 of 1 length samples and 0 of 0 weight samples"`).

4. **Wrong failure `reason` on Dirichlet RE outlier when only the immediately next bin is sparse (`M5`):**
   * **Mutation ([engine-predict.R:253](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-predict.R#L253)):**
     `min(a[table$bin[i]], sum(a[-seq_len(table$bin[i])])) < 1e-3` → `min(a[table$bin[i]], a[table$bin[i] + 1L]) < 1e-3`.
   * **Hand-worked test (`verified`):** 4-bin Dirichlet RE sample with `n = 6.0005, theta = 1` and `p = c(2, 5e-4, 2, 2) / 6.0005`, so `a = c(2, 5e-4, 2, 2)`. Bin 1's conditional Beta share is $\text{Beta}(2, 4.0005)$ (both shapes $> 2 \gg 10^{-3}$). At extreme observation `c(1 - 3e-16, 1e-16, 1e-16, 1e-16)` where `integrate()` fails on bin 1, `res$reason[1]` must be `.opal_reason$integral`, not `.opal_reason$empty` (mutant overwrites `reason[1]` with `"expected share almost zero: residual cannot be calculated"`).

5. **Non-RE index residual returning `+Inf` with `include = TRUE` instead of blank (`M8`):**
   * **Mutation ([engine-objective.R:98](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-objective.R#L98)):**
     `reason[k[!is.finite(z[k])]] <- .opal_reason$nonfinite` → `reason[k[is.na(z[k])]] <- .opal_reason$nonfinite`.
   * **Hand-worked test (`verified`):** 5-step index (`creep_step = 0:4`) with `cpue_creep = -0.25`: steps 1–4 have positive `1 + creep * step`, while step 5 has `1 + (-0.25) * 4 = 0`, giving `expected$mean[5] = -Inf` and `z[5] = +Inf` (`is.na(Inf)` is `FALSE`). Assert `is.na(res$residual[5])`, `!res$include[5]`, and `res$reason[5] == "non-finite residual"` (mutant returns `residual[5] = Inf, include[5] = TRUE, reason[5] = ""`).

6. **Shared-prior relative tolerance on large-magnitude estimation-scale parameters (`M12`):**
   * **Mutation ([engine-inputs.R:482](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-inputs.R#L482)):**
     `diff(range(x)) <= 1e-9 * max(1, abs(x))` → `diff(range(x)) <= 1e-9`.
   * **Hand-worked test (`verified`):** Two shared `initial_f` rows (`estimate = TRUE, share = "shared_f", dt = 1`) with lognormal prior medians `1e9` and `1e9 * exp(5e-9)` have estimation-scale means $\log(10^9) \approx 20.723$ differing by $5 \times 10^{-9} \le 10^{-9} \times 20.723$. Assert `.opal_engine_inputs(cfg)` succeeds with `1L` `log_init_F_f` prior row (mutant aborts with `opal_setup_share_conflict`).

*(Two defensive guards in `.opal_predict_index()` — `if (a$i == 1L) b <- settle(cells[j], b)` at [engine-predict.R:432](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-predict.R#L432) and `a$past <= 10` at [engine-predict.R:403](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-predict.R#L403) — also had 0 test failures under `OPAL_EXTENDED_TESTS = "true"`.)*

---

#### N-2 (`verified`) — 11 `uniroot()` warnings under `OPAL_EXTENDED_TESTS = "true"` from probability underflow in `s300_bent_exact()`
* **Location:** [test-spec-300-likelihoods.R:2080-2091](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/tests/testthat/test-spec-300-likelihoods.R#L2080-L2091).
* **What happens:** Running the PR's test suite with `OPAL_EXTENDED_TESTS = "true"` emits 11 warnings (`-Inf replaced by maximally negative value` / `Inf replaced by maximum positive value`) in `stats::uniroot(..., c(-4, 9))` (called from lines `2190`, `2201`, and `2214`). At `sd = 0.02` and bracket endpoints `y = -4` or `9`, `pnorm((y - mean) / sd)` underflows to `0` on the linear scale, so `qnorm(0)` returns `-Inf`.
* **Suggested fix:** Compute `low` and `up` in log space using `pnorm(..., log.p = TRUE)`, log-sum-exp over `log_w`, and `qnorm(..., log.p = TRUE)` (matching [test-engine-predict.R:660-666](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/tests/testthat/test-engine-predict.R#L660-L666)).

---

#### N-3 (`verified`) — Self-intersecting assertion on `all$reason` in `test-engine-likelihood.R`
* **Location:** [test-engine-likelihood.R:180-183](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/tests/testthat/test-engine-likelihood.R#L180-L183).
* **What happens:**
  ```r
  expect_setequal(unique(all$reason[!all$include]),
                  intersect(c("sample size below 1", "exhausted counts", "constrained final bin"),
                            all$reason))
  ```
  Intersecting the expected set with `all$reason` makes it impossible for the assertion to notice if `"sample size below 1"` or `"constrained final bin"` disappears from `all$reason` (e.g., if everything were marked `"constrained final bin"`). In addition, that test checks RE composition residuals through `.opal_engine()` only for `is.finite()`, whereas RE index residuals are checked through `.opal_engine()` against numerical integration in [test-spec-300-likelihoods.R:2166-2177](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/tests/testthat/test-spec-300-likelihoods.R#L2166-L2177).
* **Suggested fix:** Assert `c("sample size below 1", "constrained final bin") %in% all$reason` directly alongside `all(all$reason[!all$include] %in% ...)`, and add one small numerical-integration comparison for RE composition residuals through `.opal_engine()`.

---

#### N-4 (`verified`) — Minor source-list gaps and a redundant `unique()`
* **Locations:**
  1. [engine-predict.R:10](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-predict.R#L10) cites `Kristensen et al. 2016` for TMB's `oneStepPredict()` / `tmbprofile()`, which is not listed in Section 14 (`Sources`) of [ENGINE-SPEC.md:1756-1813](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/dev/ENGINE-SPEC.md#L1756-L1813).
  2. [engine-likelihood.R:196-200](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-likelihood.R#L196-L200) (`.opal_log_dirichlet_draw()`) uses the small-shape Gamma identity $\text{Gamma}(a) \stackrel{d}{=} \text{Gamma}(a + 1) U^{1/a}$ on the log scale without naming a reference (e.g. Ahrens & Dieter 1974; Marsaglia & Tsang 2000, *ACM TOMS* 26(3):363–372, Section 6); similarly, discrete randomised quantile residuals in [engine-likelihood.R:458-509](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-likelihood.R#L458-L509) originate from Dunn & Smyth (1996, *JCGS* 5:236–244), via Thygesen et al. (2017) / Trijoulet et al. (2023).
  3. [engine-likelihood.R:361](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-likelihood.R#L361) wraps `unique(paste(...))` inside `.opal_enumerate(..., 10L)`, which already calls `unique(as.character(x))` on its first line.

---

## Design Questions

1. **Parameter argument of `.opal_engine_composition_residuals()` and `.opal_index_residuals()` for random-effects models:**
   Both functions accept `parameters` and pass it both to `.opal_engine(parameters, inputs)` (for `predicted` index values and composition `p`) and as starting values to `MakeADFun()`. When `#312` wires `opal_osa()`, will it always pass `obj$env$parList()` (fitted fixed + smoothed random effects) rather than `e$parameters` (`rdev = 0`)? Even with `obj$env$parList()`, see **SF-1** regarding `p` at smoothed vs OSA random effects.
2. **`tau` vs `theta` naming in `.opal_composition_theta()` ([engine-likelihood.R:302-308](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-likelihood.R#L302-L308)):**
   Reading `R/engine-likelihood.R` alongside `R/engine-objective.R` and `dev/ENGINE-SPEC.md` is remarkably clear for a fisheries scientist. The one spot that briefly trips a reader is `.opal_composition_theta()` reading `parameters$log_lf_tau` and `parameters$log_wf_tau` for concentration $\log \theta$ (preserved from 0.2.0 parameter naming per R19), while `.opal_index_expected()` ([engine-objective.R:46](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-objective.R#L46)) reads `parameters$log_cpue_tau` for extra SD $\log \tau$. A one-line comment at `.opal_composition_theta()` noting that `log_lf_tau` / `log_wf_tau` store $\log \theta$ (R19) would prevent confusion.
3. **Partial argument matching `tra = 2` in `.opal_predict()` ([engine-predict.R:75](file:///d:/PICSR72/HOME/Code/opal-sandbox/opal-review-300/R/engine-predict.R#L75)):**
   Passing `trace = TRUE, tra = 2` neatly bypasses `RTMB:::oneStepPredict_patch`'s formal `trace` so R partially matches `tra` to `TMB::tmbprofile(..., trace = 2)`. Because `.opal_try_walks()` verifies the captured output at runtime once per session and blanks count/index RE residuals with warning `osa_steps_unreadable` if anything changes, it fails safely — just worth noting that any future `tra*` formal argument in `oneStepPredict` or `tmbprofile` will trigger that fallback.

---

## What Was Checked and Found Clean

* **PR test suite (`NOT_CRAN = "true"`, `OPAL_EXTENDED_TESTS = "true"`):** Ran the exact requested `testthat::test_local()` filter across all 10 suites: **`0` failures, `0` skips, `22,519` passing assertions** in `1,628.2 s` (`11` warnings, reported in **N-2**).
* **Review Area 1 — Independent plain-R objective from `dev/ENGINE-SPEC.md`:** Wrote an independent plain-R reference objective directly from Section 6 (unbatched per-record prediction, no zero-cell skipping, independent R32/R54/R56/R57/R29/R37 formulas) and compared against `.opal_engine_terms()` and `.opal_engine_objective()` on multi-fleet models combining all three composition distributions (`multinomial`, `dirichlet_multinomial`, `dirichlet`), length + weight compositions, off-grid weight rebinning, multiple samples in one step (months 3 and 9), `n_cap`, `var_adjust`, `add_to_comp`, `tails = "accumulate"` and `"truncate"`, out-of-order index `creep_step`, `omega`, `tau`, shared/mirrored versions, centred and uncentred `q`, all four prior distributions (`normal`, `student` df = 3, `lognormal`, `beta`), R57 shared priors, infeasible-catch penalties, and non-unit `lambda`s (including `0`): max absolute difference across all 7 terms was **`1.42e-14`** (`default` preset) and **`2.13e-14`** (`legacy` preset); objective sum difference **`0`**.
* **Review Area 2 — Equality with 0.2.0 under `preset = "legacy"`:** Verified on all four bundled models (`opakapaka`, `io_yft`, `opal_baseline`, `wcpo_bet` via `OPAL_EXTENDED_TESTS = "true"`) and two custom multi-fleet models of our own with fractional counts, zeros, LF + WF (`multinomial` + `dirichlet_multinomial` and `dirichlet_multinomial` + `dirichlet`), `n_cap`, `var_adjust`, `add_to_comp`, two centred indices, shared `par_sel` rows, `lognormal` and `normal` priors, and non-unit `lambda`s at both starting and perturbed parameters: `fn` difference **`<= 3.41e-13`**, max per-term difference across all 7 terms **`<= 2.27e-13`**, and max relative gradient difference across all parameters **`<= 4.55e-15`**.
* **Review Area 3 — Simulation theory, refit formatting, and reproducibility:** Verified `R = 10,000` draws from `o$simulate()` against exact theoretical mean vectors, covariance matrices, and correlation matrices for Multinomial with fractional `n = 12.4` and `lambda = 0.5` ($\mathbb{E}[N] = 6.2$, $\text{Var}(N) = 0.16$, $\text{Cov}(X) = \mathbb{E}[N](\text{diag}(p) - pp^\top) + \text{Var}(N)pp^\top$; max correlation diff `0.017`), saturating Dirichlet-multinomial (`n = 10, theta = 4`; max correlation diff `0.015`), and Dirichlet (`n = 8, theta = 2.5`; max correlation diff `0.009`, including small-shape log-Gamma draws down to $a \ll 0.01$). Confirmed identical seeds reproduce identical draws, `.opal_simulated_counts()` rescales multinomial draws by `1 / lambda`, and `simulate()` stops cleanly when random deviations share a value or carry a prior.
* **Review Area 4 — Residuals without random effects:** Across `4,000` independent base-R draws per scenario (`n = 1, 2, 3, 5, 10`, empty bins, near-zero `p`, and `theta` from `0.05` to `1e5`), residuals had `mean` within `[-0.02, +0.02]`, `sd` within `[0.99, 1.01]`, and Kolmogorov–Smirnov $p$-values in `[0.10, 0.98]`; `constrained final bin` was always excluded, and `fleets` / `years` subsetting preserved exact values and RNG streams.
* **Review Area 5 — Residuals with random effects & Windows `tmbprofile` trace check:** Verified `.opal_walks_readable()` returns `TRUE` on Windows with R 4.6.2 / TMB 1.9.25 / RTMB 2.0, tested `.opal_read_walks()` under `options(OutDec = ",")`, verified the `osa_steps_unreadable` warning and `"could not be calculated: the steps of the calculation cannot be checked"` blanking when `.opal_walks$readable` is `FALSE`, and checked RE index and composition residuals against independent numerical quadrature (finding **SF-1**).
* **Review Area 6 — AD safety & tape reuse:** Evaluated a single tape built at default parameters at distant parameter vectors with `n = 0` records, empty bins (`y = 0`), near-zero `p`, infeasible-catch penalties, and extreme concentrations `theta = 1e-7` and `theta = 1e7` with all finite parameters unmasked: reused-tape vs fresh-tape `fn` and `gr` differences were **`0`**, central finite-difference relative error at ordinary and `theta = 1e-7` points was **`<= 3.87e-8`**, and RTMB's AD `lgamma` derivative at `theta = 1e7` (`n * theta = 1.5e8`) matched analytical `digamma()` to **`1.86e-13`**.
* **Review Area 8 — Independence of test expected values:** Audited `test-engine-likelihood.R`, `test-engine-objective.R`, `test-engine-predict.R`, `helper-spec-300.R`, and `test-spec-300-likelihoods.R`: expected numbers are worked out from elementary `dmultinom` / `lbeta` / `pbinom` / `pbeta` / `dnorm` / `dt` formulas or independent numerical quadrature (`s300_bent_exact`, `s300_bent_laplace`, `predict_exact`), not copied from package internals (apart from the weak reason check in **N-3**).
* **Review Area 9 — Backward compatibility with `38afc87e`:** Compared `opal_setup()` messages, `fn`, and `gr` in separate R processes (`opal-before-300` at `38afc87e` vs `opal-review-300` at `3db7469e`) across `opakapaka`, `io_yft`, `opal_baseline`, `wcpo_bet`, `swordfish`, `albacore`, and `default`-preset shared/conflicting-prior models: **`0` message diffs, `0` `fn` diffs, `0` `gr` diffs** on all 8 models (with **SF-2** documenting the one case where `setup_dirichlet_zero` stops a configuration that had a finite 0.2.0 objective).
* **Review Area 11 — Literature citations:** Verified authors, years, journals, and equations for Methot & Wetzel (2013), Methot & Taylor (2011), Thorson et al. (2017, Parameterization 2 saturating DM), Thygesen et al. (2017), Trijoulet et al. (2023), and Kristensen et al. (2016) (minor omissions noted in **N-4**).

---

## What Was Not Run

* Full `R CMD check` across the entire package (suites outside the 10 PR-relevant test filters, such as vignettes, plotting, projections, and MCMC suites).
* `OPAL_SELFTEST = "true"` harness tests and the separate `opal 0.2.1` child-library reference workflow (`reference.yaml` / `benchmark.yaml`).
* Linux or macOS execution (tested on Windows only).

---

## Environment & Versions

* **OS:** Windows 11 (`x86_64-w64-mingw32/x64`)
* **R:** `R version 4.6.2 (2026-10-29 ucrt)` (`C:\Users\Nicholas.Ducharme-Ba\AppData\Local\Programs\R\R-4.6.2\bin\Rscript.exe`; note: located under `%LOCALAPPDATA%\Programs\R` rather than `C:\Program Files\R`)
* **TMB:** `1.9.25`
* **RTMB:** `2.0`
* **Supporting packages:** `RTMBdist 1.2.1`, `Matrix 1.7.6`, `renv 1.3.1`
