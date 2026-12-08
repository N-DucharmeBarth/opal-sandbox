---
date: 2026-12-08
author: nico
agent: orchestrator
topics: [release, ci, copilot, review, benchmark]
issues: []
prs: [218, 219]
title: #218 dev to main: CI, Copilot review, the #219 fixes and deferred issues
---

## What happened
* The user opened #218 (`dev` to `main`). One check failed: `benchmark.yaml` `timing-ab`, a harness error (not a timing gate): BASE `main` (0.1.1) lacks the `io_yft` data, so case `io_yft_fn` failed with `data set 'io_yft_data' not found`. Not waivable with `performance-accepted`.
* Copilot reviewed #218 (7 comments). Verified real: (1) re-saving a legacy profile left nested fits with legacy identities, (2) `.opal_matmul` missing from `opal_globals()`, (4) zero-length parameter blocks broke `opal_par_index()`, (6) the sensitivity checkpoint key ignored `phases`. Also: render workflow skipping after a force-push (3), pooled composition bin edges (5), cessation SD defaults (7).
* The user decided to fix 1, 2, 4, 6 and timing-ab before merging #218. Opus worker: `release-0.2.0-fixes` (`819c9ff`, one commit on `93f05b3`), opened as #219. It also added `do_dynamics`, `log1pexp` and `log_2pow_m1` to `opal_globals()`, and made timing-ab skip cases whose data either library lacks.
* Copilot on #219: the coverage test used `codetools` undeclared. Kept the test (it found three more missing globals); added `codetools` to Suggests plus `skip_if_not_installed` (`92a4555`; not run locally, CI verifies).

## Decisions (and why)
* 3, 5, 7 become issues, not fixes now: 7 changes numeric defaults, 5 affects plots only, 3 is CI only. Drafts: `opal-patches/release-0.2.0/issue-draft-*.md`.

## Gotchas / lessons
* The first CI reader could not read upstream: it was started with the sandbox as its source and upstream added by `add_repo` read, which gives anonymous git only (`gh api` 403). Start the reader with upstream as `source_url`; that gives `gh api` read, as in the fit roadmap.
* The MCMC failure behind fix 2 did not reproduce with an installed package, so it is a completeness fix.
* A Haiku session meant to dump Copilot's verbatim comments could not attach the sandbox; the worker used STATUS.md's summary.

## Open threads
* #219 CI and Copilot, then merge, then #218; issues 3, 5, 7 to post.
* `dev` level with `main`, tag `v0.2.0` and release notes not started.
