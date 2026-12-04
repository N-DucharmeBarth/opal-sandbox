# Optimisation diagnostics 2/3: elapsed time per pass and in total

Sub-issue of #<optimisation diagnostics>. Depends on D1 and on
#<verbosity> (`opal_fit(verbose = )`), whose per-pass timing it stores.

## Problem

How long each `nlminb` pass took, and the whole fit, is not stored, so
optimisation cost cannot be compared across models, runners or versions
from a saved fit.

## Change

- [ ] Store the elapsed seconds per pass and in total in
      `x$fit$diagnostics$optimisation$elapsed`, reusing the per-pass timing
      that `opal_fit(verbose = )` (#<verbosity>) already measures rather
      than timing again.
- [ ] #178's Newton polish gets its own elapsed time in its record, and the
      total includes it.
- [ ] Document the fields (`opal_fit()` details), NEWS.

## Notes

* Elapsed times are machine-dependent. `x$fit$diagnostics` is not part of
  the fit identity, so `opal_fit_compatibility()` and
  `dev/compare-stored-fits.R` are unaffected.
* Older objects lack the field; readers treat it as optional.

## Tests

* After `opal_fit()`: one non-negative elapsed time per pass, and a total
  at least their sum.
* With `newton_steps > 0`, the polish record has an elapsed time that the
  total includes.
