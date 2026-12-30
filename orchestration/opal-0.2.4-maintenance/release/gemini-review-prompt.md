You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one release branch, opal 0.2.4. Report only; do not change, push or comment on anything.

Use R 4.6.2 (the version opal's CI uses). On Windows Rscript is usually not on the PATH; look in "$LOCALAPPDATA/Programs/R" and "C:\Program Files\R". If you do not find R 4.6.2, say so.

Setup (Git Bash):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-024 && cd opal-review-024
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork release-0.2.4
  git checkout --detach 8012cb8dd94bc9a6c2af9cd558807e67e435861a        # stop and say so if this commit is not there
  git diff 898a3853...HEAD            # the change; 898a3853 is the released 0.2.3 (origin/main)
If packages are missing, restore the project's library as .github/CONTRIBUTING.md describes. Install 0.2.3 (898a3853) and the head into two separate libraries, so that you can compare them.
Tests of the change, about 10 minutes (set NOT_CRAN, or many are skipped):
  NOT_CRAN=true "$RSCRIPT" -e "testthat::test_local(filter = '^(spec-3|bias-adjustment|length-grid|model-signature|dm-rounding|truncate-tails|simulate-random|fit-start|composition-no-catch|initial-devs|osa-residuals)')"
Read the diff in full with the code around it, and the 0.2.4 entry of NEWS.md. Write your own findings before you read any pull request text or notes. Reproduce every claim you make.

What it is: a maintenance release. It brings bug fixes from the development branch (`origin/dev`: pull requests 370, 372, 374, 382) to `main`, and three points of #338. `main` has no `opal_setup()`, `opal_config()` or `weights()`; on `dev` they exist. The fixes: `simulate()` with random deviations (#356), a note on missing `init_bias_adj_a` (#358), data lists without the length grid (#357), `include` in the `opal_osa()` table (#349), `methot_taylor_ramp()` and `opal_bias_adjust()` (#359), a warning on composition samples without catch (#368), a message on Dirichlet-multinomial rounding (#369), messages on invalid catch and recovery advice (#338), a warning when `tails = "truncate"` meets fish outside the size range (#380; on `dev` it is the branch `380-truncate-warning` of the fork, not merged yet).

The promise to users: whatever prepared, built, fitted, read or loaded with 0.2.3 still does, with the same numbers. No refusal is new. The model contract stays v6. Project rule: statistical correctness comes before computational gains, and an approximation must be stated.

Background: recruitment is R * exp(dev - b * sigma_R^2 / 2). A penalised (fixed-effect) deviation needs b = 1 - SE^2 / sigma_R^2 (Methot and Taylor 2011); an integrated or sampled one needs b = 1, or 1/m when m steps share it.

Intended decisions (do not report them as bugs, but do report code that does not implement them, and say so if one biases results):
1. Where `dev` refuses something that 0.2.3 accepted, `main` accepts it: a list without a length grid (error at the build, where 0.2.3 failed too), length vectors taken from the user's workspace (now with a warning), `-Inf` catch in a stored object (now with a warning).
2. The checksum that `opal_model()` had in 0.1.5 to 0.2.3 is accepted for stored objects, with LF and with CRLF line ends, because the results are the same.
3. `opal_bias_adjust()` refits once by default and says how far the adjustment is from settled. It refuses random effects, a recruitment lambda other than 1, a prior on the deviations, and shared deviations.
4. #368 and #380 only warn. #369 only informs; the Dirichlet-multinomial still rounds. A fishery is named when at least a quarter of its samples lose more than 5% of their fish, or a sample is left out.
5. Absent `init_bias_adj_a` still counts as 0, absent `bias_adj_y` as 1.
6. New warnings can stop scripts that turn warnings into errors. NEWS says so.
7. A penalised fit underestimates an estimated `sigma_R` (#377), and `tails = "truncate"` drops predicted but not observed fish outside the bin limits (#380). Both are old: 0.2.4 documents the first and warns about the second.
8. A legacy fit whose map fixes random deviations uses the rebuilt model only if it agrees with the caller's object, else the caller's object with a warning.

Review areas (examples, not a checklist):
1. **The promise.** Compare 0.2.3 and the head: objective, gradient, report, default fits and data lists of the bundled models and of models you make; files of every kind written by 0.2.3 and read by the head; odd or incomplete data lists; legacy fits; `opal_update()`, `opal_profile()`, `opal_grid()` with `resume = TRUE`, `opal_multistart()`, the user's own optimiser with `opal_attach_fit()`.
2. **Windows.** If you run on Windows, this matters most, because nobody has tried it: does a fit saved by 0.2.3 on Windows read without a warning about the model code, and does `test-model-signature.R` pass? Files with CRLF and with LF line ends.
3. **Leftovers of `dev`.** Any message, help page, test or error path that names or calls something `main` does not have. Raise each new message at least once.
4. **`methot_taylor_ramp()` and `opal_bias_adjust()`**: the formula, the ramp, the refusals, and one real use on the opakapaka example.
5. **`simulate()`** with random, fixed, shared and mapped-off deviations: do the draws have the stated distribution, and do the observations follow them?
6. **The messages of #369 and #380**: check their figures by your own calculation, and follow each way out exactly as printed, for lengths and weights, with one and with several fisheries.
7. **Warnings**: does each come once per call, only when it is true, and never for a normal model?
8. **NEWS and help** against behaviour, sentence by sentence, as a user of 0.2.3 reads them. Version numbers in DESCRIPTION, NEWS and README.
9. Tests that skip, or would still pass if the change were reverted.

Output: one markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each: file:line, a concrete input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean, what you did not run, and your system and R version.
