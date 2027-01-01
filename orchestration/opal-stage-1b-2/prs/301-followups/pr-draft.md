# Stored draws, summaries and checkpoints: five fixes after #441 (part of #301)

An automatic review of `dev` found these. Each was reproduced first and has a test. Stands on pull request 447 (readable names of parameters), which is merged first.

## What this changes

* **`opal_attach_mcmc()` refuses stored draws that were changed,** on both engines. Before, edited samples were sealed again as if opal had sampled them. On the new engine the same held for the bias adjustments, and a single number was applied to every event. The error says how to give draws of your own, as a list of `samples` and `warmup`.
* **`opal_derived()` stops for a summary by `opal_posterior()` that was made with another table of outputs** (new engine). Before, after `opal_update(x, outputs = )` it still gave the summary of the former table, without a word. The error has the call that makes it again. After a change back to the former table the summary is valid again.
* **`opal_posterior()` and `opal_check(scope = "mcmc")` stop for an object of another model contract** (new engine), as all other functions that evaluate the model do. `opal_read(strict = FALSE)` gives such an object for inspection.
* **Reading an older fit of the new engine keeps the names of the user.** `opal_read()` gives the parameter `rdev_y` its present name, `rdev_est`. It also renamed a target or a partition that the user had called `rdev_y`, in stored tables. Now only the columns with names of parameters change.
* **A grid can be resumed from a folder in which nothing can be written,** on both engines, if it has the checkpoints of all scenarios. Otherwise `opal_grid()` stops before the first scenario that it would have to fit, with the error that it had.

New messages, both *(proposed)* and in `dev/CONFIG-SPEC.md`: `mcmc_changed` and `posterior_outputs`.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## What could go wrong

* A script that edits `x$mcmc` and attaches it again stops now. It has to give the draws as a list.
* A summary by `opal_posterior()` that is stored in an object of the new engine from before this pull request does not say with which table it was made. It has to be made again.

### NEWS entry

Go under `# opal 0.2.9002 (development version)`:

> - `opal_attach_mcmc()` stops for stored draws that were changed since opal stored them, and `opal_grid()` resumes from a folder in which nothing can be written if it has all checkpoints (#301).

The other three concern only the new engine, which is not released.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented (above)
- [x] Roxygen documentation regenerated if signatures changed

## Tests

The whole suite with `NOT_CRAN=true`: 217 files, 55,618 expectations passed, none failed, 42 skipped. New: `test-followups-v7.R` (9 s). Two tests that imitate stored draws by editing them now give these the checksum of stored draws. 14 mistakes were made on purpose. 13 are noticed, one of them after an addition to the tests. The other leaves out a check for a folder that does not exist, and the next one gives the same error.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HpcoiHBws3qZUnSRk
