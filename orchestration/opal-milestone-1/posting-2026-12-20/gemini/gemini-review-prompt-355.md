You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request: N-DucharmeBarth-NOAA/opal#355. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-355 && cd opal-review-355
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 350-attach-retry
  git diff origin/dev...fork/350-attach-retry     # the change (head 3dd4f8a3, base b69f483)
  git checkout fork/350-attach-retry
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md §2 and §5-7 and dev/CONFIG-SPEC.md. Read the PR description on GitHub only after you have written your own findings. If R is available, run devtools::test(filter = "attach-random-start|multistart|opal-compare|attach"), and reproduce any claim you make.

What the PR does: issue #350. opal_fit() ends with an attach that rebuilds the runtime from the configured random effects (rdev = 0, by design, #261). On large random-effect models that fresh inner optimisation can fail at the converged parameters. Now, only if the attach evaluation errors, opal_fit() retries once from the modes of the runtime it has just optimised, with a classed message (fit_attach_retry), and records it in fit$diagnostics$optimisation$attach, opal_compare(what = 'diagnostics') (attach_retried) and opal_multistart() (attach_retried per start). The public opal_attach_fit() is unchanged and never retries.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. A successful first attach is unchanged to the last bit (#261 holds); the retry happens only after an error.
2. Building the runtime is outside the retry; a construction error propagates.
3. After a retry last_par_best is path-dependent (about 1e-9 relative); this is accepted and documented.
4. Any error of the attach evaluation is retried once; a second failure reports both attempts.

Review areas (examples, not a checklist): other ways objects reach the changed code (legacy import with opal_from_legacy(), stored fits read with opal_read(), fits made from a data list, age-based selectivity); shape and size edge cases (one fleet, one season, one step, empty tables, NA); other readers of anything changed (summary(), print methods, opal_compare(), opal_multistart(), plots, vignettes); tests that skip in a plain local run or on CRAN, or that would still pass if the change were reverted; Windows paths and quoting; documentation and NEWS against behaviour. Specific to this PR:
- error classes that should not be retried, and errors that leave state behind (warnings twice, a half-built runtime, a cache);
- opal_multistart() with some starts retried and some not; opal_compare() on fits made before this change (no attach record);
- opal_read() / opal_write() of a retried fit, and opal_attach_fit() on it.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
