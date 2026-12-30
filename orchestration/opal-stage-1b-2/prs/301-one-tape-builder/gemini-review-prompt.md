You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-301a && cd opal-review-301a
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 301-one-tape-builder
  git checkout --detach 03ba3807
  git diff ca85ff29...03ba3807     # the change
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md §2 and dev/ENGINE-SPEC.md section 2. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "make-tape|phase|mcmc|opal-object|attach|prior|random")'
and reproduce any claim you make.

What the branch does (first step of issue #301): the object's runtime, a phase's tape and MCMC's joint density each called `RTMB::MakeADFun()` themselves. They now call one internal function, `.opal_make_tape()`, so that the new engine can be added in one place. No result, message, error or class should change.

Intended (report code that does not do this, not the decision itself):
1. The builder of the old class, `rebuild_opal_object()`, is left as it is.
2. Prior weights (`prior_mapped_only`) come from the object's map, never from the map of the tape: a phase or MCMC changes the second.
3. `fixed_deviations` stays an argument, set only by the object's own runtime.

Look for (examples, not a checklist):
- any difference between the three tapes before and after: map, random effects, start values, `makeadfun_args` (`silent`, `inner.control`, `intern`), `simulate()` and OBS marking, `ADREPORT` and `REPORT`, TMB/RTMB configuration left changed;
- MCMC started at the fit or at the start values; MCMC with some parameters fixed; phases with random effects; phases with all of a parameter mapped off;
- arguments lost or evaluated at another time, functions that keep an old environment alive (memory);
- tests that would pass with the change reverted or with an argument swapped.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
