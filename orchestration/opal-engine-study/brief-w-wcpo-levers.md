# Worker W: engine levers on WCPO bigeye (opal_baseline), for the colleague report

Report to the engine-study orchestrator (your caller) by your final reply. Sandbox only: never push to the opal fork or write to upstream; local engine copies only. R is installed at /opt/renv46 (CLAUDE.md environment lines; `--no-init-file`).

**The machine must be unloaded**: you are the only job in this container (4 cores, 15 GB). Record `uptime`'s load average with every timing. Run fits serially, one core each unless a step is explicitly parallel.

## Engine

opal upstream `dev` at **b69f483b** plus only `dm-zero-cell.patch` (sandbox branch `claude/opal-milestone-1-engine-validation`, `orchestration/opal-milestone-1/prototypes/engine-validation/dm-zero-cell.patch`; it switches with `options(opal.skip_zero_cells = TRUE)`, so one library serves both arms of the zero-cell ablation). **No harvest cap** (user decision; opal #351, stage 1b). Clone `https://github.com/N-DucharmeBarth-NOAA/opal` to `/home/user/w-opal`, check out b69f483b, apply the patch (`git apply`), install into `/home/user/w-lib`.

## Prior work to reuse (read, do not redo)

On `claude/opal-milestone-1-engine-validation`, folder `orchestration/opal-milestone-1/prototypes/engine-validation/`: `scripts/00-common.R` (`model_inputs("wcpo-bet")` builds opal_baseline), `scripts/02-laplace-lib.R` and V's variant (d) driver, `scripts/10-wcpo-diagnostic.R` and its log (one gradient 45 s, one objective 40-66 s, one random-effect Hessian 14 s, first taping 170 s; RE Hessian condition 607; Schur condition 3.8e6 from five selectivity parameters), and `results.md`. Read files with `git -C /home/user/opal-sandbox show origin/claude/opal-milestone-1-engine-validation:<path>` (fetch first).

## Runs (opal_baseline_parameters / _map / bounds; stored objective 4087.164083)

1. **Penalised fit** (rdev_y penalised fixed effects, sigma_R as in the model, the model's own bias adjustment): time, objective, max gradient, iterations. This is the warm start.
2. **Laplace fit, driver (d)**: rdev_y random, log sigma_R estimated (bounds as opal sets or log(0.1)-log(2)), bias_adj_y = 1; warm start from 1 (fixed effects, and the penalised rdev_y as the random effects' start); `nlminb(scale = 1/SE)` with SE from the diagonal of the penalised fit's inverse Hessian (SD 0.1 for log sigma_R); exact bounds; TMB's own inner solver; `TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")`; zero-cell skip on. At the end: max gradient, a final gradient check (if max |gradient| > 1e-3, one Newton polish step with the Laplace Hessian or a restart of nlminb from the end point, and say which), pdHess of the fixed-effect Hessian (Schur), and the random-effect Hessian's condition at the mode. Log objective and max gradient per outer iteration to a CSV as you go.
3. **Ablation** (enough to attribute the gain):
   * zero-cell skip on vs off: tape lines (`GetTape()` or `opstack_size`) and median time of 5 gradients of the joint (penalised) objective and of 1-2 Laplace gradients;
   * Hessian compression on vs off: peak memory (resident set) of the random-effect build plus one objective call. Run each in a child process (`callr` or `Rscript` via `system2`) under a memory cap (`prlimit --as=` about 13 GB, or `ulimit -v`) so an over-limit build fails cleanly; record a failure as "> cap" rather than letting the container die;
   * default driver vs (d): the default (`nlminb` on TMB's objective from opal's default start, bounds as given, no scaling, compression on, zero cells on) capped at 12 outer iterations; report objective, max gradient and distance from the (d) optimum at the cap, and extrapolate the full fit time from its per-iteration cost and progress, labelled estimated.
4. **Diagnostics first, then quantities**: convergence (max gradient, pdHess), RE Hessian condition, then B0, terminal depletion, MSY if cheap (opal_msy or the method in V's scripts), sigma_R (Laplace) against the penalised fit, and against the stored SC22 fit.

## Budget and stop

Expected: setup 15 min, step 1 about 3 min, step 2 1-3 h (2-3 min per outer iteration, 20-70 iterations), step 3 about 1.5 h, write-up 30 min; about 4.5 h. **Hard stop at 6 h wall time from your start**: if step 2 has not converged, stop it, keep its trajectory and report the iteration reached. Order: setup, 1, 3a (zero cells), 2, 3c (default driver), 3b (memory), write-up; so the most important results exist if the stop comes.

## Output

Branch `claude/opal-engine-study-wcpo-levers` (worktree `/home/user/wt-w`, already created from `claude/opal-engine-study`), folder `orchestration/opal-engine-study/w-wcpo-levers/`: `scripts/11-*.R`, `output/` (rds/csv, the per-iteration CSV), `logs/`, `fig-time-per-configuration.png` (one figure: wall time per configuration: default driver (extrapolated, marked), (d) without zero-cell skip (estimated from the gradient ratio, marked), (d) full; plus peak memory with and without compression as a second panel or annotation; follow sandbox figure conventions, readable labels), and `results.md`: a section ready for `report-revision.md` with a table of time, memory and tape per lever (measured vs estimated marked; load averages), the diagnostics, the quantities, and one line answering whether a Laplace fit of WCPO bigeye is practical today with these levers. Commit and push the branch as you go (after each step). Final reply: short, leading with that one-line answer and the key numbers.
