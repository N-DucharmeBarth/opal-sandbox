---
date: 2026-12-15
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2HBpyaHLxcYgNWFW41
topics: [stage-1b, planning, engine, contract, outputs, schedule]
issues: [293, 294, 295, 296, 299, 301, 302, 306, 307, 308, 309, 310, 311, 312]
prs: []
title: Stage 1b decisions 1, 1, 3 - old engine removed in 1b, outputs ported, finish by end of February
---

## What happened
* The project lead decided #293 option 1 (remove the 0.2.0 engine in 1b), #294 option 1 (`catchability_unit` setting, legacy "centred") and #295 option 3 (port downstream functions in 1b, no temporary 0.2.0 view).
* Six issues posted: #307 reference harness against opal 0.2.1 from a separate library, #308 `opal_from_legacy()` for seasonal models and `sel_fa_external`, #309 old engine and adapter removed with contract v7 and v6 rebuild, #310 projections, #311 `get_*()` and plots, #312 MSY, OSA residuals, sensitivity, validation, catchability.
* #293-#296, #299, #301, #302, #306 rewritten; milestone "Stage 1b: new engine" due 2027-02-26 (was 03-19). Record: sandbox orchestration/opal-stage-1b/ (STATUS table, proposal §7).

## Decisions (and why)
* Clean break: one engine, no throwaway code, output shapes designed once with partition columns (DESIGN §7); stage 4's contract items and parts of stages 2-3 move into 1b.
* Schedule recalibrated: milestone 1 was planned for 11 weeks and is finishing in about 2; 1b discounted to about a third of the first estimate (sequential critical path, exactness debugging, holidays), ending 02-26 with buffer to the April freeze.

## Gotchas / lessons
* Removing the old engine needs a live reference first: #307 reuses the benchmark harness's separate-library mechanism.
* `opal_from_legacy()` refuses `n_season > 1` and `sel_fa_external`; without #308 the NPO swordfish phase D models would be stranded.
* Estimating from planned board dates overstated the work several-fold; calibrate on merged-PR pace.

## Open threads
* Implementation orchestrator: #296 spec and #281 first; #297 when milestone 1's #243, #245 and cleanup PR merge; #307 early January.
* Stages 5-7 (blue shark) milestone to scope during February.
