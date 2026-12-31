---
date: 2026-12-31
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [recruitment, bias-adjustment, planning]
issues: [361, 303, 304, 301]
prs: [437, 438]
title: The bias adjustment follows a weight on the recruitment deviations
---

## What happened
* Study for #361 finished: one formula for shared and weighted deviations, `b = diag(M V0 M') - diag(M Cov(z) M') / sigma_r^2`. Report on `claude/opal-1b-orchestrator-2`, `orchestration/opal-stage-1b-2/prs/361-shared-deviations/report.md`.
* Pull requests 437 (#304, length grid) and 438 (#301, estimates and comparisons) are open. #303 (outputs with standard errors) is built and reviewed, and goes to Gemini.
* Comments on 14 stage 1b issues say what the check of the plan changed.

## Decisions (and why)
* **User: the bias adjustment follows the weight, in the default preset, without an extra option.** A weight of 0.25 with `sigma_r` 0.6 is the same model as `sigma_r` 1.2. With today's rule B0 came out 34 to 42% low, with the new one 5 to 11% high (Opakapaka, simulated data). Values given by hand stay as given in penalised fits; the legacy preset does not change.

## Gotchas / lessons
* A deviation at its bound with b = 0 makes the adjustment jump between refits: 60 of 240 test fits did not settle. With its standard error taken as if there were no bound, all did *(proposed)*.
* If recruitment really varies by `sigma_r` and the weight is wrong, following it is worse (B0 about 50% high). The message must say what a weight means.

## Open threads
* #361 is built after the rename to `rdev_est`.
