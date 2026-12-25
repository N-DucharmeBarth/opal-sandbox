---
date: 2026-12-25
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KcMfPjkVjgVHdQk6z
topics: [case-study, iccat, albacore, bigeye, ss3]
issues: [351, 352]
prs: []
title: ICCAT case studies - bigeye rebuild accepted, bridges start, opal 0.2.9001
---

## What happened

* South Atlantic albacore: bridge of seven SS3 steps from the rebuilt model to
  opal's equations, and opal models on the last step. Branch
  `claude/iccat-case-studies-orchestrator`, `case-studies/satl-alb/`.
* At SS3's estimates opal gives SS3's spawning biomass within 0.4% (0.1% from
  1970) and MSY within 2 t.

## Decisions (and why)

* User: the rebuilt bigeye model is accepted; both stocks are now bridged,
  albacore first.
* User: opal models of these case studies use the pre-release `v0.2.9001`
  (commit `c03ff47a`), installed in its own library beside 0.2.0.

## Gotchas / lessons

* opal turns selectivity by length into one value per age, so the lengths and
  the weight of the catch ignore that a fleet takes the larger or smaller fish
  of an age. For albacore this moves biomass in 2024 more than every other step.
  SS3 with selectivity **by age** has the same equations: use it as the last
  bridge step to compare the two programs.
* opal's harvest penalty acts on the sum of the fleets' rates (issue 351).
  Without it the fit took 160% of an age class.
* `var_adjust` divides the sample size: pass 1 / Francis weight.
* SS3 seeds its jitter from the clock in whole seconds and ignores the seed in
  the starter file. Parallel runs started in the same second are copies.
* With Pope's equation SS3 does not fit an initial catch: initial F goes to 0.
  Fix it before that step.

## Open threads

* Independent review of the albacore case study, then the bigeye bridge.
