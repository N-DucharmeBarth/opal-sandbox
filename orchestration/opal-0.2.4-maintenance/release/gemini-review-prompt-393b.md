You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). This is a short second look at one fix (issue #393) that is to go into release 0.2.4: only at what changed since the first review of 6d0d2710. Report only; do not change, push or comment on anything. Plan 60 to 90 minutes.

Use R 4.6.2, on Windows if you can. Rscript is usually not on the PATH there; look in "$LOCALAPPDATA/Programs/R" and "C:\Program Files\R". If you do not find R 4.6.2, say so. Use RTMB 2.0 and the TMB version of `renv.lock`, not newer ones: the first review ran RTMB 3.0, which users of this release do not have. State both versions in the report.

Setup (Git Bash):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-393b && cd opal-review-393b
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-024-osa-index
  git checkout --detach 58750fe727288927d649fd7f2c9ffcb42e7e5cca        # stop and say so if this commit is not there
  git diff 6d0d2710...HEAD            # the change
Restore the project's library as .github/CONTRIBUTING.md describes. Install 6d0d2710 and the head into two separate libraries.
Read the diff in full with the code around it, and the entries on #393 in NEWS.md. Write your own findings before you read any pull request text, issue or notes. Reproduce every claim you make.

Background: `opal_osa()` gives one-step-ahead residuals. For fits with random effects it calls `RTMB::oneStepPredict()`. The residual of a bin is the quantile residual of its count (or share) given the bins before it in the same sample; counts are randomised between the CDF just below the count and the CDF at the count.

What changed since 6d0d2710:
1. A bin that holds as many fish as the largest sample of its stream had a finite wrong residual. The sum now goes one count further.
2. `opal_osa()` stopped with an error when every residual of a stream failed. They are now blank with a reason; any other error must still stop.
3. Residuals are computed from the smaller tail, so that outliers get a value: counts up to about 36 on either side.
4. The sum over the counts is shorter (`ytol` 25, not 50). It is longer from the start where a bin and all bins after it have almost no expected share but fish are left (Dirichlet-multinomial; the bound is in the comment above `.opal_osa_predict()`). Where another count is far more probable than the observed one, the residual is computed again with a long sum.
5. Index residuals of outliers were shown near 3 to 4 whatever their size. A residual above 2 is now computed again with longer and longer walks, in steps of at most 0.3, until two agree within 1e-3. It is blank as an extreme outlier beyond about 31. This is slow on purpose: one residual of 20 can take a minute in a small model.
6. Blank residuals say why, in `reason` and in a warning.
7. `opal_globals()` lists the new internal objects; with `options(warn = 2)` a grid or profile holds back no warning.

Intended decisions (do not report them as bugs, but do say so if one is statistically wrong):
a. The index does not use `method = "cdf"`, which the first review proposed. It is exact where the random effect hardly moves the index, but wrong for ordinary residuals where the index error is small next to the random effect, because the Laplace approximation is then one of a step. With y ~ N(u, sd) and u ~ N(0, 1), an exact residual of 0.5 comes out as 0.70 for sd 0.2 and as 1.34 for sd 0.02; the method that stays gives 0.50.
b. A blank Dirichlet residual says "an extreme outlier, or a failure of the integration", because the two cannot be told apart. At a concentration of thousands with a strong random effect, an ordinary one can be blank too.
c. The Laplace approximation itself has an error, which the fit's likelihood has too. For the index it was up to about 0.02 / 0.1 / 1 at a `sigma_R` of 0.4 / 0.6 / 1, for compositions up to 0.02 / 0.04 where the logits of neighbouring bins vary with SD 1 / 2. The help and NEWS say so; after an outlier it can be larger (0.4 in one model at 0.6); it is not repaired in 0.2.4. Tell this error apart from a fault of the residual code, for example with your own Laplace approximation.
d. If the inner optimisation fails inside a sum, a finite wrong value is possible. This was reached in a small test model, never in an opal model. If you can reach it in an opal model, that is a finding.
e. Fractional multinomial counts are rounded for these residuals, with a message.
f. On a strongly curved toy mean (exp(0.3 u)), some outliers beyond about 23 are blank with the reason "non-finite residual" instead of "extreme outlier". This was not seen in opal models.

Project rule: statistical correctness comes before computational gains, and an approximation must be stated.

Review areas:
1. **Sweep, do not pick cases.** For both count likelihoods and small samples (1 to about 10 fish, 3 or 4 bins), compare EVERY possible count with your own exact range, both ends of it, for samples of equal and unequal sizes, streams of one sample, and streams with one residual. The first review found its fault at an end of the range; look for others at every end and at the seam between the short and the long sum. Include samples where one or more bins at the end, the start or the middle have almost no expected share (1e-15 to 1e-3) and still hold fish, with concentrations from 0.01 to 1000 and up to several hundred fish. The same on a grid of shares and concentrations for the Dirichlet. Do not use opal's own helper (`.opal_composition_pit()`), its tests or its code.
2. **Small observation error next to the random effect.** Index: sd 0.02, 0.2 and 0.5 against a random effect of SD 1. Compositions: thousands of fish or a high concentration with a random effect that moves the shares a lot. Compare ordinary and large residuals with your own integration, on a grid fine enough for the narrow peak. Check decision a yourself.
3. **Both tails of the index residuals** on a fine grid from -40 to 40, with a mean that is linear in the random effect and one that is curved (for example log(1 + exp(u)) with an index error of 0.02), across the switch at 2 and at each longer walk. Can an extreme observation get a first value below 2 and so keep a wrong number? Can two walks agree on a wrong value? Is "about 31" right?
4. **The error path.** Every residual of a stream fails, and the only one fails: for each likelihood and for the index. A real error still stops. Options and the caller's random state are restored; the same seed gives the same residuals. Also with another R language (`LANGUAGE=de`).
5. **Reasons.** Is each blank residual given the right reason and side, and is `failures` in the summary right?
6. **Nothing else changes** between a582724a and the head: objective, gradient, report, simulated data, residuals of fits without random effects, stored fits (tag v0.2.3 and a582724a), on Windows.
7. **Break the change** in several ways and see whether the tests notice.
8. NEWS and help against behaviour. Measure the times on the example the help names, and say on which computer.

Output: one markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each: file:line, a concrete input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean, what the sweeps covered in numbers, what you did not run, and your system with the versions of R, RTMB and TMB.
