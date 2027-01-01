---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [mcmc, diagnostics, design]
issues: [301, 366]
prs: [441]
title: The MCMC check follows good practice, and models are judged on their statistics first
---

## Decisions (and why)
* **User: a follow-up to opal's MCMC check, after comparing it with Monnahan's good practices for Bayesian assessments:** smallest effective sample size 400 by default instead of 100; R-hat and effective sample size also for spawning biomass and depletion; `summary()` shows the smallest effective sample size, the largest R-hat and the divergences.
* **User: no range of depletion or any other management quantity there.** "Models should principally be judged on their statistical performance first."

## Learned
* The biological checks of a draw catch impossible values, not implausible ones: depletion only has to be finite and not negative.
* Not in opal and in no plan: posterior predictive checks and PSIS-LOO. Prior predictive checks are #366.
