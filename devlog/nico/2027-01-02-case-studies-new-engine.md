---
date: 2027-01-02
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [case-study, plan, pre-release]
issues: [309, 417, 433]
prs: [442, 455, 456, 457, 458]
title: The case studies move to the new engine in three steps
---

## Done
* Merged: 442 (first age class 0, default fecundity; closes #360 and #435). Opened: 455 (a test that failed by chance), 456 (#390), 457 (gradients, data weights), 458 (peak-memory check in two steps).

## Decisions (and why)
* **User: all case studies of this repository are updated, in three steps.** South Atlantic albacore (ICCAT) on the pre-release 0.2.9003, as a trial; the other seven on 0.2.9005, the last version with both engines, so that old and new can be compared before the old one goes; a rerun of all on 0.3.0 for the final numbers.

## Open threads
* `satl-alb` and `atl-bet` are on `claude/iccat-case-studies-orchestrator` only and have to come to `main` first.
