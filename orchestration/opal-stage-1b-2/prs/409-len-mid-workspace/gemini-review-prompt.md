You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-409 && cd opal-review-409
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 409-len-mid-workspace
  git checkout --detach bc6ecfb2
  git diff ca85ff29...bc6ecfb2     # the change
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md §2 and the data-list part of dev/CONFIG-SPEC.md. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "length-grid|opal-object|lifecycle|opal-io|weight|selectivity")'
and reproduce any claim you make.

What the branch does (issue #409): a data list without `len_mid`, whose bin midpoints cannot be worked out from `len_lower`, `len_upper` and `n_len`, was accepted. If the user's workspace had a variable called `len_mid`, the model read that one without a message and gave a wrong objective. `opal_obj()`, `opal_update(data = )`, `rebuild_opal_object()` for older saved fits, and every function that builds the model of an `opal_obj` now stop with the classed error `opal_data_length_grid`, but only when the model needs the midpoints: weight at age without a `weight` vector, or a fleet with selectivity at length.

Intended (report code that does not do this, not the decision itself):
1. A model that reads no lengths still builds without the grid.
2. A list whose grid can be worked out is filled in, also for an older saved fit.
3. The old call `opal_fit(data, obj, opt)`, with a model the user built, does not check its list.
4. Other missing fields of a data list can come from the workspace in the same way. Known; a separate issue.

Already found and fixed: sound older saved fits were refused by an earlier version of the fix.

Look for (examples, not a checklist):
- a list that is refused now but gave a right result before; old saved fits from 0.1.x and 0.2.x, legacy `opal_fit` objects, lists edited by hand;
- a way to build, rebuild, simulate from, sample or profile a model that still reaches a missing `len_mid`;
- `n_len` as NA, text, a vector, or in disagreement with the edges; weight at length; age selectivity; season arrays;
- partial matching with `$` on list names, and names that differ only slightly;
- tests that would pass with the change reverted.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
