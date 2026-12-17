---
date: 2026-12-16
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [process, review]
issues: []
prs: []
title: Review workflow while the Copilot quota is used up
---

## What happened
* The Copilot review allowance ran out for the month, with #319, #248, the cleanup PR and #320 still to come.
* Copilot findings so far, against Claude's on the same PRs:
  * #246: 9 real bugs against Claude's nits;
  * #243: 21 (plus 16 on a re-review) against 5;
  * 2026-12-16: three bugs Claude's reviews missed: our own `initial_f = 0` regression, an unclassed error in `get_bias_adj_vector()`, and `random = "rdev_y"` with the bundled bigeye bounds.

## Decisions (and why)
* The Claude pre-PR reviewer prompt gains the classes Copilot kept catching:
  * run every documented example;
  * exercise changed paths with random effects, after `opal_update()`, with supplied map, bounds and parameters, and on every bundled model;
  * classed errors at every touched exported entry point;
  * for every new rule, a valid input it might now reject.
* Fix checks ask the last question too: two of the three recent Copilot catches were regressions from our own fixes.
* Gemini stands in for Copilot when available, with a per-PR prompt written by the orchestrator.
* Release PR 326 merges on CI. Every change in it had its own Copilot review, and the release had the full release review.

## Open threads
* When the quota resets, compare findings by source for PRs reviewed without Copilot.
