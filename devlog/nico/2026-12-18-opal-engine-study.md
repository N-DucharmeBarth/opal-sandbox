---
date: 2026-12-18
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2J5J6dvSoQcfPPtUSm
topics: [engine, random-effects, mcmc, bias-adjustment, performance]
issues: [340, 351]
prs: []
title: Engine study - random effects and MCMC at full size, corrected and independently reviewed
---

## What happened
Sub-orchestrator of milestone 1 checked the io-yft random-effect/MCMC findings across models. Workers (Sonnet): bias adjustment (A), engine bugs (B), zero cells vs OSA/simulation (Z), plus the earlier validation session (V); an unanchored Opus review (R) reproduced each claim with snippets. Outputs in `orchestration/opal-engine-study/` on `claude/opal-engine-study`: `report-revision.md`, issue drafts 1a, 1b, 2-5, `stage-1b-notes.md`.

## Decisions (and why)
* The 3.8 h RE failure was the final attach restarting deviations at 0 plus posfun's discarded capped value. User: attach retry from the fitted modes in milestone 1; harvest cap moved to stage 1b (#351) because the measured fix costs +10-49% tape (target <= 5%).
* Bias adjustment by mode: Methot-Taylor for penalised fits (it targets the Laplace mode, 1.1-1.2% below it on io-yft), b = 1 for Laplace and MCMC.
* MCMC: no optimiser bounds, proper priors required; in-box draws are an exact sample of the bounded posterior (B0/depletion moved <= 0.02 SD).
* Zero-count composition cells skipped in estimation builds only; OSA and simulation always full density (user requirement).

## Gotchas / lessons
* Compare a ramped penalised fit with Laplace at the same sigma_R, not with the NUTS mean (two offsets cancelled).
* Penalised/Laplace depletion is a plug-in at the modes, not "mode vs mean".
* Schur SEs are 30% off for log sigma_R; a 2-gradient correction matches sdreport (2 min vs 50 min).
* Laplace gradient grows ~k^1.5 with dense log R random effects; ~1000 is not practical on this formulation.
* Diagonal outer scaling needs a final gradient check (stopped early on EPO bigeye).
* Subagents in one container share 4 cores: timings under load; prefer iteration counts and tape sizes.

## Open threads
* WCPO bigeye lever prototype (V, unloaded) for the colleague report.
* Possible Gemini tie-break on the two MCMC verdicts where R reversed V.
