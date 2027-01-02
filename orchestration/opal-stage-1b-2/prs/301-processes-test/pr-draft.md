# Two small points after #451: a test that failed by chance, and the earlier draws in the error of `stop_on_failure` (part of #301)

## 1. The test

`test-mcmc-processes-v7.R` failed once in 14 runs on a loaded machine.

**Cause.** StanEstimators starts a process for each chain and reads what one wrote before it ended only while another is still alive. When all end at the same moment, that text is lost. `opal_mcmc()` then says "It gave no reason", which is true of what it got. The test with `adapt_delta = 2`, which Stan refuses in both processes at once, expected the reason. Repeated on a loaded machine, that call lost it in 1 of 122 runs.

### What this changes

* `opal_mcmc()` stops before sampling, on both engines, when `adapt_delta` in `control` is not a number between 0 and 1, or `max_treedepth` not a whole number from 1. Before, the chains were started and failed, and the reason could be missing.
* The test of what a process wrote has one process that waits until the session has read the other. It no longer depends on time or load.

Another reason that a process gives, such as an error in a `.Rprofile`, can still be lost when all processes end at once. That is in StanEstimators. The warning names the known causes in either case.

## 2. The object in the error of `stop_on_failure`

An automatic review of #451 found this. With `check_args = list(stop_on_failure = TRUE)` the error of a failed check has the object with the new draws. If the object had draws before, these were missing in it, and the choice between the two was not made.

`opal_attach_mcmc()`, and so `opal_mcmc()` and `opal_grid_mcmc()`, now make the choice first and stop then. The object in the error is the one that the function would have returned without `stop_on_failure`: the same draws, the others in `mcmc_history`, and the same warning.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

Nothing known: such a run failed before too.

### NEWS entry

None: a run that failed before is refused earlier now.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed (none changed)

## Tests

The whole suite with `NOT_CRAN=true`: 224 files, 56,604 expectations passed, none failed, 42 skipped. The repaired `test-mcmc-processes-v7.R` was run 51 times with other work on all cores: none failed. In these runs the waiting process waited its full two minutes, because the message of the other did not reach the test (found by Copilot). That is corrected, tests only: the file takes 41 s in place of 161. `test-mcmc-draws-chosen.R` has the new test of the object in the error, for both choices.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HpcoiHBws3qZUnSRk
