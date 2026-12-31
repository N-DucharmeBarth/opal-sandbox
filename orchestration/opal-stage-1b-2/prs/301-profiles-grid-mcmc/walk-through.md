# Before merging profiles, grids and MCMC (part of #301): walk-through

**What:** on the new engine `opal_profile()`, `opal_jitter()`, `opal_multistart()`, `opal_grid()`, `opal_mcmc()`, `opal_posterior()`, `opal_grid_mcmc()` and `opal_grid_draws()` work. With it #410 (false warning on weights) and, on the new engine, #411 (memory).

**Decided by the project lead:** `opal_profile()` takes readable names and natural units (`"B0"`, tonnes).

**Why:** with it a model on the new engine goes from setup to MCMC.

**What it does not do:** no residuals, plots of the fit or projections yet; checkpoints of `opal_grid_mcmc()`; the wrong start of chains with bounds (#406). `opal_phases()` and `opal_jitter()` take readable names in the next pull request.

**What changes with today's engine:** ordinary draws, profiles and grids are the same. A seed or warm-up written as 1e5 was read as 1 and is now read as written: other draws. `opal_mcmc(laplace = TRUE, metric = "unit")` keeps its draws. Sampling keeps stored profiles. A folder that cannot be written is said before the first fit.

**How checked:** two reviewers in several rounds (one with a sampler of their own, one trying to break it), three reports of Gemini, 55,104 checks.

**What could go wrong:** stored profile points are read with `opal_derived()`, not taken from the object. Parallel chains need the installed opal, not `load_all()`. Not tried: Windows, a full-length posterior of a large model.

**Docs:** help, both specifications, NEWS. No vignette changes.
