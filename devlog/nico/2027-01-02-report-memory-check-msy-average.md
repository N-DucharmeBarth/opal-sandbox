---
date: 2027-01-02
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [diagnostics, benchmarks, MSY]
issues: [311, 312, 398]
prs: [442, 451, 452]
title: Fit report without stock size, a memory check in two steps, and how MSY averages selectivity
---

## Decisions (and why)
* **User: the one-page report of a fit (`opal_fit_summary()`, #398) does not show the size of the stock.** Models are judged on their statistical performance first; `get_ssb()` is one command away.
* **User: the peak-memory check of pull requests gets a second step.** Each round holds another small amount of memory; a case over the limit after five rounds is measured at ten more amounts and judged once by the median of all fifteen. The limit stays 10%. False alarms fall from 11% to under 0.1% of comparisons; a rise of 35 MiB is caught in 93 instead of 78%, one of 15 MiB in 7 instead of 36%.
* **User: where selectivity changes within the period of MSY, it is averaged with the harvest rates as weights, not the catches.** So the result is the mean harvest rate at age that the fish met. Catches also depend on how many fish there were.

## Learned
* The first version of the memory check (five rounds only) failed equivalent code on #452. Testing it on the hard case before the decision was worth it.
