# Say when a fit has no valid standard errors

## What this changes

Closes #388.

opal gives no standard error that is not valid. When standard errors are asked
for (computed, or from a given `sdreport`), `opal_estimates()` now returns every
`se` and `se_method` as `NA`, random effects included, with a message that says
why, if

* the Hessian is not positive definite (`opal_estimates_hessian`), or
* a parameter is held at a bound (`opal_estimates_at_bound`; the rule behind
  `at_bound`). The message names the parameters and their bounds and says to fix
  them there and refit: with a configuration, in table units with
  `parameter_values()`; without one, in engine values with `opal_update()`, or
* the fit stopped short of its optimum, or a parameter is outside its bounds
  (`opal_estimates_not_optimum`): the largest Newton step over the parameters
  not held at a bound is more than 0.01 standard errors. It is an estimate from
  the slope and curvature at the fitted point and does not detect another,
  better minimum (`opal_multistart()`). Default and stored fits are far inside
  it (at most 0.0004). Where a fit that passed `opal_check()` is short, the
  message says why that can be.

**`max_distance` (new, last argument of `opal_estimates()`, default 0.01).** The
largest distance at which standard errors are given. A larger value shows them
for a fit up to that far, with a warning every time
(`opal_estimates_distance_override`); the message names a value that works. It
overrides this rule only: never a Hessian that is not positive definite, a
parameter at a bound or one outside its bounds. In stopped fits of the models
studied, within 0.01 about 98% or more of standard errors were within 10% of
those at the optimum; between 0.01 and 0.1 some were several times off.

It also says so when `RTMB::sdreport()` fails or gives nothing
(`opal_estimates_no_se`), when the Hessian cannot be computed, and when the
fit's current check ended in an error. A failing `sdreport()` used to stop with
an R error. Estimates and `at_bound` are unchanged. `print()` of a fitted object
now names on a "Failed on:" line every reason a failed fit check stored
(`summary()$failed_on`).

**A given `sdreport`.** It must be of the fit: the same parameter names, the same
values (estimated or not), else `opal_estimates_argument`. One made with
`ignore.parm.uncertainty = TRUE` used to give standard errors of 0 for fixed
effects; it now gives `NA`, and opal judges the Hessian itself.
With random effects, theirs are still given, without the fixed effects'
uncertainty, and a message says so (`opal_estimates_conditional_se`).

**The Hessian test.** A current `opal_check()` of the fit decides. Without one,
the `sdreport` that `opal_estimates()` computes is given `opal_check()`'s exact
Hessian and tested the same way. An `sdreport` you give is judged by its own
`pdHess`, so on an unchecked, very flat fit a numerical Hessian can still show
standard errors; run `opal_check()` to be sure.

**Existing tests.** No expectation changed; two set-ups did. The helper
`spec348_sdreport()`, a stand-in for `sdreport()`, now has a zero gradient
except at a bound, as a finished fit would: with the true gradient of the
starting values the new rule rightly withholds the standard errors those tests
of names, units and order look at (a new test checks that). And in
`test-outputs-by-name.R`, "standard errors are at the fit's estimates...": its
reference `sdreport()` now gets `hessian.fixed`, because a numerical Hessian is
1.7e-6 (relative) from the exact one. The expectation and tolerance are
unchanged. The same test
also gets a different set-up and one more expectation: its two fits now run 4
iterations instead of 2, so that they are within 0.01 of their optimum, and it
expects finite standard errors, so that it cannot compare `NA` with `NA`.

**Why.** At a point that is not a minimum `sdreport()` can still return ordinary
looking values. At stopped or displaced fits, 2 to 62% of the finite ones were
more than 1.5 times off their value at the optimum (up to 10 times); one stored
case-study fit showed 88 of 92 of them. With a parameter at a bound the values
come from the whole Hessian: up to about 2 times the standard error with that
parameter fixed, for parameters correlated with it.

**Who is affected.** A fit with any parameter held at a bound now has no
standard errors, including one that passes `opal_check()` as converged at
bounds, until the parameter is fixed and the model refitted. So has a fit that
stopped short of its optimum (an iteration limit, a loose tolerance) or lies
outside its bounds, until it is continued. The advice printed gives a new
`control`, because `opal_fit()` otherwise keeps the fit's own limit.

### NEWS entry

- **Changed output:** `opal_estimates()` returns no standard error (every `se`
  `NA`) when the Hessian is not positive definite or a parameter is held at a
  bound, and says why (`opal_estimates_hessian`, `opal_estimates_at_bound`,
  `opal_estimates_no_se`, `opal_estimates_not_optimum`) (#388). Fix a
  parameter held at a bound and refit to get the others'. A fit more than 0.01
  standard errors short of its optimum, or outside its bounds, has none
  either; `max_distance` allows a longer distance, with a warning
  (`opal_estimates_distance_override`). `print()` of an object names why a fit
  check failed. A given `sdreport` of another fit is refused, and one made
  with `ignore.parm.uncertainty = TRUE` no longer gives 0 for fixed effects;
  random effects keep theirs, with a message that they are conditional
  (`opal_estimates_conditional_se`). Standard errors of good fits also change
  slightly, being from the exact Hessian (quickstart: 0.9999 to 1.004). No
  fitted value changes. A failing `RTMB::sdreport()` no longer stops it with
  an R error.

## Numerical impact

Reported standard errors only; no fit, estimate or objective changes.
Standard errors of good fits also change slightly, because `opal_estimates()`
now computes them from the exact Hessian: new over old is 0.9999 to 1.004 on
the quickstart.

- [ ] No change to model output
- [x] Changes model output (described above)

**Checked after the last rebase.** The full suite ran on `dev` a53ae269
(17,742 expectations, 0 failed, 29 skipped). After rebasing on c4926d37 (#400,
#401) `R CMD check` (which runs the fast tests) and the test files those two
and this PR touch were run again.

## Checklist

- [ ] `devtools::check()` passes locally (not run; `R CMD check` was, without vignettes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (only reported standard errors change; no golden output holds them)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GTntZaUs9tWrQQ86u
