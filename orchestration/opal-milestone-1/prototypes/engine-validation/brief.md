# Prototype: validate the engine-review findings beyond io-yft (brief, 2026-12-18)

Sandbox-only measurement run. The engine-options review of #340 Part A found large gains on the io-yft model (sandbox branch `claude/opal-milestone-1-engine-review`, `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/engine-review.md`, scripts in `engine-review/scripts/`; the measurement run itself is on `claude/opal-milestone-1-io-yft-re-mcmc`, same folder). They were tested on one model from one warm start. This run tests whether they hold elsewhere. Never push to the opal fork; engine changes only in a local copy of opal.

Read first: CLAUDE.md, the engine review (all of it), and the run's `results.md`.

## Setup
* opal at upstream dev 361e3e9, installed from a local clone. R via the fast install in CLAUDE.md; run R with `--no-init-file`.
* TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB") for every random-effect build.
* Models: io-yft (as in the run, for reference), opakapaka (bundled), wcpo_bet (bundled; check whether its data list is runnable), and the sandbox case studies' converted opal models for EPO bigeye (`case-studies/epo-bet/`) and NPO swordfish (`case-studies/npo-swo/`), from their cached opal fits or by rebuilding them with their scripts' cached inputs (check `opal_read()`/contract helpers in CLAUDE.md; do not run the SS3 bridges). Use whichever two of the four non-io-yft models build in reasonable time; say which and why.

## Tasks
1. **Fast Laplace driver on other models.** For each model, recruitment deviations random with sigma_R estimated: (a) TMB's default fit from the penalised optimum (cap at 90 min); (b) outer scaling by the penalised fit's covariance (the review's `t8-scaled-outer.R`); (c) plus the reused-factor inner solve (`t5-fast-laplace.R`). Report iterations, wall time, objective and the largest parameter difference in SE between (a), (b), (c). If (a) does not finish within the cap, compare (b) and (c) only and say so.
2. **The default-start failure.** On io-yft, find why opal_fit() with random effects from opal's default start failed after 3.8 h with a non-finite objective (inner Newton far from the optimum? a parameter at a bound? a specific deviation?). Cheap diagnostics only (trace the first outer iterations; cap at 60 min). Say whether "penalised fit first" is a sufficient default.
3. **MCMC the way opal_mcmc() does it.** On io-yft with sigma_R fixed: dense metric from the fitted Hessian, bounds as opal_mcmc() passes them, adapt_delta 0.9, fisheries 14 and 15 selectivity fixed (mirrored or at their estimates), 4 chains x (500 + 1000). Report R-hat, bulk/tail ESS, divergences, wall time; compare with the run's 1.48 R-hat and 5.2% divergences.
4. **Zero-cell composition likelihood.** Apply the review's Dirichlet-multinomial patch (and the multinomial analogue) in a local copy; check objective and gradient identity (to 1e-10 relative) on all four bundled models and the case-study models from task 1; report tape size and gradient time before and after for each.

## Output
Sandbox branch `claude/opal-milestone-1-engine-validation`, folder `orchestration/opal-milestone-1/prototypes/engine-validation/`: scripts, small RDS outputs, and `results.md` with a 5-10 line summary, one table per task, each number traceable to a script and file, and anything that changes the review's ranked recommendations. Run long jobs in the background and push after each task. Send the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) one message with the summary when done, or a short one if blocked. Never quote external text. Then stay idle. Time budget: about 6-8 hours, mostly compute.
