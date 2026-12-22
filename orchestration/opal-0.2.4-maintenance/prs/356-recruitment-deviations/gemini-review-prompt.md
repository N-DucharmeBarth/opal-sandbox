You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request: the branch 356-recruitment-deviations of N-DucharmeBarth/opal, opened against N-DucharmeBarth-NOAA/opal `dev`. Report only; do not change the branch.

Setup (in a terminal). Use R 4.6.2 (the version opal's CI and the sandbox use).
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-356 && cd opal-review-356
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 356-recruitment-deviations
  git diff origin/dev...fork/356-recruitment-deviations     # the change (head 1261c5fb, base 0163d856)
  git checkout fork/356-recruitment-deviations
Read the diff in full and the code around it, plus dev/DESIGN.md §2 and §5-7 and dev/CONFIG-SPEC.md. Read the PR description on GitHub only after you have written your own findings. If R is available, run devtools::test(filter = "simulate|spec-35|initial-devs|opal-fit"), and reproduce any claim you make.

What the PR does: issues #356 and #358. (1) opal_rtmb(x)$simulate() failed for models with random recruitment deviations (rdev_y) or initial deviations (init_rdev_a). opal_model() now evaluates the two recruitment priors before the initial state and the dynamics, so that the simulated deviations drive the simulated population. Random deviations that the map fixes keep their values, in opal_rtmb() and rebuild_opal_object(); the runtime data carry a field fixed_deviations for this, used only inside simulate(). (2) opal_check() says, in a message of class opal_init_bias_adj_default, when initial deviations are estimated and the data have no init_bias_adj_a.

Intended design decisions (do not report them as bugs, but do report code that does not implement them):
1. No objective or gradient changes, and fixed-effect simulations with the same seed are the same as before.
2. An absent init_bias_adj_a still means 0 (issue #358 proposed 1). Only the message is new. The rule by estimation mode is issue #361.
3. simulate() draws from the priors and likelihoods without lambdas and penalties. This is stated, with its size, in ?opal_build.
4. Documented limits: random deviations that share a map level are drawn separately; a model built directly with RTMB::MakeADFun() redraws fixed deviations; a prior in data$priors on a random deviation block makes simulate() fail.
5. Project principle: statistical correctness overrides computational gains unless explicitly over-ruled. Report any approximation the PR does not state.

Review areas (examples, not a checklist): other ways objects reach the changed code (legacy import, stored fits read with opal_read(), fits made from a data list, opal_from_fit(), init_from(), opal_update()); shape and size edge cases (all deviations fixed, one free deviation, both blocks random, no initial deviations, missing map or random); other readers of anything changed (summary(), print methods, report fields, MCMC, projections, vignettes, saved results); tests that skip in a plain local run or on CRAN, or that would still pass if the change were reverted; Windows paths and quoting; documentation and NEWS against behaviour. Specific to this PR:
- whether the simulated observations follow the model's own distribution given the drawn deviations, including the bias adjustment;
- any term evaluated in another order that could change the objective, the report or the random number stream;
- opal_osa(), opal_mcmc() and opal_multistart() on the same models;
- when the opal_check() message appears and when it should not (deviations fixed by the map, vector supplied, scope = "mcmc").

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
