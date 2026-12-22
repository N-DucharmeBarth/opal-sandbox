# Worker P4: WCPO bigeye MCMC pilot (cost and early mixing)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Sandbox only: never push to the opal fork or write to upstream; local engine copies only. Read `CLAUDE.md` first. You run alone in your own container (4 cores, 15 GB); record `uptime`'s load average with every timing.

## Question

Is NUTS on WCPO bigeye (`opal_baseline`, 268 recruitment deviations) viable: what does one gradient and one draw cost, how many leapfrog steps per draw, and do a few hundred iterations show divergences or early R-hat problems? A pilot, not an inference run.

## Set-up

R: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1`, environment lines from `CLAUDE.md`, `--no-init-file`. Engine: opal upstream `dev` **b69f483b** plus `dm-zero-cell.patch` (branch `claude/opal-milestone-1-engine-validation`, `orchestration/opal-milestone-1/prototypes/engine-validation/dm-zero-cell.patch`), installed from a local clone into `/home/user/p4-lib`; zero-cell skip on, `bias_adj_y = 1` (the data's default), no harvest cap. SparseNUTS as installed by the setup script.

Templates: io-yft NUTS in `orchestration/opal-milestone-1/prototypes/engine-validation/scripts/05-task3-mcmc.R` (branch `claude/opal-milestone-1-engine-validation`; dense metric from the fitted Hessian, `skip_optimization = TRUE`, no bounds, adapt_delta 0.9); the WCPO penalised fit as in worker W (`orchestration/opal-engine-study/w-wcpo-levers/scripts/11-pen-fit.R` on `claude/opal-engine-study`: SC22 bounds, objective 4087.164083, 75 s).

## Runs (2 h hard cap for everything)

1. Penalised fit (the start and the metric). Recruitment deviations sampled as parameters (joint posterior, no Laplace), sigma_R as in `opal_baseline_map` (fixed at 0.6; say so).
2. **Priors**: list every sampled parameter without a proper prior in the model. Run as the model is (no added priors), and note whether draws escape to implausible values; if they do, one rerun with a wide normal on the engine scale for those parameters (centre the penalised estimate, SD 2), stated.
3. **Costs first**: one joint gradient (median of 20), the metric Hessian (time), tape lines.
4. **NUTS**: 2 chains, no optimiser bounds, dense metric from the penalised fit's inverse Hessian (and the diagonal metric if the dense one fails or is slow), adapt_delta 0.9, a few hundred iterations (e.g. 200 warm-up + 200 draws per chain, or what fits in the cap; chains in parallel, 2 cores). Record per chain: wall time, leapfrog steps per draw (mean, max), tree depth hits, divergences, step size; then early max R-hat and min bulk ESS (labelled as early, from few draws), the parameters with the worst R-hat, and the share of draws outside the fit's optimiser bounds per parameter group. Also count draws with non-finite objective or harvest rates above 1 (the #351 region).
5. Diagnostics first, then B0 and terminal depletion from the draws (only as orientation) against the penalised fit.

## Output

Branch `claude/opal-engine-study-p4-wcpo-mcmc` (from `claude/opal-engine-study`), folder `orchestration/opal-engine-study/p4-wcpo-mcmc/`: `scripts/`, `output/` (small; no file over 2 MB; thin draws if needed), `logs/`, `results.md` (a section ready for the final engine document: cost per gradient and per draw, leapfrog steps, divergences, early R-hat, worst parameters, out-of-bounds and #351-region shares, and one line on viability). Mark every number measured or estimated. Commit and push as you go. Final message: a few lines leading with the cost per draw and whether it mixes.
