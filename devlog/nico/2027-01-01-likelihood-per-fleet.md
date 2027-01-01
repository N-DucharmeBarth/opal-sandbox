---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [compositions, likelihood, plots]
issues: [300, 311]
prs: []
title: A composition likelihood per fleet, and two table names
---

## Decisions (and why)
* **User: the composition likelihood may differ by fleet on the new engine.** A fleet whose samples scatter no more than random ones has no finite Dirichlet-multinomial theta; it can then take the multinomial alone. Each fleet has its own theta, which goes when the fleet takes the multinomial. Small pull request after the usability fixes; no default changes.
* **User: the tables of observed and expected values are `get_composition_fit()` and `get_index_fit()`.**

## Learned
* Opakapaka, tried with the check switched off: with both fleets Dirichlet-multinomial the commercial theta sits at its bound and no parameter has a standard error; with the multinomial for that fleet alone all are there, and B0 goes from 4,465 to 4,511 t (SE 218).
