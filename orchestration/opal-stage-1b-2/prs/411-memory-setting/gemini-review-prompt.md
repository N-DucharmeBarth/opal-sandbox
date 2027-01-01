You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one small branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-411 && cd opal-review-411
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-411-memory-setting 301-profiles-grid-mcmc
  git checkout --detach e86f91af
  git diff f45de1b1 e86f91af     # the change; f45de1b1 is pull request 441, not under review
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "save-memory|runtime|mcmc|names-models")'
and reproduce any claim you make. Keep to small models: without the compression a large one can use all the memory of the machine.

What the branch does (issue #411): with random effects (`random = `, Laplace approximation) the new engine (`opal_setup(cfg, engine = "event_walk")`) always uses TMB's compression of the Hessian, which saves memory. `options(opal.save_memory = FALSE)` switches it off. The engine of opal 0.2.0 stays as it is; its error, when the Hessian cannot be taped, now says what helps.

Intended (report code that does not do this, not the decision itself):
1. Saving is always on by default, with a setting to switch it off; the engine of 0.2.0 gives the same results as before, to the last bit. Both decided by the project lead.
2. The setting is an R option of the session and not part of a model: no object, identity or checkpoint has it. It goes along into the processes of MCMC chains.
3. Results with and without agree to rounding.
4. TMB's own setting is put back after use, also after an error.
5. With saving off, a message gives the memory that a fit will need when that is above 4 GB, once for each model and session, an estimate from the size of the model (three times 250 bytes for each operation and random effect).
6. The help gives the measured times: about the same for one fit on most machines tried, a fifth less in one long chain, for about five times the memory.

Look for (examples, not a checklist):
- a place where a model is built and the setting is not followed, or is followed for a model built earlier under the other value: fits, phases, multistart, profiles, grids, chains in processes of their own, after `opal_read()`;
- a setting of TMB that stays changed for the user's other RTMB models;
- an error that is wrongly taken for a shortage of memory, or hidden;
- a message that comes too often or not at all, is false, or whose call does not work when copied;
- help that an assessment scientist would misread;
- code that could be simpler without another result;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
