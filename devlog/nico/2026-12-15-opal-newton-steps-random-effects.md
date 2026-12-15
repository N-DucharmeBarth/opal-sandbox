---
date: 2026-12-15
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2HBpyaHLxcYgNWFW41
topics: [estimation, newton, random-effects, stock-recruit, stage-1b]
issues: [178, 296, 301, 314]
prs: []
title: ADMB -hess_step (ss3-doc #131) checked against opal - Newton steps for random effects (#314)
---

## What happened
* A colleague pointed to nmfs-ost/ss3-doc#131 (ADMB `-hess_step`: Newton steps with the inverse Hessian after optimisation). opal already has it since #178: `opal_fit(newton_steps = )`, exact RTMB Hessian, bounds held, step-halving, record on the fit; documented in the quick start and `?opal_fit` (0.2.1).
* Gaps found and routed: #314 (stage 1b, off the critical path, after #281) adds Newton steps for random-effect models with a finite-difference Hessian of the marginal gradient; #301 gains an acceptance line (Newton steps unchanged on the new engine); the default `newton_steps` (0 today; the README quick start fails the gradient check) is a decision in milestone 1's cleanup backlog.
* DESIGN.md §11 note drafted (carried by #296's PR): a less correlated stock-recruit parameterisation (mean recruitment and steepness, B0 derived), to consider, not planned.

## Decisions (and why)
* No new design work: opal's polish already exceeds ADMB's (bounds, monotone objective). Rick Methot's "switch to Newton earlier" idea not pursued (Cole Monnahan doubted its value early in optimisation).

## Gotchas / lessons
* The pkgdown site host is not reachable from cloud sessions; links to it were taken from `_pkgdown.yml` and the 0.2.1 sources, not opened.

## Open threads
* User decides the default `newton_steps` (milestone 1 cleanup PR).
