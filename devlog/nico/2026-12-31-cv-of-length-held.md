---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [growth, new-engine, mcmc]
issues: [360, 435, 303, 301, 406, 410, 411]
prs: [439]
title: The CV of length is held constant outside the reference ages
---

## What happened
* #360 (first age class at age 0) and #435 (default fecundity calculated at setup) are built and reviewed. Youngest Opakapaka 6.0 cm and swordfish equal Stock Synthesis.
* Profiles, grids and MCMC run on the new engine and are with Gemini. #303 is opal pull request 439.

## Decisions (and why)
* **User: outside the reference ages the CV of length keeps the value of the nearest one, under the default preset**, as Stock Synthesis does (`SS_ALK.tpl`). opal extended the straight line, which can give a negative SD for the youngest class. Measured: no change in the four bundled models, IO yellowfin, EPO and WCPO bigeye and south Pacific albacore; swordfish below 0.002%; blue shark B0 -0.15%. The legacy preset keeps the line, with a warning.

## Gotchas / lessons
* `opal_from_legacy()` lost an unknown name in `map` or `phases` without a word: with `rdev_est` instead of `rdev_y`, 75 deviations were estimated that should have been fixed (found by Gemini). It becomes an error.
* A seed of `1e5` for `opal_mcmc()` was read as 1.
* I ruled that a bound on one side only stops `opal_mcmc()`; that would have refused models that sample correctly. A second look by the reviewer who had raised the point found it.

## Open threads
* `npo-bsh`: the stored opal fit O2 is not at its best optimum; redo it with the move to the new engine.
