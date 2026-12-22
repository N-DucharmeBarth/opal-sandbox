# Worker D: integration and compatibility matrix in opal (phase 3, after A-C and E)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Read `CLAUDE.md`, `orchestration/opal-engine-study/phase-3-plan.md` (the "works together" criteria), the contract `orchestration/opal-engine-study/phase3/README.md`, and A-C and E's `results.md` (`phase3/a/`, `b/`, `c/`, `e/` on `claude/opal-engine-study-p3a`, `-p3b`, `-p3c`, `-p3e`). You run alone in your own container: one job at a time; record the load average with every timing.

**Fork rules**: `add_repo` N-DucharmeBarth/opal with push. Create `tmp-engine-proto-int` from the fork's `tmp-engine-proto` and merge `tmp-engine-proto-a`, `-b`, `-c` and `-e` (E: the operator-style, schedule-driven event walk `opal.proto.dyn = "ops"` in `R/proto-ops.R`, including its own one-line dispatch hook; report conflicts and how you resolved them; a conflict is itself a compatibility finding). Push only `tmp-engine-proto-int`. Never push `dev` or `main`; never write upstream. Identity test (all options off = dev) after the merge. Sandbox results on `claude/opal-engine-study-p3d`, folder `orchestration/opal-engine-study/phase3/d/`.

## What A-C and E found that the merge must carry (orchestrator's notes; read their results for detail)

* **A** (`tmp-engine-proto-a` 266057f): random states work with the known-catch cap and stay sparse, but only with **three changes outside the contract** (CPUE log q centring, atomic matrix product in the composition likelihoods, lean multinomial); without them the inner Hessian is dense. **Memory**: 12.3 GB at T = 192, out of memory at T = 256 (15 GB container). So run state-space cells on opakapaka and on io-yft prefixes (T <= 128-192, as A did) and on S's series only at sizes that fit; full io-yft and WCPO with random states are expected not to fit; record that as a finding (and measure memory per step to say why).
* **A, two more items** (from the parent's reading of A's results): (i) A's three observation-side couplings (CPUE log q centring, batched matrix product, lean multinomial): check whether **row-local forms** of these (each observation row on its own, which keeps the state-space Hessian sparse) **keep C's tape gains**, or whether sparsity and C's batching pull in opposite directions; (ii) A's **SSB-before-state reporting gap** (spawning biomass reported before the state it depends on is set, per A's results): reproduce, say whether it affects the objective or only reports, and whether it is a design conflict or a patch artefact.
* **B** (`tmp-engine-proto-b` d9e9bfe): recommended `pope_cap_scalar` (one scalar cap per step on F); `pope_cap_survivors` as the per-age alternative. `baranov_solve` is a catch equation (x2.35 tape), not a cap: include it as a third catch value only where cheap. With A's random states B could not run a Laplace fit (A's inner solve NaN and out of memory in B's container): first priority among the state-space cells.
* **C** (`tmp-engine-proto-c` e100ab6): edited one line outside its files (`X_prop` added to the slot-13 input in `R/likelihoods.R`): check it against A's likelihood change. Hazard: the lean walk is disabled silently when selectivity is a data-only 3-D array (`ctx$taping` derives from `sel_fya`). Not done by C: WCPO rows for per-step selectivity, the check with A's states.
* **E** (`tmp-engine-proto-e`): `dyn = "ops"` exact; its dispatch hook is in the same commit as the walk (lines marked `# E:`); the lean saving with `ops` needs `ctx$lean` set for ops in `.opal_proto_ctx()`.

## Compatibility matrix (real opal models)

Models: io-yft (length compositions, DM), `opal_baseline` (WCPO bigeye: weight compositions, quarterly), and S's synthetic long series (state-space scaling, 2-3 sizes). Recruitment deviations per year (the deviation-map option) unless the cell tests the map.

Dimensions: state mode (deterministic, state-space or A's fallback) x catch option (dev's `posfun` cap; B's recommended option) x likelihood (multinomial, DM; lean and plain) x selectivity (constant, per step) x dynamics (walk, ops), each built for both purposes (estimation, full). If the full product is too large for the budget, run every two-way pair, then the full product for the recommended combination and its neighbours; say which cells ran.

For each cell, the plan's criteria: builds (both purposes); options off bit-identical; exact where meant to be (lean vs plain, cap when slack, zero-cell skip); sparse (state-space: bandwidth and nnz(L) as A measured); gains kept (each option's gain within 20% of its gain alone, from A-C and E); cap finite at an infeasible-catch point (B's test); **readability** (lines changed by the combination; do the dynamics still read like the model); verdict **works / works with caveat / conflicts** with the reason. For every failure or conflict, **diagnose whether it is a real design conflict** (the two options cannot coexist as designed, e.g. they need incompatible state layouts or one breaks the other's exactness by construction) **or a patch artefact** (a merge slip, a hook used differently, a missing guard, an option read at the wrong time): give the evidence (the failing check, the code location) and, for an artefact, the smallest fix and whether the cell works after it (fix it on `tmp-engine-proto-int` as a separate commit when it takes under about 20 min).

Add one row on the **DESIGN §5.1 tension**: the state has no time dimension (E's `ops` keeps no time-indexed N on the tape), but under state-space the N history is the random effect. How did A's patch reconcile it (or not), does `ops` compose with A's random states (and how), what does that imply for the 1b design, and does it conflict with any other option?

## Whole-pipeline checks on the recommended combination (and options-off for contrast)

* Laplace fit (the contract's fit harness) on io-yft: convergence (max gradient < 1e-3 after a Newton polish, pdHess), iterations, time; B0 and depletion against the study's references.
* **WCPO bigeye** (`opal_baseline`, SC22 bounds) with sigma_R estimated: does the recommended combination converge (the phase 2 question)? If not, with sigma_R fixed 0.6 and with per-year deviations, as phase 2 found.
* `opal_osa()` on a subset and `simulate()` (full build purpose), one refit of a simulated data set.
* A short MCMC pilot (2 chains, 1 h cap): cost per gradient, leapfrog steps, divergences, early R-hat.
* State-space scaling on S's synthetic series with the recommended combination: cost per outer iteration and exponent.

## Design constraints (opal `dev/DESIGN.md`; read §2, §5 from opal's `dev` and the contract's summary)

* **Readability first, performance where measured** (§2 principle 2): every optimised piece keeps its plain form close by: a comment with the maths, or a reference implementation tested for equality. Parameter-free work is done in R before taping.
* **§5 design goals**: no parameter-dependent branching; fixed iteration counts (e.g. the Baranov solve); precomputation in R; no large copied arrays; state-space capable.
* **Mirror the stage 1b operator and event architecture**: inflow, survival, record and transition hooks, and a per-step event list, as the contract maps them onto opal's code.
* Report for each patch: lines changed per file, and whether the dynamics still read like the model (a short honest judgement with an example).

## Budget and stop

Hard stop 5 h; order: merge and identity test, build all cells, exactness, gains, cap, pipeline on io-yft, WCPO, OSA and simulation, scaling, MCMC. Commit and push after each stage.

## Output

`phase3/d/results.md`: the compatibility table (one row per cell run: dimensions, builds, identity, exact, sparse, gains, cap, readability, verdict, reason; plus the DESIGN §5.1 row), merge conflicts, the pipeline checks, the WCPO result, the scaling, and a short recommendation for the stage 1b combination with its caveats; list the fork branches and SHAs used. Every number marked measured or estimated. Final message: a few lines leading with the recommended combination, how many cells work, work with caveat or conflict, and whether WCPO converges.
