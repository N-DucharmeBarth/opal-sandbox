You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request: N-DucharmeBarth-NOAA/opal#354. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-354 && cd opal-review-354
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 347-setup-start-messages
  git diff origin/dev...fork/347-setup-start-messages     # the change (head c32965f4, base b69f483)
  git checkout fork/347-setup-start-messages
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md §2 and §5-7 and dev/CONFIG-SPEC.md. Read the PR description on GitHub only after you have written your own findings. If R is available, run devtools::test(filter = "setup-start-messages|opal-setup|selectivity-units|random-effect-validation|runtime-cache"), and reproduce any claim you make.

What the PR does: issue #347. Setup and start messages that replication meets. (1) A non-finite fixed-effects start names its cause: the non-finite likelihood and penalty terms, the first step (by the calendar) where the fleets' harvest rates together exceed 1, and the B0 start with its origin; opal_diagnose() reports it. (2) Several composition samples of one fleet in one step are a setup error (setup_composition_samples) naming the steps. (3) Message fixes: setup_composition_n tests the effective n after n_cap and var_adjust; the Dirichlet-multinomial integerisation message only for that distribution; the selectivity width message no longer repeated. (4) parameter_values() and priors() take years = and step_in_year = for step-indexed rows. (5) Seasons within a step stay refused. Also documents #352 (composition floor added in number units) in roxygen and CONFIG-SPEC, with no code change.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. No change to any objective or to the engine; only messages, validation and two verb arguments.
2. Several samples of different sexes in one step are left to the sex-stage message, not summed.
3. index stays the model step; years alone matches every step of the year; years and index together are an error.
4. Seasons within a step are out of scope for stage 1a (decision 2026-12-18).
5. The #352 floor behaviour is documented now and fixed in stage 1b.

Review areas (examples, not a checklist): other ways objects reach the changed code (legacy import with opal_from_legacy(), stored fits read with opal_read(), fits made from a data list, age-based selectivity); shape and size edge cases (one fleet, one season, one step, empty tables, NA); other readers of anything changed (summary(), print methods, opal_compare(), opal_multistart(), plots, vignettes); tests that skip in a plain local run or on CRAN, or that would still pass if the change were reverted; Windows paths and quoting; documentation and NEWS against behaviour. Specific to this PR:
- the non-finite-start diagnosis on models whose start fails for other reasons (NaN in a prior, a zero index, a bad B0), and with random effects;
- the step naming on models with one season, several seasons, and a dt other than 1;
- years / step_in_year on parameters that are not step-indexed, out-of-range years, and recruitment deviation maps other than per_step.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
