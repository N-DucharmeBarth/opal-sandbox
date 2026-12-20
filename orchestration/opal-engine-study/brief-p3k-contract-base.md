# Worker K: interface contract and base assembly of `tmp-engine-proto` (phase 3, step 0)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Read `CLAUDE.md`, then `orchestration/opal-engine-study/phase-3-plan.md` (branch `claude/opal-engine-study`): it fixes the branches, the rules for the fork and what D will test.

**Fork rules**: `add_repo` N-DucharmeBarth/opal with push. Push only `tmp-engine-proto`. Never push the fork's `dev` or `main`; never write to upstream `N-DucharmeBarth-NOAA/opal`. Before each push `git fetch origin` and `git merge --ff-only origin/tmp-engine-proto`; report any "Update documentation" commit from the fork's `document.yaml`.

## Why

Three workers (A state-space states, B catch and cap, C lean likelihoods and dynamics) will patch opal in parallel from your base, and D will merge them and test every combination on real opal models. Your contract decides whether those merges are mechanical and the combinations meaningful.

## Set-up

R: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1`, environment lines from `CLAUDE.md`, `--no-init-file`. Clone the fork to `/home/user/opal`, add upstream, `git checkout -b tmp-engine-proto upstream/dev` (b69f483b). Install into a private library from the clone (`R CMD INSTALL -l`).

## 1. The contract (`orchestration/opal-engine-study/phase3/README.md`, sandbox branch `claude/opal-engine-study-p3k` from `claude/opal-engine-study`; push it as soon as it is written)

* **Options**: one naming scheme (e.g. `opal.proto.<module>`), each off by default, read once at build time (not per evaluation), recorded in the object (so a fit says which options built it). Map the existing option names (`opal.skip_zero_cells`, P3's `opal.p3_*`) onto it or keep them, stated.
* **Slots and hooks**: for each module, where it plugs in and its inputs and outputs: state mode (deterministic deviations vs random log N; A), the per-step event walk (M, fishing events in step order, recruitment at its fraction), catch module and cap (opal's known-catch harvest rate with `posfun` vs alternatives; B), selectivity constant or per step, composition likelihoods (multinomial, DM, Dirichlet; lean forms; C), recruitment deviation map as `rdev = M z` with a density (per step, per year, basis; P1's patch), bias adjustment by mode (penalised Methot-Taylor; Laplace and MCMC b = 1; fixed deviations b = 0), build purpose (estimation: zero-cell skip; full: simulation and OSA, as Z's `osa-full-likelihood-scope.patch`), compression (on for the deterministic state; off for state-space, as P2 found). Say which function each hook lives in, so A-C edit disjoint regions; where two modules must touch the same function (e.g. `do_dynamics()`), define the hook (a function call at a fixed place) and put it in the base so A-C only supply the function.
* **Invariants**: options off = dev, bit-identical; AD-safe; no data-dependent branching on AD values except through documented smooth forms; Markov per-step update when the state is random.
* **Tests every worker runs**: the identity test (below); exactness of each option against options-off where it is meant to be exact; the cost harness; the fit harness.
* **Harness scripts** (sandbox `phase3/k/`): `identity.R` (objective, and gradient, of opakapaka, `io_yft_data` and `opal_baseline` with all options off against the installed dev, bit-identical), `cost.R` (tape lines, build time, joint gradient median of 5, Laplace objective and gradient, first and steady inner Hessian, inner-Hessian nnz and bandwidth, nnz(L), peak memory, load; one CSV row per call), `fit.R` (Laplace fit with the study's driver: warm start from a penalised fit, `nlminb(scale = 1/SE)`, exact bounds, final gradient, one Newton polish, pdHess), `models.R` (the four models of the plan, built by name).

## 2. Base assembly (`tmp-engine-proto`)

Bring in the existing patches as separate commits, each behind its option, in this order, adapting them to the contract's options and hooks:
1. zero-count cells (`dm-zero-cell.patch`, branch `claude/opal-milestone-1-engine-validation`, `orchestration/opal-milestone-1/prototypes/engine-validation/`) plus the build-purpose scope (`osa-full-likelihood-scope.patch`, branch `claude/opal-engine-study-zero-cell`, `orchestration/opal-engine-study/z-zero-cell-osa-sim/`);
2. the recruitment deviation map / basis (`p1-basis.patch`, `orchestration/opal-engine-study/p1-reduced-rank/` on `claude/opal-engine-study`; note its lessons: position-indexed priors, `map$rdev_y`, bounds);
3. P3's tape diet (`p3-pre-fixed-parameters.patch`, `p3-lik-multinomial.patch`, `p3-sel-batched-pla.patch`, `p3-dyn-vectorised.patch`, `orchestration/opal-engine-study/p3-tape-wcpo/`; they assume the zero-cell patch);
4. the hooks the contract defines for A-C (empty or reference implementations, options off).

After each commit: the identity test with all options off (bit-identical), and each patch's own exactness with its option on (as its worker measured). Record the commit SHAs.

## 3. Baseline row

One row of `cost.R` for io-yft and `opal_baseline` with all options off and with all existing options on (zero-cell, P3's diet): tape and Laplace gradient, against S's and P3's published numbers.

## Budget and stop

Contract about 1 h (push it first), assembly 1-1.5 h; hard stop 2.5 h. A patch that does not apply cleanly in that time is left out and listed with the reason. Final message: the fork SHA of `tmp-engine-proto`, the list of options with their commits, the identity-test result, and anything A-C must know.
