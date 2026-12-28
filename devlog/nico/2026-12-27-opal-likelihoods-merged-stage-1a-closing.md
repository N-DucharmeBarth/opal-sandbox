---
date: 2026-12-27
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [new-engine, likelihoods, residuals, random-effects, benchmarks, tests, workflow]
issues: [300, 301, 312, 316, 340, 409]
prs: [416, 418, 419, 420, 421, 422, 423, 424]
title: Likelihoods of the new engine merged; benchmark baseline renewed; build timing tried and dropped; stage 1a closing
---

## What happened
* PR 419 (#300): objective, simulated data and residuals of the new engine. Nothing uses it before #301. Gemini found nothing blocking and two real faults, both repaired: what a composition residual needs beforehand came from random effects fitted to later data too, and `setup_dirichlet_zero` stopped a `tails = "truncate"` model that runs today.
* PR 416: `dev` is 0.2.9002. PR 418: benchmark baseline from one run on ca85ff29. PR 424: five slow tests of #300 shorter, about 7 minutes less for the suite in CI (adjusted).
* Stage 1b goes on in a session of its own: 420 (#409), 421 (#301, first part), 422 (#316). `dev` is ae560b07.

## Decisions (and why)
* **A baseline refresh is dispatched with `base_ref`, the commit of the last baseline** (PR 423, CONTRIBUTING): the yellowfin build looked 58% slower, which was only GitHub's machine; on one machine old and new code take the same time.
* **The build of a model is not timed on pull requests for now.** Tried with Opakapaka: on equal code one side measured 12% faster in all five rounds, so the check could fail a pull request for nothing. With #301, after several runs on equal code.
* **The full MCMC draws of #340 stay on a fork branch** until the new engine has been compared with them; deleted before #309.
* **The four older slow test files stay as they are**: they build the bundled models on the 0.2.0 engine, and shrink with #309.

## Gotchas / lessons
* A test made shorter can lose power without a sign: four of five first versions missed deliberate errors that the long ones noticed. Try errors on the old and the new version, also in single elements.
* Known limit of composition residuals with random effects: if two values of the random effects fit about equally well, a residual can be wrong and shown (#312).
* Before a change to a list in the test harness, search all test files for it: the first version of 423 failed on a second list.
* `NOT_CRAN=true` is needed for a full local suite; without it some 300 tests are skipped.
* Several orchestrators: each pull request has one owner, who alone gives the user its commands.

## Open threads
* Stage 1b: #301, #417 and what follows (`orchestration/opal-stage-1b-2/`). Close of stage 1a: test-time table, records to `main`, fork branches.
