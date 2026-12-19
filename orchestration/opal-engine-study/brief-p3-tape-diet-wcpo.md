# Worker P3: WCPO bigeye convergence and a tape diet (stage 1b)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Sandbox only: never push to the opal fork or write to upstream; local engine copies only. Read `CLAUDE.md` first. You run alone in your own container (4 cores, 15 GB): one run at a time; record `uptime`'s load average with every timing.

## Question

The user asks whether reducing the tape could make WCPO bigeye's Laplace fit run. Our reading (to test, not assume): the tape sets the constant (cost is about k inner sweeps times the tape), but WCPO failed on the iteration count and on a diverging gradient near a nearly singular inner Hessian, not on per-iteration cost (3.4 min). So answer two things: (a) does WCPO's Laplace fit converge once its ill-posed random-effect directions are handled, and (b) how much can the tape be cut, and what does that buy per iteration?

Context, all on branch `claude/opal-engine-study`, folder `orchestration/opal-engine-study/`: `report-revision.md` §8a and `w-wcpo-levers/` (worker W: scripts `11-*.R`, trajectories, the (d) end point with inner Hessian min eigenvalue 0.0088 and condition 1.2e5, the default and d' runs; start condition 607; penalised Schur condition 3.8e6 from five selectivity parameters `par_sel` 16, 19, 3, 9, 18), and §8 (cost about k^2).

## Set-up

R: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1`, environment lines from `CLAUDE.md`, `--no-init-file`. Engine as W: opal upstream `dev` **b69f483b** plus `dm-zero-cell.patch` (branch `claude/opal-milestone-1-engine-validation`, `orchestration/opal-milestone-1/prototypes/engine-validation/dm-zero-cell.patch`), installed from a local clone into `/home/user/p3-lib`; compression on (`TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")`), zero-cell skip on, `bias_adj_y = 1`, no harvest cap. Tape-diet changes are local sandbox patches (`p3-*.patch`) on that clone.

## P3a: WCPO convergence (first)

1. At W's (d) end point (W's `output/11-laplace-d-checkpoint.rds` / `-post.rds`) and at the start, compute the inner (random-effect) Hessian's smallest eigenvalues (say 5) and their eigenvectors; map each onto the years and quarters of `rdev_y`. Name the directions: terminal deviations with no data after them, early deviations before compositions start, others. Do the same for the fixed-effect Schur complement at the penalised optimum (flat selectivity directions).
2. Refit (Laplace, W's driver (d) and the default driver, warm start from the penalised fit, 60 min cap each) with the ill-posed directions handled, in this order, stopping at the first that converges (max gradient < 1e-3 after one Newton polish, pdHess, gradient agrees with a central difference):
   * terminal (and if indicated early) deviations mapped to 0 (tied to the stock-recruit curve);
   * plus the flat selectivity parameters fixed at their penalised values;
   * plus `log_sigma_r` fixed at 0.6 (to see whether sigma_R is the free direction).
3. Diagnostics first (convergence, inner Hessian condition, Schur pdHess, gradient check), then B0, terminal depletion and sigma_R against the penalised fit and W's stopping points.
4. **Evidence for an opal issue** (the user wants an option to not estimate, or to tie, deviations at the start and end of the series where data do not inform them): report
   * per deviation (year/quarter) a measure of how well the data inform it: the inner-Hessian diagonal (data part, i.e. minus the prior's 1/sigma_R^2) and its share (loading) in the small-eigenvalue directions, plus which data sources (each composition fleet, each index) see that cohort at selected ages; one table and one figure along the series;
   * which treatment makes WCPO converge, comparing for the same years: (i) mapped off at 0, (ii) tied to the neighbouring estimated deviation (shared parameter via the map), (iii) tied to the stock-recruit curve with sigma_R shrinkage (i.e. kept random but with a tighter prior, say what);
   * a simple data-driven rule that would have picked those years (e.g. cohorts born before the first, or after the last, composition observation that sees them at an age with selectivity above some threshold), and whether it matches the eigenvector evidence; check the same rule on io-yft (does it pick io-yft's terminal years too?).

## P3b: tape composition and reduction (WCPO and bundled `io_yft_data`)

1. **Profile** the tape by component: build the objective with each component switched off or isolated (dynamics only; plus catch; plus index; plus each composition likelihood), and report tape lines (`GetTape(obj)$print()` or the opstack size) and share per component.
2. **Reductions** (each as a separate patch, objective identical to the printed digits, then measured):
   * precompute parameter-free quantities outside the tape (anything depending only on data, e.g. fixed weights, index lookups, constant matrices);
   * RTMB tape reuse for the per-step population update: `MakeTape` for one time step, then call it each step (or an atomic for the step), so the step's operations are recorded once;
   * anything else the profile points to as large and cheap to fix (say what).
3. For each: tape lines, build time, one joint gradient (median of 5), one Laplace gradient, steady inner Hessian, peak memory. Then state what the best combination buys per outer iteration on WCPO and on io-yft, and what it cannot buy (iterations, k^2 order).

## Order, budget and stop

Set-up 30 min; P3a 2.5-3 h (fits capped); P3b 1.5-2 h; write-up 30 min. **Hard stop 5 h wall time from your start**; report what was reached. Commit and push after each stage.

## Output

Branch `claude/opal-engine-study-p3-tape-wcpo` (from `claude/opal-engine-study`), folder `orchestration/opal-engine-study/p3-tape-wcpo/`: `p3-*.patch` with a note of files touched, `scripts/`, `output/` (small; no file over 2 MB), `logs/`, one figure (tape share by component, before and after the reductions, WCPO and io-yft) and `results.md`: a section ready for `report-revision.md`, diagnostics first, with the ill-posed directions named, the refit table, the tape profile and reduction table, and two one-line answers: does WCPO converge once the ill-posed directions are handled; what tape reduction can and cannot buy. Mark every number measured or estimated. Final message: a few lines leading with those two answers.
