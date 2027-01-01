---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [plots, residuals, plan]
issues: [311, 312, 389, 398, 415]
prs: []
title: Tables, plots and residuals on the new engine start early
---

## Decisions (and why)
* **User: #311 and the residuals of #312 start now** instead of 20 and 29 January. They were planned late to spread the work; what they need is done or nearly in (#360, #302). First comes the fit to the data, observed against expected, because a model is judged by its statistical performance first and the new engine shows nothing of it yet. The rest of #312 follows after the tables of #311. The pre-release 0.2.9003 does not wait.
