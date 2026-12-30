---
date: 2026-12-30
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [new-engine, biology, opakapaka]
issues: [360]
prs: []
title: The first age class can be age 0; the bundled Opakapaka example grows a year ahead
---

## What happened
* Before the decision on #360 the setting was tried as it is today. Growth ignores `min_age`: it counts its ages from 1. `opaka_quickstart_inputs()` sets `min_age = 0` and `A1 = 0`, so its fish are one year ahead: the youngest class is 19.2 cm long instead of 6.0.
* With `A1 = 1`, as the help of `opaka_data` says, unfished spawning biomass per recruit is 16.39 (Stock Synthesis 16.40; now 18.76). The fit hides it: spawning biomass by year changes by less than 0.1%, unfished recruitment is 12% too low.

## Decisions (and why)
* **User: build #360.** `opal_config(min_age = )` takes 0 or one step; the default stays one step. Shifting ages by hand is easy to get wrong, and a fit does not show it.

## Gotchas / lessons
* A good fit does not prove the growth inputs: compare spawning biomass per recruit with the source model.

## Open threads
* User: correct the bundled Opakapaka example, and when. The sandbox's case studies are not affected, their converter passes positions.
