---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [random-effects, memory, speed]
issues: [411, 301]
prs: [440, 441]
title: The setting to switch off memory saving stays, with measured times
---

## Done
* opal pull 440 merged: recruitment deviations are `rdev_est` on the new engine. 441 open: profiles, grids and MCMC.

## Decisions (and why)
* **User: `options(opal.save_memory = FALSE)` stays as an option of the new engine, memory saving stays on by default.** Asked again after timings, because the gain is smaller than first told.

## Learned
* Switching it off on Opakapaka with 75 random deviations: one fit 93, 94 and 175 s against 87, 95 and 269 s with saving, on three machines; one chain of 150 iterations 3,503 against 4,317 s (one comparison); memory about five times as much. A single gradient is 2 to 3 times faster, but a fit tapes the model several times.
* Count checks from testthat's results, not from its printed lines: some files print the PASS line twice (67,805 told, 55,192 true).
