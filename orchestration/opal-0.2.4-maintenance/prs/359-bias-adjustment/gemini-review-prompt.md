You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request: the branch 359-bias-adjustment of N-DucharmeBarth/opal, opened against N-DucharmeBarth-NOAA/opal `dev`. Report only; do not change the branch.

Setup (in a terminal). Use R 4.6.2 (the version opal's CI and the sandbox use).
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-359 && cd opal-review-359
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 359-bias-adjustment
  git diff origin/dev...fork/359-bias-adjustment     # the change (head d032b966, base 3c0a5322)
  git checkout fork/359-bias-adjustment
Read the diff in full and the code around it, plus dev/DESIGN.md §2 and §5-7 and dev/CONFIG-SPEC.md. Read the PR description on GitHub only after you have written your own findings. If R is available, run devtools::test(filter = "bias-adjustment|spec-359|spec-368|composition-no-catch|opal-setup-catalogue"), and reproduce any claim you make.

What the PR does: issues #359 and #368. (1) methot_taylor_ramp(fit) computes the recruitment bias adjustment of Methot and Taylor (2011), b = 1 - SE^2/sigma_R^2, from a penalised fit, and SS3's five-parameter ramp fitted to it. (2) opal_bias_adjust(fit) puts these values in the data and refits until they settle. (3) opal_setup() says when penalised deviations have a bias adjustment of 1; opal_fit(), opal_multistart() and opal_mcmc() warn when integrated or sampled deviations have one below 1. (4) opal_setup(), and a fit from a data list, warn about composition samples in steps where their fleet has no catch.

Intended design decisions (do not report them as bugs, but do report code that does not implement them):
1. No objective, gradient, default or stored value changes unless opal_bias_adjust() is called, and nothing that builds, fits or loads today is refused.
2. An absent init_bias_adj_a means 0 and an absent bias_adj_y means 1, as in the engine. The reset by estimation mode is issue #361.
3. Parameters strongly active at a bound are left out of the Hessian, by opal_check()'s rule. A deviation at a bound has SE NA and b = 0.
4. Both new functions refuse a fit that has not converged, has random effects, has a Hessian that is not positive definite, or whose deviations have a recruitment lambda other than 1 or a prior in data$priors.
5. opal_bias_adjust() refits once by default and says how far the adjustment is from settled (decision of the project lead). Both new functions refuse deviations shared by several steps or initial ages.
6. A fleet with no catch at all is not listed by the composition warning: it is predicted from numbers and selectivity.
7. Project principle: statistical correctness overrides computational gains unless explicitly over-ruled. Report any approximation the PR does not state.

Review areas (examples, not a checklist): other ways objects reach the changed code (legacy import, stored fits read with opal_read(), fits made from a data list, opal_from_fit(), init_from(), phased and multistart fits); shape and size edge cases (one estimated deviation, shared map levels, reordered maps, several seasons, no composition data, NA and zero sample sizes); other readers of anything changed (summary(), print methods, saved results, vignettes); tests that skip in a plain local run or on CRAN, or that would still pass if the change were reverted; Windows paths and quoting; documentation and NEWS against behaviour. Specific to this PR:
- the formula and the ramp against Methot and Taylor (2011) and SS3's definitions, and whether the iteration settles on the right point;
- a warning or message that appears when it should not, or more than once per call;
- the user's own warning handlers, errors and return values in opal_fit(), opal_multistart() and opal_mcmc(), which must be as before;
- a data list that fits today and now stops in the new composition check.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
