# Say when a fit has no valid standard errors

## What this changes

Closes #388.

`opal_estimates()` now gives one message when standard errors were asked for
(computed, or from a given `sdreport`) and cannot be used:

* `opal_estimates_hessian`: the Hessian is not positive definite. This includes
  the case where the Hessian can be inverted and some standard errors look
  ordinary: they are not valid, because the point is not a well-determined
  minimum.
* `opal_estimates_no_se`: `RTMB::sdreport()` failed or gave no finite value.

The message says which, how many are `NA`, and points to `opal_check()`. The
Hessian test is that of `opal_check()`, so a parameter held at a bound does not
trigger it. It is quiet with `sdreport = FALSE` and for a good fit with a single
`NA`.

Also fixed: a failing `sdreport()` stopped `opal_estimates()` with an R error
instead of returning `NA` standard errors.

The standard errors themselves are returned as before. `summary()` is unchanged.

### NEWS entry

- `opal_estimates()` says when the standard errors it was asked for cannot be
  used: a Hessian that is not positive definite (`opal_estimates_hessian`), or
  `RTMB::sdreport()` failing or giving no finite value (`opal_estimates_no_se`)
  (#388). It also no longer stops with an R error when `sdreport()` fails.

## Numerical impact

None. No estimate or standard error changes.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2GTntZaUs9tWrQQ86u
