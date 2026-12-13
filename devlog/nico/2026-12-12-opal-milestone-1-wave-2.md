---
date: 2026-12-12
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2HyMuYoP41gpw82HMF
topics: [milestone, config, calendar, bins, review, orchestration]
issues: [239, 240, 241, 244, 246, 247]
prs: [262, 263, 264, 268]
title: opal milestone 1 wave 2: calendar, opal_config() tables, length grid and io_yft_obs merged
---

## What happened
* Merged: #263 (#239 calendar, `opal_config()`), #262 (#247 `io_yft_obs`, 1952-2015), #264 (#240 parameters/likelihood tables), #268 (#241 structure tables, model length grid, composition mapping). Upstream `dev` 3467c8d.
* Two design workers: bins mapping (one rule on long tables reproduces 0.2.0's rebin matrices exactly) and a configuration gap review (8 decisions, 16 milestone gaps routed in `orchestration/opal-milestone-1/gap-routing.md`). `form()` and other verbs added to #244.
* A 0.2.1 maintenance orchestrator was started for #220-#232 and runs alongside.
* Cost: #239 worker ~$13, #240 ~$16, #241 ~$25 (three review rounds each); reviewers $2.5-4; design notes ~$3.5 each; haiku readers a few cents.

## Decisions (and why)
* Year-end seasons named by the year they end in; seasons must be consecutive months; catch spanning steps split by month share at each part's own midpoint; zero catch means no catch.
* Model length grid: uniform settings rows, derived from the data (modal width) or user-set; off-grid samples rebinned by default, strict alignment a setting; plus group of the grid an open question (numerical change, later).
* `io_yft_obs` keeps SS3's true bin edges; the #248 vignette relabels them to reproduce C2 and shows rebinning in a second section. One CPUE series; quarterly q is configuration.
* Gap review: origin column on every table, `catch_newton_steps`, no default priors in the default preset, calendar/grid settings read-only after creation, likelihood keyed by partition group.

## Gotchas / lessons
* Three review layers (Opus pre-PR, Copilot, Gemini) each found distinct real bugs; Gemini's mutant testing was the most thorough. Fixers accumulate cost with each round (~$25 for #241).
* This session's `gh api` cannot read upstream; small haiku readers started with upstream as `source_url` did PR reviews and CI cheaply. The CCR `review_threads` REST route shows resolution where GraphQL is refused.
* Stacking #241 on #240 let both be reviewed at once; the rebase after the merge was trivial.
* The account's usage limit stopped workers once; a scheduled check resumed them.
* pkgdown CI fails intermittently on the random-effects article (maintenance #267/#271); re-run the job.

## Open threads
* Wave 3: #242 and #244, then #246, #243, #245, #248 (kickoff in the milestone README).
* DESIGN.md end-of-wave proposals pending the user.
