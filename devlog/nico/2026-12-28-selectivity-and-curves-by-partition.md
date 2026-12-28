---
date: 2026-12-28
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [new-engine, selectivity, partitions, design, blue-shark]
issues: [301]
prs: []
title: Design check of the new engine; selectivity at length is shared by partitions unless asked otherwise
---

## What happened
* The whole new engine was checked against opal's design plan (DESIGN 7, stages 2 to 11b), with six small prototypes: `orchestration/opal-engine-design-check/` (branch `claude/opal-1b-orchestrator-2`). It fits the plan and blocks no later stage. Not covered: real-sized models, random effects, sexes and areas together; tagging and close-kin stay open.

## Decisions (and why)
* User: the engine keeps its curves by partition (sex, area, growth morph) **now**, before fitting is built on it (#301 B2), not at stage 11a. No result changes; later, every output written on curves at age alone would have to change.
* User: a fishery fishes in one area. **Selectivity at length is one curve per fishery for all partitions in its area by default. A user can ask for different curves for different partitions of any kind, not sex alone.** Selectivity at age may differ by partition. The gear meets a length, not a sex; but the North Pacific blue shark base case has female curves at length of their own for 12 fisheries.

## Gotchas / lessons
* Blue shark: one curve at length with a free value at every age and sex, keeping selectivity at age as in Stock Synthesis, loses about 21 units of log-likelihood in the lengths, 18 of them in one fishery (F7); a single factor by sex loses 65. No refit was made.
* Lengths alone cannot tell selectivity at length by sex from selectivity at age by sex when lengths at age spread widely (SD 16 to 30 cm there).
* The engine called directly with partitions that differ used the biology of the first for all, without an error; only `opal_setup()` refuses such models. Fixed with the change above.

## Open threads
* Work on `301-curves-by-partition`; #301 B1 is with Gemini.
* From the design check, for later stages: meaning of `sex_ratio` beside a sex partition (11a), one removal event per area for the cap (11b), observations inside an interval of continuous F and its Newton steps (10), initial state with movement (11b).
