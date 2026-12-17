---
date: 2026-12-17
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [process, review, testing, cost]
issues: []
prs: []
title: Workflow refinements - two-worker tests, Sonnet workers, merge conflict checks, per-wave re-evaluation
---

## What happened
* Wave 3 cost so far, at list price: about $657 over 51 sessions.
  * the orchestrator: $162 (25%);
  * 13 workers writing code: $304;
  * 31 pre-PR reviews and fix checks: $139;
  * other (stage 1b planning, 1a reservation review, investigation, prototype, monitor): $53.
* By model: Opus $626, Sonnet $28, Haiku $4. Cache reads, 1.8 billion tokens, dominate: long-lived sessions reread their context every turn.
* The most expensive single worker was #274's, at $82. It carried four issues.
* #245 on Sonnet cost $4.70, against $42 for #243 on Opus.

## Decisions (and why)
* **Two-worker tests**, piloted on the cleanup PR.
  * The worker writes code and tests as before.
  * A Sonnet spec test author writes tests in parallel from the issue, the spec and the accepted design message only.
  * The test author then reconciles the two sets in a table: duplicates, new passing tests (kept), failing tests (findings for the code), disagreements (spec ambiguity), and worker-only tests.
  * The worker may not change the agreed spec tests.
  * Why: Copilot's recent catches were spec-versus-code gaps (missing classed errors, random-effect paths, valid inputs rejected by new rules). A test author who never sees the code tests what it should do, and the difference between the two sets shows each one's blind spots.
* **Sonnet workers by default.** Opus for design-heavy PRs, stated when chosen. Reviewers stay Opus.
* **One worker per PR, archived at merge.** The fast R set-up makes a fresh worker cheap.
* **A conflict check of every open PR branch after each merge.** PR 324 conflicted with dev after #245 merged, and it was found late.
* **A leaner orchestrator.** The Haiku monitor does routine reading, verbatim, with no triage. There is a fresh orchestrator each wave.
* **The workflow is re-evaluated at every wave clean-up,** for better development, harder testing and reviewing, and more efficient token use, using findings by source and cost per role.

## Costs accepted
* The spec test author adds a round before the pre-PR review, about $3-6 per PR, and some test-suite time (fast tests only, no skips).
* Sonnet workers may need an extra review round.
* Relying on the monitor means less first-hand reading by the orchestrator.

## Open threads
* Judge the pilot on the cleanup PR by spec-test failures (bugs found before review) against tests that found nothing new.
