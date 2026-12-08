---
date: 2026-12-07
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2FyQLnuBz1eTSPadfB
topics: [workflow, orchestration, cost, news]
issues: []
prs: []
title: What the fit roadmap cost and the token-efficient workflow
---

## What happened
* After the fit roadmap's tracks were done, the orchestrator wrote `opal-patches/ORCHESTRATION.md` from the roadmap's records and linked it from `CLAUDE.md`. Tracks A and D were archived the same day.
* Cost by session (USD): orchestrator ~99 (765k tokens of context at the end), CI reader ~35, track A ~35, track P 40+, track Y 25+, track D ~20. The #199 worker (Sonnet, one PR, one report) cost ~1.15, about 1/20 of a long-lived track per PR.

## Decisions (and why)
* Almost all cost was cache reads, which grow with session age, so: one worker session per PR, a short-lived orchestrator per wave whose memory is `STATUS.md`, archive finished sessions at once.
* Messages are few and final: one worker report when the branch is ready; the orchestrator writes to the user only when the user has something to do.
* NEWS: no edits in feature PRs; each PR's NEWS entry goes in its `pr-draft.md` and one release-prep PR writes them all (about half of all rebases had been NEWS-only).
* Copilot review requested when the PR is opened, so one fix round, not two.
* Models: large for design or debugging work, smaller for mechanical PRs, smallest for the CI reader. At most two active workers, matched to the user's review capacity.

## Gotchas / lessons
* Roughly half the orchestrator's turns changed nothing (status relays).
* A PR that is out of date with `dev` but has no conflict needs no rebase: GitHub merges it, and its CI already tested `dev` as it was.

## Open threads
* The CI-reader advice (upstream as `source_url`) was refined on 2026-12-08; see the #218 entry.
* Whether opal adopts NEWS fragments (`news/<issue>.md`) is undecided.
