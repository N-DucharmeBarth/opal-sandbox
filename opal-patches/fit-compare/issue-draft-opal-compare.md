# `opal_compare()`: compare fitted objects side by side (fits and diagnostics)

## Motivation

Comparing fits of the same model (different starts, phase plans, settings,
`newton_steps`) is now a routine step, and the fitting roadmap records
everything needed for it on each fitted object. But there is no function for
it: the Phased estimation article (#188, PR #211) defines its own helper,

```r
compare <- function(...) {
  fits <- list(...)
  data.frame(
    fit = names(fits),
    objective = vapply(fits, function(f) f$fit$opt$objective, numeric(1)),
    max_gradient = vapply(fits, function(f) f$validation$fit$metrics$max_gradient, numeric(1)),
    check = vapply(fits, function(f) isTRUE(f$validation$fit$passes), logical(1)),
    row.names = NULL
  )
}
```

and builds the per-phase table by hand. `opal_multistart()` has its own
internal table builder (`.opal_multistart_table()`) for the same kind of
columns. Users reach into `x$fit$opt`, `x$validation$fit$metrics` and
`x$fit$diagnostics$optimisation` directly, which ties their code to the
object's internal layout.

## Proposal

A new exported function in the "assessment workflow" family:

```r
opal_compare(..., what = c("fit", "diagnostics"), parameters = FALSE,
             reference = 1L, summarise = NULL)
```

* `...`: fitted `opal_obj`s, named (`opal_compare(one = fit_a, two = fit_b)`),
  or a single named list of them (for example `ms$fits` from
  `opal_multistart(keep = "all")`). Unnamed arguments get `fit_1`, `fit_2`, ...
  Unfitted objects error with a clear message.
* `what`: which column groups to include, one or both:
  * `"fit"`: `objective`, `delta` (to the lowest objective among the fits),
    `n_par` (estimated fixed effects), `convergence` (`nlminb()` code),
    `max_gradient`, `positive_hessian`, `check_passed` (from the stored
    `opal_check()` result; `NA` if the fit was not checked).
  * `"diagnostics"`: from `fit$diagnostics$optimisation`, where present:
    `n_passes`, `n_phases`, `newton_steps` and `newton_stopped`,
    `max_gradient_kkt`, `n_kkt_masked`, `elapsed_build`, `elapsed_total`,
    plus the fn/gr evaluation counts of the passes. Columns a fit lacks (for
    example no Newton polish, or a fit attached with `opal_attach_fit()`
    without diagnostics) are `NA`, not errors.
* `parameters = TRUE`: add `max_abs_par_diff` against the `reference` fit and
  `largest_diff` (the expanded name of the parameter that differs most, e.g.
  `par_sel[1, 2]`); fits with a different parameter layout error with a clear
  message.
* `reference`: index or name of the fit that `delta` and the parameter
  differences are measured against (default: the first; `delta` stays
  relative to the lowest objective).
* `summarise`: an optional function of a fitted object returning a named
  numeric vector (as in `opal_multistart()`), appended as columns, with the
  same reserved-name check.

Returns a data frame with class `opal_comparison` (one row per fit, a `fit`
column with the names) and a `print()` method; the data frame stays usable
as is.

### Reuse

* `opal_multistart()` builds its per-start table with the same helpers, so
  the two report the same columns the same way (no change to its output
  columns or values).
* A phase-level view, `what = "phases"` (one row per fit and phase: `phase`,
  `free`, `n_free`, `objective`, `max_gradient`, `elapsed`), replaces the
  hand-built table in the Phased estimation article. It could equally be a
  separate small function; proposed here as an option of `opal_compare()` to
  keep one entry point.

## Changes

- [ ] `R/opal-compare.R`: `opal_compare()`, `print.opal_comparison()`, internal
      column extractors shared with `opal_multistart()`.
- [ ] `opal_multistart()`: use the shared extractors; output unchanged
      (existing tests pass unchanged).
- [ ] Phased estimation article: replace the local `compare()` helper and the
      hand-built phase table with `opal_compare()`.
- [ ] Roxygen (family "assessment workflow"), `_pkgdown.yml`, NEWS, tests.

## Tests

* Two Opakapaka fits (default start and a jittered start reaching the other
  minimum): `objective`, `delta`, `check_passed` match the objects; `delta`
  is 0 for the lower one and 0.743 for the higher.
* `what = "diagnostics"` on a fit with and without `newton_steps`, with and
  without phases, and on a fit attached without diagnostics: missing values
  are `NA`, no errors.
* `parameters = TRUE`: identical fits give 0; the two Opakapaka minima name
  the differing `par_sel` element; differing layouts error.
* A list input (`opal_multistart(keep = "all")$fits`) gives the same rows as
  passing the fits one by one.
* `opal_multistart()`'s table is identical before and after the refactor.
* No change to fitting: no smoke timing change expected.

## Out of scope

Comparing fits of different models (different data or structure) beyond the
objective and checks, and statistical comparisons (AIC, likelihood-ratio
tests): possible later additions.

---
_Drafted with [Claude Code](https://claude.ai/code)_
