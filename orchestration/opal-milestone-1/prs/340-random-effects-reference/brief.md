# Brief: #340 part A, random effects and MCMC on a full-size model (reference on today's engine)

User, 2026-12-24: start now. Issue text: `issue-draft-30-io-yft-random-effects-mcmc.md`. Part B follows at the end of stage 1b. This is the only chance to make the reference: the 0.2.0 engine goes with #309.

Read first: `CLAUDE.md`, `opal-patches/ORCHESTRATION.md`, opal's CONTRIBUTING; `dev/ENGINE-SPEC.md` R33 to R36 (bias adjustment); `prs/sigma-r-penalty/results.md` (sigma_R in penalised fits is biased); the earlier trial in `orchestration/opal-engine-study/` (search "NUTS", "dense").

Fork `N-DucharmeBarth/opal`, branch `340-random-effects-reference` from `upstream/dev` abd9c282. Never write to upstream, open no PR.

## Phase 1: plan (send it to me before the long runs)
* Which IO yellowfin model (C2 or the article's refined one), its size, and why; data unchanged.
* The three fits: penalised (as today; sigma_R fixed at the same value in all where a comparison needs it), Laplace with sigma_R estimated and once with it fixed, NUTS. The right bias adjustment for each (b = 1 for random effects and MCMC; what is used for the penalised one).
* Priors: with flat or absent priors, is the posterior proper? List every parameter without a prior and its bounds, and what you propose. Bounds and MCMC: how SparseNUTS treats them.
* Times measured on short runs, and the machine; what runs where; how a run survives a lost container (save every chain and stage, push the small results).

## Phase 2: fits
Record for each: B0, terminal depletion, recruitment, MSY quantities, sigma_R, with uncertainty; objective, gradient, Hessian check; wall time; seeds, package versions, opal SHA, everything needed to repeat it bit for bit.
* **Check values against something known, not only that they exist** (we were caught by this in #393). Laplace: `checkConsistency()` or simulated data with known answers, and against the MCMC marginals. NUTS: R-hat, bulk and tail ESS, divergences, tree depth, energy; at least 4 chains from different starts; a second metric or longer run for the main quantities.
* A fit with a parameter at a bound, or not at its optimum, has no valid standard errors (#388): fix and refit, and say so.
* Metric and settings: the default, the dense metric from the Hessian, and one alternative; ESS per minute for the slowest main quantity. Recommend opal's default for full-size models; **changing the default is the user's decision**, so do not change it.

## Phase 3: deliverables
1. `dev/vignettes/` article from a cache, plain language, comparing the three fits; figures looked at.
2. The cache, small enough for the repository (thinned draws and summaries; say what is left out and where it is), with a script that remakes it.
3. An extended test (`OPAL_EXTENDED_TESTS`): one Laplace evaluation and a few NUTS draws against stored values with stated tolerances; under 60 s; shown to fail on a deliberate break.
4. For part B: a table of the numbers to compare, each with the tolerance or Monte Carlo error proposed, and why.

Keep commands short: run long fits in the background, in parts, never more chains than cores or memory allow (watch memory: other workers ran out with three suites side by side).

Deliver `notes.md`, `pr-draft.md` ("Part of #340"; part B stays open) here on your sandbox branch. Messages to the parent: the plan of phase 1; results when phase 2 is done; the final head. Questions for the user with a proposed default.
