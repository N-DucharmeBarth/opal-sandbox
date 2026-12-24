You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch (issue #388). Report only; do not change, push or comment on anything. Plan about an hour.

Use R 4.6.2, on Windows if you can. Rscript is usually not on the PATH there; look in "$LOCALAPPDATA/Programs/R" and "C:\Program Files\R". If you do not find R 4.6.2, say so.

Setup (Git Bash):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-388 && cd opal-review-388
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 388-no-standard-errors
  git checkout --detach 8b4d69cf      # stop and say so if this commit is not there
  git diff 59bd47ab...HEAD            # the change
If packages are missing, restore the project's library as .github/CONTRIBUTING.md describes. For comparisons with the version before, use `git worktree add ../opal-before-388 59bd47ab` and load each with `pkgload::load_all()` in its own R process.

Run the tests of the change with NOT_CRAN=true: testthat::test_local(filter = "^(estimates-no-se|outputs-by-name|spec-348-.*|converged-at-bounds)$")

Read the diff in full with the code around it. Write your own findings before you read any pull request text or notes. Reproduce every claim you make.

What the change does: `opal_estimates()` gave ordinary-looking standard errors in cases where none is valid. Now it gives none (every `se` and `se_method` is NA, random effects included), with a message, when
* the Hessian is not positive definite, or
* a parameter is held at a bound by the rule of `opal_check()`; the message names the parameter and the bound and says to fix it there and refit.
It also says so when `RTMB::sdreport()` fails or gives nothing. The standard errors that opal computes now come from opal's exact Hessian. `summary()` says why a fit check failed when the stored check knows it. Fits, estimates and objectives do not change.

Decisions of the project lead (do not report them as bugs, but do report code that does not do exactly this, and say so if one is statistically wrong):
1. No standard error is shown when it is not valid; opal does not hold a parameter fixed or recompute on its own. The user fixes the parameter and refits.
2. A parameter at a bound removes all standard errors, also when the full Hessian is positive definite.
3. An `sdreport` that the user supplies is judged by the fit's current `opal_check()`, else by its own `pdHess`; the help says so.

Review areas:
1. **Can an invalid standard error still be shown?** Try fits stopped early, flat and nearly flat parameters, redundant parameters, parameters at, near and just outside a bound, fixed and random effects, legacy fits without a configuration, stored fits read from a file, fits changed with opal_update() after the check, checked and unchecked fits, supplied sdreports of this and of another fit.
2. **Can a valid one be withheld?** Good fits, a single NA in a good fit, a parameter that is close to a bound but not held, very different parameter scales, a Hessian on which `chol()` fails for numerical reasons only.
3. **Does it agree with `opal_check()`** in every case where both can say something?
4. **The advice in the message.** Paste the printed code as it stands: by the verb and by the map; B0, catchability, selectivity elements, mirrored and shared values, several parameters at once. Is the refit right, and are its standard errors those of the model with that value fixed (compute them yourself)?
5. **The numbers.** Compare standard errors of good fits with your own calculation from the Hessian, on the table's scale (delta method), and with the version before.
6. **Cost.** How many Hessians are computed for an ordinary fit, and does the time change on the larger bundled models?
7. **Tests.** Break each rule in the code and see whether a test fails. One line of an existing test changed (`test-outputs-by-name.R`): is that justified?
8. Help, CONFIG-SPEC and messages: true, and plain for a fisheries scientist?

Output: one markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each: file:line, a concrete input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean, what you did not run, and your system and R version.
