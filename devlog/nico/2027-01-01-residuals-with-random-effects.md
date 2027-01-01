---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [residuals, random effects, diagnostics, plots]
issues: [311, 312]
prs: []
title: Fast residuals by default with random effects
---

## Decisions (and why)
* **User: in models with random effects the fast residuals are the default:** one draw of the random effects given all data, then the residuals as without random effects. Exact one-step-ahead residuals take an estimated one to three weeks for IO yellowfin and WCPO bigeye. The help says what the fast ones can hide, above all in an index, and recommends the exact ones as a last step.
* **User: `plot_cpue()` shows 95% intervals and tells the SD given with the data from the estimated extra SD.**
* Asked for by the user: a diagnostic plot of the trend in recruitment deviations, after Merino et al. (2022); proposed, not decided.

## Learned
* Simulated on a small model: the fast residuals find a doubled index error in 83% of data sets (exact 91%) and overdispersed compositions in 82% (84%), but catchability growing 6% a year in 14% (65%), because recruitment takes a slow drift up.
* Opakapaka, penalised fit, catchability growing 3% a year from 1990: the SD of the index residuals is 0.93 as without the drift, B0 goes from 4,565 to 5,885 t, and the deviations get a trend (p = 0.002). Residuals at a penalised fit have the same blind spot.
