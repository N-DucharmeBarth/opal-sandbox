# Phase 3 T: end-to-end fit timings (brief, 2026-12-20)

Worker T of the opal engine study, phase 3. Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm); send the milestone-1 orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) one line when done or blocked.

## Question
How long does a real fit take, before and after the measured computational changes, and do the fast Laplace driver and the tape savings compound? The project lead wants this per fit type for the report.

## Inputs
* CLAUDE.md; the phase 3 contract `orchestration/opal-engine-study/phase3/README.md` (sandbox branch `claude/opal-engine-study-p3k`) and harnesses `phase3/k/` (`models.R`, `fit.R`, `cost.R`); D's integration results (sandbox branch named by the orchestrator) for the recommended option set.
* Fork branch `tmp-engine-proto-int` (D's merge) on N-DucharmeBarth/opal (read only: add_repo, clone; never push), and upstream `dev` b69f483b as the baseline library.
* The fast Laplace driver ("driver d": warm start from the penalised fit, `nlminb(scale = 1/SE)` from the penalised Hessian, exact bounds, `TMB::config(tmbad.sparse_hessian_compress = 1)`, final gradient check) as used in the study (`report-revision.md`, `p1-reduced-rank/scripts/`, `w-wcpo-levers/` on `claude/opal-engine-study`).

## Runs (wall clock, one job at a time, unloaded; record load average, cores, memory)
| model | fit | configurations |
|---|---|---|
| io-yft (full-rank recruitment deviations random, sigma_R estimated) | Laplace | (1) dev, default driver; (2) dev + fast driver; (3) prototype all recommended options, default driver; (4) prototype all recommended options + fast driver |
| io-yft | penalised (fixed effects) | dev; prototype all recommended options |
| WCPO bigeye (`opal_baseline`, one deviation per year via the deviation map, sigma_R estimated: the configuration that converged) | Laplace | (2) dev + fast driver; (3) prototype, default driver; (4) prototype + fast driver; (1) dev default driver last, capped at 90 min (report as capped if so) |
| WCPO bigeye | penalised | dev; prototype all recommended options |
For each: wall time, outer iterations, function and gradient calls, peak memory, final objective, max gradient, and agreement of the optimum across configurations (objective within 1e-6 absolute, same parameter vector to 1e-4 relative; say if not). io-yft row (1): run it last with a 100 min cap; if it hits the cap, quote the study's earlier measurement (79 min, 133 iterations, at opal 361e3e9 on a loaded machine) clearly labelled as such.
"All recommended options" = the set D recommends for production (state module deterministic; per-year map only where stated); list it.

## Output
Sandbox branch `claude/opal-engine-study-p3t`, folder `orchestration/opal-engine-study/phase3/t/`: `results.md` (a table per model and fit type; speed-ups as ratios; what compounds and what does not; diagnostics first: convergence and agreement before times), scripts, small outputs. Time box 4.5 h. Never push to the opal fork or upstream.
