You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change, push or comment on anything.

Use R 4.6.2 (the version opal's CI uses). On Windows Rscript is usually not on the PATH; look in "$LOCALAPPDATA/Programs/R" and "C:\Program Files\R". If you do not find R 4.6.2, say so.

Setup (Git Bash):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-379 && cd opal-review-379
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-379-review-fixes
  git checkout --detach ece867d631a85b6b5d5286a6bcda76a49df01e99        # stop and say so if this commit is not there
  git diff b2fa93c0...HEAD            # the change, issue #379
If packages are missing, restore the project's library as .github/CONTRIBUTING.md describes. Tests of the change, a few minutes (set NOT_CRAN, or many are skipped):
  NOT_CRAN=true "$RSCRIPT" -e "testthat::test_local(filter = '^(silent-changes|spec-379|opal-verbs|opal-setup-catalogue)')"
Read the diff in full with the code around it, plus dev/DESIGN.md sections 2 and 5 to 7 and the parts of dev/CONFIG-SPEC.md that the diff changes. Write your own findings before you read any pull request text or notes. Reproduce every claim you make.

What it does: opal says when it changes a model, or leaves part of one behind.
(1) `init_from()` names the fit's values that the configuration has no rows for. (2) Deviations fixed at 0 get a bias adjustment b of 0 from the verbs; `opal_setup()` reports fixed zeros that keep one. (3) A default prior moves with a new `init` given to `parameter_values()`. (4) `model = "baseline"` says when the bundled map and bounds are not used. Rules and messages are in `R/opal-silent-changes.R`.

Background: recruitment is R * exp(dev - b * sigma_R^2 / 2). b = 1 is the full lognormal adjustment, right for a deviation with its full variance; a deviation fixed at 0 has no variance, so b = 0.

Intended decisions (do not report them as bugs, but do report code that does not implement them, and say so if one biases results):
1. "Fixed" means `estimate = FALSE`. A phase hold or a random deviation is not fixed.
2. Freeing a deviation, or giving a value to one fixed at 0, turns b = 0 into 1. Any other b (a ramp) is kept. Fixing at 0 overwrites a ramp value.
3. When recruitment deviations are fixed at 0 and there are no b rows, the rows are added (absent counts as 1 in the engine). For initial ages absent counts as 0 and nothing is added.
4. `opal_from_legacy()` and `opal_setup()` never change a b or a prior; a verb called on an imported configuration does, with a message.
5. With a value other than 0 that `init_from()` puts into a fixed deviation, b comes from the fitted object. A bare list of parameters says nothing about b. The b of estimated deviations is not taken from the fit (issue #373); the help says so.
6. Priors do not move with `init_from()`.
7. No column records who wrote a prior: one set by the user that equals the default moves too.
8. A printed call runs as printed and changes nothing it does not name. Where no call can do that, the message names the rows to add.
9. Each message appears at most once per call.

Review areas (examples, not a checklist):
1. **Results.** Compare objective and gradient with `b2fa93c0` over many configurations and orders of calls. Only deviations fixed at 0 and moved default priors may differ. Check the new numbers by hand.
2. **`init_from()` round trip**: is the rebuilt model's objective the fit's, for penalised and random deviations, ramps, shared and fixed parameters, Dirichlet, Dirichlet-multinomial and multinomial fits, and models with some rows missing? Where it is not, does a message or the help say so?
3. **Run every printed call** as printed, in configurations with several fleets, indices, blocks, seasons, sub-annual steps, user bounds, phases and priors.
4. **Default priors** of every parameter and selectivity slot; units and scales; values where the old and new centre look equal; versions; two calls in a row.
5. Entry paths: `opal_config()` with every verb, `opal_from_legacy()` of the bundled models, `opal_update()`, stored objects, `opal_multistart()`, `opal_bias_adjust()`, `opal_jitter()`.
6. Messages when nothing is wrong: does a user with a normal model see one?
7. The messages themselves: true, short, and clear to an assessment scientist who does not know opal's internals. Fleet names with spaces, quotes or non-ASCII letters in printed calls.
8. Tests that skip, or would still pass if the change were reverted; assertions that became weaker.
9. Help, CONFIG-SPEC and article sentences against behaviour.

Output: one markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each: file:line, a concrete input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean, what you did not run, and your system and R version.
