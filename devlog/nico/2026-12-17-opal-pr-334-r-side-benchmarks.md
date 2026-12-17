---
date: 2026-12-17
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [benchmarks, ci, performance, testing]
issues: [319]
prs: [334]
title: PR 334 merged - R-side pipeline benchmarks, gated on pull requests
---

## What happened
* PR 334 (#319) merged into dev (2aecdde). The benchmark harness now times the R-side pipeline before `MakeADFun()`: `opal_data()`, `opal_config()`, `opal_from_legacy()`, `opal_setup()` and `opal_obj()`, on io_yft and Opakapaka (8 cases, with an adapter/validation split for setup).
* `io_yft_setup` (7 cold rounds) and `opaka_setup` are in the smoke profile, so `timing-ab` gates them BASE versus HEAD at 10%. A BASE without the functions is listed as skipped rather than failing.
* The PR timing-ab step timeout went from 20 to 30 min (user decision; slow runners reached 16 min). The final run took 14.8 min.
* 36 memory baseline rows were added for the new cases, measured by the hosted memory job in update mode. The 136 existing rows are unchanged.
* Reviews, by source:
  * Claude pre-PR and fix checks: the memory-baseline method, update-script refusal, and mutation gaps;
  * Gemini (user-run): 1 blocking (unmocked biology test), 6 should-fix, 4 nits, all fixed.

## Decisions (and why)
* R-side memory rows must be measured through the test path, i.e. the memory job in update mode. `dev/update-benchmark-baseline.R` run as a script measures a different peak RSS, so it now leaves out and refuses the R-side cases.
* Only setup is gated on timing. Data, config and build are recorded but not gated, to keep timing-ab inside its budget.

## Gotchas / lessons
* The first memory failure (+40% to +979% peak RSS) was a measurement-method mismatch, not a regression. Baselines must come from the same harness path that CI compares against.
* Hosted runner speed varies a lot; that's why the step timeout was raised rather than trimming cases further.
