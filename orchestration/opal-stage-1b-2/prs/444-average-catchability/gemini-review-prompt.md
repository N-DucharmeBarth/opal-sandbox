You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-444 && cd opal-review-444
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-444-average-catchability 302-catchability-unit
  git checkout --detach 10afa7fa
  git diff 1c0b6fcf 10afa7fa     # the change; 1c0b6fcf is another pull request (#302), not under review
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus rule R41 and section 8 of dev/ENGINE-SPEC.md and sections 5.2 and 5.12 of dev/CONFIG-SPEC.md. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "average-catchability|catchability-unit|setup-catalogue|phases|mcmc-v7")'
and reproduce any claim you make.

What the branch does (issue #444): in a model with random effects (Laplace approximation, new engine) opal averages over an uncentred catchability q together with the random effects, as restricted maximum likelihood does. Setting `average_catchability`: "auto" (on for `catchability_unit = "uncentred"`, off for `"centred"`), "yes", "no".

Intended (report code that does not do this, not the decision itself):
1. Decided by the project lead: on by default for uncentred q, with a setting to switch it off; both units stay options.
2. Centred models, penalised fits, and configurations stored before do not change, to the last bit.
3. Without a prior on q, B0 and its standard error are the same in both units when averaged.
4. q is still shown with its standard error; priors on it count; a fixed one stays fixed; a shared or mirrored one is averaged over once; each block or season has its own.
5. Bounds on q have no effect in the fit and with `opal_mcmc(laplace = TRUE)`; the setup says so for bounds of the user. Joint MCMC keeps them, so its posterior does not depend on the setting.
6. With phases, only the last one averages. `simulate()` keeps an averaged q. `random = TRUE` in the rows of q wins over the setting.

Known, no need to report: with `sigma_r` estimated too, averaging is not better in our simulations; objectives with and without averaging cannot be compared.

Look for (examples, not a checklist):
- a model that averages when it should not, or the other way round: only some q estimated, a q without observations, no other random effect left, all random effects fixed, profile points, grids, `init_from()`, `opal_update()`, stored objects;
- a wrong estimate or standard error of q or B0; a starting value, jitter or phase that uses an old q;
- priors or bounds lost, or kept where they have no meaning, without a message;
- MCMC that samples another density than stated;
- messages that are false or whose call does not work when copied; help an assessment scientist would misread;
- code that could be simpler without another result;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
