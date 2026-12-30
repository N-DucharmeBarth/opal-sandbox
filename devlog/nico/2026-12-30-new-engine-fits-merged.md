---
date: 2026-12-30
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa
topics: [new-engine, fitting]
issues: [301]
prs: [432]
title: A model can be fitted on the new engine (432 merged)
---

## What happened
* 432 merged into `dev` (c8b95748): fit, phases, random effects, checks, diagnosis and report on the new engine. The old engine stays the default, with the same results.
* Same estimates as the old engine under the legacy settings; `io_yft` fits in 17 s instead of 77 s; with random recruitment Opakapaka needs 0.7 GB instead of 3.5 GB.
* Part B3 of #301 started: estimates by name, data weights, comparisons, start values from a fit.

## Decisions (and why)
* None by the project lead beyond the merge. For B3: estimates are named from the configuration's table, so that the renaming of the deviations in #361 touches one place.

## Gotchas / lessons
* The memory job's table lists seconds against an old stored baseline. They are recorded and never gated: `opaka_setup` showed +11% there and +0.8% side by side with `dev`.
* A slow test file was flagged as slower than its stored time. Timed with and without the change it took the same: the stored time was out of date.

## Open threads
* #301: B3 under way, then profiles and MCMC (C), messages and import (D).
