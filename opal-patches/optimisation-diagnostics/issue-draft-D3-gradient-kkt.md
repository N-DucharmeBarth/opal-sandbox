# Optimisation diagnostics 3/3: gradient vector and KKT-masked max gradient

Sub-issue of #<optimisation diagnostics>. Depends on D1; independent of D2.

## Problem

`opal_check()` computes the full gradient at the optimum but keeps only
`max(abs(gradient))`, so which parameters carry the remaining gradient (the
question #178 had to answer by hand) cannot be read from a saved fit. And a
parameter at an active bound with the gradient pushing outward (a
Karush-Kuhn-Tucker point) contributes its full gradient to `max_gradient`,
although the optimum there is correct, so the metric cannot tell such a fit
apart from one that stopped early.

## Change

- [ ] Store the full gradient at the final point (after any Newton polish),
      named like `opt$par`, in `x$fit$diagnostics$optimisation$gradient`.
      One extra `gr()` call.
- [ ] Store a KKT-masked max gradient alongside it
      (`max_gradient_kkt`) and the names of the masked parameters. A
      component is masked when its parameter is within a small tolerance of
      a bound and the gradient points out of the feasible region (at the
      lower bound `g > 0`, at the upper bound `g < 0`, for minimisation).
      One internal helper computes it from `par`, the gradient and
      `x$bounds`.
- [ ] Add the same two values to `opal_check()`'s fit metrics
      (`metrics$max_gradient_kkt`, `metrics$kkt_masked`), computed from the
      gradient it already evaluates. `opal_check()` keeps passing or failing
      on the raw `max_gradient`; the masked value is reported only.
- [ ] Document the metrics in `opal_check()`, `man/`, NEWS.

## Notes

* `opal_check()` recomputes its own values rather than reading the stored
  diagnostics, so it does not depend on them and works on older objects.
* No change to which fits pass, and no change to the optimiser's path.

## Tests

* Gradient vector present, named and of the length of `opt$par`.
* Masked equals raw when no parameter is at a bound (the Opakapaka fit).
* A synthetic fit with a tight bound: the at-bound component with an
  outward gradient is masked and named; an at-bound component with an
  inward gradient is not.
* `opal_check()`'s pass/fail is unchanged for both.
