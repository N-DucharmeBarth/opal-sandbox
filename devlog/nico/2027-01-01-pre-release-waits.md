---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [pre-release, plan]
issues: [310, 311, 312, 398]
prs: [442, 451, 452, 453, 454]
title: The pre-release 0.2.9003 waits for plots, residuals and the articles
---

## Done
* Merged: 448 (import), 449 (uncentred catchability, closes #302), 450 (follow-ups). Opened: 451 (MCMC check), 452 (#361), 453 (usability fixes), 454 (profile plots).

## Decisions (and why)
* **User: 0.2.9003 waits for the plots of the fit to the data, the residuals, the recruitment trend plot and the two articles.** To judge whether a model fits is what makes the new engine worth trying. It does not wait for the fit report (#398), MSY, projections (#310) or averaging over catchability (#444); those without a place in it go into 0.2.9005.
