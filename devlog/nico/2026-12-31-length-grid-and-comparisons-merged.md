---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [new-engine, length-grid, comparisons]
issues: [304, 301, 303, 360, 435]
prs: [437, 438]
title: Fish beyond the length grid, and estimates and comparisons on the new engine, are merged
---

## What happened
* opal pull request 437 (#304): setting `length_grid_tails`, `"renormalise"` or `"accumulate"`. No result changes yet; `"accumulate"` becomes the default with the new engine.
* opal pull request 438 (part of #301): `opal_estimates()`, `opal_data_weights()`, `opal_compare()` and `init_from()` on the new engine. `init_from()` now goes by name also with today's engine when fleets, years or length bins differ.
* Built and in review: the rename to `rdev_est`, profiles and several starts, outputs with standard errors (#303). Started: first age class at age 0 with the default fecundity (#360, #435), grids of models.

## Decisions (and why)
* Orchestrator: a stored profile leaves out the configuration of each point: 20 points of `opal_baseline` take 39 MB instead of 793.

## Gotchas / lessons
* `ADREPORT()` of RTMB overwrites an earlier value of the same name. Two rows whose names were equal after `format()` put standard errors on the wrong rows, with no message but a recycling warning that was suppressed. Check the length of what comes back from `sdreport()`, and never build names with `format()` under the user's `options()`.

## Open threads
* `opal_compare()` does not list `length_grid_tails` among the rules that differ yet.
