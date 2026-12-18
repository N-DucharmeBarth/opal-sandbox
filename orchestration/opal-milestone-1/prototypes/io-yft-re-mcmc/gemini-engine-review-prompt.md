You are an independent reviewer of a performance and estimation study for the R package opal (fisheries stock assessment on RTMB/TMB). Report only; change nothing.

Setup (terminal):
  git clone https://github.com/N-DucharmeBarth/opal-sandbox sbx && cd sbx
  git fetch origin claude/opal-milestone-1-io-yft-re-mcmc claude/opal-milestone-1-engine-review claude/opal-milestone-1-engine-validation
  git worktree add ../run origin/claude/opal-milestone-1-io-yft-re-mcmc
  git worktree add ../review origin/claude/opal-milestone-1-engine-review
  git worktree add ../valid origin/claude/opal-milestone-1-engine-validation
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal && git -C opal checkout 361e3e9
The study lives in orchestration/opal-milestone-1/prototypes/: io-yft-re-mcmc/results.md (the measurement run, ../run), io-yft-re-mcmc/engine-review.md (an independent review of it with its own experiments, ../review, scripts in engine-review/scripts), and engine-validation/ (a validation run in progress, ../valid). opal's engine is in opal/R (dynamics.R, likelihoods.R, recruitment.R, selectivity.R, model.R, opal-fit.R, opal-mcmc.R). If R 4.6 with RTMB 2.0 and TMB >= 1.9.18 is available, rerun what you need; the RDS outputs are in each output/ folder.

The questions the study answers, and its conclusions you should test:
1. Random effects (256 recruitment deviations) on a full-size tuna model: the build ran out of memory until TMB::config(tmbad.sparse_hessian_compress = 1); the Laplace fit then took 79 min from a warm start and failed from opal's default start. The review claims 4.5 min by rescaling the outer optimiser with the penalised fit's covariance and reusing the Hessian factor in the inner solve. Is the method sound, is it the same optimum, and does it generalise (the validation run finds little gain from rescaling on a 46-random-effect model)?
2. The random-effect Hessian is "dense numerically, not only structurally", so sparse, banded and Lanczos-type methods gain nothing at this size. Is that right, and is the reparameterisation suggested (log recruitment as the random effect, banded Hessian) correct?
3. MCMC: poor mixing (R-hat 1.48) attributed to two fleets with almost no length data but freely estimated selectivity; the recommended defaults (dense metric from the Hessian, adapt_delta 0.9, bounds). Note the runs passed no bounds to the sampler. Is the diagnosis right and complete?
4. The tape: skipping zero-count composition cells in the Dirichlet-multinomial is claimed exact and -24% tape, -28% gradient. Check the identity (lgamma(0 + alpha) - lgamma(alpha) = 0 and the sum(alpha) shortcut) and the patch in engine-review.md.
5. Scaling to multi-region models (the extrapolation table) and the back-end conclusion: stay on RTMB; exact Laplace adequate to about 1000 coupled random effects; beyond that the number of Hessian columns limits any reverse-mode back end. Is the cost model sound? What does it miss (parallel Hessian columns, checkpointing, other approximations)?
6. Recruitment bias adjustment: opal applies bias_adj_y (an SS3-style ramp) inside get_recruitment() whatever the estimation mode. Following Methot and Taylor (2011, CJFAS 68:1744), the ramp is a penalised-likelihood correction and the full adjustment (1 in every year) should apply when deviations are random effects or sampled. Did the study's random-effect and MCMC fits use a ramp, and how would that change its numbers?

Output: a markdown report. Findings ranked: wrong conclusion / weakly supported / nit, then open questions. Each finding: the claim, the evidence (file:line, a number you reproduced or an argument), verified or plausible, and what to do. End with what you checked and found sound.
