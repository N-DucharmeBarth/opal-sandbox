---
date: 2026-12-17
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [ci, testing, performance]
issues: [329]
prs: [333]
title: PR 333 merged - per-file test-time report on pull requests
---

## What happened
* PR 333 (#329) merged into dev (64258db).
  * With `OPAL_TEST_TIMES_FILE` set, `tests/testthat.R` adds a reporter that writes per-file wall times. The suite still runs once.
  * The Ubuntu release leg of R-CMD-check writes the 15 slowest files, with the runner-adjusted change against `tests/testthat/_test-times.csv`, to the job summary, and uploads the CSV.
  * The warnings are soft, never failures: the suite total (adjusted) more than 25% up, or the raw total more than 60% up; a new file over 60 s; a changed file over 60 s that also grew by more than max(15 s, 25%). PR text then carries `Test-time rationale:`.
* The baseline comes from hosted run 50146780424 (4 columns, 79 files). CONTRIBUTING documents the budget (about 15 min for the release job, `OPAL_EXTENDED_TESTS`) and the refresh path.
* Reviews, by source:
  * Claude pre-PR and two fix checks;
  * Gemini (user-run): 2 blocking, both real:
    * a 3-column baseline against a 4-column artifact, which silently disabled all warnings;
    * tests that skipped locally;
  * 4 should-fix: renames and splits counted as growth; git path quoting and subdirectories; duplicate runs; mutation gaps;
  * nits.

## Decisions (and why)
* A soft warning, not a gate: hosted runner speed varies too much (the same check takes 10-17.6 min). Normalising by the median ratio of unchanged files makes a per-file comparison meaningful.
* Removed or split baseline files stay in the baseline total, so splitting a slow file isn't flagged as growth.

## Gotchas / lessons
* A committed baseline must match the format the reporter writes now. Read it with a field-count check, and say why it was refused.
