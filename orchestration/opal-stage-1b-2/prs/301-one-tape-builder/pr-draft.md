# Build the tapes of an opal_obj in one function

## What this changes

First step of #301 (part A). The object's runtime, a phase's tape and MCMC's joint density each called `RTMB::MakeADFun()` themselves. They now call one internal function, `.opal_make_tape()`, so that the new engine can be added in one place. The two builders of the old class `opal_fit` are unchanged.

The function takes prior weights (`prior_mapped_only`) from the object's map, never from the map of the tape, as before. `fixed_deviations` stays an argument: only the object's own runtime sets it.

No NEWS entry: internal.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

Results, messages, errors and classes are unchanged.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that `dev` has or that come from the checkout)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (no exported signature changed)

## Tests

`test-make-tape.R` checks that a phase tape takes mapped-only prior weights from the object's map, and that the three tapes get the object's `makeadfun_args`. Both mistakes, made on purpose, passed 26 existing test files that touch phases, priors and `makeadfun_args`; the new tests fail on each. Whole suite (not extended): 40,649 expectations in 168 files, 0 failures, 0 errors, 345 skips.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
