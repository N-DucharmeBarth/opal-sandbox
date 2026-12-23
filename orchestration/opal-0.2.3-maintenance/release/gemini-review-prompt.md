You are an independent reviewer for a maintenance release of the R package opal (fisheries stock assessment, RTMB). Review one release branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-023 && cd opal-review-023
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork release-0.2.3 && git fetch origin dev
  git diff origin/main...fork/release-0.2.3      # release 0.2.3 on main b9c12b4 (v0.2.2), head b3f880a
  git log --oneline origin/main..fork/release-0.2.3
  git diff 80a27ec 5911102                        # the same two PRs as merged on dev (PR 330, PR 331)
If R is available, run the full suite with NOT_CRAN=true (devtools::test()) on the release branch and reproduce any claim you make.

What the release is: main (0.2.2) plus PR 330 (#322, invalid observed catch reported by cell, classed error opal_data_catch_invalid for NA/NaN/+-Inf catch) and PR 331 (#328, accurate failure-path messages of opal_check(), opal_read(), opal_mcmc()), cherry-picked with -m 1 -x; one release-only commit (45c3bfa); the release commit (version, NEWS, README); a NEWS wording commit from the release review (b3f880a). The PR text (release-pr-draft) lists the release-only changes.

Intended design decisions (do not report as bugs; do report code that does not implement them):
1. No stage 1a code in 0.2.3 (opal_setup, opal_config, parameter_values, R/conditions.R, dev/CONFIG-SPEC.md, PR 324's new opal_baseline and opal_baseline_bounds). main's opal_baseline still holds MFCL's -1 at fleet 12, step 265, so it warns.
2. The opal_data_catch_invalid condition is built by hand on main with the same class vector, id, call and message as dev's .opal_abort().
3. R/opal-io.R is dev's file (PR 331 plus the #321 bundled-alias guard eb25e1d); on 0.2.x it only drops a non-bundled model label from the recovery example.
4. Model contract v6 unchanged; fits saved with 0.2.0-0.2.2 read and refit identically.
5. Validation version stays opal_validation_v3; old records keep their result until opal_check() is re-run.

Already found and fixed (do not repeat): NEWS claimed nothing that worked is newly rejected (-Inf was accepted on 0.2.2); undocumented opal-io.R provenance.

Review areas:
1. Cherry-pick fidelity: every difference between the release diff and the dev PRs is a justified release-only change; nothing dev-only leaks.
2. Bugs on main's code paths: the changed paths with random effects (random = "log_cpue_q"), after opal_update(), with supplied map/bounds/parameters, on bundled models (opal_baseline, opakapaka, wcpo_bet, io_yft); 0.2.2-saved fits; MCMC fits; opal_read() of legacy files.
3. NEWS 0.2.3: every claim true on this branch; version strings.
4. Tests: release-only test changes keep their strength; no weakened assertions.
5. The planned main-into-dev merge: conflicts only in R/get-data.R, R/opal-validation.R and test-biological-validation.R.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, verified or plausible, and a suggested fix. End with what you checked and found clean.
