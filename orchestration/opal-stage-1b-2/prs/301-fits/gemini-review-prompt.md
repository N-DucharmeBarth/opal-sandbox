You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-301f && cd opal-review-301f
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-301-fits
  git checkout --detach 0d27ad28
  git diff 103bd2cf...0d27ad28     # the change (103bd2cf is the pull request before this one)
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md sections 2, 6 and 7 and, in dev/ENGINE-SPEC.md, sections 2, 3, 4 and 11 and rules R8, R9, R25, R29, R53 and R61. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "values-v7|object-v7|opal-gate|spec-301|opal-phases|lambdas|attach-random")'
and reproduce any claim you make.

What the branch does (third step of issue #301): a model set up with `opal_setup(cfg, engine = "event_walk")` (model contract v7) can now be fitted, also in phases and with random effects, checked, diagnosed and reported. The numbers come from one numeric pass of the engine (R/opal-values-v7.R); the fit is in R/opal-lifecycle.R and R/opal-phases.R; checks and diagnosis share their rules with the engine of 0.2.0.

Intended (report code that does not do this, not the decision itself):
1. The default stays the engine of 0.2.0, and no result changes there. Known exceptions are texts: the warning on a likelihood weight of 0 and the error on random effects in an early phase give a call that can be copied, and that warning no longer appears when another index or fleet that is fitted shares the parameter.
2. The two engines are expected to agree only with the legacy preset. With the default preset the new engine has other rules.
3. Models with random effects always use TMB's compression of the Hessian; the user's TMB and RTMB settings are restored after a fit, also one that fails.
4. A fit that does not take all of the catch warns (`opal_fit_catch_not_taken`) and fails the check `catch_reconstruction`; 0.2.0 could take more fish than there were.
5. A model with no fixed effect to estimate stops with `opal_fit_nothing_estimated`; `opal_report()` and `opal_diagnose()` still work on it.
6. `opal_estimates()`, comparisons, grids, profiles, multistart, residuals, MCMC, reference points and projections come with later steps; `.opal_gate()` stops them until then.

Known, no need to report: the names in `opal_report()` of the new engine can still change; a tape that a user makes again with `retape()` does not have the compression; EPO bigeye, a case study, converges fully on neither engine.

Look for (examples, not a checklist):
- any other difference with the default engine before and after the branch;
- numbers of a report, check or diagnosis that differ from the engine's own (`.opal_engine()` and the tape's report), or belong to the wrong fleet, year, step or partition;
- phases: elements freed, held or started wrongly, or constants and priors of a phase that differ from those of the final fit;
- random effects: starting values, the inner optimisation, the retry after a failed attachment, standard errors;
- a fit that is wrong or out of date and gives no error or warning; a sound one that is refused;
- settings, caches or runtimes left changed after an error or an interruption;
- errors, warnings and advice that are false, or that a user cannot act on;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
