You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one small branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-301names && cd opal-review-301names
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-301-parameter-names 301-profiles-grid-mcmc
  git checkout --detach 93e6e44e
  git diff f45de1b1 93e6e44e     # the change; f45de1b1 is another pull request, not under review
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md section 2, rules R33 and R48 of dev/ENGINE-SPEC.md and section 5.12 of dev/CONFIG-SPEC.md. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "parameter-names|profile|names-v7|phases|spec-301")'
and reproduce any claim you make.

What the branch does (part of issue #301): on the new engine (`opal_setup(cfg, engine = "event_walk")`) `opal_profile()`, `opal_phases()` and `opal_jitter()` take and show readable names of parameters ("B0", "recruitment_deviation[2003]", "a:l50") by default, and internal ones ("log_B0", "rdev_est") with `names = "internal"`. `opal_parameter_names()` and a help page map one to the other.

Intended (report code that does not do this, not the decision itself):
1. The project lead decided: readable by default, internal as an option, in what is given and in what is shown. A name and its number always belong together: internal names go with values on the engine's scale.
2. A stored profile can be shown either way without a new one.
3. `scale` of `opal_jitter()` and its starts are on the engine's scale in both cases.
4. The list that `opal_phases()` returns keeps internal names and only prints readable ones (class `opal_phases`); an object stores the plain list.
5. With internal names an element of a vector is given by `element`, its place in the vector; "rdev_est[3]" as one string is an error, because `opal_estimates()$engine_name` counts estimates and not elements.
6. On the engine of opal 0.2.0 the three functions keep their internal names, and nothing changes there; `names = "readable"` given there is an error.
7. The help page is made from the same table as the function.
8. No result changes.

Look for (examples, not a checklist):
- another element held, phased or jittered than the one named, or a number on the wrong scale: several steps a year, shared, fixed and random values, versions and partitions, selectivity at length and at age, which share one internal vector;
- a wrong or misleading row in the table: meaning (for an assessment scientist), unit, scale, internal name of either engine, place;
- a table, plot, print or message that mixes the two forms;
- scripts that use the result of `opal_phases()` as a list;
- messages that are false or whose call does not work when copied;
- code that could be simpler without another result;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
