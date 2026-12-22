# Engine study: plan-first revision (Fable brief, 2026-12-19)

Rewrite `orchestration/opal-engine-study/engine-study-final.md` (sandbox branch `claude/opal-engine-study-final`, e967bc0 or later; it is fact-checked) into a plan-first document for the project lead and colleagues (stock assessment scientists). Nobody has seen earlier versions: do not refer to or compare with them. Keep every number exactly as in the current file (with its measured/estimated label and condition); do not add numbers that are not in it or in its sources (`sources-index.md`, `factual-notes.md` on `claude/opal-engine-study`).

## The project lead's framing (agreed; build the document around it)
1. A handful of computational changes are clear wins: established by prototyping, minimal downside.
2. Once they are done, opal is in a reasonably good place computationally for today's models (about 250-400 recruitment deviations). Future models with several random-effect sets (spatial recruitment, 2D selectivity deviations, time-varying parameters) are where the k^2 cost of full-rank Laplace would bite.
3. WCPO bigeye is an identifiability problem, not a computational one: within-year quarter contrasts in the recruitment deviations once sigma_R is estimated, plus two flat selectivity parameters. Alternative recruitment parametrisations (one deviation per year; reduced-rank bases) address the first; priors or fixing address the second.
4. Bayesian capability is within reach once priors are formalised (proper priors on everything sampled, no bounds), random-effect simulation is fixed, and prior sampling, pushforward and prior predictive checks exist. io-yft MCMC works today; the WCPO pilot failed for the same identifiability and improper-prior reasons.
5. Recruitment bias correction must change: Methot-Taylor ramp for penalised fits only, b = 1 for Laplace and MCMC, the initial-deviation default aligned, and the adjustment must follow the deviation structure (a deviation fixed at 0 needs b = 0).
6. Two design questions, neither blocking:
   a. The harvest-rate cap. Baranov solves it where F is estimated; with catch conditioned (known catch, F solved) an infeasible catch still exists and the solver needs its own cap or penalty. Until then, prior pushforward flags infeasible draws.
   b. State-space. Not blocking if stage 1b writes the dynamics as a per-step transition N(t) = f(N(t-1), theta) with observations indexed by event (the tape diet's step reuse wants the same structure); then a state-space mode (N as random effect, process error) can be added later. At 300-400 steps there is no cost reason to do it now.
Caveats to keep: the zero-cell skip needs a build-purpose argument so OSA and simulation keep the full likelihood (invariant); the fast Laplace driver's gain is model-dependent (about 10x io-yft, none on WCPO) and needs a final gradient check.

## Structure
1. Summary in the framing above (half a page).
2. Work plan table: item, what changes, evidence (named descriptively, e.g. "the synthetic scaling runs", "the WCPO one-deviation-per-year fit"), downside or cost, when (now: 0.2.x or stage 1a; stage 1b; later/optional), dependencies, opal issue number where one exists (#350 attach retry, #351 harvest cap, #352 composition floor units; others not yet posted: say "to be filed").
3. The two design questions: options, what keeps each open, when it must be decided.
4. Evidence by question, not by experiment: Is Laplace fast enough, and for how many random effects? Which levers help and are they exact? Why does WCPO bigeye fail, and what fixes it? What do alternative recruitment parametrisations cost statistically? Is state-space worth it? Is MCMC viable? What does bias adjustment need? Each with the key numbers, conditions and figures.
5. Untested items and caveats.
No shorthand codes (P1-P4, S, W, R, RUN, V, A, B, Z, PY) anywhere: name experiments in words. Diagnostics before management quantities throughout. Plain, concise prose; tables where they help. List the figures to include (paths as in the current file's sources) and where each goes.

## Output
Sandbox branch `claude/opal-engine-study-plan` (from `claude/opal-engine-study-final`), file `orchestration/opal-engine-study/engine-study-plan.md`. Read only; never push to the opal fork. Send session_01DnfY2KFsN352tQp3kpf3R6 one short message with the path when done.
