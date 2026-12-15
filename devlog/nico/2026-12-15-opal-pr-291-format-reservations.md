---
date: 2026-12-15
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [milestone-1, configuration, reservations, catchability]
issues: [285]
prs: [291]
title: PR 291 merged - stage 1a format reservations, q kept centred, analytic q reserved
---

## What happened
* PR 291 (#285) merged into opal dev (aa6b48c). It adds:
  * the `config_format` setting (read-only);
  * `move()` keyed by destination area name;
  * `version_map$month` (NA in 1a);
  * `outputs` columns `target`, `age_lower` and `age_upper`;
  * the exported `opal_catchability(fit)`, which gives uncentred q per index from the fit's report.
* Spec reserves uncentred stored q for stage 1b (config_format bump plus migration, unfished-equilibrium start rule) and analytic (profiled-out) q.
* Reviews: Claude pre-PR (6 should-fix), two scoped fix checks, Copilot (1 comment: lambdas in the analytic q formula, fixed in the spec).

## Decisions (and why)
* D5 narrowed: the tables keep the engine's centred q in 1a. Converting to uncentred q needed a model evaluation, left q stale after data edits, and made priors and bounds exact only at one parameter vector. Stage 1b removes centring, so the conversion becomes exact at no cost then.
* Analytic q: closed-form weighted mean of log residuals with likelihood and prior lambdas; lognormal index, no time-varying q; under MCMC it must be sampled or integrated. Engine work not before 1b (form "analytic", stage 8).

## Gotchas / lessons
* The worker found a plain-R evaluation (0.05-0.12 s) instead of a tape (1-15 s) after the pause; the decision still held on semantics, not speed.
* Crossing messages again: conditions arrived after the worker's push. Put them in the first message.

## Open threads
* PR 289 (#246) is being rebased onto aa6b48c (conflicts in verbs, spec, setting docs).
* #243 adds the setup checks and stage messages for these reservations, including a message when q is fixed or shared.
