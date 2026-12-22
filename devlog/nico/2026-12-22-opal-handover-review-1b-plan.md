---
date: 2026-12-22
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [stage-1a, stage-1b, design, review, planning]
issues: [296, 299, 300, 301, 305, 308, 309, 340, 347, 348, 351, 360, 361, 362, 363, 364, 365, 366]
prs: []
title: Milestone 1 handover review and the reconciled stage 1b plan
---

## What happened
A Fable reviewer built swordfish B7 and albacore M3 with the stage 1a interface alone (part 1), then reconciled the engine study's work plan with the stage 1b issues (part 2). No change of architecture is needed. Files: `orchestration/opal-milestone-1/handover-review/` on `claude/opal-milestone-1-handover-review` (`report-part1.md`, `report-part2.md`, `design-amendments.md`). Seven new issues (#360-#366) and 14 comments were posted on 2026-12-22. The engine report is `engine-study-plan.md` on `claude/opal-engine-study-plan`.

## Decisions (and why)
User, 2026-12-20:
* Bias adjustment: helper, `init_bias_adj_a` default and a warning in 0.2.4; the reset to b = 1 for random-effect and MCMC fits waits for contract v7, because it changes refits.
* #305 (splines) leaves stage 1b.
* MCMC without bounds comes after the harvest cap; unbounded draws give NaN without it.
* The cap's penalty scale is settled inside #351, with an MCMC acceptance test.
* A recruitment deviation is indexed by its spawning step.
* #308 maps old seasonal models as `dt = 1` with pulses at `(s-1)/n_season`; `dt = 1/n_season` would make annual ages quarterly.

## Gotchas / lessons
* No issue built the stored configuration that #293 and #309 rely on; it is now asked for in the #301 comment.
* Work-plan items that patch the 0.2.0 engine would be written twice; build them once, in the new engine.
* Large issue snapshots sent between sessions did not arrive reliably; small batches did.

## Open threads
* `design-amendments.md` (11 entries) is not yet in `dev/DESIGN.md`.
