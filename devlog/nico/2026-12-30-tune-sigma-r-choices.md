---
date: 2026-12-30
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [sigma-r, bias-adjustment, stock-synthesis]
issues: [377, 304]
prs: []
title: opal_tune_sigma_r(), six choices decided; Gemini's findings being fixed
---

## What happened
* Gemini's review of `opal_tune_sigma_r()` (#377): 11 findings, three serious (the `"ss3"` search refuses some sound models, a tuned value lost by `opal_update()`, a search that can stop too far from the answer). Being fixed; the study's data sets are run again.
* The setting for fish beyond the length grid (#304) is built and in review.

## Decisions (and why)
* No reliable value: an error with the reason, no fit returned. A script cannot carry on with a meaningless value.
* An answer needs an approximate standard error of `log(sigma_r)` of at most 0.5. A stricter 0.3 would turn away usable answers.
* `"ss3"` gives its value without a warning where a Stock Synthesis run would not stay at it. The help says that opal calculates the bias adjustment again at every `sigma_r`, where Stock Synthesis keeps it fixed.
* No option to keep the adjustment fixed for now. In a trial with little data the answer then depended on where the adjustment came from (0.61, 0.37 or a collapse, against 0.45). It can be added later, for comparisons with Stock Synthesis runs that estimate `sigma_r`.
* `"ss3"` counts deviations that the user fixed at values other than 0, as Stock Synthesis does; the default method does not.
* The search covers 0.05 to 3 and starts at the fit's value, or at 0.6 when the fit estimated `sigma_r`.
* Both new messages stay: the answer with its interval, and one of `opal_fit()` when `sigma_r` is estimated together with penalised deviations.

## Gotchas / lessons
* A test of the answer 5% to either side does not see a bump narrower than that. Left as it is, and the help says so.

## Open threads
* `orchestration/opal-stage-1b-2/prs/377-tune-sigma-r/triage.md` on `claude/opal-1b-orchestrator-2`.
