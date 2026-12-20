# Worker F2: lean catch-conditioned Baranov in opal (phase 3 follow-up)

**Superseded (2026-12-20 08:21):** the parent started worker F from its own brief (`orchestration/opal-milestone-1/prs/engine-synthesis/brief-p3f-lean-baranov.md` on `claude/opal-milestone-1-orchestrator`, 4.5 h); this brief's random-state check and fallback rule were sent to F as additions. Kept for the record.

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Read `CLAUDE.md`, `orchestration/opal-engine-study/phase-3-plan.md`, the contract `orchestration/opal-engine-study/phase3/README.md` (branch `claude/opal-engine-study-p3k`), and the results of B (`phase3/b/results.md` on `claude/opal-engine-study-p3b`: `baranov_solve`, x2.35 tape of lean Pope) and D (`phase3/d/results.md` on `claude/opal-engine-study-p3d`: rule 1(b), a removal declares whether it owns an interval; D3). You run alone in your own container: one job at a time; record the load average with every timing.

**Fork rules**: `add_repo` N-DucharmeBarth/opal with push. Work on `tmp-engine-proto-f`, branched from the fork's `tmp-engine-proto-int` (b3b4047); push only that branch. Never push `dev` or `main`; never write upstream. Before each push `git fetch origin` and `git merge --ff-only origin/tmp-engine-proto-f`. Options off must stay bit-identical to dev (the contract's identity test before every push). Sandbox results on `claude/opal-engine-study-p3f`, folder `orchestration/opal-engine-study/phase3/f/`.

## Binding user decisions (factual-notes.md on `claude/opal-engine-study`)

The production lean population loop must allow **time-varying (per-step) selectivity**, must **keep the unfished trajectory** (no `skip0`), and must **work with Baranov as well as Pope**. D delivered the lean Pope loop; this worker delivers the lean Baranov one.

## Work

1. **Lean, matrix-form, catch-conditioned Baranov** as a catch option (e.g. `catch = "baranov_lean"`): F per fishery-step solved from observed catch with a **fixed number of Newton iterations** (no data-dependent loop; state the count and the residual it reaches over the data range), written in matrix form per step (fisheries x ages products, as the lean Pope loop does), with **per-step selectivity**, the **unfished trajectory kept**, and a **cap form** (on F or total Z, as B's `baranov_solve` or `pope_cap_scalar` adapted; finite when catch is infeasible).
2. **Exact against plain Baranov** (B's `baranov_solve`): objective and gradient to 1e-10 relative (or the size and reason), estimation and full build purposes.
3. **Cost**: tape lines, joint gradient, Laplace gradient, steady inner Hessian, peak memory, against plain Baranov and against lean Pope (`pope_cap_scalar`, lean), on io-yft and `opal_baseline`, with constant and with per-step selectivity, skip0 off.
4. **Both dynamics**: the walk and the operator walk (`dyn = "ops"`, with D's rule 1(b): the Baranov removal owns its interval, so the gap's survival is skipped); exact between them.
5. **Under random states** (A's option) on the io-yft prefix (T <= 128): builds, exact, sparse (nnz as D measured: 76,188 at T = 64).
6. A penalised and a Laplace fit on io-yft with the recommended options and `baranov_lean` (the contract's fit harness): iterations, time, convergence.

## Design constraints

DESIGN §2 principle 2 (plain form kept beside the optimised one; parameter-free work in R before taping) and §5 (no parameter-dependent branching; fixed iteration counts; no large copied arrays; state-space capable); mirror the operator and event architecture (the removal operator owns its interval). Report lines changed per file and whether the code still reads like the Baranov equation.

## Budget and stop

Hard stop 3 h; order 1, 2, 3, 4, 5, 6. Commit and push after each step. If the matrix form is not feasible in about 1.5 h, say why and measure what the plain solve costs inside the lean loop instead.

## Output

`phase3/f/results.md`: a section ready for the report: exactness, cost table (against plain Baranov and lean Pope; constant and per-step selectivity; walk and ops; skip0 off), the random-state check, the fits, lines changed. Every number marked measured or estimated. Final message: a few lines leading with lean Baranov's tape and gradient against lean Pope and plain Baranov, and whether it is exact.
