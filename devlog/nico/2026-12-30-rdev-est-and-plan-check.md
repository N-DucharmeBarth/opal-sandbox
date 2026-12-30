---
date: 2026-12-30
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [new-engine, recruitment, planning]
issues: [301, 361, 373, 377, 303, 309, 311, 314, 360, 362]
prs: []
title: The open 1b issues checked against the plan; rdev_y becomes rdev_est
---

## What happened
* The user asked for a check of the 33 open 1b issues against the design plan, the new engine and each other. Nothing blocks, and no issues wait on each other in a circle. Report and what follows: `orchestration/opal-stage-1b-2/prs/plan-check/` on `claude/opal-1b-orchestrator-2`.
* Now written down: the work for the day the new engine becomes the default; the changes of the stored form that must be in before it; the port of the bias adjustment functions with #361 and #373.

## Decisions (and why)
* **User: the recruitment deviations are called `rdev_est` on the new engine**, before profiles and MCMC are built. opal has almost no users yet, so the change is cheapest now. The vector can hold fewer values than steps (shared, or one per year); under the old name a script could take them for one per step.
* Orchestrator: no new issue for fast standard errors; they belong to #314, the data curvature of the deviations to #362.

## Gotchas / lessons
* I first advised keeping `rdev_y` to protect users' scripts. The user asked how much that matters with hardly any users: little. Ask who is affected before giving compatibility as a reason.
* `.gitignore` leaves out new folders without a message: check with `git ls-files` after committing one.

## Open threads
* User, one at a time: #360 (`min_age`) by about 18 January; `get_recruitment()` and `get_selectivity()`, whose names #311 wants for tables of a fit.
