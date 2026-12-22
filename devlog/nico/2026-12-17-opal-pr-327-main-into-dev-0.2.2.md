---
date: 2026-12-17
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [release, maintenance]
issues: []
prs: [327]
title: PR 327 merged - main (0.2.2) merged back into dev
---

## What happened
* PR 327 merged into dev (b264781). dev is now version 0.2.2, with the NEWS 0.2.2 section and the README naming 0.2.2 as the release.
* Conflicts in `R/opal-lifecycle.R` and `man/opal_check.Rd` kept dev's side: the at-bounds advice names `parameter_values()`, which is stage 1a work not in 0.2.2.
* Conflict check after the merge: the open PR 324 (#321) still merges cleanly.

## Open threads
* 0.2.3 maintenance: #322 (biology check of invalid catch) and #328 (failure-path messages from the 0.2.2 release review, plus the NEWS completion for #284).
