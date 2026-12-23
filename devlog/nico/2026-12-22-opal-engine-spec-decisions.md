---
date: 2026-12-22
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [stage-1b, design, engine, compositions, mcmc, principles]
issues: [296, 311, 351, 352, 361, 364]
prs: [367]
title: The user's answers on ENGINE-SPEC, and correctness before speed
---

## What happened
The eight questions the ENGINE-SPEC (#296) review raised are answered. Two of them (samples without catch, double normal joiners) are in the earlier entry of the same day.

## Decisions (and why)
* **Principle: statistical correctness comes before computational gains, unless the user explicitly decides otherwise.** Now in DESIGN section 2 and CONTRIBUTING (PR 367).
* **Harvest-rate cap (#351)** limits the largest harvest rate at age, summed over fleets. The cheaper bound adds each fleet's own peak and cuts catch that could be taken when fleets take different ages. Tape +4.9% (IO yellowfin), +1.6% (WCPO bigeye), +14.1% (Opakapaka, where the 5% limit is waived).
* **Composition floor** stays on observed and predicted compositions, both in proportion units. On the predictions alone it biases the fit (SD 4.00 estimated as 3.88 with a floor of 1e-3 and 40 bins).
* A fixed recruitment deviation leaves the penalty and tied ones count once (default preset), because counting them pulls sigma_R down.
* One estimated value may be shared across selectivity versions; `get_f()` returns harvest rates per removal and annual F.

## Gotchas / lessons
* The recommendation to drop the floor from the data came from a tape saving and did not ask whether the likelihood was still right. The user caught it.
* The cap as built is about 20 times sharper than Kim's (2026) smooth treatments. #351's MCMC test now varies sharpness as well as penalty scale. A softer cap would change legacy fits from a harvest rate of about 0.6.
* A question under discussion was first written into DESIGN as decided, then corrected. Record a decision only after the user has made it.

## Open threads
* The cap's sharpness and penalty scale (#351, MCMC test).
* Corrections to post on #351 and #364.
