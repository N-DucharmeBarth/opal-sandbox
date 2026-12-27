# Build the tapes of an opal_obj in one function

## What this changes

First step of #301 (part A). The object's runtime, a phase's tape and MCMC's joint density each called `RTMB::MakeADFun()` themselves. They now call one internal function, `.opal_make_tape()`, so that the new engine can be added in one place. The builder of the old class `opal_fit`, `rebuild_opal_object()`, is unchanged.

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

`test-make-tape.R` checks that a phase tape takes mapped-only prior weights from the object's map, that the three tapes get the object's `makeadfun_args`, that only the object's own tape integrates over the random effects and records the deviations its map fixes, that `silent` is passed on, and that MCMC of a fitted object starts at the fit. Each of these mistakes, made on purpose, passed the existing test files that touch it; the new tests fail on each. Whole suite (not extended): 40,649 expectations in 168 files, 0 failures, 0 errors. The 37 files with tests that this run skipped were run again with `NOT_CRAN=true`: 9,011 checks, 0 failures; `test-make-tape.R` changed after that run (tests only) and passes, 24 checks. An independent review compared the object, phase and MCMC tapes with `dev`: identical values, gradients and simulations. Gemini's review found the same, and three gaps in the tests, now filled.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
