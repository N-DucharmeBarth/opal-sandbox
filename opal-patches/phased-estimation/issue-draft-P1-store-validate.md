# Phased estimation 1/4: store and validate `phases` on `opal_obj`

Sub-issue of #<phased estimation>, which has the full specification. No
change to fitting in this PR: `opal_fit()` ignores `phases`.

## Change

- [ ] `phases = NULL` argument of `opal_obj()` and `opal_update()`, stored
      on the object like `map` and saved with it.
- [ ] Accept both forms: cumulative (map-shaped integers, element estimated
      from phase `k` on) and explicit phase sets (one map-shaped list of
      logicals per phase). An internal function converts the cumulative
      form to explicit phase sets; `NULL` means one phase with everything
      free.
- [ ] Validation (in `.opal_obj_parameters()` / `validate_opal_obj()`):
  * shape matches the parameter (length and `dim`); `NA` exactly where
    `map` is `NA`; unknown parameter names error;
  * elements sharing a `map` factor level have the same phases;
  * phases contiguous from 1, each freeing at least one element;
  * the last phase estimates every element the map estimates;
  * random-effect parameters free only in the last phase, and then all of
    their elements.
- [ ] Not part of `.opal_obj_identity()`'s `target` hash (like `control`):
      changing `phases` does not clear a fit.
- [ ] `summary()` prints the number of phases and the parameters freed in
      each.
- [ ] roxygen for `opal_obj()` and `opal_update()`, `man/`, NEWS (marked as
      not yet used by `opal_fit()`, or held back until P2).

## Tests

* Cumulative and the equivalent explicit form convert to the same phase
  sets; `NULL` and all-ones give a single phase.
* Each validation rule above errors with a clear message.
* `opal_update(phases = )` keeps an existing fit; the fit identity is
  unchanged.
* `save_opal_fit()` / `opal_read()` round-trip keeps `phases`.
