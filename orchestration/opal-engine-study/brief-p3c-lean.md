# Worker 3C: lean likelihood and dynamics modules in the shared skeleton (phase 3)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Sandbox only; standalone RTMB prototype, not opal. Read `CLAUDE.md`, `orchestration/opal-engine-study/phase-3-plan.md`, the skeleton's contract `orchestration/opal-engine-study/skeleton/README.md` (branch `claude/opal-engine-study-skeleton`), and P3's tape-diet section and patches (`orchestration/opal-engine-study/p3-tape-wcpo/results.md`, P3b; `p3-lik-multinomial.patch`, `p3-dyn-vectorised.patch`, `p3-sel-batched-pla.patch`). You run alone in your own container: one job at a time; record the load average with every timing.

## Rules for working in the skeleton

Branch `claude/opal-engine-study-p3c-lean` from `claude/opal-engine-study-skeleton`. Add only `skeleton/modules/obs_*_lean.R` and `skeleton/modules/dyn_*.R` (new names; do not edit references) plus `orchestration/opal-engine-study/phase3-c/`. Request any fix to the reference modules, assembler or harnesses through the orchestrator.

## Question

Can the tape diet that halved WCPO's Laplace call in opal (P3) be written as skeleton modules that stay exact against plain references for every likelihood stage 1b needs, with time-varying selectivity and an estimated length-at-age key, and what does each buy?

## Modules (each exact against its plain reference: objective and gradient to 1e-10 relative, estimation and full build purposes)

1. `obs_multinomial_lean`: P3's form (one product of catch at age with the constant key per fishery, log on positive cells, log of row sum).
2. `obs_dm_lean`: Dirichlet-multinomial lean form (with its overdispersion parameter; lgamma terms on positive cells only where exact; state which terms cannot be skipped).
3. `obs_dirichlet_lean`: Dirichlet lean form (no zero cells allowed: say how zeros are handled, as the reference does).
4. **Estimated length-at-age key**: the composition rewrite when the key depends on growth parameters (the product cannot be a constant matrix): measure what the lean form keeps.
5. `dyn_vectorised`: the per-step population update as matrix-vector products per step (P3's `p3-dyn`), extended to **per-step selectivity** (the time-invariance assumption P3 needed removed or guarded); must work under the deterministic state; check it composes with the state-space transition (A's module if pushed, otherwise state why it should or should not).
6. **Per-step tape reuse measured once**: `MakeTape` (or an atomic) for one step's update, called each step: tape lines, gradient and inner Hessian time against the vectorised form; one measurement, at io-yft-like T = 256.

## Measurements

For each module, on io-yft-like (length compositions) and, where cheap, WCPO-like (weight compositions): exactness (both purposes), tape lines, joint gradient, Laplace gradient, steady inner Hessian, peak memory, against its reference; then all lean modules together against all references (do the gains add up?). Note any zero-cell interaction (the estimation purpose skips zero cells; DM and Dirichlet treat zeros differently).

## Budget and stop

Hard stop 4 h; order 1, 2, 5 (constant selectivity), 5 (per-step selectivity), 3, 4, combined, 6. Commit and push after each module.

## Output

`phase3-c/results.md`: a section ready for the report, one table per module (exactness, tape, times, memory) and the combined table; what D must know to combine these with A and B (assumptions, guards). Every number marked measured or estimated. Final message: a few lines leading with the combined tape and gradient gain and any module that could not be made exact.
