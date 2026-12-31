# #301 C3: review of MCMC on the new engine, brief for two reviewers

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. Report only: change no code of opal and push nothing to its repositories.

**What.** Fork `https://github.com/N-DucharmeBarth/opal`, branch `tmp-301-mcmc`, head 91f34d61 against 4802247b (`git diff 4802247b...91f34d61`). On the new engine `opal_mcmc()`, `opal_attach_mcmc()`, `opal_check(scope = "mcmc")`, `opal_posterior()`, `opal_grid_mcmc()` and `opal_grid_draws()` work; #410 (false warning on weights) and #411 (memory) with it; `opal_mcmc(laplace = TRUE, metric = "unit")` is repaired on both engines.

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md`; in this folder `brief.md`, `notes.md`, `pr-draft.md`, `issues-410-411.md`; `../301-profiles-mcmc/decisions.md`. In opal: `dev/ENGINE-SPEC.md` R1 to R9, R33, R35, R52, R55; `dev/DESIGN.md` 2, 5 to 8; `R/opal-mcmc*.R`, `R/opal-posterior.R`, the checks of draws, `.opal_walk_history()`.

## Reviewer A: are the draws right?

1. **The density.** Value and gradient of what is sampled against the joint objective, at many points, with every kind of parameter: bounds on one or both sides, deviations with and without bounds, fixed and shared elements, priors, lambda, `prior_mapped_only`, several versions, random and penalised deviations. Is the Jacobian of the bounds right? Work out a posterior yourself for a small model (integration on a grid, or a sampler of your own in plain R) and compare means, SDs and quantiles, with the Monte Carlo error.
2. **Laplace sampling** (`laplace = TRUE`): the marginal density, against integrating the deviations out by hand; what the record then holds and what the user is told.
3. **The bias adjustment:** the b sampled with, in the record, in the check and in `opal_posterior()`; the warning for b below 1; the draws of a model whose rows were changed afterwards.
4. **The check of draws:** the fast way on the tape against the plain way, for draws near and beyond the catch limit: no draw judged otherwise; NaN; draws at a bound; the largest rate; the message for few and for many bad draws.
5. **What belongs to what:** draws of another model, map, prior, data, scenario or point of a profile; attached by hand; saved and read; after `opal_update()`; order and names of columns; thinning, warm-up, chains; labels in tables.
6. The 0.2.0 engine: same draws with the same seed as `dev` for every call that worked before.
7. Tests: break the code in at least 12 places.

## Reviewer B: design, and break it

1. **Processes and memory:** parallel chains with an installed opal, with `load_all()`, another installed version, `.Rprofile`, a user's own data in the environment, an error in one chain, an interrupted run, `cores` above `chains`; the TMB option before, during and after, also in the user's session with another RTMB model.
2. **A user's way through:** fit, sample, check, posterior, plot, grid, draws of a grid: what goes wrong for a beginner; are messages plain; is what is slow said before it starts; what is lost when it stops?
3. **What comes next:** #361 (fewer estimates than steps, b by estimation mode, old draws), #303 (`303-outputs`, a2588be9: three conflicts; `opal_update(x, outputs = )` keeps draws; posterior of the rows of `outputs`), #310 (projections from draws), #311 (tables with `draw`, R44), #351 (test of the harvest cap under MCMC), #365 and #406 (scales, starts). Does something here have to be undone? Prototypes where that decides.
4. **#406:** the notes say a chain of Opakapaka starts at log B0 = 21.99 where the fit is near 9. How bad is that for a user of the default call, on both engines? Is there a small, safe repair?
5. **Simpler?** At most five cuts, each with its lines.

**How.** Set up R as `CLAUDE.md` says. Runs of a few minutes at most, at most 3 processes side by side. Rank the findings: blocking, should fix, nit, question of design; each with the input that shows it and what you ran. Say what you did not check. Write `review-a.md` or `review-b.md` in this folder on your own branch, commit and push there, and send me at most 18 lines with `send_message`. Keep the session for the check of the fixes. No model names in files or commits, apart from the attribution lines of your own instructions; no personal data of the user to any outside service.
