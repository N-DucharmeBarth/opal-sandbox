---
date: 2026-12-20
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2J5J6dvSoQcfPPtUSm
topics: [engine, stage-1b, random-effects, performance, design]
issues: [340, 351]
prs: []
title: Engine study phase 3 - the stage 1b pieces work together inside opal
---

## What happened
Phase 3 tested whether the stage 1b engine pieces compose, inside opal itself: option-gated patches on throwaway fork branches (`tmp-engine-proto*`), options off bit-identical to dev b69f483b. K wrote the interface contract and base; A state-space states, B catch and cap, C lean likelihoods and dynamics, E the operator walk (`dyn = "ops"`); D (Opus) merged them and ran a 121-cell compatibility matrix; T timed end-to-end fits; F built lean Baranov and checked the unfished trajectory. Fable revised the plan-first report with a "Compatibility with the stage 1b design" section; an Opus fact-check (16 corrections) followed. `HANDOVER.md` in `orchestration/opal-engine-study/` is the one-page entry point.

## Decisions (and why)
* Recommended 1b combination: deterministic state by default, scalar cap on F (`pope_cap_scalar`, +0.5-2.6% tape, exact when slack, finite where dev is NaN), lean multinomial, the operator walk, the tape diet; state-space as an option. 79 cells work, 37 with caveat, 0 conflict after fixes.
* User-binding for the production lean loop: time-varying selectivity allowed, unfished trajectory kept (it costs nothing on the tape), Baranov as well as Pope.
* Comparing reported quantities (ADREPORT) belongs in the 1b reference harness: a Baranov-under-ops bug left the objective exact but depletion wrong.

## Gotchas / lessons
* Objective-exactness tests miss errors in reported-only quantities.
* State-space in opal needs row-local observation operators (no cross-observation centring or batching); memory, not time, is its limit (out of memory at io-yft's 256 steps on 15 GB).
* Ask integration workers to classify each failure as a design conflict or a patch artefact: two of six were real (Baranov x ops M twice; deviation map inert under random states).
* Measured speed-ups compound only partly: io-yft Laplace 96.8 -> 13.1 min (tape savings 3.0x, driver 3.1x, together 7.4x).
* Briefs extended after a worker starts must be sent to the worker directly; parallel parent and sub-orchestrator briefs for the same worker happen: compare and send the difference.

## Open threads
* WCPO bigeye still has no verified optimum with sigma_R estimated.
* End-deviation treatment (tie vs map vs prior) not compared; the parent drafts the deviation-window issue.
* Lean Baranov's Laplace cost (inner Hessian 5.1x lean Pope); state-space cap tests with the scalar cap; fork branches to delete when the user says so.
