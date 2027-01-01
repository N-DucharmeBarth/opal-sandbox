---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [reference points, MSY]
issues: [312]
prs: []
title: What MSY is based on, on the new engine
---

## Decisions (and why)
* **User: MSY is based on the average over time periods that the user gives; the default is the last model year.** The periods apply to the mix of fleets, selectivity and biology alike, so that how the fleets fish and which fish they meet come from the same time. The period for the biology can be given apart, and opal says when something changes within a period, so that nobody averages over it unnoticed.
* **User: two sexes and seasonal models are covered right away** (blue shark needs two sexes by April). The check is the engine itself: fished at the MSY level for a long time it has to settle at the same biomass and catch.
