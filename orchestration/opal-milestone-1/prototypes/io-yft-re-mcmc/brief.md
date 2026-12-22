# Prototype: #340 Part A measurement run, io-yft random effects and MCMC (brief, 2026-12-18)

Overnight, sandbox-only measurement run for issue #340 Part A (text: `orchestration/opal-milestone-1/issue-draft-30-io-yft-random-effects-mcmc.md`).
It gathers the reference numbers on the current engine before the stage 1b engine swap.
The issue's deliverables (developer article, cache in opal, extended-tier smoke test) come later in a PR: this run only measures, and recommends.
Never push to the opal fork; any engine change stays in a local copy of opal.

## Context
* opal at upstream dev 361e3e9 (merged #319, #329, #248, #337 spec, #336). Install it into the R library from a local clone (`R CMD INSTALL`). Run R with `--no-init-file`.
* Model: the bundled io_yft model (C2), about 310 fixed effects plus the recruitment deviations, Dirichlet-multinomial compositions. Build it the documented 1a way (the io-yft article in opal's `vignettes/`) if it supports what you need; if a fit route (e.g. `random =`) is only reachable through the legacy path, use that and say so.
* Earlier prototype (`../derived-uncertainty/results.md`): SparseNUTS with a dense metric from the stored Hessian gave 2 x 500 draws in about 200 s; opal's default Stan diagonal metric had not finished 2 x 150 iterations in 25 min. Read it first.

## Tasks
1. **Fixed-effect fit (today's default).** Fit, record the objective, max gradient, Hessian PD, and the estimates and SEs of B0, terminal depletion, recruitment (a few years plus the mean) and the MSY quantities (`opal_msy()`, or #303-style reporting if available). Wall time.
2. **Random-effect fit.** Recruitment deviations as random effects (Laplace) with sigma_R estimated. Record the same quantities, wall time, inner-optimisation convergence (any failed inner solves, the inner max gradient at the optimum), and the estimated sigma_R against the fixed value of fit 1. Check the Laplace approximation: a `checkConsistency()`-style simulation if it runs in reasonable time (say under 1 h; else a reduced version, and say what), and the comparison with the MCMC marginal from task 3.
3. **NUTS MCMC.** Start from a dense metric from the Hessian (SparseNUTS or the route opal exposes). Choose chains, warm-up and draws so the run finishes overnight with converged diagnostics; e.g. 4 chains x 1000 draws. Record R-hat, bulk and tail ESS, divergences, tree depth and step size, wall time per chain, and the posterior of the quantities in task 1 (MSY per draw by `opal_msy()`, or on a thinned subset of draws if that is the bottleneck; say how many). If time allows, one short run with opal's default metric for comparison, stopped at a fixed time limit (e.g. 30 min) and reporting how far it got.
4. **Default MCMC settings.** Recommend opal's default metric and settings for full-size models (when to use a dense metric from the Hessian, what to do without one), with the run times that justify them.

## Practicalities
* Run long jobs in the background (`run_in_background`) and write results to disk as you go (one RDS per fit or chain), so a container restart loses at most one piece. Push the summaries and scripts to the sandbox branch after each task, not only at the end.
* Commit draws only if the compressed file is under 50 MB; otherwise commit summaries and say where the full draws were.
* Record machine details (CPU model, cores used, R and RTMB versions, opal sha).
* If something breaks (inner solver failure, a crash, a route that is not reachable from 1a), that is a finding: record it with a minimal snippet and move on.

## Output
* Sandbox branch `claude/opal-milestone-1-io-yft-re-mcmc`, folder `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/`: the scripts, and `results.md` with a 5-10 line summary, one comparison table of the three fits (estimates, uncertainty, wall time), the diagnostics, the recommendation of task 4, and anything that should change #340's Part A plan.
* `.gitignore` whitelists file types: check that your files are tracked before you push.
* Send the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) one message with the summary when done, or a short one if blocked. Don't quote external text. Then stay idle.
* Time budget: about 8 hours, mostly compute.

## Addition (2026-12-18, user request): bottlenecks
Task 5, alongside the others: cost of fn/gr evaluations and tape size; evaluations per fit and per NUTS draw; RE inner-solve iterations, time and Hessian sparsity; where divergences or deep trees occur and correlations above 0.9 (funnel; non-centred deviations if a small change); a profile of one gradient evaluation; the cheapest model, settings or engine changes that would help, each measured or estimated. In results.md under "Bottlenecks".

## Follow-up review (planned)
If the results look problematic (Laplace inner failures or inaccuracy, MCMC that cannot reach converged diagnostics in a few hours, or per-evaluation cost that would dominate 1b), the orchestrator starts an engine-options review (Fable, or Opus) from the raw results and the code, not from the orchestrator's conclusions. Question: which fixes are in the model parameterisation, sampler settings or RTMB use, and whether any of it needs a backend change. If the results look fine, no review; the numbers go into #340's PR.
The review also gets `backend-feasibility-2026-12.md` (the user's earlier RTMB/Julia/Rust note, v0.1.5, unbenchmarked) as a prior to test against the measurements, not as a conclusion. Its "measure first" options (vectorised inner loops, `TapeConfig`, a TMB atomic or small C++ hot section) are part of task 5e.
It also gets `lanczos-note-2026-10.md` (the user's lanczosRTMB note): Hessian-tape versus dynamics-tape bottleneck, task 5b measures it.

## Review scope (user, 2026-12-18)
The engine-options review, if it runs, covers both sides: the Hessian / random-effect machinery (compression, Laplace alternatives) and the dynamics tape itself (size by component, scaling with ages x fleets x bins, vectorisation, constants hoisted out of the time loop, work skipped where there is no data, TapeConfig, atomics for hot sections), with readability costs stated (DESIGN principle 2). Worker task 5 gathers the tape-size breakdown and a list of taping waste with file:line.
