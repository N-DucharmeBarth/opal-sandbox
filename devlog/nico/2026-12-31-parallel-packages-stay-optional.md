---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [mcmc, parallel, dependencies, ci]
issues: [301, 360, 435]
prs: [441, 442]
title: callr and future stay optional; parallel running gets an issue for later
---

## Done
* opal pull 442 opened (first age class 0, default fecundity, CV of length outside the reference ages).
* opal pull 441 failed in CI twice and was fixed.

## Decisions (and why)
* **User: callr and future, which parallel chains need, stay in Suggests for now.** `opal_mcmc()` stops before sampling when one is missing and says what to install, or to use `cores = 1`. How opal runs things in parallel is to be settled for all functions together after stage 1b, as first noted on 2026-12-24; an issue is drafted.

## Learned
* A package that another one only suggests can be missing for users although our environment has it: StanEstimators needs future for parallel chains, and opal never asked for it. Our sandbox keeps all packages in `.Library`, CI only base R; a test that hides libraries behaves differently there. Run such tests in CI's layout before pushing.
