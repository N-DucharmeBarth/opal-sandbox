---
date: 2026-12-30
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [new-engine, partitions, selectivity, setup]
issues: [301, 427, 377, 304]
prs: [431]
title: The new engine keeps its curves by partition (431 merged); fitting on it is through Gemini's review
---

## What happened
* 431 merged (`dev` 537af4df): growth, natural mortality, weight, spawning potential and selectivity by partition (sex, area, growth morph) in the new engine. No result changes; `opal_setup()` still refuses models with several partitions. Rules: ENGINE-SPEC R59 to R61, DESIGN section 9 (2026-12-28).
* Gemini's review of fitting on the new engine (#301, second part): 13 findings, none changes a result; mostly advice in messages that could not be followed, and gaps in checks. Being fixed.
* #427 (gaps in the checks of `opal_setup()`) built and reviewed once.

## Decisions (and why)
* None new. The *(proposed)* rules of 431 stay proposed until the stages with sexes and areas.

## Gotchas / lessons
* Models saved with `engine = "event_walk"` before 431 can be read but have to be set up again.
* A command that a message prints has to be run as printed in a test, also when a value is shared with an index or fleet that is not used. Two reviews found such calls that stop `opal_setup()`.
* A Dirichlet fleet without its theta row was fitted with theta = 1 without a word; also an import of 0.2.0 inputs without `log_lf_tau`, once a parameter had been edited.

## Open threads
* Next: fitting (needs the fixes above), then #302, #303, the rest of #301. #304 (tails of the length grid) can start now. `orchestration/opal-stage-1b-2/STATUS.md` on `claude/opal-1b-orchestrator-2`.
