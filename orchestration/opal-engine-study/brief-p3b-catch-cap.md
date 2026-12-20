# Worker B: catch module and harvest cap in opal (phase 3)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Read `CLAUDE.md`, `orchestration/opal-engine-study/phase-3-plan.md`, the contract `orchestration/opal-engine-study/phase3/README.md` (branch `claude/opal-engine-study-p3k`), and the cap issue draft `orchestration/opal-engine-study/issue-draft-1b-harvest-cap-stage-1b.md` (#351: the bug, the reproductions, the cost of the first fix, target at most 5% tape). You run alone in your own container: one job at a time; record the load average with every timing.

**Fork rules**: `add_repo` N-DucharmeBarth/opal with push. Work on `tmp-engine-proto-b`, branched from the fork's `tmp-engine-proto`; push only that branch. Never push `dev` or `main`; never write upstream. Before each push `git fetch origin` and `git merge --ff-only origin/tmp-engine-proto-b`. Commits only for your option(s) and in the hook regions the contract assigns you; options off must stay bit-identical to dev (identity test before every push). Sandbox results on `claude/opal-engine-study-p3b`, folder `orchestration/opal-engine-study/phase3/b/`.

## Question

Which catch module and cap form should stage 1b use in opal: exact when the cap is slack, at most 5% tape, smooth gradient, finite and sensible when observed catch is infeasible, under the deterministic state (and the state-space state when A's branch exists)?

## Options (each a commit, patching `do_dynamics()` / `get_harvest_rate()` at the contract's hook)

1. `pope_cap_full`: B's earlier fix (`b-engine-bugs/patches/0001-*.patch` on `claude/opal-engine-study-engine-bugs`: per-age harvest held below 1 using the `posfun` value), ported onto the base.
2. `pope_cap_survivors`: cap on survivors only (minimum survival fraction per age).
3. `pope_cap_softmin`: per-age soft minimum of the requested harvest rate and the cap (smooth; state the sharpness).
4. `baranov_solve`: catch-conditioned Baranov: F per fishery-step solved from observed catch with a fixed number of Newton steps (no data-dependent loop), cap on F or total Z; report the catch residual. If the solve is not feasible as a patch in about 2 h, say why and keep the Pope forms.

## Measurements (io-yft and `opal_baseline`; opakapaka for the #351 reproductions)

* **Exact when slack**: objective and gradient against options-off at the fitted parameters (1e-10 relative, or the size of the difference and why); stored fits unchanged (B's earlier test: 25 fits, objective difference 0).
* **Tape cost**: tape lines, joint gradient and Laplace gradient time, peak memory, against options-off (target at most 5% tape; the first fix cost +10-49%).
* **Gradient smoothness**: along a line in log B0 (or log R0) crossing into the binding region: objective, gradient, finite-difference check; kinks or jumps.
* **Infeasible catch**: the #351 cases (opakapaka `log_B0` lowered by 1 and 1.5; io-yft deviations at 0 at the Laplace optimum): finite objective? harvest rate below 1? negative numbers? penalty size; NaN vs finite against dev.
* **Fits**: penalised and Laplace fits (the contract's fit harness) on io-yft with the best one or two options; the attach from deviations at 0 (the #350 case) with each.
* For `baranov_solve`: Newton steps needed for a catch residual below 1e-8 relative over the data range; cost per step.
* When `tmp-engine-proto-a` has A's state-space option: the recommended cap with random states (build, cap binding, inner solve).

## Design constraints (opal `dev/DESIGN.md`; read §2, §5 from opal's `dev` and the contract's summary)

* **Readability first, performance where measured** (§2 principle 2): every optimised piece keeps its plain form close by: a comment with the maths, or a reference implementation tested for equality. Parameter-free work is done in R before taping.
* **§5 design goals**: no parameter-dependent branching; fixed iteration counts (e.g. the Baranov solve); precomputation in R; no large copied arrays; state-space capable.
* **Mirror the stage 1b operator and event architecture**: inflow, survival, record and transition hooks, and a per-step event list, as the contract maps them onto opal's code.
* Report for each patch: lines changed per file, and whether the dynamics still read like the model (a short honest judgement with an example).

## Budget and stop

Hard stop 4.5 h; order 1, 3, 2 (exactness and tape), smoothness and infeasible catch, fits, 4, then the state-space check. Commit and push after each stage.

## Output

`phase3/b/results.md`: a section ready for the report, one table per measurement and a ranked recommendation (which option for stage 1b and why, with its tape cost; which combinations need care). Every number marked measured or estimated. Final message: a few lines leading with the recommended option, its tape cost and whether it is exact when slack and finite when infeasible.
