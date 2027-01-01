---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [documentation, vignettes]
issues: [306, 311, 312]
prs: []
title: The two articles on the new engine wait for plots and residuals
---

## Decisions (and why)
* **User: two articles** ("A first assessment on the new engine", "Moving a model of opal 0.2.0 to the new engine"), **finished only when #311 and #312 are done,** so that they show the fit to the data with opal's own plots and residuals.
* User: better words to tell opal's penalised fit from the MCMC. Proposed: "penalised MLE" and "MCMC posterior", two estimates of the same model; later in help and messages too (#306).
