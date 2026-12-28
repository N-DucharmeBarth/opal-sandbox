---
date: 2026-12-23
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [recruitment, bias-adjustment, compositions, release, workflow]
issues: [297, 298, 348, 369, 377, 378, 379, 380]
prs: [370, 371, 372, 374, 375, 376, 382]
title: sigma_R study and decision, version scheme, rounding message merged, lost items found
---

## What happened
* Merged: 370 to 372 and 374 to 376 (engine and interface specifications, reference harness, 0.2.4 fixes) and 382 (#369, message where Dirichlet-multinomial rounding changes composition samples; no result changes).
* An audit of all earlier lists found 39 items that had no home; all have an issue or a row now (#378, #379, #380 and comments).
* Study of #377 and #380 by simulation (`orchestration/opal-milestone-1/prs/sigma-r-penalty/results.md`).
* #297 (one form registry) and #348 (fit outputs by name) reviewed and ready; #298 started.

## Decisions (and why)
* **sigma_R in penalised fits (#377)**: one optional function, `opal_tune_sigma_r()`, offers both methods. Default: update sigma_R between refits, `sqrt(var(dev) + mean(SE^2))`. Alternative: the Stock Synthesis weighting. Both return a fit with sigma_R fixed at the answer, so opal's objective does not change. Usable answers of 600 data sets: opal today 251, SS3 weighting 317, update 560, Laplace 554.
* **Versions**: `dev` becomes 0.2.9000; stage 1a is a pre-release from `dev`, 0.2.9001, when #320 merges; the next release from `main` is 0.3.0 after stage 1b. 0.2.5 and up stay free for maintenance.
* **#369** names a fleet when a quarter of its samples lose more than 5% of their fish. 0.2.x keeps the rounding; the new engine fits unrounded counts (#300).
* Double normal joiners stay until stage 5 (they change selectivity by up to 0.036 on one bundled fit).
* #348 starts once 372, 374 and 376 are merged, #320 once #348 is, whatever the date. #298 may start before the pull request of #297 is open.
* The handover to a new orchestrator follows the 0.2.4 release.

## Gotchas / lessons
* The weighted penalty has the right answer, but plain refits slide past it to 0 when data are weak or sigma_R is low. Being right on paper is not enough; it was tested on a full model before building.
* `tails = "truncate"` drops predicted but not observed fish outside the range: B0 +86%, +11% and +606% with 5, 15 and 30% outside (#380).
* Side lists (gap lists, review questions) lose items. New rule: they are emptied at the end of each wave.
* A pull request that keeps a known limitation should say where it is going to be fixed; 382 did not at first.

## Open threads
* #380: what `tails = "truncate"` should do. #379 is in its Gemini review; then the 0.2.4 release.
