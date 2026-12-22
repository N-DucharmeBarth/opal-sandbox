# Engine study: final synthesis (Fable brief, 2026-12-19)

You write the one document that harmonises all of the opal engine work: `engine-study-final.md`. It goes to the project lead's colleagues (stock assessment scientists) as a shared report, and it is the engine input to the stage 1a handover and the stage 1b plan (handover review part 2). Write it from the sources, not from earlier summaries, and weigh the evidence yourself.

## Sources
* Index: `orchestration/opal-engine-study/sources-index.md` on sandbox branch `claude/opal-engine-study` (every result file by claim area, with branch and path), and the engine-study orchestrator's factual notes there.
* Archived record of phase 1, with the independent review folded in: `report-revision.md` (same branch). Reviewer R's verdicts: `claude/opal-engine-study-review`, `r-review/review.md`.
* Phase 2: P1 reduced-rank (`claude/opal-engine-study-p1-reduced-rank`), P2 state-space (`...-p2-state-space`), P3 tape diet and WCPO convergence (`...-p3-tape-wcpo`), P4 WCPO MCMC pilot, the WCPO per-year run, scaling S (`...-scaling`), WCPO levers W.
* Issue drafts in `orchestration/opal-engine-study/` (posted: #350 attach retry, #351 harvest cap; drafts 2, 4, 5, 6, 7).
* Context: opal `dev/DESIGN.md` (stage 1b section) and `dev/CONFIG-SPEC.md` on upstream dev; the handover review part 1 (`claude/opal-milestone-1-handover-review`, `orchestration/opal-milestone-1/handover-review/report-part1.md`); MULTIFAN-CL's orthogonal-polynomial recruitment (public repo PacificCommunity/multifan-cl, `src/myorth.cpp`, `src/recinpop_orth.cpp`).

## Project lead's principles and decisions (binding)
* Diagnostics-forward: data fits, convergence and diagnostics before management quantities, in every section.
* Simulation and OSA must work for every model.
* MCMC: no optimiser bounds; proper priors on every sampled parameter; report the share of draws outside the bounds. Prior sampling and pushforward machinery is wanted (draft 7).
* Bias adjustment: the Methot-Taylor ramp for penalised fixed-effect fits only; b = 1 for Laplace and MCMC.
* The harvest-rate cap does not land in stage 1a (tape +10-49%); it is a stage 1b design item (#351) with a cost target of at most 5% tape, to be designed with the catch equation.
* State-space horizon: at most 300-400 time steps are expected.
* An option to not estimate, or to tie, poorly informed recruitment deviations (and their resolution: per step vs per year vs a basis) is wanted.

## Content
1. Summary: what is now known, what changed during the study (and why), and the recommendation in a few lines.
2. Measured results on today's engine: io-yft fits (penalised, Laplace, MCMC), bias adjustment by mode, computation levers, scaling, WCPO bigeye (levers, why it fails to converge).
3. The formulation prototypes: reduced-rank (AR(1) eigenbasis, B-splines, MFCL-style orthogonal polynomials; penalised vs Laplace; what the basis smooths away), state-space (cost order, sparsity, set-up cost at 300-400 steps, what opal's dynamics would need), tape diet, WCPO convergence diagnosis and the per-year run.
4. MCMC viability: io-yft results, the WCPO pilot, cost per draw by size (label estimates), mixing caveats, prior machinery.
5. One reconciled recommendation with an ordering: what goes into stage 1a or a 0.2.x maintenance release now, what stage 1b builds (and in which order), what stays optional. Name trade-offs and contract effects.
6. Untested items and caveats.
Every number must come from a named source; label estimates and extrapolations. Where sources disagree, say so and say which you trust and why. Plain, concise prose; tables where they help; list the figures (paths) to include.

## Output and reporting
Sandbox branch `claude/opal-engine-study-final` (from `claude/opal-engine-study`), file `orchestration/opal-engine-study/engine-study-final.md`. Read only; never push to the opal fork or write to upstream. When done, send the milestone-1 orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) one short message with the path and the recommendation in three lines; a narrow fact-check of your numbers follows.
