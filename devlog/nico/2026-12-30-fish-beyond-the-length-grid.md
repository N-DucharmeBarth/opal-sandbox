---
date: 2026-12-30
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [length-grid, defaults, new-engine, ss3]
issues: [304]
title: Fish beyond the length grid count in the end bins under the default preset
---

## What happened
* #304 has the setting `length_grid_tails` on the new engine and a study of its two values, `"renormalise"` (0.2.0) and `"accumulate"` (Stock Synthesis). Study: `orchestration/opal-stage-1b-2/prs/304-length-grid-tails/study/` on the branch `claude/opal-304-length-grid-tails`.

## Decisions (and why)
* **The default preset uses `"accumulate"`, the legacy preset `"renormalise"`** (project lead). With bins that cover the fish it changes final-year spawning biomass by at most 0.04% (npo-swo, 5% of the oldest age beyond the bins: 0.4%). With bins that end too low it does less harm: io_yft cut at 150 cm +33% instead of +76%, Opakapaka cut at 70 cm -2% instead of +15%. It is the rule of Stock Synthesis and costs no time.
* The value changes on the day the new engine becomes the default, because the 0.2.0 engine cannot run it. Until then both presets keep `"renormalise"`.

## Gotchas / lessons
* Neither value replaces a grid that is long enough, and at the lower end they are equally good or bad.
* npo-swo has two minima 17 units apart: start each fit from the other's result before two settings are compared.
* epo-bet, with most fish beyond its grid, gives no answer: no fit converges with either value.
