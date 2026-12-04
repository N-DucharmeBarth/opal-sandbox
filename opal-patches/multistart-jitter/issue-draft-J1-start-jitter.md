# Multi-start 1/2: `opal_fit(start = )` and `opal_jitter()`

Sub-issue of #<multi-start>, which has the full specification. Land after
#178 (both change `.opal_optimise()`).

## Change

- [ ] `start = NULL` argument of `opal_fit()` for an `opal_obj`: a named
      vector matching `opal_rtmb(x)$par`, finite and inside `x$bounds`,
      used as the first pass's starting point in `.opal_optimise()`. The
      fit is attached to `x`; `x$parameters` and the target identity are
      unchanged. Record the start in
      `x$fit$diagnostics$optimisation$start`. Reject `start` on the legacy
      `opal_fit(data, obj, opt)` path.
- [ ] `opal_jitter()` as specified: `n`, `scale` (scalar or named by
      parameter), `parameters`, `method` (`uniform`, `normal`), `seed` with
      the caller's RNG state restored, `include_start`, `around`
      (`"start"` or `"fit"`), clipping to the bounds.
- [ ] Export, roxygen (family "assessment workflow"), `man/`,
      `_pkgdown.yml`, NEWS.

## Tests

* `start = NULL` gives the same `opt` and evaluation counts as now.
* A fit from `start` equal to `opal_rtmb(x)$par` matches the default fit;
  from another start, `x$parameters` and the target identity are
  unchanged and the start is recorded.
* Invalid `start` (names, length, non-finite, outside bounds) errors.
* `opal_jitter()`: same seed gives the same starts; the global RNG state is
  unchanged afterwards; only the named parameters move; every start is
  within the bounds; elements tied by `map` move together (one element of
  `obj$par`).
* `opal_jitter(x, n = 7L, scale = 0.1, method = "uniform", seed = 174L)`
  reproduces the benchmark harness's Opakapaka starts (documents the
  equivalence; the harness itself is not changed here).

No benchmark baseline change: the default path of `opal_fit()` is unchanged.
