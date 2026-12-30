---
date: 2026-12-28
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [milestone, tests, workflow]
issues: []
prs: [423, 424, 426]
title: Stage 1a of opal closed; stage 1b goes on in its own session
---

## What happened
* PR 426, the last one of stage 1a: status lines of DESIGN, and a test-time table measured on `dev` ae560b07 (3,479 s in 172 files). `dev` is 07db2d71, the same files as the tested head: 48,074 checks, 0 failed, coverage 94.24%.
* Released in this stage: 0.2.4, and the pre-release 0.2.9001 for testers. `dev` is 0.2.9002.
* The records of the milestone 1 sessions go to `main` with sandbox pull request 40. `opal-patches/ORCHESTRATION.md` is now one set of rules, and `OPEN-ITEMS.md` one list by issue.

## Decisions (and why)
* The second stage 1b session owns the open items from now on (`orchestration/opal-stage-1b-2/`), so that each pull request and each open item has one owner.

## Gotchas / lessons
* A pull request that adds test files adds their rows to `_test-times.csv` itself. Two files of PR 425 are missing; the next pull request that adds or removes test files takes them in. No check depends on it.
* Before a clean-up of fork branches, compare every listed branch with its commit on the fork; the script leaves a branch that has moved.

## Open threads
* The user merges sandbox pull request 40, then runs `orchestration/opal-milestone-1/schedule/delete-merged-branches.sh`.
* `tmp-340-reference-results` stays until part B of #340 is done, `tmp-298-spec-tests` until stage 6.
