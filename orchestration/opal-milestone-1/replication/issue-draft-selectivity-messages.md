# Two small selectivity messages: estimates off the length grid, and `unused_` slot names

Found in the #320 final run, opal `dev` 59bd47ab.

## What happens

* In the south Pacific albacore model built with the verbs, the logistic index selectivity is estimated with `l50` = 178 cm on a length grid whose bin midpoints run from 31 to 129 cm. Nothing says so: `opal_setup()` checks starting values against the grid, the fit and `summary()` do not check estimates.
* `parameter_values(cfg, "selectivity", slot = "peak", init = 100)` on a model with a logistic version stops, correctly, with: `'peak' is not a slot of form "logistic" (version 'F2'); slots: l50, l95_minus_l50, unused_3, unused_4, unused_5, unused_6.` The `unused_` names are internal.

## Proposed

* `summary()` of a fit lists selectivity locations outside the grid, beside the parameters at bounds.
* The error lists only the slots the form has, and says to choose versions with `fishery =` when forms are mixed.
