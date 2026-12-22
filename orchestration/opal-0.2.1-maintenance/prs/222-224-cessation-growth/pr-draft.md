Cessation growth: CV-implied default SDs at the curve's reference lengths; validate the log_rmax start (#222, #224)

Closes #222. Closes #224.

## Problem

* **#222.** With `growth_model = "cessation"` and `growth_sd_model = "sd"`,
  `opal_model()` uses the cessation curve at `A1` and `A2` as the reference
  lengths of the SDs (cessation has no L1/L2). `get_parameters()` set the
  default `log_SD1`/`log_SD2` from `log_L1`/`log_L2`, the bundled von
  Bertalanffy lengths that cessation does not use. The defaults were
  therefore not the CV-implied SDs that the documentation describes, and
  `get_map()` fixes them, so the mismatch stayed in a fit.
* **#224.** The cessation `log_rmax` start, `log((L2 - L1) / (A2 - A1))`, was
  not checked: `A1 == A2` gave `Inf`, `A2 < A1` or `L2 < L1` gave `NaN`, and
  the failure showed up later, far from the cause.

## Change

* `get_parameters()`, cessation + `"sd"`: the default SDs are
  `log_CV1 + log(mu_a[A1])` and `log_CV2 + log(mu_a[A2])`, where `mu_a` is
  the starting cessation curve computed with `get_growth()` exactly as
  `opal_model()` does. Von Bertalanffy and Richards are unchanged. The
  default `log_SD` prior means follow, since `get_priors()` takes them from
  the parameter values. Under `"sd"`, `A1` and `A2` must be modeled ages
  for this, so an invalid `A1` now stops in `get_parameters()` with
  `get_growth()`'s message instead of in `opal_obj()`.
* `get_parameters()`, cessation: stops when `(L2 - L1) / (A2 - A1)` is not
  finite and positive. The error gives `A1`, `A2`, `L1` and `L2`, names
  the condition that fails, and says to correct `A1`/`A2` (or `log_L1`/
  `log_L2`) or to supply the parameter list with `log_rmax` set.
* `?get_parameters` documents both.
* `?get_parameters` and `?get_sd_at_age` add a note on cessation + `"sd"`:
  `log_SD1`/`log_SD2` are absolute SDs, fixed by default while the curve is
  estimated, so the implied CV drifts as the fitted curve moves (as SS3's
  `CV_Growth_Pattern = 2`). Use `"cv"` or estimate the SDs to keep the CV
  relative to the fitted curve.

## Numerical impact

The objective at any given parameter vector is unchanged. Only the
starting values for cessation + `"sd"` change, and so the fixed SDs of fits
that use them. On the bundled parameter sets the default SD at `A2` falls
by 38-45%. The default curve flattens well below `L2` by `A2`, so the old
default implied a CV at `A2` about 1.7 times `CV2`. The SD at `A1` rises
by 10-24% when `growth_age_offset = 0`, and does not change when the first
age is absolute age 0. Details: Opakapaka SD2 5.74 -> 3.31,
`opal_baseline`/`wcpo_bet` SD2 16.5 -> 10.2 (offset 0).

No bundled data set, stored fit or golden reference uses cessation, so
none changes. Fitting the bundled data from the default cessation start
does not give a usable fit under either version, nor under `"cv"`, which
this PR does not change. The Opakapaka start is not finite, and
`opal_baseline` ends at a degenerate optimum. In practice, then, only
users who rely on the default SDs for their own cessation models see a
difference. Models converted from SS3 (e.g. the EPO bigeye case study) set
`log_SD1`/`log_SD2` themselves and are unaffected.

CONTRIBUTING counts changed default values as a numerical change. There is
no contract bump or regeneration here, because no saved fit is
reinterpreted: stored fits carry their own parameter values, and the
golden Opakapaka model (von Bertalanffy, `"cv"`) is unaffected.

## Verification

* New tests in `test-growth.R`:
  * the cessation + `"sd"` defaults reproduce the CV-implied SDs at `A1`
    and `A2` through `get_sd_at_age()` as `opal_model()` calls it, and
    match `"cv"` there, for `growth_age_offset = 0` (both reference lengths
    differ from L1/L2) and `-1` (only the one at `A2` differs);
  * one test for each #224 case: `A2 == A1`, `A2 < A1`, and `L2 <= L1`
    (through mocked bundled parameters, since L1 and L2 come from the
    bundled set).

  With the change reverted, 9 of the 12 new expectations fail: every
  check of a changed value. The 3 that pass are the two guards that the
  reference lengths differ from L1/L2, and SD1 at offset -1, which does
  not change.
* Full test suite (cefc118): 0 failures, 0 errors, 8076 passes, 4 skips
  (f3a3ff8: 8073).
  `R CMD check --no-manual --ignore-vignettes` (f3a3ff8): 0 errors. The 1 warning and
  4 notes were all there before this change: offline repository indexes,
  undeclared `data.table`/`pkgload`/`tibble` in tests, `.renvignore`,
  `dev/` and `codecov.yml`, and `head`/`tail` in the composition code.
* All three commits cherry-pick cleanly onto `main` (34e7515). `test-growth.R`
  passes there too.

Timing: no tape change. `get_parameters()` runs outside the objective, and
the benchmark models do not use cessation.

## NEWS

```
## Bug fixes

* `get_parameters()` with `growth_model = "cessation"` and
  `growth_sd_model = "sd"` now sets the default `log_SD1` and `log_SD2` to
  the SDs implied by `log_CV1` and `log_CV2` at the starting cessation
  curve's lengths at `A1` and `A2`, the reference lengths the model uses.
  Before, they used the unused `log_L1` and `log_L2`. On the bundled
  parameter sets, the default SD at `A2` falls by about 40%. Because
  `get_map()` fixes `log_SD1` and `log_SD2` by default, fits that use the
  default SDs change. Models that
  set these parameters themselves, and saved fits, are unchanged. An
  unbuilt object saved without parameters takes the new defaults when it
  is built (#222).
* `get_parameters()` with `growth_model = "cessation"` now stops with an
  informative error when `A2 <= A1` or `L2 <= L1`, instead of returning a
  non-finite `log_rmax` start (#224).
```

This fix is self-contained and cherry-picks cleanly onto `main` (v0.2.0)
for 0.2.1.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GFs3A63g9nJPVHNUT
