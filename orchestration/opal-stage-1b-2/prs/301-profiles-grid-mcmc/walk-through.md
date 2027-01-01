# Before merging 441, profiles, grids and MCMC (part of #301; head 0d78cec3): walk-through

**What:** on the new engine `opal_profile()`, `opal_jitter()`, `opal_multistart()`, `opal_grid()`, `opal_mcmc()`, `opal_posterior()`, `opal_grid_mcmc()` and `opal_grid_draws()` work. With it #410 (false warning on weights) and, on the new engine, #411 (memory).

**Since the walk-through was first written:** parallel chains ask for callr and future, which stay optional (user, 2026-12-31), and a failed chain says why; standard errors of outputs with random effects only; grids with a member that cannot be read or sampled.

**Decided by the project lead:** `opal_profile()` takes readable names and natural units (`"B0"`, tonnes).

**Why:** with it a model on the new engine goes from setup to MCMC.

**What it does not do:** no residuals, plots of the fit or projections yet; checkpoints of `opal_grid_mcmc()`; the wrong start of chains with bounds (#406). `opal_phases()` and `opal_jitter()` take readable names in the next pull request.

**What changes with today's engine:** ordinary draws, profiles and grids are the same. A seed or warm-up written as 1e5 was read as 1 and is now read as written: other draws. `opal_mcmc(laplace = TRUE, metric = "unit")` keeps its draws. Sampling keeps stored profiles. A folder that cannot be written is said before the first fit.

**How checked:** three reviewers in several rounds, three reports of Gemini, Copilot, 55,174 checks in the library layout of CI.

**What could go wrong:** stored profile points are read with `opal_derived()`, not taken from the object. Parallel chains need the installed opal, not `load_all()`. Not tried: Windows, a full-length posterior of a large model.

**Docs:** help, both specifications, NEWS. No vignette changes.
