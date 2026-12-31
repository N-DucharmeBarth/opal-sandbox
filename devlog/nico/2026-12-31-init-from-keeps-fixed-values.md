---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [interface, starting-values]
issues: [361, 373, 302, 301]
prs: []
title: init_from() keeps the values that a configuration fixes
---

## What happened
* Started: the build of #361 with #373 (two pull requests), #302 (uncentred catchability), and the last part of #301 (benchmarks on the new engine, import).

## Decisions (and why)
* **User: `init_from(cfg, fit)` keeps the fixed values of `cfg` by default; an option replaces them by those of the fit. Both are documented in the help with minimal examples.** Today it replaces them: a sensitivity run with steepness fixed at 0.7, started from a fit with 0.8, becomes the base model again.

## Open threads
* The bias adjustment of the fit is a question of its own (ENGINE-SPEC R35).
