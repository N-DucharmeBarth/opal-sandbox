---
date: 2027-01-01
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [fitting, usability, selectivity]
issues: [301, 311, 312, 417]
prs: []
title: The last step of a fit is taken automatically; usability review
---

## Decisions (and why)
* **User: on the new engine `opal_fit()` takes the last Newton steps by itself when the optimiser stops with a gradient above the limit of the check, and records that it did.** Only without random effects; `newton_steps = 0` switches it off. A failed check should mean a problem of the model, not an optimiser that stopped a little early: Opakapaka ends at 0.0014 (limit 0.001), one step gives 1e-7, and B0 goes from 4,499.06 to 4,499.07 t.

## Learned
* A reviewer used the new engine as a new user would, before reading its source: every step works; 15 awkward places, the small ones fixed before 0.2.9003 (`orchestration/opal-stage-1b-2/prs/new-engine-article/usability.md`). The largest gap is that a fit to the data cannot be plotted yet (#311, #312).
* The default rule for selectivity at length within an age (#417) moves B0 of an Opakapaka model from 4,217 to 4,559 t. With all changed rules switched back, both engines agree to 4e-6 in the objective.
* A Newton step for IO yellowfin (310 parameters) takes 6 to 8 s and 140 MB.
