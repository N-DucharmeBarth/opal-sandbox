---
date: 2026-12-22
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [stage-1b, selectivity, compositions, bias-adjustment, release]
issues: [296, 358, 359, 361]
prs: [367]
title: Three decisions - double normal joiners, samples without catch, initial-age bias adjustment
---

## What happened
Three questions from the stage 1b specification and the 0.2.4 wave were settled with the user, after measuring each one.

## Decisions (and why)
* **Double normal joiners stay as they are**; documented, looked at again in stage 5. An age-based curve differs by up to 0.0016 between quarters and years; a length-based one by 9e-8 between cm and mm.
* **Composition samples without catch**: stage 1b compares them with numbers at age times the fleet's selectivity (default preset). 0.2.4 only warns. Where there is catch both predictions are the same, so only these samples change: 69 of 1,114 in `io_yft_data`, 10-21% of the sample size of fleets 10, 12 and 13.
* **`init_bias_adj_a` default stays 0 in 0.2.x**, with a message when initial deviations are estimated without it. This replaces the "align the default" part of the decision of 2026-12-20. A default of 1 is right only for random-effect and MCMC fits; the rule by estimation mode comes with contract v7.

## Gotchas / lessons
* #358 said no stored fit would change. The bundled `io_yft_age_sf_fit` would have: initial numbers 16% lower. The author of the independent tests found it.
* "Make the defaults consistent" was not a sufficient reason; the user's question about the rationale showed it.

## Open threads
* Six of the eight ENGINE-SPEC questions are still with the user; what the harvest-rate cap bounds (#351) is the main one.
