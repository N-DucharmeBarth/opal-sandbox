---
date: 2026-12-26
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KcMfPjkVjgVHdQk6z
topics: [case-study, iccat, albacore, bigeye, ss3, selectivity, benchmark]
issues: [305, 351, 352]
prs: []
title: ICCAT case studies - final reports, selectivity by length tested, SS3 and opal timed
---

## What happened

* Both reports are final, on branch `claude/iccat-case-studies-orchestrator`
  (`case-studies/satl-alb/`, `case-studies/atl-bet/`). Each had an independent
  review and revision (`orchestration/iccat-case-studies/prs/<stock>-bridge/`).
* With selectivity by age opal agrees with SS3: SSB in the last year 50.4 against
  49.0 kt (albacore), 460 against 458 kt (bigeye).
* With selectivity by length it does not: 69.7 against 29.1 kt and 397 against
  511 kt. Keeping the length curve within each age (functions replaced in memory,
  `shared/ss3-to-opal/opal-test-variants.R`) gives 31.1 and 513 kt.
* Start to standard errors, SS3 / opal: 43 / 7 s (albacore), 60.5 / 3.6 min
  (bigeye). opal needs more memory for the fit (`shared/benchmark/`).

## Decisions (and why)

* User: benchmark both programs in the vignettes, including time to the optimum and
  standard errors.
* User: document the selectivity difference, its test and SS3's harvest limit, for a
  possible opal issue later. Reports hedge where the evidence is limited.

## Gotchas / lessons

* Correction of `2026-12-25-iccat-bridges-start.md`: in albacore opal's harvest
  limit also contributes: 16 kt as released, 2 kt once the length curve is kept.
* For bigeye the likelihood favours opal as released by 26 units, with curves
  narrower than a length bin. The case for the change rests on what the curve
  represents and on agreement with SS3.
* SS3's time for standard errors grows with the number of derived quantities (1.9 s
  each for bigeye); limit the years in the starter file. `-sdonly` redoes them from
  a saved Hessian.
* SS3 with Pope's equation can leave catch out; its cap on an age class does not
  show in the expected catch. Compare expected and observed catch in every run.

## Open threads

* Whether to tell ICCAT about duplicated samples and a misprinted table, and to ask
  the authors for their SS3 files (OPEN-ITEMS #6 of the job).
* opal's `dev/DESIGN.md` already plans a limit by age and catch on the age-by-length
  grid; check it before writing an issue.
