# Worker C: lean likelihoods and dynamics in opal (phase 3)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done or blocked, leading with the result. Read `CLAUDE.md`, `orchestration/opal-engine-study/phase-3-plan.md`, the contract `orchestration/opal-engine-study/phase3/README.md` (branch `claude/opal-engine-study-p3k`), and P3's tape-diet section (`orchestration/opal-engine-study/p3-tape-wcpo/results.md`, P3b, and its patches, now on the base behind options). You run alone in your own container: one job at a time; record the load average with every timing.

**Fork rules**: `add_repo` N-DucharmeBarth/opal with push. Work on `tmp-engine-proto-c`, branched from the fork's `tmp-engine-proto`; push only that branch. Never push `dev` or `main`; never write upstream. Before each push `git fetch origin` and `git merge --ff-only origin/tmp-engine-proto-c`. Commits only for your option(s) and in the hook regions the contract assigns you; options off must stay bit-identical to dev (identity test before every push). Sandbox results on `claude/opal-engine-study-p3c`, folder `orchestration/opal-engine-study/phase3/c/`.

## Question

Can the tape diet that halved WCPO's Laplace call (P3: multinomial only, time-invariant selectivity, constant length-at-age key) be extended to every likelihood and dynamics case stage 1b needs, staying exact against options-off, and what does each buy?

## Options (each a commit; exact against options-off: objective and gradient to 1e-10 relative, estimation and full build purposes)

1. Dirichlet-multinomial lean form (`R/likelihoods.R`; lgamma terms on positive cells only where exact; say which terms cannot be skipped).
2. Dirichlet lean form (zeros handled as opal does).
3. Composition rewrite with an **estimated** length-at-age key (growth parameters free, so the key is not a constant matrix): what the lean form keeps.
4. The vectorised per-step population update (`p3-dyn`) extended to **per-step selectivity** (remove or guard P3's time-invariance assumption); exact under the deterministic state; say whether it composes with A's random states (check on `tmp-engine-proto-a` if pushed).
5. **Per-step tape reuse, measured once**: `RTMB::MakeTape` (or an atomic) for one step's update called each step, against the vectorised form: tape lines, gradient and inner Hessian time, at io-yft size.

## Measurements

For each option, on io-yft (length compositions; the study model uses DM) and `opal_baseline` (weight compositions, multinomial), plus one model with Dirichlet compositions if any opal model has one (otherwise io-yft switched to Dirichlet, stated): exactness (both purposes), tape lines, joint gradient, Laplace gradient, steady inner Hessian, peak memory, against options-off; then all of P3's and your options together against options-off (do the gains add up?). Note any interaction with the zero-cell skip (DM and Dirichlet treat zero cells differently).

## Design constraints (opal `dev/DESIGN.md`; read §2, §5 from opal's `dev` and the contract's summary)

* **Readability first, performance where measured** (§2 principle 2): every optimised piece keeps its plain form close by: a comment with the maths, or a reference implementation tested for equality. Parameter-free work is done in R before taping.
* **§5 design goals**: no parameter-dependent branching; fixed iteration counts (e.g. the Baranov solve); precomputation in R; no large copied arrays; state-space capable.
* **Mirror the stage 1b operator and event architecture**: inflow, survival, record and transition hooks, and a per-step event list, as the contract maps them onto opal's code.
* Report for each patch: lines changed per file, and whether the dynamics still read like the model (a short honest judgement with an example).

## Budget and stop

Hard stop 4 h; order 1, 4 (constant then per-step selectivity), 2, 3, combined, 5. Commit and push after each option.

## Output

`phase3/c/results.md`: a section ready for the report, one table per option (exactness, tape, times, memory) and the combined table; what D must know (assumptions, guards). Every number marked measured or estimated. Final message: a few lines leading with the combined tape and gradient gain on io-yft and WCPO, and any option that could not be made exact.
