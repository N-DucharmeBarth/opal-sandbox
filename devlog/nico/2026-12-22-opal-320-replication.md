---
date: 2026-12-22
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [stage-1a, replication, case-studies, mfcl]
issues: [320, 348, 352]
prs: []
title: Case studies replicated through the stage 1a interface (#320)
---

## What happened
The sandbox case studies (io-yft, npo-swo, epo-bet, swpo-alb, simulations) were replicated on opal `dev` 12864ad3 on 2026-12-18/19, one worker each. Every stored fit that stage 1a can express replicates exactly; the rest are listed gaps with the stage that adds them. Summary: `orchestration/opal-milestone-1/replication/summary.md` on `claude/opal-milestone-1-orchestrator`; reports on `claude/opal-milestone-1-320-<case-study>`. It was posted as a comment on #320.

## Decisions (and why)
* Seasons within a step are out of scope for #320 (user, 2026-12-18). This leaves out 11 albacore fits and the two swordfish phase D fits.
* #320 stays open and closes with the next stage 1a wave (user, 2026-12-20).
* #352: `lf_addtocomp` is added in number units, not to proportions, so the floor depends on the catch units. Document it now (PR 354), fix it in stage 1b.

## Gotchas / lessons
* The verb-built albacore model differs from the converted one by 1.33 objective units; #352 explains it.
* The verb-built swordfish B7 refit ends 1.6 units higher: the default start reaches a local minimum.
* `mfcl_to_opal()` failed for `n_season = 1` (dropped array dimensions); fixed in sandbox PR 37, merged.

## Open threads
* Gaps by stage: fixed external selectivity (stage 5), annual recruitment in quarterly models (stage 7).
