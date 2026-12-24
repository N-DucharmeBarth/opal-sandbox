# Say when a fit has no valid standard errors

## What this changes

Closes #388.

opal gives no standard error that is not valid. When standard errors are asked
for (computed, or from a given `sdreport`), `opal_estimates()` now returns every
`se` and `se_method` as `NA`, random effects included, with a message that says
why, if

* the Hessian is not positive definite (`opal_estimates_hessian`; the test is
  `opal_check()`'s), or
* a parameter is held at a bound (`opal_estimates_at_bound`; the rule behind
  `at_bound`). The message names the parameters and their bounds and says to fix
  them there and refit.

It also says so when `RTMB::sdreport()` fails or gives nothing
(`opal_estimates_no_se`). A failing `sdreport()` used to stop with an R error.
Estimates and `at_bound` are unchanged. `print()` of a fitted object now shows
"Hessian not positive definite" beside a failed fit check that found it.

**Why.** At a point that is not a minimum `sdreport()` can still return ordinary
looking values. At stopped or displaced fits, 2 to 62% of the finite ones were
more than 1.5 times off their value at the optimum (up to 10 times); one stored
case-study fit showed 88 of 92 of them. With a parameter at a bound the values
come from the whole Hessian: up to about 2 times the standard error with that
parameter fixed, for parameters correlated with it.

**Who is affected.** A fit with any parameter held at a bound now has no
standard errors, including one that passes `opal_check()` as converged at
bounds, until the parameter is fixed and the model refitted.

### NEWS entry

- **Changed output:** `opal_estimates()` returns no standard error (every `se`
  `NA`) when the Hessian is not positive definite or a parameter is held at a
  bound, and says why (`opal_estimates_hessian`, `opal_estimates_at_bound`,
  `opal_estimates_no_se`) (#388). Fix a parameter held at a bound and refit to
  get the others'. No fitted value changes. A failing `RTMB::sdreport()` no
  longer stops it with an R error. Printing an object shows "Hessian not
  positive definite" when its fit check found that.

## Numerical impact

Reported standard errors only; no fit, estimate or objective changes.
Standard errors of good fits also change slightly, because `opal_estimates()`
now computes them from the exact Hessian: new over old is 0.9999 to 1.004 on
the quickstart.

- [ ] No change to model output
- [x] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run; `R CMD check` was, without vignettes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (only reported standard errors change; no golden output holds them)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GTntZaUs9tWrQQ86u
