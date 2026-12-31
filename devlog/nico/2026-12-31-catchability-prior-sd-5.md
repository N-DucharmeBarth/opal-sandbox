---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [catchability, priors, random-effects]
issues: [302, 303, 301, 411]
prs: [439, 440]
title: The prior on catchability keeps SD 5; standard errors of reported quantities are merged
---

## What happened
* opal pull request 439 (#303) is merged: the table `outputs` decides which quantities get a standard error on the new engine, also after a fit. 440 (the rename to `rdev_est`) is open.
* Random effects, Opakapaka on two hosted machines: TMB's compression of the Hessian, which the new engine always uses, cuts the memory of a fit from 4.2 to 0.8 GB and makes a gradient 1.9 to 2.7 times slower. Without it the memory of a build grows by about 250 bytes for each operation of the tape and random effect, so opal can know the need before it builds.

## Decisions (and why)
* **User: the default prior on the uncentred catchability keeps SD 5 on the log scale, final.** Tried on five models: B0 moves by at most 0.36% with the full data; SD 1.5 moves it by up to 4%, and with little data and a bad start it tripled it.

## Gotchas / lessons
* `opal_mcmc(num_warmup = 1e5)` was read as 1 on today's engine and kept its draws: repeat such runs. Fixed with the MCMC part of #301.
* Do not compare the speed of two engines on a busy machine: a first run said that both take the same time.

## Open threads
* Compress always, above a size, or by a setting: for the user, when the runs of IO yellowfin are in.
