---
date: 2026-12-22
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2KFsN352tQp3kpf3R6
topics: [planning, workflow, mcmc, release]
issues: [351, 356, 357, 358, 359, 365, 366]
prs: [353, 354, 355]
title: Wave split, new dates to February, and three papers for MCMC and the cap
---

## What happened
Wave 3 is closing with PRs 353, 354 and 355, open and under Gemini review. The 0.2.4 maintenance wave and stage 1b step 1 (specification) started in parallel, each with its own orchestrator. Briefs: `orchestration/opal-milestone-1/kickoff/`; dates: `orchestration/opal-milestone-1/schedule/`, both on `claude/opal-milestone-1-orchestrator`.

## Decisions (and why)
* Dates (user): 0.2.4 by 31 Dec, stage 1a by 15 Jan, stage 1b by 26 Feb.
* Order: wave 3, then maintenance, then a short 1a wave (#348, #320). The 1b specification runs alongside because it is mostly documents.
* Gemini reviews code PRs, up to three at a time; documentation-only and test-only PRs get an Opus stand-in round. Prompts state R 4.6.2. Copilot returns on 1 January.
* Project board: "In progress" means a worker is running or a PR is open.
* The engine prototype is kept as one patch in `orchestration/opal-milestone-1/fork-archive/`; it is the starting point for #298-#300.

## Gotchas / lessons
* Kim (2026, Fisheries Research 303, 107890): smooth feasibility rules with a centred parametrisation were the most stable under NUTS, and high ESS did not imply good calibration. #351's acceptance test therefore uses prior-only runs, simulation-based calibration and divergences.
* Kim and Neubauer (2025, Fisheries Research 288, 107405): a model's structure silently changes its priors, so prior pushforward must run the same code as the fit. Notes: `orchestration/opal-milestone-1/references.md`.
* Kickoff briefs must name the workflow refinements explicitly; the two-worker tests were left out at first.

## Open threads
* Wave 3 clean-up: DESIGN.md changes, workflow re-evaluation, project README and status update.
