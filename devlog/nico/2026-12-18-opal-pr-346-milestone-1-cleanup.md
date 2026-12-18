---
date: 2026-12-18
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [validation, catch, catchability, likelihood-names, reviews, workflow]
issues: [338]
prs: [346]
title: PR 346 merged - milestone 1 cleanup (#338 and backlog)
---

## What happened
* PR 346 merged into dev (b69f483b). Catch is validated on every evaluating path; `.opal_build(catch = FALSE)` exempts only -Inf, for plots and `project_selectivity()`. The default-origin `log_cpue_q` is sized to the engine's index count, with length checks on the q, tau, omega and creep parameters (`opal_obj_index_q_length`). Bounds have a fixed layout (`opal_bounds_layout`). The Dirichlet-multinomial is renamed "dirichlet_multinomial_linear". Duplicate `makeadfun_args` abbreviations are refused where objects are built (`opal_obj()`, `opal_update()`); reading a stored object warns with advice.
* All CI checks passed on 069be83, including the timing and memory gates.

## Reviews, by source
* Two-worker test pilot: a separate spec-test author wrote 55 tests from the design before the code existed (about 3.8 USD). It caught 2 design errors before implementation; 0 code findings. It missed what both sessions read the same way in the design (Gemini's S1).
* v2 pre-PR review and an Opus stand-in round: should-fix items only.
* Gemini (user): 2 blocking both Claude rounds missed: a random flag on a fixed row dropped its bounds; the q-length check was skipped when `n_index` was absent. Ruling on S1: default parameters are sized to the data.
* Fix checks caught one regression from a fix (F1: the duplicate check blocked reading stored objects; now construction only).

## Decisions (and why)
* Default-origin parameters follow the data's dimensions, user-supplied ones are checked against them: a stored parameter list must not silently mis-size the engine.
* Stored objects stay readable when a newer check would refuse to build them: reading is not building.

## Gotchas / lessons
* Spec tests written by a second session from the same design share its blind spots; they catch design errors, not misreadings both make.
* A fix that adds a check must be traced to every reader (here `opal_read()`), not only the builder.
