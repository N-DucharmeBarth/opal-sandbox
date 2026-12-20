# Worker K: shared prototype engine skeleton and interface contract (phase 3, step 0)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Sandbox only: never push to the opal fork or write to upstream; this is a standalone RTMB prototype, not opal. Read `CLAUDE.md`, then `orchestration/opal-engine-study/phase-3-plan.md` (this branch's base, `claude/opal-engine-study`).

## Why

Three workers (A state-space, B catch and cap, C lean likelihoods and dynamics) will each build modules into your skeleton in parallel containers, and a fourth (D) will combine them in every combination. Your interfaces decide whether that works. Keep the skeleton small, plain and correct; speed comes later from the modules.

## Set-up

R: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1`, environment lines from `CLAUDE.md`, `--no-init-file`. RTMB 2.0, TMB 1.9.25. opal upstream `dev` b69f483b only to read code and the bundled `io_yft_data` / `io_yft_parameters` (clone `https://github.com/N-DucharmeBarth/opal`, check out b69f483b; read `R/dynamics.R`, `R/recruitment.R`, `R/likelihoods.R`, `R/model.R` for conventions, e.g. the harvest-rate catch method with `posfun`, bias adjustment `exp(rdev - b sigma_R^2/2)`, composition likelihoods). Read P2's prototype (`orchestration/opal-engine-study/p2-state-space/scripts/model.R`) and P3's patches (`p3-tape-wcpo/p3-*.patch`) for what A-C will build on.

## Build (branch `claude/opal-engine-study-skeleton`, folder `orchestration/opal-engine-study/skeleton/`)

1. **`README.md` first: the interface contract.** For each module slot, the R function signature, what it receives (data list, parameter list, current state, step index, build purpose), what it returns, which quantities it may `REPORT`, and the invariants (AD-safe; no data-dependent branching on AD values except through the documented smooth forms; the per-step update reads only step t-1 state so state-space stays Markov). Slots:
   * `state`: deterministic N from recruitment deviations (reference) vs state-space log N random (A); the per-step transition with sub-step events (event walk: M, fishing events in step order, recruitment at its fraction), shared by both modes.
   * `catch`: given numbers, selectivity, weight and observed catch per fishery-step, return harvest or F at age and predicted catch; reference = opal's known-catch harvest rate (Pope-type) with the `posfun` cap as opal does it (penalty only); slots for B's Baranov solve and cheaper caps.
   * `sel`: constant over time (reference) or per step.
   * `obs`: composition likelihoods taking predicted catch at age, a bin key (length-at-age or weight-at-age matrix, possibly with estimated parameters) and observed counts: plain multinomial (reference), plain Dirichlet-multinomial and Dirichlet (references), slots for C's lean forms; CPUE lognormal; catch (if not known).
   * `devmap`: recruitment deviation map as a linear map `rdev = M z` with a density on z: per step (identity), per year (indicator), basis (k x r); the density supplies the prior; bias adjustment per mapped step from diag(M Sigma M') and the mode.
   * `biasadj`: by mode (penalised: Methot-Taylor b_y from supplied SEs; Laplace and MCMC: b = 1; fixed deviations b = 0).
   * `purpose`: `"estimation"` (zero-count composition cells skipped) or `"full"` (simulation, OSA: every cell), the same build otherwise.
   * Compression flag (`tmbad.sparse_hessian_compress`) set by the harness per state mode (on for deterministic, off for state-space, as P2 found), recorded in every result.
2. **Operating model and data** (`om.R`): io-yft-like (28 ages, the bundled data's fisheries, 256 quarterly steps, growth and length-at-age key, maturity, weight, selectivity from `io_yft_parameters`; catch histories from the bundled data; simulated indices and length compositions with the bundled sample sizes, seeded) and WCPO-like (40 ages, about 268 quarterly steps, weight compositions via a weight-at-age key; dimensions and biology from opal's `opal_baseline_*` where easy, otherwise stated). Both small enough to save as `.rds` (< 2 MB each) or regenerate by seed.
3. **Reference modules** (`modules/*.R`): the plain, obviously-correct implementations listed above, written for clarity, not speed.
4. **Assembler** (`skeleton.R`): `make_obj(config, data, purpose)` building an RTMB objective from a config list naming the module for each slot; random effects as the state mode requires.
5. **Harnesses**:
   * `harness-exact.R`: compares two configs (or a module against its reference) at the same parameters: objective, gradient (relative 1e-10), and the reported quantities.
   * `harness-cost.R`: tape lines, build time, joint gradient (median of 5), Laplace objective and gradient, first and steady inner Hessian, inner Hessian nnz and bandwidth, nnz(L), peak memory (`VmHWM`), load average; one call writes one row of a CSV.
   * `harness-fit.R`: Laplace fit with the study's driver (warm start from a penalised fit, `nlminb(scale = 1/SE)`, exact bounds), final gradient, one Newton polish, pdHess.
6. **Baseline numbers** (the reference config, deterministic state, io-yft-like, per step deviations, multinomial, constant selectivity, estimation purpose): one row from each harness; tape and gradient should be of the order of opal's io-yft (S: 948,691 lines at k = 256); say how they compare and why.
7. **Smoke tests** (`tests/`): every reference config builds, simulation runs (`obj$simulate()` with the full purpose), the estimation and full purposes give the same objective on data without zero cells.

## Budget and stop

About 1 h for the contract and reference modules, 2 h hard stop for everything. Push the README as soon as it is written (A-C may start from it), then the code. Final message: the commit SHA, the slot list, the baseline numbers, and anything A-C must know (known limits, decisions you had to make).
