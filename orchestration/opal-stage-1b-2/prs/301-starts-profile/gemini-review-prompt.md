You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-301c1 && cd opal-review-301c1
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-301-starts-profile tmp-301-c1-base
  git checkout --detach 36caeebe
  git diff 82a526b7671a 36caeebe     # the change; the base is dev with the rename of rdev_y, which is under another review
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md sections 2, 6 and 7, and in dev/ENGINE-SPEC.md rules R1 to R9, R33, R35, R48, R49 and R51. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "profile|multistart|sensitivity|spec-301|opal-gate")'
and reproduce any claim you make.

What the branch does (part of issue #301): on the new engine (`opal_setup(cfg, engine = "event_walk")`) `opal_jitter()`, `opal_multistart()`, `opal_profile()` and `plot_opal_profile()` work.

Intended (report code that does not do this, not the decision itself):
1. Nothing changes on the engine of opal 0.2.0, the default.
2. On the new engine `opal_profile()` takes the names of `opal_estimates()` ("B0", "recruitment_deviation[2003]", "a:l50") and values in its units; table, plot and print show the same. An engine name ("log_B0") is an error that gives the readable one. Decided by the project lead.
3. An element that a profile holds keeps its prior, its density and its bias adjustment: the objective at the estimate is that of the fit.
4. A point of a profile is stored without the configuration and the engine's inputs, which are those of the fit; it records what is held (`pinned`), inside its identity. `opal_derived()` gives whole objects.
5. A fit whose engine inputs have changed since (another version of the engine) is refused before the first point.
6. Under the legacy preset the results equal those of the 0.2.0 engine, except where that engine stops at a worse optimum.

Known, no need to report: points of large models can fail opal_check() on both engines; `opal_phases()` and `opal_jitter()` still take engine names; #361 will let one deviation stand for several years; #303 (outputs with standard errors) is merged separately.

Look for (examples, not a checklist):
- a value held that is not the value given: units, log and logit scales, rates and ages with several steps a year, selectivity, shared and fixed elements, versions and partitions, rows in another order;
- a table, plot or print that names another element or another unit;
- a point with the wrong configuration, inputs or identity: two profiles in one object, a profile of a point, a renamed result, a fit changed afterwards, files read and saved again;
- a user's input that gives a wrong result, or an unclear error;
- any difference on the default engine;
- messages that are false or whose call does not work when copied;
- code that could be simpler without another result;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
