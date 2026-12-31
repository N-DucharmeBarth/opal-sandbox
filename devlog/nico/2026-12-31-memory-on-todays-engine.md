---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [random-effects, memory]
issues: [411, 309]
prs: []
title: Today's engine does not save memory by itself, it only says how
---

## Decisions (and why)
* **User: the engine of opal 0.2.0 stays as it is with random effects, with only a clearer message when memory runs out** (which setting helps, or the new engine). It is removed at the end of stage 1b, and with the option its numbers would change in the last digits.
* Orchestrator: on the new engine the switch is an R option, `options(opal.save_memory = FALSE)` (working name): not stored with a model, so that one made on a large machine still runs on a small one.
