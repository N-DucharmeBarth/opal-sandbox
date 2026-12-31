The outputs table sets the reported quantities on the new engine, also after a fit (#303)

## What this changes

Closes #303. For models set up with `opal_setup(cfg, engine = "event_walk")` the table `outputs` of
the configuration decides which quantities get a standard error:

* the four series of opal 0.2.0 (default), `recruitment`, `numbers` over a range of ages, and
  `vulnerable_biomass` of an index at the time of its observations, each also by partition;
* `opal_update(fit, outputs = )` puts another table on a fitted object. It keeps the fit, its check and
  the posterior draws, and optimises nothing but the random effects at the stored estimates. It
  refuses when the model no longer gives the fit's objective there;
* `opal_derived(fit, "outputs")` gives the values and standard errors as a table by time and partition.

`opal_fit()` calculates the table only when it is not the default one, so that default fits take no
longer. For the default rows use `opal_update(fit, outputs = fit$config$outputs)`.

A fit now keeps the Hessian of its fixed effects (`x$fit$hessian`), with a mark that says whether
standard errors can be taken from it, by the rule of #388, a hash of its content and a key of what it was
made for; one that does not match is made again. #310,
#314, #397 and #398 will read it.

Still refused: `fishing_mortality_*` (stage 3), `vulnerable_biomass` of a fleet (it has no single
time in a step), and every row but the default ones on the 0.2.0 engine.

## Numerical impact

None on a fit. On Opakapaka, `io_yft` and `opal_baseline` the engine's inputs, objective and gradient
are those of `dev` to the last bit, at the start and at a perturbed point; so are the optimum and
the number of iterations of an Opakapaka fit and of a small fit with random deviations.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (run without tests and vignettes: no error or warning, 2 notes,
      neither from this change; the test suite was run separately, file by file: 203 files, 53,802
      checks, no failure, 43 skipped)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed

## NEWS entry

- With the new engine (`opal_setup(cfg, engine = "event_walk")`) the table `outputs` of a configuration
  sets which quantities get a standard error: spawning biomass and depletion (default),
  recruitment, numbers over a range of ages, and what an index sees, each also by partition.
  `opal_update(fit, outputs = )` adds quantities to a fitted model without fitting it again, and
  `opal_derived(fit, "outputs")` gives the values and standard errors by time. No standard error is
  given for a fit whose standard errors would not be valid, and a message says why; nor for a value
  that is 0 or that no estimate moves (#303).

## What could go wrong

- A fit saved with the development version of 2026-12-31 (after #304) reads and can be updated, with the usual
  warning that the code of the engine has changed. It has no stored Hessian, which is then made once: seconds
  with fixed effects, longer with random ones. An older one of the new engine reads, but `opal_update()` stops
  and asks for a new object, as it does without this change.
- Saved fits grow by the Hessian: `io_yft` (310 parameters) from 0.37 to 1.06 MB, `opal_baseline` (294)
  from 6.2 to 6.8 MB.
- `x$config$outputs` changed by hand stops with an error that names `opal_update()`.
- A table with other rows makes `opal_fit()` take longer, by one more tape (3 s on `io_yft`, 6 s on
  `opal_baseline`) and about 2 to 3 ms per value; `check = FALSE` leaves it out. `opal_multistart()` and `opal_jitter()`, once
  they work on this engine, would do it for each start.
- The standard errors are on the natural scale. For values close to 0 an interval of two of them can go
  below 0.
- Depletion by partition is relative to the unfished output of the same partition.

Vignettes: none shows the new engine yet. The one on uncertainty should show `opal_update(fit, outputs = )`
when the new engine becomes the default.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2Jg6s1zext4JSbg9RQ
