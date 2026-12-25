---
date: 2026-12-25
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [residuals, random-effects, new-engine, release, ci]
issues: [299, 300, 340, 409]
prs: [407, 408]
title: Residuals of random-effect models through TMB's own means, no sum of our own; the site stayed at 0.2.3 after the release
---

## What happened
* PR 407 (0.2.4 into `dev`) and PR 408 (#340, article with the penalised, Laplace and MCMC reference fits of Indian Ocean yellowfin) opened. Issue #409: a data list without `len_mid` can use a variable of that name from the workspace.
* #299: Gemini's second look found nothing blocking. Two repairs: the penalty on lost catch had a false slope for a catch above 14 times the fish within reach; with natural mortality given by length, fish shorter than the length bins got M = 0 without a message, and setup will stop there.
* #300: all likelihoods written, equal to 0.2.0 on the four bundled models.

## Decisions (and why)
* **#300, residuals of random-effect models** (replaces the decision of 2026-12-24 to prototype our own sum): counts through TMB's `discreteSupport`, the Dirichlet through `splineApprox = FALSE`; the index is still to be tested. A calculation that fails gives a blank, not a wrong number. About today's speed, and much less code than our own sum, whose expected gain in time was a mistake: nearly all of the time is in the calculation itself, not in building the model. The problem is reported to TMB.

## Gotchas / lessons
* Publishing a GitHub release cancelled the site build of the push to `main`, and the build of the release event does not deploy, because its ref is the tag. Dispatch `pkgdown.yaml` on `main` after a release; remove the `release` trigger on `dev` before 0.2.9001.
* Check a finding for what lies behind it: a rounding value of -4e-171 in M led to the M of 0.

## Open threads
* Index residuals; the grouping of the counts and its time.
