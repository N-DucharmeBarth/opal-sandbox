---
date: 2026-12-30
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [workflow, new-engine, planning]
issues: [281, 301, 302, 303, 304, 306, 308, 309, 310, 311, 312, 314, 340, 351, 352, 360, 361, 362, 363, 364, 373, 377, 380, 389, 390, 397, 398, 403, 410, 411, 412, 415, 427]
prs: []
title: New order and dates for the 33 open issues of stage 1b
---

## What happened
* The dates of 22 December no longer fitted: #301 is ahead of them, 13 issues had none, and some went against the dependencies (#281 before #361).
* Gemini's review of #427 came in: 12 findings, none changes a sound model; most are being fixed.

## Decisions (and why)
* New dates in five steps, by the project lead's decision: fitting on the new engine to 15 January; deviations, catchability, outputs and imports to 26 January; tables, plots and projections to 4 February; residuals, MSY and simulation to 10 February; comparison, removal of the old engine and validation to 19 February.
* The milestone stays at 26 February. The week in between is a reserve for the removal of the old engine (#309).
* #352, #364 and #412 are solved in the new engine and close with #309, because the old engine still has them.

## Gotchas / lessons
* Sessions cannot read the project board or upstream's issues: the project lead ran one read-only command for the live list.

## Open threads
* #360 (first age class of age 0) has a date as a placeholder and still needs a decision.
* Dates per issue: `orchestration/opal-stage-1b-2/schedule/` on `claude/opal-1b-orchestrator-2`.
