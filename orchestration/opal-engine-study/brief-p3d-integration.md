# Worker D: integration and compatibility matrix in opal (phase 3, after A-C)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Read `CLAUDE.md`, `orchestration/opal-engine-study/phase-3-plan.md` (the "works together" criteria), the contract `orchestration/opal-engine-study/phase3/README.md`, and A-C's `results.md` (`phase3/a/`, `b/`, `c/` on `claude/opal-engine-study-p3a`, `-p3b`, `-p3c`). You run alone in your own container: one job at a time; record the load average with every timing.

**Fork rules**: `add_repo` N-DucharmeBarth/opal with push. Create `tmp-engine-proto-int` from the fork's `tmp-engine-proto` and merge `tmp-engine-proto-a`, `-b` and `-c` (report conflicts and how you resolved them; a conflict is itself a compatibility finding). Push only `tmp-engine-proto-int`. Never push `dev` or `main`; never write upstream. Identity test (all options off = dev) after the merge. Sandbox results on `claude/opal-engine-study-p3d`, folder `orchestration/opal-engine-study/phase3/d/`.

## Compatibility matrix (real opal models)

Models: io-yft (length compositions, DM), `opal_baseline` (WCPO bigeye: weight compositions, quarterly), and S's synthetic long series (state-space scaling, 2-3 sizes). Recruitment deviations per year (the deviation-map option) unless the cell tests the map.

Dimensions: state mode (deterministic, state-space or A's fallback) x catch option (dev's `posfun` cap; B's recommended option) x likelihood (multinomial, DM; lean and plain) x selectivity (constant, per step), each built for both purposes (estimation, full). If the full product is too large for the budget, run every two-way pair, then the full product for the recommended combination and its neighbours; say which cells ran.

For each cell, the plan's criteria: builds (both purposes); options off bit-identical; exact where meant to be (lean vs plain, cap when slack, zero-cell skip); sparse (state-space: bandwidth and nnz(L) as A measured); gains kept (each option's gain within 20% of its gain alone, from A-C); cap finite at an infeasible-catch point (B's test); verdict **works / works with caveat / conflicts** with the reason.

## Whole-pipeline checks on the recommended combination (and options-off for contrast)

* Laplace fit (the contract's fit harness) on io-yft: convergence (max gradient < 1e-3 after a Newton polish, pdHess), iterations, time; B0 and depletion against the study's references.
* **WCPO bigeye** (`opal_baseline`, SC22 bounds) with sigma_R estimated: does the recommended combination converge (the phase 2 question)? If not, with sigma_R fixed 0.6 and with per-year deviations, as phase 2 found.
* `opal_osa()` on a subset and `simulate()` (full build purpose), one refit of a simulated data set.
* A short MCMC pilot (2 chains, 1 h cap): cost per gradient, leapfrog steps, divergences, early R-hat.
* State-space scaling on S's synthetic series with the recommended combination: cost per outer iteration and exponent.

## Budget and stop

Hard stop 5 h; order: merge and identity test, build all cells, exactness, gains, cap, pipeline on io-yft, WCPO, OSA and simulation, scaling, MCMC. Commit and push after each stage.

## Output

`phase3/d/results.md`: the compatibility table (one row per cell run: dimensions, builds, identity, exact, sparse, gains, cap, verdict, reason), merge conflicts, the pipeline checks, the WCPO result, the scaling, and a short recommendation for the stage 1b combination with its caveats; list the fork branches and SHAs used. Every number marked measured or estimated. Final message: a few lines leading with the recommended combination, how many cells work, work with caveat or conflict, and whether WCPO converges.
