---
date: 2026-12-22
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
topics: [simulation, recruitment, bias-adjustment, release]
issues: [356, 358]
prs: [370]
title: PR 370 merged - simulate() with random recruitment deviations; note on init_bias_adj_a
---

## What happened
* `simulate()` failed for every model with random recruitment or initial deviations (#356): the dynamics used the deviations before their priors were evaluated. The priors now come first. Objective, gradient and fixed-effect simulations are unchanged.
* `opal_check()` says when initial deviations are estimated and `init_bias_adj_a` is absent (#358). The default stays 0; contract v6.
* An imported configuration no longer recomputes its inputs when only row names changed.

## Decisions (and why)
* The default of `init_bias_adj_a` stays 0 in 0.2.x: a default of 1 would change the bundled `io_yft_age_sf_fit` (initial numbers 16% lower). The rule by estimation mode is #361.
* Lambdas are not applied to simulated draws; the limits are documented in `?opal_build`.

## Gotchas / lessons
* RTMB's `simulate()` ignores the map: random deviations that the map fixes are redrawn unless the model is told which they are.
* Independent tests written from the issues found the `io_yft_age_sf_fit` conflict before any code was reviewed.
* A deviation that m steps or ages share needs a bias adjustment of 1/m, not 1, when integrated or sampled. The new message says "1"; its wording is corrected in the 0.2.4 release PR.

## Open threads
* 0.2.4: #372 open (#357, #349); #359 and #368 to follow; #369 in review.
