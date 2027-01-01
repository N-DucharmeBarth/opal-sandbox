---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [plots, compositions]
issues: [311]
prs: []
title: Mean size over time, plot and names
---

## Decisions (and why)
* **User: the plot of the mean size over time stays as drafted, with the names `plot_mean_size()` and `get_mean_size_fit()`.** Points are the observed means with their 95% interval, the line is the expected mean; `show = "quantiles"` shows the spread of the sizes instead.

## Learned
* IO yellowfin (simulated data): 69 of 1,114 length samples are in quarters without catch of their fleet. The legacy preset compares them with equal proportions, so they inform nothing (B0 1.3% lower if they are compared with the available fish). `opal_setup()` warns; the default preset is not affected.
