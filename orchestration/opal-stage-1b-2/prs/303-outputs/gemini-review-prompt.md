You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-303 && cd opal-review-303
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-303-outputs
  git checkout --detach d2559143
  git diff a04317d4...d2559143     # the change
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md sections 2, 5.7, 6 and 7, in dev/ENGINE-SPEC.md rules R1 to R9, R25, R44, R45, R49, R51 and R62, and dev/CONFIG-SPEC.md section 5.11. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "outputs-v7|object-v7|values-v7|spec-301-object|outputs-by-name")'
and reproduce any claim you make.

What the branch does (issue #303): for a model set up with `opal_setup(cfg, engine = "event_walk")` the table `outputs` of the configuration decides which quantities get a standard error; `opal_update(fit, outputs = )` puts another table on a fitted object without fitting again; `opal_derived(fit, "outputs")` gives values and standard errors as a table. The Hessian of the fixed effects is kept with the fit, once, with a mark of its validity, a hash of its content and a key of what it was made for.

Intended (report code that does not do this, not the decision itself):
1. The default engine (0.2.0) does not change. On the new engine nothing that a fit gives changes, to the last bit; a fit with the default table takes no longer.
2. The quantities are only on the tape that `sdreport()` makes, not on that of the objective.
3. `outputs` is no part of the model's identity: it is stored in the configuration and hashed apart, and the engine's rows are made from it when a tape is made.
4. No standard error, and a message, where the rule of #388 gives none: a parameter at a bound, a Hessian that is not positive definite, more than 0.01 standard errors from the optimum. NA also for a value that is 0 or that no estimate moves.
5. Refused: `fishing_mortality_*`, `vulnerable_biomass` of a fleet, ages for other quantities than `numbers`.
6. Depletion by partition is relative to the unfished output of the same partition.
7. A stored Hessian that does not match its hash or key is made again.

Known, no need to report: with random effects the stored Hessian covers the fixed effects only; setup refuses partitions until a later step; messages name the engine's parameters until another branch is merged; `rdev_y` will be renamed.

Look for (examples, not a checklist):
- a wrong value, standard error, year, step, age, unit or target: several steps a year, `min_age`, random effects, shared, fixed and transformed parameters, several indices, partitions;
- a standard error given where it is not valid, or withheld where it is;
- a stored Hessian used for other estimates, map, random effects, data or weights; saved files of `dev`;
- any other difference in objective, gradient, inputs, time or stored form for a user who asks for nothing extra;
- messages that are false or whose call does not work when copied;
- something that later work would have to undo: projections, long tables with the columns of R44, more partitions, fishing mortality;
- code that could be simpler without another result (about 550 new lines in R/);
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
