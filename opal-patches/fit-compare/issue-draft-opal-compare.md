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
             reference = 1L)
opal_phase_records(x)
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
Returns a data frame with class `opal_comparison` (one row per fit, a `fit`
column with the names) and a `print()` method; the data frame stays usable
as is.

### `opal_phase_records(x)`: an accessor for one fit's phase records

The article's "What the fit records" chunks read
`fit$fit$diagnostics$optimisation$phases` directly and build the table with
`vapply()`. A small exported accessor returns it instead:

* one row per phase: `phase`, `free` (the parameters with any element free,
  comma-separated), `n_free`, `objective`, `max_gradient`, `max_gradient_kkt`,
  `n_passes`, `elapsed`;
* `par` and `active` (the full parameter vector at the end of the phase, and
  which elements were free) as list-columns, so
  `records$par[[1]][!records$active[[1]]]` gives phase 1's held values;
* an unphased fit gives one row (the whole fit as phase 1); an unfitted object
  errors.

`opal_compare(what = "phases")` stacks `opal_phase_records()` of each fit with
a `fit` column, so the two cannot disagree.

### Reuse

* `opal_multistart()` builds its per-start table with the same helpers, so
  the two report the same columns the same way (no change to its output
  columns or values).
* `what = "phases"` (one row per fit and phase, from `opal_phase_records()`)
  and `opal_phase_records()` itself replace the hand-built tables in the
  Phased estimation article.

## Changes

- [ ] `R/opal-compare.R`: `opal_compare()`, `print.opal_comparison()`,
      `opal_phase_records()`, internal column extractors shared with
      `opal_multistart()`.
- [ ] `opal_multistart()`: use the shared extractors; output unchanged
      (existing tests pass unchanged).
- [ ] Phased estimation article: replace the local `compare()` helper with
      `opal_compare()` and the hand-built phase tables with
      `opal_phase_records()` / `opal_compare(what = "phases")`.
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
* `opal_phase_records()`: a two-phase fit gives two rows whose `objective`,
  `par` and `active` equal the stored records; an unphased fit gives one row;
  `opal_compare(what = "phases")` equals the stacked records.
* No change to fitting: no smoke timing change expected.

## Out of scope

A `summarise =` argument (user-defined extra columns, as in
`opal_multistart()`); comparing fits of different models (different data or structure) beyond the
objective and checks, and statistical comparisons (AIC, likelihood-ratio
tests): possible later additions.

---
_Drafted with [Claude Code](https://claude.ai/code)_
