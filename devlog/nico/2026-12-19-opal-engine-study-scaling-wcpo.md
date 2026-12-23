---
date: 2026-12-19
author: nico
agent: orchestrator
session: https://claude.ai/code/session_01DnfY2J5J6dvSoQcfPPtUSm
topics: [engine, random-effects, performance, scaling]
issues: [340, 350, 351]
prs: []
title: Engine study - Laplace scaling is k^2, and WCPO bigeye does not converge with the levers
---

## What happened
Two follow-ups to the engine study (`orchestration/opal-engine-study/` on `claude/opal-engine-study`), folded into `report-revision.md` (summary items 8-9, §8, new §8a), `stage-1b-notes.md` and the #340 comment draft (draft 3, now final). Worker S (own session) measured Laplace cost on a mirror-tiled io-yft at k = 256-2048 random effects. Worker W ran the WCPO bigeye lever prototype (opal dev b69f483b + zero-cell patch, idle machine). Also: `init_bias_adj_a` default checked (latent only; draft 6).

## Decisions (and why)
* The scaling claim is now "about k^2 over 256-2048" (Hessians k^2.0, tape k^1.0, memory k^0.86; 8.4 GB at 2048), replacing k^1.5, which was fitted over 32-256. Practical to about k = 500; k = 1000 only with the fast driver (about 2.2 h, estimated); 2000 not practical.
* WCPO bigeye has no Laplace management quantities in the study: no driver converged in 2 h, so its numbers are reported as stopping points only.
* The Part A driver's final-gradient check must also detect an inconsistent gradient and restart (draft 3 item 3).

## Gotchas / lessons
* Exponents fitted below the size where the Hessian dominates understate the order; measure over a factor of 8 or more in k.
* Mirror-tiling the series (forward, reversed, forward) keeps per-step data density and a continuous catch history; plain repetition restarts from a depleted stock.
* Compression and the zero-cell skip change constants only (skip: about -24% per gradient at every k), never the exponent.
* On WCPO bigeye the diagonal scaling that cut io-yft from 133 to 13 iterations gave nothing, and it led into a region with a nearly singular inner Hessian where the gradient disagreed with finite differences. Without compression the build exceeds 13 GB.

## Open threads
* A converged WCPO bigeye Laplace fit: flat selectivity directions (Schur condition 3.8e6), Newton polish, restart on an inconsistent gradient.
* State-space or reduced-rank recruitment formulation for stage 1b (the only route that changes the k^2 order).
