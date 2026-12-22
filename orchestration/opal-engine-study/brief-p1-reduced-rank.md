# Worker P1: reduced-rank recruitment basis inside opal's engine (stage 1b prototype)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Sandbox only: never push to the opal fork or write to upstream; local engine copies only. Read `CLAUDE.md` first. You run alone in your own container (4 cores, 15 GB): run one fit at a time and record `uptime`'s load average with every timing.

## Question

Does `rdev_y = B z` (z random, r << k) make Laplace cost grow roughly linearly in the number of recruitment deviations k, what does it cost statistically, and how hard is it to build into opal? Context: `orchestration/opal-engine-study/report-revision.md` §8 (full-rank cost grows as k^2: dense RE Hessian, about k reverse sweeps of a tape proportional to k) and §8a (WCPO bigeye: no full-rank Laplace fit converged in 2 h). With r random effects the inner Hessian is r x r and needs about r sweeps, so the expected cost is about r x k.

## Set-up

* R: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1`, then the environment lines in `CLAUDE.md`; run R with `--no-init-file`.
* Engine: clone `https://github.com/N-DucharmeBarth-NOAA/opal` to `/home/user/p1-opal`, check out **b69f483b**, apply `dm-zero-cell.patch` (branch `claude/opal-milestone-1-engine-validation`, `orchestration/opal-milestone-1/prototypes/engine-validation/dm-zero-cell.patch`; on with `options(opal.skip_zero_cells = TRUE)`), then add the basis as a **local sandbox patch** (`p1-basis.patch`, kept in your output folder). Install into `/home/user/p1-lib`. Always `TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")`, zero-cell skip on, `bias_adj_y = 1`, no harvest cap.
* The patch: a new parameter `z` (length r) and a fixed basis matrix `B` (k x r) in the data; inside the model `rdev_y <- B %*% z` replaces the parameter (keep the full-rank path unchanged when no basis is given). Keep it minimal and note every engine file you touched and why: that list is the "build effort" evidence.

## Bases (z random; r = 10, 20, 40, 80)

1. **Low-rank AR(1)/GP**: leading r eigenvectors of the AR(1) correlation over the k steps (rho fixed, e.g. 0.5 and one larger value; say which), scaled by sqrt(eigenvalue); `z ~ N(0, sigma_R^2 I)`. Report the share of the AR(1) variance kept (sum of the kept eigenvalues over k).
2. **B-spline** (cubic, r knots evenly spaced) with a random-walk (first-difference) prior on the coefficients, or an equivalent penalised spline; state the prior and how sigma_R maps to it.

If time is short, run basis 1 at all r and basis 2 at r = 20 and 40 only.

## Models and measurements

* **io-yft (k = 256)**: the study's model, from `scripts/00-setup.R` in `orchestration/opal-milestone-1/prototypes/io-yft-re-mcmc/` on branch `claude/opal-milestone-1-io-yft-re-mcmc` (full-rank Laplace at sigma_R 0.456 in `output/02b-re-warm.rds`; full-rank Laplace at sigma_R 0.6 fixed: B0 2.305e6, depletion 0.238, objective 12434.947, review `s02b`, branch `claude/opal-engine-study-review`, `orchestration/opal-engine-study/r-review/`). Fit with sigma_R fixed 0.6 and with sigma_R estimated.
* **WCPO bigeye (k = 268)**: `opal_baseline_*` with the SC22 bounds, as in worker W (`orchestration/opal-engine-study/w-wcpo-levers/` on `claude/opal-engine-study`, scripts `11-*.R`; its full-rank runs did not converge). Warm start from the penalised fit: z start = least-squares projection of the penalised rdev_y onto B.
* **Synthetic k = 512, 1024, 2048**: worker S's mirror-tiled models (`orchestration/opal-engine-study/s-scaling/scripts/00-build.R` on `claude/opal-engine-study`; its measurement script `01-measure.R` is the template). Cost only (no fits needed), at r = 20 and 40, plus one r proportional to k (r = k/12) so the report can say what happens if the basis must grow with the series.

Per model and basis/r:
* **Cost**: tape lines, build time, peak memory, first and steady inner Hessian, one Laplace gradient, one outer iteration (fn + gr), inner Hessian size and density.
* **Fits** (io-yft and WCPO): Laplace with the driver of the study (warm start from the penalised fit; `nlminb`, optionally `scale = 1/SE`; exact bounds). Convergence: max gradient (final gradient check; one Newton polish or restart if > 1e-3, say which), pdHess, iterations, wall time. Cap each fit at 45 min (WCPO 60 min).
* **Diagnostics first**: convergence, then residuals (index and composition fit compared with the full-rank fit: objective components, a residual RMSE per data type), then the recruitment series against the full-rank penalised (and Laplace where available) series, and **what the basis smooths away**: variance of the full-rank deviations minus the variance of their projection onto B (high-frequency recruitment variance lost), with a figure of the series.
* **Then quantities**: B0, terminal depletion, sigma_R against the full-rank fits.
* **Model choice across r**: Laplace marginal likelihood (objective) and AIC (2 x objective + 2 x fixed parameters) per r and basis.

## Order, budget and stop

Set-up and patch (about 45 min); synthetic cost scan (about 1 h; reuse S's builders); io-yft fits; WCPO fits; write-up. **Hard stop 5 h wall time from your start**: report what was reached. Commit and push after each stage.

## Output

Branch `claude/opal-engine-study-p1-reduced-rank` (from `claude/opal-engine-study`), folder `orchestration/opal-engine-study/p1-reduced-rank/`: `p1-basis.patch` with a short note of files touched, `scripts/`, `output/` (small rds/csv; no file over 2 MB), `logs/`, two figures (cost against k on log-log axes for full-rank (S's points) and reduced-rank; recruitment series full-rank vs bases on io-yft and WCPO), and `results.md`: a section ready for `report-revision.md` with, diagnostics first, the cost table with the fitted exponent, convergence, fit and smoothing loss, quantities, AIC across r, and an honest estimate (with reasons) of the work to build this into opal (parameter handling, config/contract v6 implications, OSA, simulation, MCMC, bias adjustment). Mark every number measured or estimated. Final message: a few lines leading with the exponent, whether WCPO converges, and the statistical cost.
