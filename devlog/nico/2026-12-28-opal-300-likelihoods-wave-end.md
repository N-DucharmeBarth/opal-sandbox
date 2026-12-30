---
date: 2026-12-28
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2HxAj7oAisPXT19tb8
topics: [engine, stage-1b, likelihoods, residuals, tests]
issues: [300, 352, 364]
prs: [419, 424]
title: New engine's likelihoods merged (#300), and its slow tests shortened without losing strictness
---

## What happened
* #300 merged as PR 419 (dev c71174c9): one function per likelihood for fit, simulation and residuals; equal to 0.2.0 on the four bundled models under the legacy preset. Nothing uses it before #301. Gemini's review of 27 December found two things to repair, nothing blocking.
* PR 419 made the suite 29% slower. PR 424 (dev ae560b07) shortens five tests (about 300 s less per normal run) and adds the NEWS entry for `opal_setup_dirichlet_zero`.
* This closes the first orchestrator of stage 1b (#296 to #300, #307). #301 and later: `orchestration/opal-stage-1b-2/`. Entry point: `orchestration/opal-stage-1b/HANDOVER.md`.

## Decisions (and why)
* User: shorten the tests, but a short version that misses an error the long one notices goes back to long. Two of seven stayed long.
* With random effects, what a composition residual needs beforehand (blank or not, scale, how far to sum) comes from the observations before that bin, not from the fit to all data: a later sample could blank a residual or make it wrong.
* Known limit, documented and not repaired: two values of the random effects that fit about equally well can give a wrong composition residual that is shown (0 of 1,341 with one recruitment deviation). It comes with the Laplace approximation; the help of `opal_osa()` (#312) must say it.

## Gotchas / lessons
* "Identical numbers with the same seed" does not show that a shorter test is as strict; it holds only for right code. I had taken it as enough. Deliberate errors in the old and new version showed losses in five of the six short versions, e.g. a wrong SD in only the first or last deviation once 200 copies share a model.
* An independent reviewer found this; the authors of the short tests (I was one) did not.
* Profile new tests before the pull request: two tests took 277 of 779 s, one of them on residuals that were thrown away.
* Compare with integration or by hand in the corners: index residuals were finite, smooth and wrong with nothing failing (points of the integration too far apart).

## Open threads
* `.opal_residual_data()` takes quadratic time in the number of samples (#312).
* Open with the user: #360 as an own pull request; a parameter that is estimated although its form does not use it; defaults of #362 and #304; scale of the catch penalty (#351).
* Fork branches that can go: `HANDOVER.md` section 9.
