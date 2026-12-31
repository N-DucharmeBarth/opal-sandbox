---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [new-engine, interface, documentation]
issues: [301, 311, 398]
prs: []
title: Readable names of parameters by default, internal ones as an option
---

## Decisions (and why)
* **User: `opal_profile()`, `opal_phases()` and `opal_jitter()` show readable names (`B0`, `recruitment_deviation[2003]`) by default and internal ones (`log_B0`, `rdev_est`) as an option, and a table maps one to the other.** This adds the option to the decision of the same day on `opal_profile()`.
* Orchestrator: the option holds for names given and shown, and for the scale of the values, so that a name and its number always belong together. Plan in `orchestration/opal-stage-1b-2/prs/301-parameter-names/decisions.md`.

## Open threads
* Built after the reviews of profiles, grids and MCMC, in a pull request of its own.
