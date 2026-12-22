You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request: the branch 357-raw-inputs-osa-include of N-DucharmeBarth/opal, opened against N-DucharmeBarth-NOAA/opal `dev`. Report only; do not change the branch.

Setup (in a terminal). Use R 4.6.2 (the version opal's CI and the sandbox use).
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-357 && cd opal-review-357
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 357-raw-inputs-osa-include
  git diff origin/dev...fork/357-raw-inputs-osa-include     # the change (head a4654576, base b69f483b)
  git checkout fork/357-raw-inputs-osa-include
Read the diff in full and the code around it, plus dev/DESIGN.md §2 and §5-7 and dev/CONFIG-SPEC.md. Read the PR description on GitHub only after you have written your own findings. If R is available, run devtools::test(filter = "length-grid|osa|opal-setup|opal-baseline"), and reproduce any claim you make.

What the PR does: issues #357 and #349. (1) get_data("wcpo_bet") and get_data("opakapaka") are documented as raw inputs, with a worked example of building the bigeye model. (2) A data list without len_lower, len_upper and len_mid gets them from len_bin_start, len_bin_width and n_len in opal_obj(), opal_update(data = ) and when a stored, unbuilt object is built; a list that defines no grid is an error of class opal_data_length_grid. The adapter opal_from_legacy() uses the same function. (3) In the residual table of opal_osa(), include is TRUE only for rows that have a finite residual; reason is unchanged.

Intended design decisions (do not report them as bugs, but do report code that does not implement them):
1. No objective changes, and nothing that builds today is refused. With both edges given, len_mid is their midpoint; when the edges disagree with each other or with n_len, the list is left as it is.
2. A complete grid is never checked or changed. Reading a stored object neither changes it nor fails.
3. inst/extdata/assessment_example.rds is not refreshed: OSA results stored before 0.2.4 keep the old include until opal_osa() is run again.
4. The SDNR summary, the residuals and the plots of opal_osa() results do not change.
5. A stored fit of a list without len_mid is cleared when the same data are supplied again with opal_update(). This is stated in the PR.
6. Project principle: statistical correctness overrides computational gains unless explicitly over-ruled. Report any approximation the PR does not state.

Review areas (examples, not a checklist): other ways objects reach the changed code (legacy import, stored fits read with opal_read(), fits made from a data list, opal_from_fit(), init_from()); shape and size edge cases (one length bin, non-uniform grids, NA, integer against double, partly given grids); other readers of anything changed (summary(), print methods, plots, vignettes, saved results); tests that skip in a plain local run or on CRAN, or that would still pass if the change were reverted; Windows paths and quoting; documentation and NEWS against behaviour. Specific to this PR:
- a list that built before and is now refused, or gives another objective;
- opal_osa() with random effects, Dirichlet and Dirichlet-multinomial compositions, zero lambdas, removed fleets and zero sample sizes;
- code by users that filters on include or reason, or on is.finite(residual);
- the ?get_data example, run as written.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
