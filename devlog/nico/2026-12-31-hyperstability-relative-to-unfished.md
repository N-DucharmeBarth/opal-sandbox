---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [catchability, hyperstability, random-effects]
issues: [302, 411]
prs: []
title: Hyperstability is relative to the unfished stock with the uncentred catchability
---

## Decisions (and why)
* **User: under `catchability_unit = "uncentred"` the power of hyperstability applies to the stock relative to its unfished level, provided that the estimated results do not change.** With the plain power V^omega the default prior and bounds on q biased omega (0.465 for a true 0.4 in a large stock) and the answer depended on the unit of numbers. Relative to the unfished stock or to the average of the index's years the bias is gone; the unfished one keeps the meaning of q when a year is added or an index shares q. Nothing changes without hyperstability; no real model here has it.

## What happened
* IO yellowfin with 256 random deviations: with TMB's compression one fit of the new engine took 66 minutes and 2.7 GB; without it the build needs more than 15 GB.

## Gotchas / lessons
* Stock Synthesis raises the stock to the power 1 + p without a reference (`SS_expval.tpl`), so its q has to be converted.

## Open threads
* The setting for the compression (always, above a size, or by the user) is the next question to the user.
