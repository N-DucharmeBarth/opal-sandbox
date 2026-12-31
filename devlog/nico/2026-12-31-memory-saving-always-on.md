---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [random-effects, memory, speed]
issues: [411, 301]
prs: []
title: With random effects the new engine always saves memory
---

## Decisions (and why)
* **User: the new engine always uses TMB's compression of the Hessian with random effects, and a setting switches it off.** One fit of Opakapaka takes about as long either way (87 against 93 s on a fast machine, 269 against 175 s on a slower one) with 0.8 GB instead of 4.4; IO yellowfin cannot run without it on 15 GB. Running out of memory stops the work, being slower does not. A rule by size was not chosen: it gains little in ordinary fits, and parallel chains of a small model could need more memory than there is.

## Open threads
* Whether today's engine gets it too (#411): asked.
