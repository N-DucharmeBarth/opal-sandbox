---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [new-engine, profiles, interface]
issues: [301]
prs: []
title: opal_profile() takes readable names and units on the new engine
---

## What happened
* Two reviews of profiles and several starts on the new engine (#301, part C1): results equal today's engine, nothing blocking.

## Decisions (and why)
* **User: on the new engine `opal_profile()` takes the names of `opal_estimates()` and values in their units**: `opal_profile(fit, "B0", c(500, 600, 700))`, `"recruitment_deviation[2003]"`. Today's engine keeps `"log_B0"` and a position. By position a user could profile the wrong year without a message, because the number of an estimated deviation is not its place in the vector when one is fixed. It is cheapest now, before anyone uses it.

## Gotchas / lessons
* At a low B0 the 0.2.0 engine stops early in a profile (43.56 where 13.38 is possible, small model); the new engine finds the optimum.

## Open threads
* The same question comes up for the other functions that take parameter names (`opal_jitter()`, `opal_phases()`, `random =`).
