# Say when a fit has no standard errors: every `se` is `NA` with no message

Found in the #320 final run, opal `dev` 59bd47ab.

## What happens

On the EPO bigeye quarterly model (262 estimated parameters) `opal_estimates(fit)` returns 262 rows with `se = NA`. `TMB::sdreport()` gives `pdHess = FALSE` (the Hessian has 9 negative eigenvalues) and a covariance of `NaN`, so there is nothing to report. No message or warning says so, neither from `opal_estimates()` nor from `summary()`.

`NA` when a standard error cannot be computed is what the help says, so this is not a wrong number. But a user sees an empty column and does not learn that the fit is not at a well-determined optimum.

## Proposed

`opal_estimates()` and `summary()` give one classed message when standard errors were asked for and none could be computed, naming the reason (Hessian not positive definite) and pointing to `opal_check()`. When only some are `NA` (a width at a very large value in the north Pacific swordfish fit), the existing behaviour is enough.

## Acceptance

A test on a model with a flat parameter shows the message; a well-determined fit stays quiet.
