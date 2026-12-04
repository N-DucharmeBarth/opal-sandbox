# Phased estimation 3/4: random effects in the last phase

Sub-issue of #<phased estimation>. Depends on P2.

## Change

- [ ] Lift P2's error for phased models with random effects.
- [ ] Phases before the last: random-effect parameters held at their
      current values (normally the starting values, e.g. zero deviations)
      and dropped from the phase's `random`, so these are fixed-effect fits.
- [ ] Last phase: the object's full `random`, Laplace approximation as in a
      one-phase fit. Carry the random effects' final inner-optimisation
      values (`last.par.best`) into the attached fit.
- [ ] #178's Newton polish is fixed-effect only, so it is skipped (with its
      `random_effects` reason) when the last phase has random effects.
- [ ] NEWS.

## Tests

* A random-effects model phased with its random effects in the last phase
  matches the one-phase random-effects fit (objective within tolerance) and
  passes `opal_check()`.
* Random effects stay at their starting values through earlier phases.
* P1's validation still rejects random effects free before the last phase
  or only partly free in it.
