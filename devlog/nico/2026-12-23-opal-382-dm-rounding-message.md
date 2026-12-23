---
date: 2026-12-23
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2JqmnMX5ckE6WEs1Fo
topics: [compositions, dirichlet-multinomial, release]
issues: [369, 338]
prs: [382]
title: PR 382 merged - message on Dirichlet-multinomial rounding; 0.2.4 ported to main
---

## What happened
* PR 382 (#369): opal says for which fleets rounding to whole counts noticeably changes the Dirichlet-multinomial samples, and how to avoid it. No result changes.
* It was the last code change of the 0.2.4 wave. PRs 370, 372, 374, 382 and #338 are now on the fork branch `release-0.2.4` (from 0.2.3), before the version commit. Full suite there with the extended tests: 6885 passed, 0 failed.

## Decisions (and why)
* User, 2026-12-23: a fleet is named when at least a quarter of its samples lose more than 5% of their fish in emptied bins, or when a sample is left out. A rule on the median misses fleets where almost half of the samples are affected (`fishing_gi_4` in `io_yft_obs`: 46%).
* The new engine fits unrounded counts by default (#300); 0.2.x keeps the rounding so that results do not change.
* On `main`, nothing that 0.2.3 built, fitted or read is refused. Where dev stops with an error (a list without a length grid, `-Inf` catch in stored objects), `main` accepts or warns; the `-Inf` refusal comes with 0.3.0.

## Gotchas / lessons
* The way out needs two steps together: the fish measured as the sample size, and theta estimated. One alone does not help.
* After a switch to the multinomial by hand, tau must be fixed in the map, or the fit check fails.
* The first text said `lf_var_adjust = 1`, which stops with more than one fishery (one value per fishery). Porting to `main` found it, not the reviews. Run every piece of advice as printed, with several fleets.
* #356 changed the text of `opal_model()`, so its stored checksum changed although results are the same. `main` accepts the old checksum. The checksum also depends on the line ends, so it differs on Windows.

## Open threads
* Version commit, Gemini review of the release, release PR, then `main-into-dev-0.2.4` (also carries the tau sentence of the direct-call message to dev).
