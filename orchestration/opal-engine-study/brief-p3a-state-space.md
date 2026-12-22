# Worker A: state-space random states in opal (phase 3)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Read `CLAUDE.md`, `orchestration/opal-engine-study/phase-3-plan.md`, then the contract `orchestration/opal-engine-study/phase3/README.md` (branch `claude/opal-engine-study-p3k`). You run alone in your own container: one job at a time; record the load average with every timing.

**Fork rules**: `add_repo` N-DucharmeBarth/opal with push. Work on `tmp-engine-proto-a`, branched from the fork's `tmp-engine-proto`; push only that branch. Never push `dev` or `main`; never write upstream. Before each push `git fetch origin` and `git merge --ff-only origin/tmp-engine-proto-a`. Commits only for your option(s) and in the hook regions the contract assigns you; options off must stay bit-identical to dev (run the contract's identity test before every push). Sandbox results on branch `claude/opal-engine-study-p3a`, folder `orchestration/opal-engine-study/phase3/a/`.

## Question

Can opal's population block take random log N states with process error (state-space) behind an option, keeping opal's own known-catch harvest rate with its cap acting on random states and its length or weight compositions, and do sparsity and linear cost survive? P2's prototype (`p2-state-space/results.md`) showed sparsity and T^1.04 with Baranov and estimated F; its flagged main risk is exactly opal's known-catch rule.

## Work (each step a commit or a measurement)

1. **Patch** `do_dynamics()` (and `get_recruitment()`, `get_initial_numbers()`, the parameter plumbing: parameters, map, bounds, random-effect names, `opal_obj()`/`opal_rtmb()` as needed) so that, with the option on, log N_{y,s,a} are random effects: recruitment around BH(SSB) with sigma_R (bias adjustment as the contract defines for this mode), survivors with sigma_N, initial ages around equilibrium; harvest rates still from known catch and the current state with the `posfun` cap (opal's reference behaviour, and B's catch module when merged). The step must read only the previous step's state.
2. **If the full patch is not feasible in about 2.5 h**, say so with the reason and fall back to the smallest in-opal version (e.g. random states for the population block only, with catch and observations unchanged, or random states for ages 0-k only); that finding is a result.
3. **Limit check**: with sigma_N small and process errors at 0, the data part of the objective matches the deterministic engine at the same parameters (how close, at which sigma_N).
4. **Sparsity and cost** on io-yft (256 steps) and S's synthetic series at two or three larger sizes: inner Hessian nnz and bandwidth, nnz(L), first and steady inner Hessian, Laplace gradient, outer iteration, peak memory, against the deterministic engine at the same size (compression on for deterministic, off for state-space; record both at 256); exponents if three sizes.
5. **Inner solve when the cap binds**: fixed effects where trial states push the harvest rate to the cap (lower R0, a large-catch year): Newton iterations, failures, penalty size, inner Hessian positive definite?
6. **Laplace fit** on io-yft (and WCPO if time): iterations, time, final gradient after a Newton polish, pdHess; B0 and depletion against the deterministic Laplace fit (sigma_R 0.6: B0 2.305e6, depletion 0.238; review `s02b`).
7. **Simulation** (recursive process error; full build purpose) and one refit of a simulated data set; **OSA** on a subset (one index, one composition fleet).
8. **Short MCMC pilot** (last): 2 chains, about 1 h cap, sparse or diagonal metric; cost per gradient, leapfrog steps, divergences, early R-hat.

## Design constraints (opal `dev/DESIGN.md`; read §2, §5 from opal's `dev` and the contract's summary)

* **Readability first, performance where measured** (§2 principle 2): every optimised piece keeps its plain form close by: a comment with the maths, or a reference implementation tested for equality. Parameter-free work is done in R before taping.
* **§5 design goals**: no parameter-dependent branching; fixed iteration counts (e.g. the Baranov solve); precomputation in R; no large copied arrays; state-space capable.
* **Mirror the stage 1b operator and event architecture**: inflow, survival, record and transition hooks, and a per-step event list, as the contract maps them onto opal's code.
* Report for each patch: lines changed per file, and whether the dynamics still read like the model (a short honest judgement with an example).

## Budget and stop

Hard stop 5 h; order 1 (or 2), 3, 4, 5, 6, 7, 8. Commit and push after each step.

## Output

`phase3/a/results.md`: a section ready for the report, diagnostics first; which opal functions changed and how much (lines), whether the full patch was feasible (or the fallback and why); tables for the limit check, cost and sparsity (with exponents), cap behaviour, fit, simulation, OSA, MCMC; what D must know to combine it with B and C. Every number marked measured or estimated. Final message: a few lines leading with whether sparsity and linear cost survive opal's known-catch cap, and whether the fit converges.
