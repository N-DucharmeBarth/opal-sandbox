You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-301c2 && cd opal-review-301c2
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-301-grid tmp-301-c1-base
  git checkout --detach e74f125d
  git diff 82a526b7671a e74f125d     # the change; the base is dev with the rename of rdev_y, which is under another review
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md sections 2, 6 and 7, and in dev/ENGINE-SPEC.md rules R1 to R9, R48, R49 and R51. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "grid|spec-301|opal-gate|opal-compare")'
and reproduce any claim you make.

What the branch does (part of issue #301): `opal_grid()` works on the new engine (`opal_setup(cfg, engine = "event_walk")`). Its scenarios are configurations.

Intended (report code that does not do this, not the decision itself):
1. On the engine of opal 0.2.0, the default, fits and results do not change. Changed on both engines: a `directory` that cannot be written is an error before the first fit, a fit is kept with a warning when its checkpoint cannot be written, texts on damaged checkpoints and wrong scenarios, a print method.
2. Each scenario gives the same fit as its configuration set up and fitted alone. The object `x` gives control, makeadfun_args and metadata, and is no scenario itself.
3. Scenarios on the new engine are configurations only; anything else is an error before the first fit. A point of a profile as `x` is refused.
4. A scenario in which nothing is estimated is evaluated and checked, not fitted.
5. `resume = TRUE` uses a checkpoint only when model, data, settings of the fit, engine code and version of the checks are the same; the key is made without building the model.
6. `opal_compare()` names `length_grid_tails` among the rules that differ.

Known, no need to report: `opal_grid_mcmc()` and `opal_grid_draws()` do not work on the new engine yet and have no checkpoints; the grid runs one scenario after the other; #303 (outputs with standard errors) and the profiles of #301 are merged separately.

Look for (examples, not a checklist):
- a scenario that gets something of another one, or of `x`, that it should not: starts, phases, bounds, random effects, control, metadata;
- a checkpoint that is used for another model, data set, control or engine code, or a good one that is not used; stopped runs, damaged, swapped or old files, two grids in one directory;
- a user's list of scenarios that gives a wrong result or an unclear error: names, duplicates, one configuration, configurations of another engine, an imported model;
- a scenario that fails: what is kept, what is said, what the other scenarios do;
- any other difference on the default engine;
- messages that are false or whose call does not work when copied;
- code that could be simpler without another result;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
