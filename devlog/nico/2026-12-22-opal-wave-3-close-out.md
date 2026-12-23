---
date: 2026-12-22
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [workflow, review, stage-1b, simulation, release]
issues: [296, 300, 309, 356, 358, 363]
prs: [367, 370, 374, 375, 376]
title: Wave 3 closed; workflow changes; ENGINE-SPEC after its Gemini review
---

## What happened
* Merged: 367 (DESIGN, CONTRIBUTING) and 370 (#356, #358: simulation with random recruitment deviations). Opened: 374 (#359, #368), 375 (ENGINE-SPEC, #296), 376 (CONFIG-SPEC). 109 finished `tmp-*` branches deleted from the fork, archived first.
* Gemini reviewed ENGINE-SPEC on its own: the walk reproduces 0.2.0 to 1e-15; 5 blocking, 7 should-fix, 16 rules without a test. All taken; a third review found nothing blocking.
* Evaluation and figures of the wave: `orchestration/opal-milestone-1/wave-3/` (sandbox PR 39).

## Decisions (and why)
* **Gemini straight after the first Claude review**; the second Claude review is only a fallback when the user cannot run Gemini within a day or so. Gemini found blocking problems in 9 of 11 PRs, the second Claude review one in 5 PRs.
* **Memory check and extended tests before any review.** Three problems surfaced only afterwards.
* **A fresh orchestrator once per wave**, first after 0.2.4 is released.
* **Separate test authors stay on all code PRs** with a specification (a proposal to limit them was declined).
* **Simulated data and residuals follow the new engine's rules for legacy models too**: whole fish, rounded to the nearest, sample totals kept. Fits are unchanged.

## Gotchas / lessons
* `simulate()` in RTMB stops when a random vector is used before its density. Put the densities of random effects before the walk.
* The harvest-rate cap was negative at very small rates with a soft setting; the reciprocal form is not.
* A proposal rested on a claim about merge conflicts that the log did not support. Check the claim before putting it to the user.
* An item that is only on the orchestrator's list is not in anyone's scope: two limits of `simulate()` were missing from #363.

## Open threads
* 371, 372, 374, 375 and 376 wait for their checks. #369 and #297 are in their fix rounds.
* For the user with #363: how lambdas enter simulated data. Before #300: pooled tails for the Dirichlet.
