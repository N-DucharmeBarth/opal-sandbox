## What this changes

Issue: #183 (part of #180). Uses #181's `opal_attach_fit(diagnostics = )`.

`opal_fit()` stores, in `x$fit$diagnostics$optimisation` and at the final
point (after any Newton steps):

* `gradient`: the gradient, named like `fit$opt$par` (one extra `gr()`
  call);
* `max_gradient`: its maximum absolute value;
* `max_gradient_kkt`: the maximum over the parameters not held at a bound,
  where held means within `1e-8` of a bound with the gradient pointing out
  of the feasible region (at the lower bound `g > 0`, at the upper bound
  `g < 0`), i.e. a Karush-Kuhn-Tucker point for that parameter;
* `kkt_masked`: the names of the held parameters (`name[i]` for elements of
  vector parameters, as in the bounds).

`opal_check()` adds `max_gradient_kkt` and `kkt_masked` to its fit metrics,
computed from the gradient it already evaluates. It still passes or fails on
the raw `max_gradient`: the masked value is reported only, so no fit changes
from passing to failing or back. It does not read the stored diagnostics, so
it works as before on objects fitted with earlier versions.

One internal helper, `.opal_kkt_gradient()`, computes both from `par`, the
gradient and the bounds; the held-at-bound rule (`.opal_kkt_held()`) is the
one the Newton polish from #178 already used, now shared (same rule and
tolerance, no change in the polish).

Design choices (agreed before the PR): the record also keeps the raw
`max_gradient`; `kkt_masked` uses element names (`rdev_y[3]`, as in the
bounds) while `gradient` is named exactly like `fit$opt$par`; the bound
tolerance is an absolute `1e-8`, the same as the Newton polish.

* `R/opal-lifecycle.R`: helpers, `.opal_optimise_attach()` (computes the
  gradient; takes the RTMB object), `.opal_newton_polish()` (shared held-at-bound
  rule), `opal_check()` and its roxygen. `R/opal-fit.R`: `opal_fit()` documents the optimisation record.
* `tests/testthat/test-gradient-kkt.R`: the mask on synthetic vectors
  (outward at lower and upper masked, inward kept, tolerance, vector names,
  no bounds); the stored gradient matches `gr()` and the masked value equals
  the raw one when nothing is at a bound (small fixture); a fit with a tight
  upper bound masks that parameter in both the diagnostics and the check,
  the masked value is below the tolerance and the check still fails on the
  raw gradient.
* `man/opal_check.Rd`, `man/opal_fit.Rd`, NEWS.

## Numerical impact

Numerically inert: the optimiser's path, the fitted point and every check
result are unchanged. One extra gradient evaluation per `opal_fit()` call
(after the optimisation, not in it), so the smoke timing A/B is expected to
be unchanged.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (new fields only; readers treat them as optional; stored fits need no regeneration)
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KaQqDeR9EsZZgFC6D
