---
date: 2026-12-26
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [selectivity, engine, stage-1b, iccat, decisions]
issues: [300, 351]
prs: []
title: Selectivity by length keeps its curve within an age - moved into stage 1b
---

## What happened

* Reviewed the two ICCAT case studies against opal's plan
  (`orchestration/opal-stage-1b-2/iccat-review/README.md`, branch
  `claude/opal-1b-orchestrator-2`). A prototype on the new engine gives SS3's
  albacore SSB 2024 at SS3's estimates (29,061 against 29,060 t).
* The new engine repeated 0.2.0's average over the lengths of an age; DESIGN had
  the right rule, but for stage 5, and no issue covered it.
* Refitted with the curve kept, last year's spawning output: albacore 53.5 to
  29.2 kt (SS3 29.1), Atlantic bigeye 397 to 513 (511), Opakapaka +7%, the bundled
  WCPO bigeye +49%. The fit improves in two models and gets worse in two.

## Decisions (and why)

* User: build it in stage 1b, as its own pull request after #300, default preset
  only; the legacy preset keeps the average. Results then change once, and MSY and
  projections are written once. Rule: ENGINE-SPEC R58 (fork branch
  `tmp-length-within-age`).
* The harvest cap stays on the largest rate at age. Reading the share by length too
  was proposed, then held back: it can lie at lengths with almost no fish.

## Gotchas / lessons

* `spawning_output` has one value more than the model has steps. Take the last
  model year, not the last element, when comparing with SS3.

## Open threads

* The user posts the issue (`issue-draft-02-length-within-age.md`).
* Whether the cap should read the share by length: with #351.
