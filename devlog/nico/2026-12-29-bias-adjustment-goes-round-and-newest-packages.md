---
date: 2026-12-29
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [recruitment, sigma-r, bias-adjustment, new-engine, ci]
issues: [301, 377, 427]
prs: [428, 429, 430, 431]
title: A bias adjustment that goes back and forth stays as it is; weekly check with the newest packages; fitting on the new engine built
---

## What happened
* `opal_tune_sigma_r()` (#377) is built and reviewed, on today's engine. Fitting on the new engine (#301, second part) is built, reviewed twice and with Gemini. Open: curves by partition (431) and a weekly check of `dev` and `main` with the newest CRAN and GitHub packages (429, 430). Work on the gaps in the checks of `opal_setup()` (#427) started.
* A trial with RTMB 3.0 and TMB 1.9.27 passed on `dev` and `main`: no maintenance release is needed for them.

## Decisions (and why)
* User: **no issue and no change of code for `opal_bias_adjust()` when the bias adjustment goes back and forth** between refits. It refits once by default and says when it has not settled. On the bundled WCPO bigeye model (`sigma_r` 0.787) one deviation of 268 goes between 0 and 0.113; from one end to the other B0 moves by 0.06% and spawning biomass by at most 0.12%. The help says so.
* User: **`opal_tune_sigma_r()` keeps its half-step** for that case: without it there was no answer on bigeye after 40 refits, with it 0.786 after 18. What counts as settled is not loosened.
* User: the weekly check with the newest packages is wanted.

## Gotchas / lessons
* Going back and forth has two causes. An overshoot has a value in between that agrees with itself, and half steps find it. A jump (a deviation on and off its bound) has none: stop and say so.
* Measure what an oddity changes in B0 and biomass before drafting an issue on it.
* The -15% for yellowfin in #377 was an error of the study's own code: it counted 28 fixed deviations.

## Open threads
* `orchestration/opal-stage-1b-2/STATUS.md` and `OPEN-ITEMS.md` (branch `claude/opal-1b-orchestrator-2`); numbers in `prs/377-tune-sigma-r/flip/` there.
