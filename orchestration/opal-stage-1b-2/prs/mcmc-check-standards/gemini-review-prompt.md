You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one small branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-mcmc && cd opal-review-mcmc
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-mcmc-check-standards
  git checkout --detach a9cd67b6
  git diff 0d78cec3 a9cd67b6     # the change; 0d78cec3 is pull request 441, merged
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "mcmc|opal-object|biological-validation")'
and reproduce any claim you make.

What the branch does: it brings `opal_check(scope = "mcmc")` in line with good practice for Bayesian stock assessments (Monnahan 2024, doi 10.1016/j.fishres.2024.107024), on both engines.

Intended, decided by the project lead (report code that does not do this, not the decision itself):
1. The smallest effective sample size is 400 by default (it was 100). A looser limit can be given.
2. R-hat and bulk and tail effective sample size are checked for the parameters and for spawning biomass and both depletions in every time step. A series that is the same in all draws is left out; chains that are stuck at different values fail.
3. `summary()` and its print show the smallest effective sample size, the largest R-hat (each with its name), the divergences and the iterations at the largest tree depth, also when the check passed.
4. No management quantity is shown: no value of biomass or depletion in the check, its warnings or prints. The value of a parameter at its bound may be shown.
5. After a run that fails, earlier draws stay in its place only if they pass the limits of the new run too; a warning says which draws the object has and that the others are in `mcmc_history` (our choice).

Look for (examples, not a checklist):
- a series with the wrong name, step, chain or draw; random effects; `laplace = TRUE`; one chain; thinned or imported draws; draws with a warm-up that is stored too;
- NA, NaN or Inf in some draws; a parameter that never moves;
- a stored check or object of an earlier version that no longer prints, reads or is taken for a check of the new limits;
- draws lost, or kept without the user being told;
- time and memory with many draws of a large model;
- messages that are false or whose call does not work when copied; help an assessment scientist would misread;
- code that could be simpler without another result;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
