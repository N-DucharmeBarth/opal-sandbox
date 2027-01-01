---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [catchability, random-effects, laplace, mcmc]
issues: [302, 306, 361]
prs: []
title: With random effects opal averages over uncentred catchability
---

## Decisions (and why)
* **User: with random effects (Laplace), opal averages over uncentred catchability by default, with a setting to switch it off.** Centred and uncentred both stay options of the new engine. An issue of its own, after #302 and before the change of default.

## Learned
* Gemini found that the two forms are different models with random effects: the mean of the predictions depends on the deviations that are integrated out. In penalised fits they give the same estimates.
* Its advice (use uncentred there) was wrong in our simulations. RMSE of log B0, centred / uncentred / q integrated too: 0.304 / 0.313 / 0.304 with an index of 25 years; 0.327 / 0.461 / 0.327 with the last 15 years only (few sets make much of that gap; median error 0.070 / 0.104 / 0.070). A second study by a reviewer agrees. It is maximum likelihood against REML.
* Told wrong before: that both forms give the same fit without qualification. Corrected on the day.

## Open threads
* Bounds on an integrated q, comparison of fits with and without, an estimated `sigma_r`.
