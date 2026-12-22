You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-338 && cd opal-review-338
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 338-milestone-1-cleanup
  git diff origin/dev...fork/338-milestone-1-cleanup     # issue #338 plus milestone 1 cleanup
  git checkout fork/338-milestone-1-cleanup
Read the diff in full: R/opal-validation.R, R/opal-io.R, R/opal-object.R, R/opal-fit.R, R/opal-sensitivity.R, R/opal-lifecycle.R, R/opal-forms.R, R/opal-data-weights.R, R/opal-data.R, the verbs' docs, dev/CONFIG-SPEC.md, dev/update-benchmark-baseline.R, README.Rmd, and the tests (test-cleanup-338.R and the test-spec-338-*.R files). If R is available, run devtools::test() with NOT_CRAN=true and OPAL_SOURCE_ROOT set to the checkout, and reproduce any claim you make.

What the PR does:
* Invalid catch (#338): messages split by value (NA, NaN and +Inf cannot be evaluated; -Inf is treated as no catch for the whole fleet). The opal_data_catch_invalid error now also fires on every path that evaluates the model: opal_build() (so opal_fit(), sampling, jitter, grid, opal_project()), opal_profile() and opal_read(rebuild = TRUE). Inspection keeps working on a stored object with such catch: opal_read(rebuild = FALSE), opal_update() without data, opal_diagnose(), opal_check(), opal_report(), opal_rtmb(), summary(), the plot_*() functions and project_selectivity(). The remedy printed depends on the object (opal_update(x, data = ) for opal_obj; edit, save_opal_fit(), opal_read() for a legacy fit).
* opal_diagnose(): catch cells of kind negative and negative-changes-fleet are compared with 0 in max_relative_catch_error.
* opal_read()/opal_from_fit()/opal_save(): the recovery snippet for unsupported MakeADFun arguments runs as printed, including duplicate and partially matched names, and names what it drops.
* Rename of the reserved distribution "dirichlet_multinomial_saturating" to "dirichlet_multinomial_linear" (SS3 CompError 1); "dirichlet_multinomial" is documented as the saturating form.
* New classed errors: opal_obj_index_q_length (log_cpue_q length against the engine's index count, in opal_obj() and opal_update()), opal_bounds_layout (raised when the object is built).
* opal_check() wording, the opal_read() recovery hint's model aliases, summary.opal_obj @return, opal_data() time-column docs, README quick start with newton_steps = 5L, benchmark baseline tooling (subset runs keep top-level metadata; CPU models noted), held review nits.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them): the list above, plus: no exported signature or default changes; the BLAS probe after a non-gradient estimability error with a positive definite Hessian is kept as before.

Already found and fixed by a pre-PR review (do not repeat): log_cpue_q compared with n_index instead of the engine's count; the remedy wrong for legacy fits; plots refused on stored objects; missing class docs; held nits; four nits.

Review areas (examples, not a checklist):
1. Bugs: every entry path for a stored object (0.2.0 fits, opal_from_fit(), opal_read() of files written before this PR), random effects, mapped and fixed parameters, supplied bounds, one fleet and many, sub-annual dt, catch in numbers and in weight.
2. The printed snippets and remedies: do they run exactly as printed?
3. Consistency: messages, roxygen, CONFIG-SPEC rows and NEWS text against the code; the rename everywhere.
4. Tests: each test fails with its code change reverted; no slow tests in the default tier; tests that pass for the wrong reason.
5. Forward compatibility (design questions, never blocking).

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
