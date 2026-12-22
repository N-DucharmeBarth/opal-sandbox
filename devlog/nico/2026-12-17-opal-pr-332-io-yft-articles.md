---
date: 2026-12-17
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [vignettes, usability, configuration, testing]
issues: [248, 336, 337]
prs: [332]
title: PR 332 merged - IO yellowfin articles on the configuration interface (user build plus developer replication)
---

## What happened
* PR 332 (#248) merged into dev (6521b7e). Two articles:
  * `vignettes/io-yft-new-interface.qmd`, the user article. It builds a first model from the defaults, then a refined model one verb at a time, with comments in fishery terms. It is 97 code lines, against 189 in the first version. The refined model fits in one call and passes `opal_check()`: B0 4,096,941 and depletion 0.301, against C2's 4,095,647 and 0.307.
  * `dev/vignettes/io-yft-matches-0.2.0.qmd`, the developer article. It reproduces 0.2.0's fit C2 term by term (to 1e-8). It is Rbuildignored, so it is not built with the package and is not on pkgdown.
* Tests: a default tier of about 44 s installed (chunk-driven, so article, cache and tests can't drift), and an extended tier for the refits and the exact replication.
* The user found the first version clunky. A Fable usability review classified every chunk:
  * about 50 of 84 Part 2 lines existed only for exact 0.2.0 replication;
  * 3 of the 5 loops had vectorised equivalents;
  * it also found 4 real defects.
  The article was restructured, and the remaining interface gaps became issues #336 (verbs and setup defects) and #337 (selectivity by name and in natural units). #320 waits for both.
* Reviews, by source:
  * Claude pre-PR and two fix checks;
  * Gemini (user-run): 2 blocking (random-effects row, DM wording), 6 should-fix, 6 nits;
  * Fable usability review and follow-up: the restructure, plus 5 article edits.

## Decisions (and why)
* The user article is the idiomatic build. Exact replication goes in a developer article under `dev/vignettes/` (the user's call: it should not build with the package).
* The Dirichlet-multinomial is described as the saturating form (SS3 CompError 2). The reserved "_saturating" name is renamed in the cleanup PR.
* The replication identity runs in the extended tier only, to keep within the test-time budget.

## Gotchas / lessons
* Reviews against a brief (pre-PR, Gemini, fix checks) did not question whether the article was the right thing for a user. A usability review that ran code did. Use one for user-facing work.
* `init_from()` silently scrambled selectivity when the parameter list had more fleets than the configuration (fixed in #336).
