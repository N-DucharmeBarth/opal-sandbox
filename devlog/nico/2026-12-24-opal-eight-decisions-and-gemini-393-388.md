---
date: 2026-12-24
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [residuals, standard-errors, projections, b0, outputs, credit, reviews]
issues: [298, 299, 311, 340, 379, 388, 393, 397, 398]
prs: [392, 394, 395, 396]
title: Decisions on residuals, B0, projections and the fit report; Gemini finds faults in the fixes of 393 and 388
---

Second entry of the day; the first is `2026-12-24-opal-standard-errors-residuals-replication.md`.

## What happened
* Merged into `dev`: 394 (faster tests), 395 (#379), 396 (credits). Posted: #397, #398. Started: #340 part A (IO yellowfin with penalised deviations, Laplace and MCMC on today's engine, the reference for the new one).
* #299: a Fable session reviewed the design before the build. No error in the equations; no test had the harvest-rate cap on more than one fleet, and four interfaces would have had to be reopened later. All taken.
* Gemini reviewed #298 part 1, #388 and #393, each after our own reviewer's go, and found blocking points in all three.

## Decisions (and why)
* **Index residuals go into 0.2.4 with #393**: for fits with random effects, large ones were cut off (a true 5 shown as 3.5). Gemini has a second look at what changed.
* **Partial first or last model years stay**, with a warning; rare, since analysts wait for a final last year.
* **B0 without the youngest age class** in the new engine: it is empty when spawning is counted, so an unfished stock stays at B0. Fish spawning in the step they recruit into would be odd; shorter steps deal with early maturity. Imported models keep the old rule.
* **Projections and `get_cor_pairs()` stop** when a parameter is at a bound (#397), as standard errors do: refitting is fine when a model is not well determined.
* **#388 also gives no standard errors when a fit stopped short** of its optimum by more than 0.1 standard errors, estimated by one Newton step; 0.1 is a starting point to be tested on more models.
* **#398**: `opal_estimates()` becomes the complete parameter table (options for fixed parameters, deviations, random effects), with a one-page fit report, shown in the new-interface vignette. `get_par_table()` goes with 0.3.0: there are few users besides the developers.
* Running slow functions in parallel is an idea for later, no issue yet.
* Credits: the first version of opal was ported by Darcy Webber from his package `sbt`.

## Gotchas / lessons
* Checks on chosen cases missed a fault that a sweep over every possible count finds. For discrete answers, test all of them on a small case.
* Tests that share a helper with the code cannot catch an error in the helper; hand-worked tests stay in.
* The gradient alone does not say whether standard errors are right: the default Opakapaka fit fails `opal_check()` and has right ones; the distance in standard errors tells.

## Open threads
* 0.2.4 (PR 392) waits for the fixes of #393 and Gemini's second look; then its merge into `dev`, the #320 article and the pre-release 0.2.9001.
