# Worker 3D: integration and compatibility matrix (phase 3, after A-C)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Sandbox only; standalone RTMB prototype, not opal. Read `CLAUDE.md`, `orchestration/opal-engine-study/phase-3-plan.md` (the "works together" criteria), the skeleton contract `skeleton/README.md`, and the three module workers' `results.md` (`phase3-a/`, `phase3-b/`, `phase3-c/`) on their branches. You run alone in your own container: one job at a time; record the load average with every timing.

## Set-up

Branch `claude/opal-engine-study-p3d-integration` from `claude/opal-engine-study-skeleton`; merge `claude/opal-engine-study-p3a-state-space`, `claude/opal-engine-study-p3b-catch` and `claude/opal-engine-study-p3c-lean` (module files do not overlap by design; report any conflict and how you resolved it). Your work goes in `orchestration/opal-engine-study/phase3-d/`. Module choices come from A-C's recommendations: B's recommended catch module (plus the reference), C's lean likelihoods and `dyn_vectorised`, A's `state_ss`.

## Compatibility matrix (io-yft-like, 256 steps, per-year deviation map)

Dimensions: state mode (deterministic, state-space) x catch module (reference Pope + penalty-only cap; B's recommended module) x likelihood (multinomial, Dirichlet-multinomial; lean and plain) x selectivity (constant, per step), each built for both purposes (estimation, full). If the full product is too large for the budget, run all two-way pairs first and the full product only for the recommended combination and its neighbours; say which cells were run.

For each cell, the plan's criteria:
* **builds** (both purposes);
* **exact**: lean vs plain composition of the same modules (objective and gradient, 1e-10 relative), both purposes;
* **sparse** (state-space cells): inner Hessian bandwidth and nnz(L) as A measured;
* **gains kept**: tape and gradient time against the all-reference cell of the same state mode; each module's gain within 20% of its gain alone (from A-C);
* **cap**: finite objective at an infeasible-catch point (B's test);
* verdict **works / works with caveat / conflicts**, with the reason.

## Whole-pipeline checks on the recommended combination (and the deterministic all-reference cell for contrast)

* Laplace fit (harness-fit): convergence (max gradient < 1e-3 after a Newton polish, pdHess), iterations, time.
* OSA on a subset (full build purpose) and simulation (recursive for state-space), and one refit of a simulated data set.
* A short MCMC pilot (2 chains, 1 h cap): cost per gradient, leapfrog steps, divergences, early R-hat.
* **WCPO-like configuration** (quarterly, 40 ages, weight compositions): Laplace fit of the recommended combination with sigma_R estimated: does it converge (the phase 2 question)? If not, with sigma_R fixed 0.6 and with the per-year map, as phase 2 found.

## Budget and stop

Hard stop 5 h; order: merge and build all cells, exactness, gains, cap, then the pipeline checks, then WCPO-like, then the MCMC pilot. Commit and push after each stage.

## Output

`phase3-d/results.md`: the compatibility table (one row per cell run: dimensions, builds, exact, sparse, gains, cap, verdict, reason), the pipeline checks, the WCPO-like result, and a short recommendation for the stage 1b combination with its caveats. Every number marked measured or estimated. Final message: a few lines leading with the recommended combination, how many cells work, work with caveat or conflict, and whether WCPO-like converges.
