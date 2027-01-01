---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [plots, compositions, likelihood]
issues: [311, 312, 389]
prs: []
title: First view of the compositions, and mean size over time
---

## Decisions (and why)
* **User: `plot_composition()` starts with the samples summed by fleet; single samples are an option.** One panel per sample is unreadable for a quarterly fleet (169 panels). The sum hides a misfit that changes over time, which the plot says.
* **User: a plot of mean length or weight over time, observed against expected, with quantile bars,** to see what the sum hides. Proposed: the observed mean with its 95% interval from the effective sample size, the expected one as a line, and quantiles of the sizes as an option.

## Learned
* The new engine can already take a likelihood per fleet for compositions, as SS3 does; only `opal_setup()` refuses it, a part of #300 that was left. A small pull request follows.
* Exact one-step-ahead residuals with random effects take an estimated one to three weeks for IO yellowfin and WCPO bigeye, and seconds without random effects. Alternatives are being tried (#312).
