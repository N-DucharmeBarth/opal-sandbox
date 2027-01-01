---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [diagnostics, recruitment, bias adjustment, benchmarks]
issues: [311, 360]
prs: [442]
title: A second line in the recruitment trend plot
---

## Decisions (and why)
* **User: the lower panel of the recruitment trend plot also shows the same model with all deviations at 0.** The entry of earlier today says that the unfished stock stays at B0 without deviations. That is wrong: the bias adjustment alone lowers it, to 0.88 of B0 for Opakapaka. The area between the two lines is what the deviations do.

## Learned
* Pull request 442 failed the gate on peak memory by a step of R's heap, not by more live memory (223.2 against 223.1 MB). 0.25 MB held before the build moves the peak by 25 MB, in `dev` too; equivalent code is over the limit in 1 to 4% of comparisons. A small pull request varies the held memory between rounds, with the limit unchanged.
