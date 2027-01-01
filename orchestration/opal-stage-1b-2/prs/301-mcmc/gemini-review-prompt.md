You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-301c3 && cd opal-review-301c3
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-301-mcmc
  git checkout --detach ea1e15b6
  git diff 4802247b 91f34d61     # the change, first part
  git diff fa675e97 ea1e15b6     # the change, second part (fixes after two reviews)
Between the two, three other branches were merged in (profiles, grids, outputs with standard errors); they are under reviews of their own. Judge the code as it stands at ea1e15b6.
Use R 4.6.2 (the version opal's CI and the sandbox use) with SparseNUTS and StanEstimators as in renv.lock.
Read the diffs in full and the code around them, plus dev/DESIGN.md sections 2, 6 and 7, and in dev/ENGINE-SPEC.md rules R1 to R9, R33, R35, R44, R45, R52, R55 and R62. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "mcmc|posterior|spec-301|opal-gate")'
and reproduce any claim you make.

What the branch does (part of issue #301, with #410 and #411): on the new engine (`opal_setup(cfg, engine = "event_walk")`) `opal_mcmc()`, `opal_attach_mcmc()`, `opal_check(scope = "mcmc")`, `opal_posterior()`, `opal_grid_mcmc()` and `opal_grid_draws()` work.

Intended (report code that does not do this, not the decision itself):
1. What is sampled is the joint density of the model with its bounds: fixed effects have theirs, deviations none. With `laplace = TRUE` it is the marginal density of the fixed effects; only `metric = "unit"` is accepted when a bound is finite.
2. Draws belong to one model (`target_id`) and carry the bias adjustment they were sampled with; every later evaluation of a draw uses that one. Draws of another model, or of the other engine, are refused.
3. The check of the draws walks the model for each draw, on a tape; a draw that fails there is judged again in plain numbers. No draw is left out.
4. `opal_posterior()` on the new engine summarises the rows of the table `outputs`, with the columns of ENGINE-SPEC R44.
5. Sampling keeps the stored analyses of the fit (profiles, outputs) and drops those of the previous draws, on both engines.
6. Parallel chains load the installed opal; when the loaded opal is another one, opal stops before sampling.
7. The memory option of TMB is set for the Hessian of the random effects around each evaluation and put back, also after an error (#411, new engine only).
8. On the engine of opal 0.2.0, the default, the draws are those of before with the same seed. Changed there: a seed or a count such as 1e5 is read as written (before: a seed of 1), `laplace = TRUE, metric = "unit"` keeps its draws, the warning on weights comes only for weights that act (#410), texts, and point 5.

Known, no need to report: with bounds the chains start in the wrong place and need the warm-up to come back (#406, a fault of StanEstimators); with `laplace = TRUE` the deviations are not in the draws, so the check of the biology is "not checked" and the whole check says "failed"; `opal_grid_mcmc()` has no checkpoints; #361 will change the bias adjustment by estimation mode.

Look for (examples, not a checklist):
- a density that is not the intended one: bounds, transformations, priors, weights, fixed and shared elements, several versions of a curve, random and penalised deviations;
- a draw, a year, a unit, a name or a quantity in the wrong place; draws judged wrongly near the catch limit; a wrong bias adjustment;
- draws accepted for a model that is not theirs, after `opal_update()`, saving and reading, or in a grid;
- a failing or interrupted chain that leaves a wrong or half state, in the object or in TMB's settings;
- any other difference on the default engine;
- messages that are false or whose call does not work when copied;
- code that could be simpler without another result;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
