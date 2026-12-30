---
date: 2026-12-30
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [workflow, new-engine, handover, length-grid]
issues: [301, 304, 377, 427]
prs: [429, 430, 432]
title: Handover to a new orchestrator planned for the end of #301; fitting on the new engine is open as 432
---

## What happened
* 429 and 430 merged: a weekly check of opal with the newest CRAN and GitHub packages, on `dev` and `main`.
* 432 opened: a model on the new engine can be fitted, checked and reported (#301, second part). Checks running.
* #304 (fish beyond the length grid) started in a session of its own; first numbers are in.
* Gemini reviews of #427 and #377 running. Records of the stage go to `main` with sandbox pull request 41.

## Decisions (and why)
* The present stage 1b orchestrator hands over when #301 is finished and #377, #427 and #304 are merged. The work then changes from the engine to the functions around a fit, and the session is long. The handover includes notes on how the project lead and the orchestrator work together.

## Gotchas / lessons
* Weight 0 does not mean unused: such data are still simulated, so a Dirichlet-multinomial fleet needs its theta at weight 0 too. The first ruling looked at the fit only and was taken back (#427).
* The table in a handover file ages while the status file is current: change both when an issue changes state.

## Open threads
* `orchestration/opal-stage-1b-2/HANDOVER.md` and `WORKING-TOGETHER.md` on `claude/opal-1b-orchestrator-2`.
