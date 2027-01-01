---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [grids, ensembles, mcmc, uncertainty]
issues: [301]
prs: [441]
title: Uncertainty across the models of a grid, to come back to
---

## Decisions (and why)
* **User: grids are fine as they are for now.** To come back to later: how structural and estimation uncertainty are combined across models, possibly with unequal weights. Most straightforward with MCMC draws.

## Open threads
* Today `opal_grid_draws()` takes the same number of draws from each model, an equal weight. Questions are listed in the current `OPEN-ITEMS.md`; no issue yet.
