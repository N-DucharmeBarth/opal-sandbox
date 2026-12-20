# Worker 3B: catch and cap modules in the shared skeleton (phase 3)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Sandbox only; standalone RTMB prototype, not opal. Read `CLAUDE.md`, `orchestration/opal-engine-study/phase-3-plan.md`, the skeleton's contract `orchestration/opal-engine-study/skeleton/README.md` (branch `claude/opal-engine-study-skeleton`), and the harvest-cap issue draft `orchestration/opal-engine-study/issue-draft-1b-harvest-cap-stage-1b.md` (#351; target at most 5% tape). You run alone in your own container: one job at a time; record the load average with every timing.

## Rules for working in the skeleton

Branch `claude/opal-engine-study-p3b-catch` from `claude/opal-engine-study-skeleton`. Add only `skeleton/modules/catch_*.R` (one file per catch module) plus `orchestration/opal-engine-study/phase3-b/`. Do not edit the reference modules, the assembler or the harnesses; request any fix through the orchestrator.

## Question

Which catch module and cap form should stage 1b use: one that holds harvest below the stock exactly when the cap is slack, costs at most 5% tape, has a smooth gradient, behaves sensibly when the observed catch is infeasible, and works under both state modes?

## Modules (each a file, same interface as the reference catch module)

1. `catch_pope_cap_full`: B's earlier candidate (opal patch 0001 in `b-engine-bugs/patches/` on `claude/opal-engine-study-engine-bugs`: per-age harvest held below 1 using the `posfun` value, not only its penalty), ported.
2. `catch_pope_cap_survivors`: cap applied to survivors only (keep a minimum survival fraction per age), cheaper form.
3. `catch_pope_cap_softmin`: per-age soft minimum of the requested harvest rate and a cap (smooth, e.g. log-sum-exp with a stated sharpness).
4. `catch_baranov_solve`: catch-conditioned Baranov: solve F per fishery-step from observed catch with a fixed number of Newton steps (state it; no data-dependent loop), with a cap on F or on total Z; report the residual catch error.

## Measurements, each module, under the deterministic state (reference) and, when A's `state_ss` exists, the state-space state (otherwise state-space with a minimal local copy of P2's form, stated)

* **Exact when slack**: objective and gradient against the reference (opal's penalty-only cap) at parameters where the cap does not bind (relative 1e-10, or the size of the difference and why).
* **Tape cost**: tape lines and joint and Laplace gradient time against the reference (target <= 5% tape); peak memory.
* **Gradient smoothness**: along a line in log R0 (or log B0) crossing the binding region: objective, gradient and its finite-difference check; any kink or jump.
* **Infeasible catch**: parameters where observed catch exceeds the stock: finite objective? harvest rate below 1? negative numbers? the size and sign of the penalty; reproduce the #351 cases (opaka `log_B0` lowered by 1 has its analogue here: a low R0) and report NaN vs finite.
* **Fits**: a Laplace fit (harness-fit) with the best one or two modules on io-yft-like data; iterations, time, convergence.
* For `catch_baranov_solve`: how many Newton steps are needed for a catch residual below 1e-8 relative over the data range; cost per step.

## Budget and stop

Hard stop 4 h; order: 1, 3, 2, 4 for exactness and tape, then smoothness and infeasible catch, then the fits, then the state-space runs. Commit and push after each stage.

## Output

`phase3-b/results.md`: a section ready for the report, with one table per measurement and a ranked recommendation (which module for stage 1b, and why; which combinations with the state modes need care). Every number marked measured or estimated. Final message: a few lines leading with the recommended module, its tape cost and whether it is exact when slack and finite when infeasible.
