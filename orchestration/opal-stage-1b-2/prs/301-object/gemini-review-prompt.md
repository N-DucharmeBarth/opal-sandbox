You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-301b && cd opal-review-301b
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-301-object
  git checkout --detach 643c1c17
  git diff 96d9bf53...643c1c17     # the change
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md sections 2, 6 and 7 and dev/ENGINE-SPEC.md sections 2, 3, 4 and 11. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "object-v7|opal-gate|spec-301|opal-object|opal-setup|opal-compare|make-tape")'
and reproduce any claim you make.

What the branch does (second step of issue #301): `opal_setup(cfg, engine = "event_walk")` and `opal_obj()` make an object that runs on the new engine (model contract v7). It can be built, reported, simulated, saved and read. Its fitting and everything after a fit come with later steps: until then `.opal_gate()` (R/opal-gate.R) stops the functions that do not work on such an object. The rest is in R/opal-object-v7.R, R/opal-object.R and R/opal-setup.R.

Intended (report code that does not do this, not the decision itself):
1. The default stays the engine of 0.2.0, and nothing changes there: no result, message, error or class. Two known exceptions: `print()` and `summary()` name the engine.
2. The configuration is the source of an object of the new engine. `opal_update()` refuses what would make the two disagree; the user changes the configuration and sets the model up again.
3. An object keeps the engine's inputs. When its signature differs from the installed engine's, the inputs are made again from its configuration and compared: a warning when they are the same, error `opal_engine_inputs_changed` when not. Reading without `rebuild = TRUE` still works.
4. The signature covers the code that computes the model, so some changes of code that alter no result also give the warning.
5. Whether an object belongs to the new engine is read from its contract; a runtime carries a mark in its environment.

Known, no need to report: in the comparison of point 3, a vector that is wholly rounding of 0 (2e-16 against 0) counts as different; comments of six test files still say "until #301".

Look for (examples, not a checklist):
- any difference with the default engine before and after the branch;
- inputs, bounds, map, start values, priors or random effects that reach the new engine wrongly or in the wrong order: compare the object's objective, gradient and report with a direct call of `.opal_engine()`;
- a function that takes an object of the new engine and gives a wrong or partial answer instead of stopping, or that stops when it should work; objects given in lists, by name, or as runtimes;
- an object that was edited, saved by another version, or built with another map, that is used without an error or warning; a sound object that is refused;
- identity and signature: the same model with two hashes, two models with one, dependence on the session, locale, R version or order of calls;
- errors and advice that a user cannot act on;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
