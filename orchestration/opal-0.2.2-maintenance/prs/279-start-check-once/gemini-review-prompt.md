You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-279 && cd opal-review-279
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 279-start-check-once
  git diff origin/dev...fork/279-start-check-once     # issue #279: two commits on dev 6e7878b (head 574dcf8, or later)
  git checkout fork/279-start-check-once
Read the diff in full (R/opal-lifecycle.R, R/opal-multistart.R, R/opal-fit.R, R/opal-io.R, tests) and the start-check code in R/opal-object.R it relies on. If R is available, run devtools::test(filter = "random-effect|makeadfun|multistart|opal-io") and reproduce any claim you make.

What the PR does: (1) a random-effect fit runs the start check once (in opal_build()); the optimiser and attach runtimes are built without re-evaluating the start (the check = FALSE mode refits use). Start checks per call: first fit 3 -> 1, two-phase fit 3 -> 1, opal_profile() with 2 values 4 -> 2, opal_jitter(fit, 2) 1 -> 0. Fits are bit-identical. (2) opal_jitter() on a fitted object derives the fixed-effect start without evaluating it. (3) opal_read() of a file saved with a forbidden makeadfun_args value (intern, ADreport, integrate, profile) names a recovery route: readRDS(), drop the entry, rebuild with opal_obj() keeping the model configuration and metadata.

Context: 0.2.1 added a start check for unfitted random-effect objects (#267: Laplace evaluation, gradient, Hessian tape, retried once); refits and stored-fit rebuilds skip it (#261). #274 (merged) adds a BLAS diagnosis to the error of a twice-failed start check.

Already found and fixed (do not repeat): the recovery example missed the model configuration and metadata; a test file's identity was not resealed; wording that jitter changes only random-effect objects.

Review areas (examples, not a checklist):
1. Bugs: any path that now reaches an unchecked start (unfitted object with a user start, opal_update(), objects built before this change, phases, profile, multistart, attach, MCMC, stored-fit rebuilds); any failure that used to be caught early and now surfaces later with a worse message; bit-identical fits.
2. Consistency: messages and retry behaviour as in 0.2.1; the read-time remedy for every forbidden entry, including abbreviated names.
3. Downstream: callers of .opal_refit_runtime() and .opal_jitter_centre(); the runtime cache.
4. Tests: each test fails without the change; no leaks (options, env vars, files).
5. Design (never blocking): should the "checked" state be explicit on the object?

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
