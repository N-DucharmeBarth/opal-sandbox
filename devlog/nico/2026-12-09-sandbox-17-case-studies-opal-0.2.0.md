---
date: 2026-12-09
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2K2Jnxf4xrX4ncRDsF
topics: [sandbox, case-studies, refit, r-4.6, opal-0.2.0, multistart, orchestration]
issues: []
prs: []
title: Sandbox #17: case studies refitted on opal 0.2.0 (02a0ad2) and R 4.6.2
---

## What happened
* Target recorded at start: upstream `dev` = `main` = `v0.2.0` = `02a0ad2` (contract v6). opal NEWS `b89f1ea..02a0ad2` has no numerical change for default one-phase fits. Plan and log: `orchestration/sandbox-17/` (`README.md`, `STATUS.md`, `prs/*/`).
* Seven sandbox PRs, one worker each, all merged on 2026-12-09: #23 environment (renv.lock, tests.yaml, install-r-opal.sh pinned; `check_opal_contract()`), #24 io-yft, #25 npo-bsh, #26 epo-bet, #27 npo-swo, #28 swpo-alb, #29 wrap-up (wcpo-bet check, timing simulation, README/CLAUDE.md, NEWS). Sandbox issue #17 closed.
* io-yft, npo-swo: same optima (<= 2.3e-8 rel). epo-bet: O2's default start lands worse under R 4.6.2; jittered starts recover the old point. npo-bsh: #155 gap (269) closed; O2 (never converged) moves. swpo-alb: 25 starts found lower minima for O2-split, O3*, O4*; old points were local minima.
* Cost: orchestrator ~$12; workers ~$24 (swpo-alb opus $12, io-yft opus $5, npo-swo opus $2.6, sonnet ones $0.9-1.6).

## Decisions (and why)
* npo-bsh O2 kept from SS3's curves, multistart reported: no start converged; the lowest (depletion 0.16) is not credible.
* swpo-alb: the lower O4-fix minimum (487 kt 2022, depletion 0.64 vs MFCL 860 kt / 0.75) is the headline; the "close to MFCL" text was rewritten. More starts for O2-split/O3 (best from 1/25) not pursued.
* epo-bet O2: lowest objective kept over a slightly higher point with a smaller gradient (same rule everywhere).
* Caches record `opal_sha` (RemoteSha, else env `OPAL_SHA`; `R CMD INSTALL` from a clone leaves RemoteSha empty). `om-inputs.rds` not regenerated (<= 2.3e-8).

## Gotchas / lessons
* `main`'s `.gitignore` did not whitelist the new `orchestration/` folder: put the whitelist on `main` (or in PR 1) before workers branch from it.
* Basing case-study workers on the unmerged environment branch let all of them run in parallel; their PRs shrank to their own diff once #23 merged.
* A default-start refit is not enough under R 4.6.2 for poorly converged fits: several case studies now fit from jittered starts and store the end points.
* Child sessions do not appear in the user's sidebar; give their links.
* `install-r-opal.sh` failed once on an openssl parallel-make race; a serial openssl build and re-run fixed it.

## Open threads
* Possible lower minima for swpo-alb O2-split and O3 fits.
* `opal-export/` and `opal-patches/` snapshots remain v5 (out of scope).
