# CI: weekly check of main and dev with the newest packages

## What this changes

A new workflow, `newest-packages.yaml`. Once a week, on Sunday two hours after `R-CMD-check`, it sets up R from `renv.lock`, updates every package (CRAN's newest release; for SparseNUTS and StanEstimators, which `renv.lock` takes from GitHub, the newest commit), and runs `R CMD check` with all tests. The other workflows use `renv.lock`, so they never run what a new user installs that day.

* It checks `main`, which users install, and `dev`, side by side.
* The run's summary lists every package that differs from `renv.lock`.
* It does not run on pull requests. It can also be started by hand.
* A failure usually comes from another package. `R-CMD-check` of the same Sunday, with `renv.lock`, shows whether `dev` itself is at fault. GitHub mails a failed scheduled run to the person who last changed the schedule.
* One paragraph in `CONTRIBUTING.md`.

GitHub runs a schedule only from the default branch. So the same commit goes to `dev` and to `main`, in two pull requests from one branch that starts at `main`. No cherry-pick is needed, and a later merge of `main` into `dev` has nothing to do.

What could go wrong: when a server that the run needs does not answer, the run fails without a fault in opal; start it again. It happened once in the trial.

### NEWS entry

None: nothing changes for users.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [x] `devtools::check()` passes locally (no R code changes)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (none changed)
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (none changed)

## Tests

Run once on the fork with a push as its trigger, on 2026-12-29, R 4.6.2:

* `main` (0.2.4): 34 of 209 packages newer than `renv.lock`, among them RTMB 3.0, TMB 1.9.27 and ggplot2 4.0.5. 10,644 checks, 0 failures, the 2 known notes, 33 minutes in all.
* `dev`: (07db2d71): the same packages. 48,074 checks, 0 failures, the same 2 notes, 56 minutes.

Both GitHub packages were at their newest commit already, so the trial did not install a newer one.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
