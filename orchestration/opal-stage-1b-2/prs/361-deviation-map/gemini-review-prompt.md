You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-361 && cd opal-review-361
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-361-bias-adjustment 301-profiles-grid-mcmc
  git checkout --detach f7174240
  git diff f45de1b1 f7174240     # the change; f45de1b1 is pull request 441, not under review
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md sections 5 to 7, rules R33 to R36 of dev/ENGINE-SPEC.md and sections 5.3 and 5.12 of dev/CONFIG-SPEC.md. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "deviation|bias-adjustment|init-from|tune-sigma|compare-v7")'
and reproduce any claim you make.

What the branch does (issues #361, #373), for models set up with `opal_setup(cfg, engine = "event_walk")`: recruitment deviations by step, by year, fixed and shared; the penalty counts each estimate once (default preset); `simulate()` with them; the bias adjustment b that suits the way of estimating; `opal_bias_adjust()`, `methot_taylor_ramp()` and `opal_tune_sigma_r()` on that engine. And on both engines: `init_from(fixed = "keep" / "replace")`.

Intended (report code that does not do this, not the decision itself):
1. Default preset: a fixed deviation has no penalty and, at 0, no adjustment; a shared one is counted once. Legacy preset: every step counts, as in 0.2.0.
2. Random and sampled deviations have the full adjustment, a ramp is for penalised fits only. Laplace fits and MCMC of models with a ramp change by this (B0 +4.4% on Opakapaka, +7.8% on io_yft).
3. The adjustment follows a weight (lambda) on the deviations, decided by the project lead: b = 1 / (lambda * count + (sigma_r / s)^2) for random and sampled ones, s the SD of a normal prior of their own. Setup says what a weight means.
4. Penalised fits: the formula of Methot and Taylor (2011) with the variance that the penalty gives the deviation.
5. `init_from()` keeps the fixed values of the configuration by default (project lead), says which differ, and takes those of the fit with `fixed = "replace"`. It takes b only from a penalised fit into a penalised configuration, and keeps the whole adjustment of the configuration when any of its values is other than 0 and 1.
6. Without any of this, models are identical to the last bit, but for the constant of fixed deviations under the default preset.

Look for (examples, not a checklist):
- a deviation counted twice or not at all; a wrong b: shares across blocks or years, several settlements in a step, spread initial ages, weights, both presets, estimated `sigma_r`, phases;
- the sampled density and the density that evaluates the draws later: the same b? also after saving and reading;
- `simulate()`: SD, mean on the curve, fixed values kept;
- a fixed or estimated value that `init_from()` changes, loses or puts on another year without a message;
- an adjusted or tuned model whose configuration, set up again, is another model;
- messages that are false or whose call does not work when copied;
- code that could be simpler without another result;
- tests that would pass with the code they test reverted or changed.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
