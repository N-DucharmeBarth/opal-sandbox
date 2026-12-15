---
date: 2026-12-15
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2HBpyaHLxcYgNWFW41
topics: [stage-1b, planning, engine, prototype, milestone, catchability]
issues: [281, 293, 294, 295, 296, 297, 298, 299, 300, 301, 302, 303, 304, 305, 306]
prs: []
title: Stage 1b (new engine) planned - P1 prototype, 14 issues posted (#293-#306)
---

## What happened
* Scoped milestone "Stage 1b: new engine" from DESIGN §8.1 and everything milestone 1 reserved for 1b. Record: sandbox branch claude/opal-stage-1b-orchestrator, orchestration/opal-stage-1b/ (proposal, spec outline, drafts, review, STATUS table).
* Prototype P1 (event-walk engine against opal_model(), dev 549945f): objective identical (difference 0) on Opakapaka, IO yellowfin, bigeye and a two-season variant; same tape and run time; MakeADFun 5-9x faster on the large models; per-event composition evaluation 1.5-1.7x the gradient time, so batch after the walk.
* One independent review of the issue set (2 blocking, 15 should-fix), all fixed before posting.
* Posted by the user: decisions #293-#295, spec #296, work #297-#305, validation #306; milestone due 2027-03-19; #281 dated 2027-01-04 to 01-15.

## Decisions (and why)
* Moved out of 1b: analytic q (stage 8), saturating Dirichlet-multinomial (after April), F output options (stage 3), projections and get_*() on the new engine (stages 2-3).
* Proposed (open in #293-#295): 0.2.0 engine frozen for v6 objects until stage 4; string setting catchability_unit (legacy "centred") so golden stays exact; an internal "0.2.0 view" built off the tape for downstream functions.
* Kept in 1b by the user: cubic-spline selectivity (#305); a quarterly dt = 1/4 equivalence test in #299.

## Gotchas / lessons
* Downstream functions read the 0.2.0 data list, not just the report: "keep the report shape" was not enough (review B-1/B-2 class of finding).
* Converting a fixed or shared centred q to uncentred changes the model; only estimated single-index q converts exactly.
* This session could not read upstream via gh api or start sessions (lineage depth 8): in-process subagents did the prototype and the review.

## Open threads
* User decides #293-#295; then an implementation orchestrator starts #296 and #281.
* Scope the stages 5-7 (blue shark) milestone before 1b ends: three weeks to the April freeze.
