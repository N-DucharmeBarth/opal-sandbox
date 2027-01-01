---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [diagnostics, recruitment, plots]
issues: [311, 312]
prs: []
title: A diagnostic plot of the trend in recruitment deviations
---

## Decisions (and why)
* **User: a plot with two panels.** Above, the recruitment deviations with their trend, after Merino et al. (2022, Fisheries Research 256, 106478). Below, the unfished spawning biomass with the deviations of the fit relative to B0, which shows what the deviations add up to, from the same fit. A first version compared biomass with and without deviations; the user doubted it, rightly: these are two fits, in which everything else is estimated again.
* It gives no verdict and is no part of `opal_check()`: a real change in productivity looks the same.

## Learned
* Opakapaka with catchability growing 3% a year from 1990: the unfished stock goes from 0.65 to 1.57 of B0; with constant catchability it stays between 0.77 and 1.07.
