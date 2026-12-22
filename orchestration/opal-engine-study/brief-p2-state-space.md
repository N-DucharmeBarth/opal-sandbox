# Worker P2: state-space formulation, standalone RTMB prototype (stage 1b)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Sandbox only: never push to the opal fork or write to upstream. Read `CLAUDE.md` first. You run alone in your own container (4 cores, 15 GB): one run at a time; record `uptime`'s load average with every timing.

## Question

Does a state-space formulation (log N_{a,t} random with process error, so N_t depends only on N_{t-1}) give a banded or block-sparse random-effect Hessian and a Laplace cost roughly linear in the number of time steps, and what would opal's dynamics need to change? Context: `orchestration/opal-engine-study/report-revision.md` §8 on `claude/opal-engine-study`: opal's current formulation (log R deviations random, N deterministic) gives a 97-99% dense RE Hessian and costs growing as k^2 (worker S, `s-scaling/results.md`, k = 256-2048).

## Set-up

R: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1`, environment lines from `CLAUDE.md`, `--no-init-file`. Pure RTMB (2.0; TMB 1.9.25); opal itself only to read its code and S's data.

## Prototype (not opal; need not match opal's model)

A minimal SAM-like age-structured model in RTMB, quarterly steps, ages as in io-yft (or a smaller age range, stated):
* States: log N_{a,t} random. Recruitment log N_{0,t} = log R0 (or a Beverton-Holt mean on SSB_{t-1}) + process error (sigma_R); survivors log N_{a+1,t+1} = log N_{a,t} - Z_{a,t} + process error (sigma_N, estimated or fixed small); plus group.
* Fishing: a few aggregated fleets (2-4), log F_{f,t} random walk (or fixed effects; state which, and count them in k).
* Observations: catch by fleet (lognormal, Baranov catch from N and F), one or two indices (lognormal, q fixed effect), age (or length via a fixed age-length key) compositions (multinomial) for some fleet-steps.
* **Same model in the current formulation** for a like-for-like comparison: N deterministic from log R deviations (random) and F, the same observations. Cost only.

Data: simulate from the prototype itself with an io-yft-like operating model (worker S's mirror-tiled io-yft data and `00-build.R` in `orchestration/opal-engine-study/s-scaling/` give realistic catch, index and composition density per step; a simplified version is fine, stated).

## Measurements at T = 256, 500, 1000, 2000 steps (and 4000 if cheap)

For both formulations: number of random effects, tape size, RE Hessian nonzeros and density, bandwidth/block structure (an image of the sparsity pattern at T = 256), first and steady inner Hessian, one Laplace gradient, one outer iteration (fn + gr), inner Newton iterations, peak memory, and the scaling exponent (log-log fit, 95% interval). **Confirm TMB's sparse path**: that the RE Hessian is held sparse and factorised by sparse Cholesky (e.g. `obj$env$spHess(random = TRUE)` class and nnz, `obj$env$L.created.by.newton` / the Cholesky factor's nnz and fill-in), and which tmbad settings matter (`tmbad.sparse_hessian_compress`, and anything else); compare with compression on and off. One full Laplace fit at T = 256 and 1000 for the state-space model (cap 45 min each) to show it converges and in how many iterations.

## What opal would need to change

From opal's code (upstream `dev` b69f483b: `R/dynamics.R`, `R/recruitment.R`, `R/model.R`, the observation and composition likelihood files), a short assessment: catch equation (Baranov vs opal's current harvest-rate method and the posfun cap, #351), observation models indexed by event (fleet-step lookups into N rather than a forward loop), the meaning of bias adjustment when N is random, initial conditions (equilibrium or random initial ages), selectivity and growth (unchanged?), OSA residuals and simulation (process-error simulation), MCMC (more parameters), and the config/contract v6 implications. Give an effort estimate with reasons (which files, rough size), labelled as an estimate.

## Order, budget and stop

Set-up (about 30 min), prototype and simulator (about 1.5 h), cost scan both formulations (about 1 h), the two fits, opal-change assessment, write-up. **Hard stop 4.5 h wall time from your start**; report what was reached. Commit and push after each stage.

## Output

Branch `claude/opal-engine-study-p2-state-space` (from `claude/opal-engine-study`), folder `orchestration/opal-engine-study/p2-state-space/`: `scripts/`, `output/` (small; no file over 2 MB), `logs/`, two figures (cost against T on log-log axes, both formulations, with S's opal points for reference; the sparsity pattern at T = 256 for both), and `results.md`: a section ready for `report-revision.md` with the cost table, exponents, sparsity, the sparse-Cholesky confirmation, the fits, and the opal-change assessment. Mark every number measured or estimated. Final message: a few lines leading with the two exponents and whether the sparse path was confirmed.
