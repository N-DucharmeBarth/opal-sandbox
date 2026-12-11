---
date: 2026-12-11
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2FbP2Ajsejiv7RyBBd
topics: [milestone, opal-data, units, plots, spec, review, orchestration]
issues: [238, 255, 256]
prs: [254, 257, 258]
title: opal milestone 1 wave 1: opal_data(), plot.opal_data() and named units merged
---

## What happened
* #238 `opal_data()` (PR #254): observation tables in calendar time, classed conditions `opal_<id>` (`R/conditions.R`), re-validation `opal_data(<opal_data>)`, time-overlap errors in all tables. Three review rounds: Opus pre-PR review, a second independent Opus review (user's request), the user's Gemini review.
* User added two issues mid-wave: #255 named units (`opal_units()`, `bin_units`, catch units required, CONFIG-SPEC §3/§5/§9.1 synced with #238's ids) and #256 `plot.opal_data()` (availability bubbles, stacked catch bars, indices, pooled compositions, mean size; opal brand palette, turbo for many, white theme). #258 also converts plot units (catch to t, bins to cm/kg).
* Wave scope set by the user: #238, #255, #256; #239 and #247 go to wave 2 (kickoff in `orchestration/opal-milestone-1/README.md`).
* A separate orchestrator was started for an ISC SHARKWG working paper (branch `claude/isc-sharkwg-wp-orchestrator`).
* Cost: #238 worker ~$30 (one session through three review rounds), reviewers ~$3-3.5 each, #256 worker (Sonnet) ~$5.

## Decisions (and why)
* Catch units required, no default (user): a defaulted "weight" goes unnoticed under suppressed messages. Model count unit 1000s (biomass in t, as 0.2.0).
* Overlapping time resolutions are errors in catch, indices and compositions (user).
* No `indices$sex` yet; composition `sex` a closed set until partitions (widening later is compatible, tightening is not).
* Plain issues in the milestone, not sub-issues: one issue per PR; the milestone is the umbrella.
* Stacked branch (#256 on #238) let plotting start before #254 merged; rebased onto dev after.

## Gotchas / lessons
* An outside model's review (Gemini) found real bugs after two Opus reviews (precision at extreme CV, overlap rows misattributed, catch bars spanning gaps). Worth keeping as a second opinion; every finding still checked by the orchestrator before a fixer gets it.
* A long-lived fixer session gets expensive (~$30 for #238); a fresh fixer per round would be cheaper.
* Messages crossing a worker's final report get applied late: re-send decisions explicitly when a report predates them.
* The account's spend limit stopped a worker mid-turn; uncommitted work survived in its container.
* PNGs under `orchestration/*/prs/` need a `.gitignore` rule per branch until it reaches main.
* I recorded the #238 PR as #253 for a while (it was #254); check numbers against `dev`'s merge commits.

## Open threads
* Wave 2: #239 (calendar, `opal_config()`, December-January season rule, model units slot), #247 (IO yellowfin tables with named units).
* Data bins versus model bins (setup mapping) for #241/#243.
* DESIGN.md updates proposed to the user at the end of wave 1 (§11 questions; lengths no longer fixed in cm).
