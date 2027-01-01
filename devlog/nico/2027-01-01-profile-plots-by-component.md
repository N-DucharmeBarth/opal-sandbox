---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [profiles, plots, diagnostics]
issues: [301, 311]
prs: [441]
title: Profile plots by component and by fishery
---

## Decisions (and why)
* **User: `plot_opal_profile()` gets one line for each component of the objective as an option, and one for the fisheries and indices within a component, like r4ss's PinerPlot.** It shows which data or penalties determine a parameter. After 441 and the readable names.

## Learned
* B0 of the bundled Opakapaka model is determined mostly by the penalty on recruitment deviations: at 3,000 it rises by 13.7 of a total of 18.5, the index by 0.7.
