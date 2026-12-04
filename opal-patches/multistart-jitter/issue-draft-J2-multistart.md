# Multi-start 2/2: `opal_multistart()`

Sub-issue of #<multi-start>, which has the full specification. Depends on
J1.

## Change

- [ ] `opal_multistart(x, starts, ..., summarise, tolerance, keep)`: fits
      from each start with `opal_fit(x, start = , ...)`, catching errors
      and recording non-convergence.
- [ ] `table` (one row per start), `minima` (one row per distinct minimum,
      grouped by objective within `tolerance` and optionally by the
      `summarise` columns), `fit` (lowest-objective passing fit, attached to
      `x`), and `fits` per `keep`.
- [ ] `print()` method or a documented layout so the two tables read well
      in a console.
- [ ] Export, roxygen, `man/`, `_pkgdown.yml`, NEWS.

## Tests

* On a synthetic objective with two known minima, starts on either side
  are grouped into two minima with the right counts, and `fit` is the
  lower one.
* A start that errors or does not converge appears in `table` and is not
  chosen as `fit`.
* `summarise` columns appear in both tables; grouping by them separates
  minima with equal objectives.
* Opakapaka: the jittered starts of J1 reach one minimum, and `fit` passes
  `opal_check()`.
* `keep = "best"`, `"minima"` and `"all"` return the documented fits.
