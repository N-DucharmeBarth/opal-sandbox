# A setting that Stan refuses is an error before sampling; a test that failed by chance (part of #301)

`test-mcmc-processes-v7.R` failed once in 14 runs on a loaded machine.

**Cause.** StanEstimators starts a process for each chain and reads what one wrote before it ended only while another is still alive. When all end at the same moment, that text is lost. `opal_mcmc()` then says "It gave no reason", which is true of what it got. The test with `adapt_delta = 2`, which Stan refuses in both processes at once, expected the reason. Repeated on a loaded machine, that call lost it in 1 of 122 runs.

## What this changes

* `opal_mcmc()` stops before sampling, on both engines, when `adapt_delta` in `control` is not a number between 0 and 1, or `max_treedepth` not a whole number from 1. Before, the chains were started and failed, and the reason could be missing.
* The test of what a process wrote has one process that waits until the session has read the other. It no longer depends on time or load.

Another reason that a process gives, such as an error in a `.Rprofile`, can still be lost when all processes end at once. That is in StanEstimators. The warning names the known causes in either case.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

Nothing known: such a run failed before too.

### NEWS entry

None: a run that failed before is refused earlier now.

## Checklist

- [ ] `devtools::check()` passes locally (not run; the files concerned were)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed (none changed)

## Tests

*(Result of 51 runs of the file under load to come, running.)*

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HpcoiHBws3qZUnSRk
