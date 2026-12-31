---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [releases, planning]
issues: [301, 310, 311]
prs: []
title: Two pre-releases before 0.3.0
---

## Decisions (and why)
* **User: a pre-release 0.2.9003 when #301 is finished, and 0.2.9005 when tables, plots and projections work on the new engine.** `dev` is 0.2.9002 now, then 0.2.9004 and 0.2.9006. The first is for trying the new engine from setup to MCMC; results on it will still change (catchability, recruitment deviations). The second has nearly everything a normal assessment needs. 0.3.0 on `main` stays planned for after stage 1b, end of February.

## Open threads
* NEWS entries are in the texts of the pull requests and have to be collected for 0.2.9003.
