---
date: 2026-12-15
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [maintenance, fit-checks, convergence, mcmc]
issues: [288]
prs: [292]
title: PR 292 merged - opal_check() accepts convergence at bounds with a warning, as SS3 does
---

## What happened
* PR 292 (#288, milestone 0.2.2 maintenance) merged into opal dev (7b0d350). With it, all four 0.2.2 issues (#274, #279, #270, #288) are merged.
* opal_check() passes a fit whose free parameters satisfy the gradient and positive-definite Hessian checks while some parameters sit at a bound with outward gradients.
* A classed warning (`opal_converged_at_bounds`) names those parameters and says to fix them or change their bounds. On a failed check the wording is neutral.
* summary() keeps `checks$fit` as plain passed/failed and adds `at_bounds`.
* opal_mcmc() warns that the posteriors of those parameters are truncated, even for unchecked fits.
* opal_profile() uses the same KKT gradient, and a non-finite raw gradient fails a point.
* Reviews: Claude pre-PR (3 should-fix) and Copilot (5 comments), each followed by a scoped fix check by the same reviewer.

## Decisions (and why)
* "Held" means within 1e-6 of the bound's range with the gradient pointing out. Every held parameter is reported, but only strictly active ones (|g| above the tolerance) leave the Hessian test, so a flat parameter parked on a bound is still tested.
* Every other check (harvest penalty and the rest) still fails the fit.
* No validation-record version bump.

## Gotchas / lessons
* Changing a summary string ("passed (at bounds: ...)") silently broke opal_grid() and opal_grid_mcmc(), which compared it to "passed"; Copilot caught it. Keep machine-read fields plain and put the detail in print().
* The PR's "Closes #288" had no effect because PRs target dev while the default branch is main. Open-PR commands now set the milestone and add the PR to the project (option B); the user closes issues.

## Open threads
* README quick start: the default fit fails the 1e-3 gradient check. Whether opal_fit() should default to newton_steps > 0 is a decision for the cleanup PR.
