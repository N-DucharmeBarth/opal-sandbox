# Tape the catch-at-age × PLA products in the composition likelihoods as atomic matrix products

**Depends on:** #170 (R 4.6.2, RTMB 2.0, TMB 1.9.25). Branch from `dev` after
it merges.

## Summary

In `get_length_like()` and `get_weight_like()` (`R/likelihoods.R`), the
product of predicted catch-at-age and the probability-of-length-at-age matrix
(`catch_ya %*% t(pla)`; `catch_ya %*% t(rebin_pla)` on the weight
likelihood's legacy path) is taped by RTMB as scalar operations, one multiply
and one add per element of an `[n_obs × n_age] × [n_age × n_len]` product.
For the IO yellowfin AGE-SF model this is about 2.1 of 2.9 million tape
operations and about three quarters of the gradient time.

Taping only these products as atomic matrix products, by switching RTMB's
`matmul` setting to `"atomic"` around each product and restoring it after,
leaves the model unchanged. In a sandbox study (R 4.6.2, RTMB 2.0, TMB
1.9.23; `opal-sandbox/benchmarks/gradient-refactor/`, report
`gradient-refactor.html`) it:

* cut gradient and Hessian times to 35–55% of the original:

  | Model | gr per call | Hessian per call | nlminb fit, same starts |
  |---|---|---|---|
  | Opakapaka | 1.2 → 0.5 ms | 193 → 103 ms | about 50% of the time |
  | IO yellowfin AGE-SF | 21.5 → 8.5 ms | 10.0 → 3.4 s | about 40% of the time |

  (medians of 6 paired, alternating rounds; Hessian 2 rounds for IO
  yellowfin; fits from 21 Opakapaka and 5 IO yellowfin starts);
* kept the objective bit-identical for IO yellowfin and within one rounding
  unit (1.9e-16 relative) for Opakapaka; gradients within 7e-14 (scaled by
  1 + the gradient's largest element); Hessians within 3e-16 relative and
  positive definite; REPORT output identical;
* matched objective and gradient to rounding with every parameter estimated
  (map removed, so growth, steepness, sigma_r, variance terms, initial F and
  fixed selectivity elements are on the tape and the PLA and weights are AD):
  159 (Opakapaka) and 477 (IO yellowfin) parameters;
* passed opal's tests of the affected code (158 tests, 1,051 expectations,
  same results as unmodified opal);
* reached the same objective as the original from every start tested;
* gave the same gains in the weight-composition likelihood, tested by
  supplying each model's length data as weight compositions (identical
  objective), on both its scheme and legacy paths.

With R 4.6.2's `nlminb()` fix (#170), IO yellowfin fits that took about 14 s
on R 4.5.2 took about 2.6 s with this change from good starts. That figure
combines two measurements from different sessions; the combined effect has
not been measured in one run (see *Re-benchmark*, step 3).

## Background

Cumulative cost inside `get_length_like()`, IO yellowfin, stored estimate:

| Step | tape ops added | gr ms added (approx.) |
|---|---|---|
| everything outside the length likelihood | 451k (total) | 3.3 (total) |
| `catch_ya %*% t(pla)`, one product per fishery | +2.08M | +15 |
| per-row rebinning (`lf_rebin_s[[...]] %*% pred`) | +0 | ~0 |
| add `lf_addtocomp`, normalise | +0.17M | +1–2 |
| multinomial density | +0.18M | +0.5–1 |

`pla` is an `advector` even when every growth parameter is mapped, so the
cost is the same whether growth is estimated or not.

Measured and rejected, so they are not re-tried here:

* `RTMB::TapeConfig(atomic = "enable")` for the whole tape: almost no gain
  for IO yellowfin, because the 1,241 per-row rebinning products also become
  atomic and their cost replaces the saving. It also changes `mvnorm` taping.
* Vectorising the per-fishery loop in `do_dynamics()`: no measurable change
  in gradient time. Everything outside the composition likelihoods is about 3
  ms of the IO yellowfin gradient.
* On top of the atomic product: rebinning per block, skipping identity
  rebinning (1,114 of the 1,241 IO yellowfin rows use a 39 × 39 identity),
  block normalisation and atomic rebinning. Each gave at most about 10% more,
  within run-to-run noise. Revisit only for models where these steps dominate
  after this change.

## Implementation

### 1. Helper

In `R/utils.R`:

```r
# Matrix product taped as one atomic RTMB operation whatever the current tape
# configuration; the previous matmul setting is restored afterwards. With
# plain numeric operands this is an ordinary %*%.
# options(opal.atomic_matmul = FALSE) gives the scalar-taped product (tests,
# benchmarks, debugging).
.opal_matmul <- function(a, b) {
  if (!isTRUE(getOption("opal.atomic_matmul", TRUE))) return(a %*% b)
  prev <- RTMB::TapeConfig(list(matmul = "NA"))$matmul
  RTMB::TapeConfig(list(matmul = "atomic"))
  on.exit(RTMB::TapeConfig(list(matmul = prev)), add = TRUE)
  a %*% b
}
```

* `TapeConfig(list(...))` passes the list to RTMB's `set_tape_config()`. A
  value of `"NA"` leaves a setting unchanged, and the call returns the
  configuration, so the first call reads the current `matmul` value. This was
  tested with RTMB 2.0, the version locked by #170. Add `RTMB (>= 2.0)` to
  `Imports` in `DESCRIPTION` unless an earlier version is confirmed to support
  the list form.
* `on.exit` restores the setting if the product errors.
* RTMB's `%*%` method for `advector` handles a vector left operand (a fishery
  with one observation). The IO yellowfin model has such a fishery and
  passed.

### 2. `get_length_like()`

```r
pred_yl  <- catch_ya %*% t(pla)
```

becomes

```r
pred_yl  <- .opal_matmul(catch_ya, t(pla))
```

Nothing else changes: per-row rebinning, normalisation, density calls,
`REPORT()` objects and the `OBS()` calls stay as they are.

### 3. `get_weight_like()`

Both per-fishery products:

```r
pred_yl <- catch_ya %*% t(pla)          # schemes
pred_yw <- catch_ya %*% t(rebin_pla)    # legacy path
```

become `.opal_matmul(catch_ya, t(pla))` and `.opal_matmul(catch_ya,
t(rebin_pla))`. `rebin_pla <- wf_rebin_matrix %*% pla` (once per call)
stays as it is.

### 4. Constraints

* **`OBS()` stays on the original names.** RTMB's `OBS()` registers an
  observation under the text of its argument (`deparse(substitute(x))`).
  Any future helper shared by the length and weight likelihoods must call
  `OBS()` on `lf_obs_flat`, `lf_obs_prop`, `lf_obs_ints` and `wf_obs_*` in the
  exported functions, not on renamed copies inside the helper. In the study, a
  shared helper that called `OBS(obs_flat)` passed every objective, gradient
  and Hessian check but broke `obj$simulate()` and OSA residuals ("'observation.name'
  must be in data component"). This issue does not need a shared helper.
* **AD safety.** Any fixed parameter may be estimated. Nothing may depend on a
  quantity being constant (for example, testing whether `pla` is constant).
* No global `TapeConfig()` changes, and no other changes to the composition
  code in this issue.

## Tests

### Existing (must give the same results as `dev`)

The full suite. The relevant files are `test-likelihoods-length.R`,
`test-likelihoods-schemes.R`, `test-likelihoods-weight.R`,
`test-model-weight-integration.R`, `test-composition-schemes-reporting.R`,
`test-osa-residuals.R`, `test-model-gradients.R`,
`test-opaka-quickstart.R`, `test-golden-opaka.R`, `test-selftest-opaka.R`
and `test-dynamics*.R`. The OSA and simulation tests are the ones that catch
an `OBS()` mistake.

### New (`tests/testthat/test-atomic-matmul.R`)

For the Opakapaka quickstart model (legacy bin pooling) and the IO yellowfin
AGE-SF model (schemes), build the object with `options(opal.atomic_matmul =
FALSE)` and with the default. Compare at the stored estimate and at three
perturbed parameter vectors:

1. objective: `expect_equal(..., tolerance = 1e-12)`;
2. gradient: `max(abs(g1 - g0)) / (1 + max(abs(g0))) < 1e-10`;
3. `obj$report()`: same names and shapes, values within 1e-12 relative;
4. Hessian at the stored estimate: within 1e-8 relative (Opakapaka only if
   the IO yellowfin Hessian is too slow for the suite; it took 3–10 s in the
   study);
5. 1–2 with `map = list()` (every parameter estimated);
6. 1–3 for a weight-composition model: `helper-synthetic.R`'s
   `synth_full_data(wf_switch = 1L, lf_switch = 0L)`, and the same with
   schemes as in `test-likelihoods-schemes.R`;
7. tape size: the IO yellowfin AGE-SF tape
   (`.Call(get("InfoADFunObject", asNamespace("RTMB")), obj$env$ADFun$ptr)$opstack_size`)
   is below 1.2 million operations (2.88 million before the change), so that
   a later reversion to scalar taping is caught.

## Re-benchmark

The committed baseline (`tests/testthat/_benchmark/`) was recalibrated on R
4.6.2 by #170, so before/after comparisons on the new environment are valid.

1. **PR checks.** The PR's `timing-ab` job compares BASE and HEAD for
   Opakapaka and IO yellowfin objectives and gradients. The gradient should
   fall by roughly half (Opakapaka) and 60% (IO yellowfin). The `opaka_fit`
   count gate (+10% fails; `performance-accepted` does not waive it) compares
   fit counts. In the study, the fit from the stored start used the same
   number of gradient calls (11) with and without the change, so this gate
   should pass. If it fails, report the counts in the PR rather than changing
   the code to pass it. The memory job gates peak RSS and structural size
   against the baseline; both should fall or stay level.
2. **Full A/B.** Run `benchmarks` by `workflow_dispatch` on the PR branch with
   `base_ref: dev` and `timing_profile: full`. That covers BET, tape
   construction, Hessians, trajectories, reports and the BET and IO yellowfin
   fit counts. Report BASE vs HEAD for every case in the PR description,
   especially BET (not measured in the study) and the Hessians.
3. **Combined effect of #170 and this change.** This is not for the opal PR.
   It will be run in `opal-sandbox` with the jitter scripts of
   `benchmarks/nlminb-r46` and `benchmarks/optimizers`: Opakapaka (20 starts)
   and IO yellowfin (10 starts) under (a) R 4.5.2 + `dev` before #170, (b) R
   4.6.2 + `dev` after #170 and (c) R 4.6.2 + this branch, on one machine in
   one session. It replaces the "about 14 s → about 2.6 s" estimate above.
4. **Baseline refresh after merge.** Structural sizes and instruction counts
   will fall. Generate candidate baselines with `workflow_dispatch`
   (`update_baseline: true`), review them, and commit the merged
   `baseline.rds` with an updated calibration note at the top of
   `test-benchmark-models.R`, as in #170.

## Acceptance

* All existing and new tests pass.
* Agreement as in *New* 1–6.
* `nlminb` fits of Opakapaka and IO yellowfin from the stored starts reach the
  stored objective (within 1e-6).
* PR `timing-ab` and memory jobs pass; the full A/B shows no regression in any
  case, and the gradient and Hessian gains above (within runner variation).
* `NEWS.md` entry.

## References

* Study: `opal-sandbox/benchmarks/gradient-refactor/` (scripts, results,
  `gradient-refactor.qmd` / `.html`).
* `nlminb()` in R 4.5.2 vs R 4.6.2: `opal-sandbox/benchmarks/nlminb-r46/`.
* Optimiser comparison: `opal-sandbox/benchmarks/optimizers/`. Its statement
  that the dynamics account for most of the non-composition gradient cost came
  from cut tapes that keep quantities the full model drops; the gradient
  refactor study corrects it.
