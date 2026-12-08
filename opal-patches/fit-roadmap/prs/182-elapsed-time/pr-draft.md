## What this changes

Issue: #182 (part of #180; the last sub-issue of #180)

`opal_fit()` stores elapsed times, in seconds, in
`x$fit$diagnostics$optimisation$elapsed`:

* `build`: everything before the first pass (applying `control`,
  `opal_build()`, building the RTMB objective);
* `passes`: one per `nlminb()` pass, the timing `.opal_optimise_passes()`
  already measures for `verbose` (#195), not timed again;
* `total`: from the start of the call to the end of the Newton polish, so
  `build`, the passes and the polish. Attaching the fit and `opal_check()`
  run after the record is written and are not timed.

The Newton record (`optimisation$newton`) gains its own `elapsed`, which
the total includes. The record goes through `opal_attach_fit(diagnostics = )`
(#181) like the rest.

Times depend on the computer. `x$fit$diagnostics` is not part of the fit
identity, so `opal_fit_compatibility()` and `dev/compare-stored-fits.R` are
unaffected. Older objects lack the field.

* `R/opal-lifecycle.R`: `.opal_optimise()`, `.opal_optimise_polish()`,
  `.opal_optimise_attach()` (`elapsed` is stored last, after #183's gradient
  fields). `R/opal-fit.R`: `opal_fit()` documents the
  fields.
* `tests/testthat/test-elapsed-time.R`: build and one time per pass present
  and non-negative, build + passes (+ polish) at most the total; the polish's time is included in the total;
  the fit and its identity do not depend on the times.
  `test-gradient-kkt.R` expects the new field in the record names;
  `test-fit-verbose.R` leaves the times out when comparing records across
  verbose levels.
* `man/opal_fit.Rd`, NEWS.

## Numerical impact

Numerically inert: the optimiser's path and fitted point are unchanged
(Opakapaka quickstart with and without Newton steps, and from a jittered
start: same `opt`, records apart from the times, and check results as
`dev`). Two `proc.time()` calls per fit; the smoke timing A/B is expected
to be unchanged.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (new fields only; stored fits need no regeneration)
- [x] Roxygen documentation regenerated if signatures changed

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KaQqDeR9EsZZgFC6D
