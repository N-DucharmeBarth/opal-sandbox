# Check of the fixes for opal pull request 441: 681d39b7 against f45de1b1 (2027-01-01)

Both versions installed, R 4.6.2, StanEstimators 0.4.0, SparseNUTS 1.0.2. Nothing in opal was changed.

**Result: right, nothing blocking.** One part has gaps in its tests (T1), and there are three nits.

## Findings

**T1, should fix: four of 13 breaks are not noticed** by `test-mcmc-processes-v7`, `test-mcmc-grid-v7` and `test-grid-v7`:
* what a process wrote before it ended is not used (`said`). This is the only source of a reason for a `.Rprofile` that stops and for a setting that Stan refuses, so a test with `control = list(adapt_delta = 2)` would be worth having;
* only the density is wrapped, not its gradient;
* the temporary file is not removed;
* in a grid, `next` after a member that did not pass its fit check becomes `break`: the members after it are not sampled.

A fifth, a value that is not finite is noted also later in a chain, is not noticed either. It could only put a wrong "at the start" into the text of a run that fails for another reason.

**N1.** A reason from the file is not shortened, one from `said` is (300 characters). An error of 1,800 characters in each of two chains gives a warning of more than 3,600, with the advice behind it. One `substr()` for both.

**N2.** A process that ends without a word (`quit()`, or ended by the system for its memory) gives no "It said", as expected. The text then reads as before.

**N3, older than this commit, both engines, any `cores`.** When the density fails from some point *inside* a chain on, the run ends with values that are not finite, and `opal_mcmc()` stops with
"Stored MCMC samples must be a finite numeric iteration-chain-variable array." It is an error and not the warning of a failed run, and the cause is not named. The new file does not help: it takes only the first value.
I forced this (an error at every call after the 40th); I have no real model that does it. For `OPEN-ITEMS.md`, not for this pull request.

## What was run

| | |
|---|---|
| future hidden (a library without it, not a mock), both engines | The default call stops before sampling: "... need the package 'future', not installed here. Run install.packages("future"), or sample with cores = 1." `chains = 1`, `chains = 2, cores = 1` and a sampler of the user work |
| Draws and sampler diagnostics, old against new | Identical to the last bit: both engines, joint and `laplace = TRUE`, one and two processes |
| Speed | 9 and 11 microseconds a value on a model of 7 parameters. Whole runs, old and new: 4.5 and 4.6 s, 6.0 and 7.2, 12.6 and 13.4, 12.1 and 13.7 with other work on the machine; an earlier pair had 6.9 and 6.0, 12.4 and 12.1. No cost that can be seen |
| An infinite value now and then in chains that work | Draws, no message |
| Two processes that fail at once, each with its own error | Both reasons are there, each whole |
| `%` and a backslash in the error | Printed as they are |
| Refused setting, both engines | "It said: 2 is not a valid value for "delta" Valid values: 0.100000 <= delta <= 1.000000 ..." |
| `.Rprofile` that stops | "It said: Error in eval(ei, envir) : profile stops ...". One that only prints a message does no harm, but its message comes first in the text of another failure |
| One bound on B0 | "the density or its gradient is not finite at the start", then the advice on the bound: reads well |
| Another opal found by the processes, 0.2.0's engine | Fails on both versions; now it says "unused argument (fixed_deviations$rdev_y)", which names the cause |
| Interrupt after 14 s of sampling | TMB's settings are back, no file left, the next run works. I saw no child process called R afterwards, by name only |
| Standard errors with random effects only | Six quantities against a delta method of my own on the hand-written model (second differences, no RTMB): 6e-7 relative, values to 1e-13, NA where nothing moves. `opal_update(x, outputs = )` gives the same table. With nothing estimated still NA |
| Outputs of a model with fixed and random effects | Identical to f45de1b1 |
| Grid of four: changed by hand, NULL and without identity after a good one | The first keeps its draws; a warning names each of the two that cannot be read. An unreadable member first: an error, nothing lost. A sampler that fails for the second member: the other three have draws |

Breaks noticed (8): no check of the packages; the check also for one core; only future asked for; notes from the session too; a value changed by the wrapper; no note of a value that is not finite; no standard errors with random effects only; an error after a failed sampler taken as if draws were at stake.

Not checked: the whole suite, `renv.lock` against the hosted runs, Windows (processes, temporary files), a session without callr (only the text, through the tests), `io_yft`.
