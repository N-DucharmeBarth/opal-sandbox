---
date: 2026-12-15
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [review-workflow, orchestration, cost, copilot, testing, github]
issues: [243, 246, 270, 288]
prs: [289, 290, 292, 313]
title: Review workflow - Copilot finds what Claude reviews miss; contract sweep, fuzz tests, PR tracking
---

## What happened
* Copilot comments that came after our Claude reviews, by PR:
  * 289 (#246): 9, after 5 Claude rounds;
  * 290 (#270): 3;
  * 292 (#288): 5, one a regression our own fix introduced;
  * 313 (#243): 21, after a pre-PR review with 5 should-fix and 2 fix checks.
* Several were serious, not cosmetic: catch split shares summing below 1 silently dropping catch; `estimate = TRUE` on a data-only input silently ignored; a summary string change breaking `opal_grid()`.
* Diagnosis: Copilot probes line by line ("what input gets past this check, and what breaks downstream"). Our reviewers were steered by the orchestrator's item checklists, sampled mutations, and reviewed design and brief compliance. The scoped fix checks are narrow by design.

## Decisions (and why)
* Contract sweep, now required first in every pre-PR review: list each downstream assumption and try to break it; item checks come after (+$1.5-3 per PR).
* Fuzz tests for validation-heavy code, written by a cheap Sonnet session in parallel. The first is for opal_setup(): single random edits to bundled configurations; each must end in a classed error or a finite objective. About $3-6.
* Workers do not run the `code-review` skill ($5-10+ per PR).
* Copilot is not free: each review uses the user's premium-request allowance. One review per PR, never re-requested. It is set to adaptive depth (313 got a max review), so comment counts are not like-for-like across PRs.
* Findings are recorded by source (Claude pre-PR, fix check, fuzz, Copilot) to test whether the sweep shortens Copilot's lists.
* PR tracking: opal's default branch is `main` and PRs target `dev`, so "Closes #N" neither links nor closes issues. Kept `main` as default, because `install_github()` would otherwise hand users unreleased `dev`. Open-PR commands now set the PR milestone and add the PR to project 1; the user closes issues.

## Gotchas / lessons
* Telling reviewers exactly what to check anchors them; ask for the open-ended hunt first.
* Machine-read result fields (summary()$checks$fit) must stay plain; put detail in print().
* Cost reference points: Opus pre-PR review $4-7; Sonnet fix check $1-2; long-lived workers $30-80. A worker's per-turn cost grows with its context (about $0.2-0.3 a turn at 540k tokens), so start a fresh session per issue.

## Open threads
* Judge the sweep after 2-3 PRs, against Copilot depth.
* Fuzz findings for #243 pending.
