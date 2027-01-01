You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-312 && cd opal-review-312
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-312-draw
  git checkout --detach 494a7946
  git diff 1c0b6fcf 494a7946     # the change; 1c0b6fcf is in dev already
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus R7 and R54 to R56 of dev/ENGINE-SPEC.md. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "osa|engine-predict|gate")'
and reproduce any claim you make.

What the branch does (issue #312, first part, with #415): `opal_osa()`, `plot_osa_residuals()` and `plot_osa_sdnr()` work for a fit of the new engine. Without random effects the residuals are exact and take seconds. With random effects there are two kinds.

Intended (report code that does not do this, not the decision itself):
1. Decided by the project lead: with random effects the fast residuals are the default: one draw of the random effects from their distribution given all data (a short MCMC of the random effects alone, fixed effects at the fit), then the residuals as without random effects. Exact one-step-ahead residuals take days for large models; they stay available, also for chosen data, fleets and years.
2. The help, the message and the table say which kind it is, and that the fast ones can hide a slow change, above all in an index. Recommended as a last step: the exact residuals of the indices, last 20 years.
3. Correctness before speed: a residual that may be wrong is not shown as if it were right. It is blank with a true reason.
4. The draw is checked (R-hat, effective sample size); if its chains do not agree it runs longer, then stops with an error.
5. Counts are whole fish, rounded as the likelihood and the simulation do. Samples below one fish have no residual. The first value of a catchability that is averaged over without a prior has none: it only informs that catchability.
6. The summary shows the mean of the residuals beside their standard deviation (SDNR), with the range by chance, for an index also of the last 20 years.
7. The expected time is shown before a long run; above `max_hours` (24) opal stops and says how to go on. No result of a model changes, and the engine of 0.2.0 gives the residuals of before.

Known, no need to report: the fast residuals change with the seed; the simulations behind the choice are in the sandbox, not in the package; exact residuals of large models take days.

Look for (examples, not a checklist):
- a wrong residual: each likelihood, `lambda`, `var_adjust`, `n_cap`, `add_to_comp`, pooled or truncated tails, extra SD, creep, several catchabilities, shared ones, blocks and seasons, few fish, small theta, samples by sex, lengths and weights;
- a draw that is not from the distribution it claims: bias adjustments, deviations with weight 0 or shared, `sigma_r` estimated, a catchability averaged over, fixed random effects, starts, seeds, the state of the random number generator after the call;
- a limit or mean in the summary that is wrong, such as its range by chance when values are blank or few;
- residuals of one kind taken for the other after saving, updating outputs, or in a plot;
- an expected time that misleads; a long run that cannot be stopped or whose results are lost;
- messages or help that are false or that an assessment scientist would misread; code that could be simpler without another result; tests that would pass with the code they test changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
