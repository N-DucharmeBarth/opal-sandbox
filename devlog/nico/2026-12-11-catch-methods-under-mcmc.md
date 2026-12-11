---
date: 2026-12-11
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KGAEkcxj9tCV8cPZ7
topics: [catch, baranov, pope, mcmc, design, prototype]
issues: []
prs: []
title: Catch methods under MCMC (prototype 3) and the DESIGN.md docs PR
---

## What happened
* Prototype 3 (sandbox branch `claude/opal-milestone-1-baranov-mcmc`,
  report at dddd2f8): shark-like model, 69 parameters, SparseNUTS dense
  metric 4x(500+500); Stan diagonal metric 4x(150+150) for the scaling tests.
* Docs PR prepared on fork branch `design-catch-mcmc` (DESIGN.md §5.6, 8.2,
  9, 11); draft in `orchestration/opal-catch-method-research/prs/`.

## Decisions (and why)
* Baranov k = 3 stays the default: catch exact (<= 1.3e-15) at every draw
  and leapfrog point checked; lowest s/ESS with the dense metric.
* Smooth cap on Newton iterates plus catch penalty confirmed: infeasible
  catch is Baranov's only failure (NaN for any k); the cap removes it and
  moves the mode by 5e-12.
* Pope: same spread, depletion 2.5% lower; its cap hides unmet catch, so
  report unmet catch as a diagnostic.
* Estimated F is a separate model: a hierarchical F prior moved depletion
  0.43 -> 0.52 (truth 0.45). Its priors must not inform stock size.
* Follow-ups (better-identified test model, other estimated-F priors) not
  started, by the user's choice.

## Gotchas / lessons
* Poor mixing in every method came from one unbounded logistic selectivity
  slope, not the catch method; check the model before blaming the solver.
* Dense (Hessian) metric is affine invariant: rescaling and non-centring
  with fixed sigma do nothing under it. Non-centred estimated F has a
  degenerate joint mode, so no dense metric.
* Every Pope run had one chain with a tiny adapted step; Pope 4 pulses never
  finished (one seed: suggestive only).
* Container restarts killed long NUTS runs three times; time per ESS was
  taken as gradient calls x quiet single-process ms per gradient.

## Open threads
* Docs PR to be opened and merged by the user.
* DESIGN.md §11: bound or prior logistic slopes by default?
