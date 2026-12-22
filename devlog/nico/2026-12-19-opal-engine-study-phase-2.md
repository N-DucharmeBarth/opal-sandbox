---
date: 2026-12-19
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2J5J6dvSoQcfPPtUSm
topics: [engine, random-effects, scaling, stage-1b, mcmc, performance]
issues: [340, 351]
prs: []
title: Engine study phase 2 - reduced rank, state space, tape diet, WCPO convergence and deviation window
---

## What happened
Phase 2 of the engine study prototyped the changes of order for stage 1b and finished the WCPO bigeye question. Workers (Sonnet, own containers): P1 reduced-rank recruitment bases inside opal (AR(1) eigenbasis, B-spline, MULTIFAN-CL-style orthogonal polynomials penalised and Laplace, plus one deviation per year), P2 a standalone state-space RTMB prototype, P3 WCPO convergence and an exact tape diet, P4 a WCPO NUTS pilot. A Fable session wrote the synthesis (`engine-study-final.md` on `claude/opal-engine-study-final`); an Opus fact-check found 40 corrections (none changing a conclusion), all applied. Inputs for the synthesis: `sources-index.md` and `factual-notes.md` on `claude/opal-engine-study`. Issue draft 7 (prior sampling and pushforward) added.

## Decisions (and why)
* The k^2 Laplace cost belongs to the log R formulation: reduced rank at fixed r is about k^1.1-1.2 per outer iteration (build time still k^2.2); the state-space prototype is about T^1.04 with a sparse, banded inner Hessian (prototype, not opal; known-catch harvest rate with random states untested).
* WCPO bigeye: the near-singular inner directions are within-year recruitment contrasts, not end deviations; fixing sigma_R (or tying quarters within a year, or any reduced-rank basis) lets the Laplace fit converge.
* Deviation window for an opal option: cohorts seen by <= 20 composition observations at selectivity > 0.1 (data curvature < 1) = last 6-7 quarters on WCPO and io-yft. It addresses poor information, not convergence. A deviation fixed at 0 needs bias adjustment b = 0.
* Final document written by Fable from the index and notes; report-revision.md stays as the archived phase 1 record.

## Gotchas / lessons
* `tmbad.sparse_hessian_compress` must be ON for the dense formulation (memory) and OFF for a sparse one (first Hessian 20 s vs 1,756 s at T = 2000).
* Basis models change the meaning of sigma_R (AR(1) bases are not variance-preserving) and need bias adjustment from diag(B B').
* An exact tape diet (composition likelihood and vectorised dynamics) halves each WCPO Laplace call (108 -> 61 s per outer iteration) but not the iteration count.
* Joint NUTS on WCPO: no draws in 2 h (about 42 s per warm-up iteration); 26 sampled parameters lack a proper prior.
* Workers running several jobs at once give ±30-50% timings; brief "one job at a time" when timings matter. A brief extended after a worker starts can be missed: message the worker directly.
* Worker cost can exceed the estimate (P3 13 USD against 5-7).

## Open threads
* Treatment of end deviations (tie to neighbour vs map to 0 vs tighter prior) not compared.
* State-space with opal's known-catch harvest rate and posfun cap: the main untested risk.
* Shared Claude Doc from engine-study-final.md (parent).
