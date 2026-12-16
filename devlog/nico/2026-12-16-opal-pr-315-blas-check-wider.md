---
date: 2026-12-16
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [maintenance, blas, fit-checks, ci]
issues: [284]
prs: [315]
title: PR 315 merged - faulty-BLAS diagnosis on Hessian and non-finite-objective failure paths; 0.2.2 issues complete
---

## What happened
* PR 315 (#284) merged into opal dev (249d89c). The last 0.2.2 issue is in: #274, #279, #270, #288 and #284 (PRs 283, 286, 290, 292, 315).
* `.opal_blas_faulty()` (from #274) now also runs after these failures, at most once per failing call:
  * a failed or erroring Hessian test;
  * an estimability factorisation error;
  * the singular-matrix stops;
  * a non-finite objective after attaching a fit;
  * a failed Newton polish.
* The advice text (`OPENBLAS_CORETYPE=Haswell` or another BLAS) is shared with the start check. `opal_check()` records `metrics$blas`: absent, `character(0)`, the fault names, or NA when the probe itself errors.
* A drift test keeps `.github/scripts/check-blas.R` and the package function in step: matrices, tolerances, NaN rule and chol handling.
* Reviews: a Sonnet worker; an Opus pre-PR review (the first with the contract sweep: 5 of its findings came from the sweep, including a probe firing on passing at-bounds checks); 2 Copilot comments (a LAPACK error escaping the Hessian test; faults recorded with no warning on a passing check).

## Decisions (and why)
* Probe only on failure: healthy fits pay nothing.
* No new condition class; a failing check names BLAS once, in its failure warning; a passing check with faults gets its own warning.

## Gotchas / lessons
* The drift test runs only from the source tree; switch it to `OPAL_SOURCE_ROOT` (from #243) in the cleanup PR.
* Copilot's review depth was adaptive here (2 comments) against max on #243 (21, then 16).

## Open threads
* The 0.2.2 release: a release branch from main with the five merge commits cherry-picked, an over-arching review, then the release PR (plan in the sandbox's orchestration/opal-0.2.2-maintenance/README.md).
