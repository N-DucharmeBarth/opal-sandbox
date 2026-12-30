---
date: 2026-12-30
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [new-engine, outputs, testing]
issues: [301, 377, 427, 435]
prs: [434]
title: opal_compare() shows the difference of the objective with a note
---

## What happened
* `opal_tune_sigma_r()` (#377) opened as opal pull request 434.
* #435 posted: a default fecundity at age stays behind when growth or length-weight is changed; to be done with #360.
* The part of #301 on estimates by name, comparisons and start values has had two reviews and a check of the fixes.

## Decisions (and why)
* **User: `opal_compare()` gives the difference of the objective with a note when catches, a fixed `sigma_r`, the bias adjustment, priors or weights differ**, and the note names what differs. Sensitivity runs differ in just these. The orchestrator had proposed to leave it blank for priors and weights.
* It stays blank for other observations, another distribution, or random effects against penalised deviations: there the number has no meaning.

## Gotchas / lessons
* Whether a composition constant is added to numbers or proportions looked harmless (6e-5 on `io_yft`), but moves the objective by 10 to 30 units when a fish is seen where almost none is predicted. Measure an exception on a case made to break it.
* opal's CI is Linux only. A Windows check can run on a hosted runner from a throwaway branch of the fork, rather than on somebody's own computer.

## Open threads
* Result of the Windows run for #427.
