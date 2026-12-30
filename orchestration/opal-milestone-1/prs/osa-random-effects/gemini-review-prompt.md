You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one fix (issue #393) that is to go into release 0.2.4. Report only; do not change, push or comment on anything. Plan about an hour.

Use R 4.6.2, on Windows if you can. Rscript is usually not on the PATH there; look in "$LOCALAPPDATA/Programs/R" and "C:\Program Files\R". If you do not find R 4.6.2, say so.

Setup (Git Bash):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-393 && cd opal-review-393
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-024-osa-random-effects
  git checkout --detach 6d0d2710        # stop and say so if this commit is not there
  git diff a582724a...HEAD            # the change
If packages are missing, restore the project's library as .github/CONTRIBUTING.md describes. Install a582724a and the head into two separate libraries, so that you can compare them.
Read the diff in full with the code around it, and the entry on #393 in NEWS.md. Write your own findings before you read any pull request text, issue or notes. Reproduce every claim you make.

The defect: `opal_osa()` gives one-step-ahead residuals. For fits without random effects it uses exact sequential distributions. For fits with random effects it calls `RTMB::oneStepPredict()`, and since 0.1.0 the residuals of length and weight compositions were wrong there: finite and normal-looking, without a warning. The fix covers the multinomial, the Dirichlet-multinomial and the Dirichlet.

What right means: the residual of a bin is the quantile residual of its count (or proportion) given the bins before it in the same sample. Counts are randomised between the CDF just below the count and the CDF at the count. Without random effects, or with ones of nearly no variance, the distributions are the binomial (multinomial), the beta-binomial (Dirichlet-multinomial) and the beta (Dirichlet). The last bin has no residual.

Project rule: statistical correctness comes before computational gains, and an approximation must be stated.

Intended decisions (do not report them as bugs, but do say so if one is statistically wrong):
1. Multinomial counts that are not whole are rounded for these residuals, with a message, as for fits without random effects. The fit itself does not change.
2. A residual that the calculation cannot reach is blank with a reason. Exact values beyond about 8 can be blank, and values beyond about 9 are cut off there.
3. A Dirichlet bin with almost no expected share (concentration below about 1e-4) can be blank. The help does not say so yet; the sentence is being added.
4. The counts are summed over whole numbers up to the largest sample, but the sum stops where the probability is negligible (`ytol`), because summing over all of them would take many times longer. For counts this takes about 1.6 times as long as before; the Dirichlet takes about 12 times as long.
5. If the inner optimisation over the random effects fails part of the way, RTMB gives a finite wrong value. This was never seen in an opal model; it is listed for the new engine. If you can make it happen in an opal model, that is a finding.

Review areas:
1. **Exact values.** Compute the ranges yourself. Do not use opal's own helper (`.opal_composition_pit()`), its tests or its code. All three likelihoods, on fits with a random effect of nearly no variance: empty first, middle and last bins; samples of one fish; samples of thousands; samples of very different sizes in one fit; fractional counts; small expected proportions; several fisheries, with different bins; lengths and weights together; a fishery with lambda 0.
2. **A real random effect.** `opal_osa()` on a small fit with random recruitment (`rdev_y`; see `opal_example_inputs()`). If you can, check some residuals by numerical integration of your own. Do residuals of data simulated from the model have mean 0 and SD 1?
3. **Nothing else changes.** Objective, gradient, report, fits and simulated data are bit-identical between a582724a and the head. So are index residuals and the residuals of fits without random effects.
4. **Stored fits.** Files saved by a582724a and by 0.2.3 (tag v0.2.3) read with the head without a warning about the model code, on Windows, with LF and with CRLF sources. `test-model-signature.R` passes.
5. **Failure.** Where a residual cannot be computed it must be blank with a reason, never a wrong number. Does the same seed give the same residuals, and is the caller's random state restored? Is the time acceptable for a real model?
6. **Break the fix** in several ways (support, the count above the fish left, the rounding, the order of the bins) and see whether the new tests notice.
7. NEWS and help against behaviour.
8. **A second fix, not on the branch: index (CPUE) residuals of the same fits.** They are cut off for outliers: with a normal likelihood, exact values of 5, 6 and 8 come out near 3.5 to 3.9, without a warning. Reproduce this. The proposed fix is to give `ytol = 50` to the `RTMB::oneStepPredict()` call for `cpue_log_obs` in `R/opal-residuals.R`. Try it in your own copy: which values become exact, from where are they blank, do ordinary residuals stay the same, and what does it cost in time? Is there a better cure? Say plainly whether you would put it into the release.

Output: one markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each: file:line, a concrete input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean, what you did not run, and your system and R version.
