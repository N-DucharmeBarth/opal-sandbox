---
date: 2026-12-24
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [release, mcmc, random-effects, residuals, new-engine]
issues: [298, 299, 320, 340, 351, 365, 388, 393]
prs: [392, 399, 400, 401, 402, 404, 405]
title: Stage 1a has no open issue left; opal_mcmc() starts its chains in the wrong place; 0.2.4 is released first
---

## What happened
* Merged into `dev`: PRs 399 (#320), 400, 401, 404 (#388) and 402 (#298 part 1). `dev` b5d3d735 is green (21,451 checks) and still gives the results of 0.2.1. Stage 1a has no open issue left.
* Opened: PR 405 (#298 part 2: catch, index and composition tables of the new engine; models still run on the 0.2.0 engine).
* Gemini's second look at #393: nothing blocking, no change to the code; two tests and one sentence in NEWS added. The release head is 1fe78a25 (PR 392).
* #340, Indian Ocean yellowfin, finished: Laplace and MCMC agree (final depletion 0.307 and 0.303 with sigma_R 0.6; 0.325 and 0.319 with sigma_R estimated at 0.345 and 0.346). The largest gap is in U_MSY, 0.177 and 0.173, 0.8 posterior SD.
* The sampler comparison on that model gives no reason to change the default metric (`"stan"`).

## Decisions (and why)
* **0.2.4 is released first**, with the start bug of `opal_mcmc()` as a known problem in the GitHub release notes; the repair is separate. The bug is not new, 0.2.4 corrects wrong residuals, and nobody uses opal in earnest yet, so there is time for a proper repair.
* **#351**: the default penalty also covers catch that is lost because a selectivity finds almost no fish (comment posted; code with #299).

## Gotchas / lessons
* `opal_mcmc()` with its defaults (metric `"stan"`, finite bounds) passes the starting values as they are, but SparseNUTS reads them on the logit scale of the bounds: a start of 15 with bounds 0 and 22 becomes 21.99999. Runs that converged are right. In the yellowfin model no chain had arrived after 300 iterations.
* Converting the starts is no repair: the sampler then stops on NaN. Sampling without bounds works, but needs a proper prior on every parameter (#365).
* Of the posteriors in the package, `assessment_example.rds` was made this way and converged; the two others used the dense metric and start correctly.

## Open threads
* The issue for the start bug, and whether opal's MCMC check always notices a run that never arrived.
* #340: the prior on sigma_R when it is estimated (proposed: lognormal, centre 0.6, SD 1 of the log; it moves sigma_R by 0.06 standard errors).
* Checks of PRs 392 and 405; Gemini's second look at #299; `main` into `dev` after the release.
