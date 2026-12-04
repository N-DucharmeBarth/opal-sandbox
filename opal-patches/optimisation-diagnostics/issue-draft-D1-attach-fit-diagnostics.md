# Optimisation diagnostics 1/3: `opal_attach_fit(diagnostics = )`

Sub-issue of #<optimisation diagnostics>. Depends on #178 being merged
(it changes `.opal_optimise()` too).

## Problem

`opal_attach_fit()` resets `x$fit$diagnostics` to `list()` and has no way to
take diagnostics, so externally optimised fits (multi-start, other
optimisers, case-study scripts) put timings and gradients in
`provenance$metadata`. `.opal_optimise()` works around it by writing
`x$fit$diagnostics$optimisation` after the call.

## Change

- [ ] New argument `diagnostics = list()` on `opal_attach_fit()`, validated
      with `.opal_validate_named_list()` and stored as `x$fit$diagnostics`.
- [ ] `.opal_optimise()` passes its record (`n_passes`, `passes`, and #178's
      `newton` record) through the argument instead of assigning it
      afterwards. The stored object is otherwise unchanged.
- [ ] roxygen, `man/`, NEWS.

## Tests

* `opal_attach_fit(diagnostics = )` stores the list and it round-trips
  through `save_opal_fit()` / `opal_read()`.
* An unnamed or invalid `diagnostics` errors.
* `opal_fit()` gives the same `x$fit$diagnostics` as before the change.

No numerical change: benchmark counts and stored fits are unaffected.
