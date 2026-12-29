You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-377 && cd opal-review-377
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-377-tune-sigma-r
  git checkout --detach 981898ac
  git diff 2085bf64...981898ac     # the change
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it (R/tune-sigma-r.R is the new file; R/bias-adjustment.R holds the Methot-Taylor adjustment it uses), plus dev/ENGINE-SPEC.md R33 and R35 and what the branch changes in dev/. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "tune-sigma-r|bias-adjust|spec-301-gate|opal-gate")'
and reproduce any claim you make.

What the branch does (issue #377): a penalised fit (recruitment deviations as fixed effects) cannot estimate sigma_r; the estimate comes out far too low. `opal_tune_sigma_r(fit, method = c("update", "ss3"))` refits with sigma_r fixed until the value agrees with the deviations. "update": sigma_r^2 = var(dev) + mean(SE^2) (Methot and Taylor 2011; r4ss reports it). "ss3": the value where the slope of Stock Synthesis' objective is zero, its penalty counting log(sigma_r) sum(b) times (Methot and Wetzel 2013), with the bias adjustment b computed again at every value. It returns a fit with sigma_r fixed.

Intended (report code that does not do this, not the decision itself):
1. No estimate is a classed error with the reason, the refits and the last fit: collapse, a limit, not settled, hardly informed (approximate standard error of log(sigma_r) above 0.5), a refit that fails.
2. Under "ss3" the answer may be a point where Stock Synthesis, with b held, has no minimum: the value is returned with a classed warning.
3. When b goes back and forth between refits, the next refits go half of the way. What counts as settled is not loosened. `opal_bias_adjust()` has no such step on purpose: the effect is small, and its help says so.
4. "ss3" counts deviations fixed at a value other than 0, as Stock Synthesis does; "update" does not. Deviations fixed at 0 are out of both.
5. An answer is tested by refits about 5% below and above it. A prior on sigma_r counts under "ss3" only.
6. Fits that do not call the function are unchanged, apart from one message when a penalised fit estimates sigma_r.
7. The standard error is approximate and local, and the returned fit treats sigma_r as known. The help says so.

Look for (examples, not a checklist):
- an error in either relation or its derivative: which deviations count, weights, shared, fixed or random deviations, initial-age deviations beside recruitment deviations, blocks with different settings, b between 0 and 1;
- a value returned as an answer that is none (a maximum, a limit, one that has not settled), or a sound model that is refused;
- compare "ss3" with the source of Stock Synthesis (SS_objfunc.tpl, SS_popdyn.tpl) and "update" with r4ss::SS_output(), if you can;
- a fit that is changed besides sigma_r and b: map, bounds, priors, phases, control, metadata, random effects;
- state left behind after an error or an interruption;
- help, messages and advice that an assessor would misread or cannot act on;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
