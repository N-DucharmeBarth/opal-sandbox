---
date: 2026-12-28
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [new-engine, model-objects, dependencies, ci, sigma-r]
issues: [301, 377]
prs: [428]
title: Objects of the new engine merged; RTMB 3.0 tried; no 0.2.5 for now
---

## What happened
* PR 428 (part B1 of #301) merged: `opal_setup(cfg, engine = "event_walk")` and `opal_obj()` build, update, save and read a model on the new engine. It cannot be fitted yet (part B2, started). The default stays the 0.2.0 engine, with identical results.
* opal 0.2.4 and `dev` were tried with RTMB 3.0 and TMB 1.9.27: same test results, the four bundled models identical, random effects within 8e-10 (`orchestration/opal-rtmb-3-trial/results.md`, branch `claude/opal-1b-orchestrator-2`).

## Decisions (and why)
* User: no 0.2.5 maintenance milestone until the RTMB trial was in; it shows no need. Maintenance releases are cherry-picked from `dev`, so fixes go to `dev` first.
* User: `opal_tune_sigma_r()` (#377) starts now, on today's engine, beside the main line.
* User: a weekly check with the newest CRAN and GitHub packages, because every CI job uses `renv.lock` and none runs what a new user installs.

## Gotchas / lessons
* Gemini found four places in the engine that read one partition's value for all, which two reviews had missed. What found the rest was a table of every place that names a partition, checked against a second one made without it.
* GitHub runs a schedule only from the default branch: a new scheduled workflow has to reach `main`. A branch that starts at `main` can go to both without a cherry-pick.

## Open threads
* The curves by partition are ready for their pull request after a last look at the merge.
* `renv.lock` to RTMB 3.0 and TMB 1.9.27: with the next refresh of the benchmark baselines or at the end of stage 1b.
