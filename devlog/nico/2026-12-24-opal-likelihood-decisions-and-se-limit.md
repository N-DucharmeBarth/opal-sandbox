---
date: 2026-12-24
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [standard-errors, residuals, simulation, likelihoods, random-effects, new-engine]
issues: [298, 299, 300, 312, 320, 340, 363, 388, 393, 403]
prs: [392, 399, 400, 401, 402]
title: Limit for standard errors 0.01 with an override, the four likelihood questions of the new engine, a residual method withdrawn
---

## What happened
* Opened: 399 (#320, article), 400 (bigeye benchmark that measures a fit), 401 (short message for a moved prior), 402 (#298 part 1). Issue #403: `simulate()` returns no compositions at all when a fleet or sample is left out.
* Gemini reviews of #298 part 2 and of #299 (engine core, equal to 0.2.0 to rounding) started.
* #340, first results on Indian Ocean yellowfin: penalised, Laplace and MCMC agree (sigma_R 0.345 and 0.346, final depletion 0.325 and 0.319).
* 0.2.4 stays on hold: the review of the #393 fix found two more faults.

## Decisions (and why)
* **#388, limit**: `opal_estimates()` withholds standard errors when the fit stopped more than **0.01** standard errors short of its optimum (first idea 0.1). Near 0.06 up to 19% of the standard errors of a large model were more than 10% off, near 0.01 2%. Finished fits stop at 0.0004 or closer, four Laplace fits with 256 random effects at 0.00016 or closer. A message explains it when `opal_check()` passed. The user can override the limit, with a warning; not for an invalid Hessian or a parameter at a bound.
* **#300, small samples**: no residual for a multinomial or Dirichlet-multinomial sample that counts as less than one fish: no set of proportions can vary that much, so the size is a weight, not a distribution. Printed, in the table, the captions and the help. The Dirichlet keeps its residuals.
* **#300/#363, simulated sizes** are rounded up or down at random, right on average (replaces the nearest whole fish of 22 December).
* **#300/#363, lambdas** are followed in simulated data and residuals where the weighted term is a known distribution (normal, multinomial); else a warning.
* **#300, Dirichlet with empty bins**: a message; the user pools the bins or keeps the small constant.
* **#300, slow residuals**: all of them exact, expected time first; no fast approximation, which makes residuals look too small.
* **#312**: a plot and table of observed against expected mean size by year, which also give the Francis weights.

## Gotchas / lessons
* `oneStepPredict(method = "cdf")` was recommended for index residuals after checks in which the random effect hardly moved the index. With a precise index an exact 0.5 comes out as 1.34. Check a method at the edges of its range first (now in `ORCHESTRATION.md`).
* The README's credits were added to `README.md` only; the render workflow rebuilt it from `README.Rmd` and removed them. Edit the `.Rmd`.
* A worker reads messages only between turns: a decision sent during a long run arrives after it. Ask for a confirmation.

## Open threads
* #388 with the new limit after PR 399; second Gemini look at #393; #351: penalty for catch lost where selectivity finds no fish.
