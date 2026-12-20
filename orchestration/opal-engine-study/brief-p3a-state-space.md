# Worker 3A: state-space module in the shared skeleton (phase 3)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Sandbox only; standalone RTMB prototype, not opal. Read `CLAUDE.md`, `orchestration/opal-engine-study/phase-3-plan.md`, then the skeleton's contract `orchestration/opal-engine-study/skeleton/README.md` (branch `claude/opal-engine-study-skeleton`). You run alone in your own container: one job at a time; record the load average with every timing.

## Rules for working in the skeleton

Create branch `claude/opal-engine-study-p3a-state-space` from `claude/opal-engine-study-skeleton`. Add only `skeleton/modules/state_ss.R` (and helpers named `state_ss_*`) plus your folder `orchestration/opal-engine-study/phase3-a/` (scripts, output, logs, `results.md`). Do not edit the reference modules, the assembler or the harnesses; if one needs a fix, message the orchestrator with the smallest change and wait.

## Question

Does a state-space state (log N random, process error) keep its sparsity and linear cost with opal's own catch rule, i.e. known catch through a Pope-type harvest rate with the cap acting on random states, and with length compositions? P2 showed it with Baranov and estimated F (`p2-state-space/results.md`); its flagged main risk is exactly this.

## Work

1. `state_ss` module per the contract: log N_{a,t} random; recruitment around BH(SSB) with sigma_R; survivors with sigma_N (estimated, and a run with it fixed small); initial ages around equilibrium; the same event walk as the deterministic state; catch from the skeleton's reference catch module (known catch, harvest rate, `posfun` cap as opal does it).
2. **Exactness in the limit**: with sigma_N -> small and the process errors at 0, the state-space objective's data part matches the deterministic state's at the same parameters (say how close, and at which sigma_N).
3. **Sparsity and cost** at T = 256 (io-yft-like) and two larger T (e.g. 512, 1024; mirror-extend the series as S did, or simulate longer): inner Hessian nnz and bandwidth, nnz(L), first and steady inner Hessian, Laplace gradient, outer iteration, peak memory; the same for the deterministic state at the same T (compression on for deterministic, off for state-space; record both settings at T = 256). Exponents if three sizes.
4. **Inner solve when the cap binds**: choose fixed effects where some trial states make the harvest rate approach or exceed the cap (e.g. a lower log R0, or a large catch year); record inner Newton iterations, failures, the penalty's size and whether the inner Hessian stays positive definite; does the `posfun` penalty on random states break or slow the inner solve?
5. **Laplace fit** at T = 256 from a perturbed start (harness-fit): iterations, time, final gradient after a Newton polish, pdHess; recovery of the OM truth.
6. **Short MCMC pilot**: joint NUTS with a sparse metric if available (SparseNUTS as installed; otherwise diagonal), 2 chains, about 200 + 200 or 1 h cap; leapfrog steps per draw, divergences, early R-hat, cost per gradient.
7. **OSA on a subset** (one index and one composition fleet, full build purpose) with RTMB's `oneStepPredict` (or the skeleton's OSA helper if the contract has one): runs, time, residuals look standard normal.
8. **Recursive simulation**: `simulate()` with the process error drawn step by step (time loop), full build purpose; check a simulated data set can be refitted (one fit).

## Budget and stop

Hard stop 4.5 h; order 1, 2, 3, 4, 5, 8, 7, 6 (MCMC last). Commit and push after each step.

## Output

`phase3-a/results.md`: a section ready for the report, diagnostics first; tables for exactness, cost (with exponents), cap behaviour, fit, MCMC, OSA, simulation; every number marked measured or estimated; what D must know to combine this module with B's catch modules and C's likelihoods. Final message: a few lines leading with whether sparsity and linear cost survive the known-catch cap, and whether the fit converges.
