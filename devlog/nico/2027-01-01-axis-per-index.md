---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [plots, indices]
issues: [311, 389]
prs: []
title: An axis per index in plot_cpue()
---

## Decisions (and why)
* **User: each index has its own y-axis in `plot_cpue()` by default,** because a small index is a flat line on a shared one. The seasons of one index share an axis, so that they can be compared; `scales =` changes it.
