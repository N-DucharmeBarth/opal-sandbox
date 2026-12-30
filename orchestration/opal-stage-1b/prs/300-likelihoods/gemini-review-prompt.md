You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Use R 4.6.2 (the version opal's CI and the sandbox use). On Windows, Rscript is usually not on the PATH; it is normally in C:\Program Files\R\R-4.6.2\bin. Find it first.

PowerShell:
  $rscript = "C:\Program Files\R\R-4.6.2\bin\Rscript.exe"
  if (-not (Test-Path $rscript)) { $rscript = (Get-ChildItem "C:\Program Files\R", "$env:LOCALAPPDATA\Programs\R" -Recurse -Filter Rscript.exe -ErrorAction SilentlyContinue | Where-Object FullName -like "*R-4.6.2*" | Select-Object -First 1).FullName }
  & $rscript --version

Git Bash:
  RSCRIPT="/c/Program Files/R/R-4.6.2/bin/Rscript.exe"
  [ -x "$RSCRIPT" ] || RSCRIPT="$(find "/c/Program Files/R" "$LOCALAPPDATA/Programs/R" -path '*R-4.6.2*' -name Rscript.exe 2>/dev/null | head -n 1)"
  "$RSCRIPT" --version

If neither finds R 4.6.2, say so in the report instead of using another version silently.

Setup (the same in both shells):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-300
  cd opal-review-300
  git remote add fork https://github.com/N-DucharmeBarth/opal
  git fetch fork 299-engine-core 300-likelihoods
  git checkout fork/300-likelihoods
  git rev-parse HEAD             # must be 3db7469eb2d0844f46ff7efc0d9e429d532dff19; stop and say so if it is not
  git diff 38afc87e...HEAD       # issue #300; 38afc87e is #299 (PR 414), that it is stacked on

If packages are missing, restore the project's library as .github/CONTRIBUTING.md describes. Say in the report which versions of TMB and RTMB you used.

Run the tests of the change (several minutes). Set NOT_CRAN, because many tests are skipped without it, and OPAL_EXTENDED_TESTS for the longer cases.

PowerShell:
  $env:NOT_CRAN = "true"; $env:OPAL_EXTENDED_TESTS = "true"
  & $rscript -e "testthat::test_local(filter = '^(engine-likelihood|engine-objective|engine-predict|engine-inputs|engine-records|engine-walk|spec-300-likelihoods|spec-298-tables|opal-setup|opal-setup-catalogue)$')"

Git Bash:
  NOT_CRAN=true OPAL_EXTENDED_TESTS=true "$RSCRIPT" -e "testthat::test_local(filter = '^(engine-likelihood|engine-objective|engine-predict|engine-inputs|engine-records|engine-walk|spec-300-likelihoods|spec-298-tables|opal-setup|opal-setup-catalogue)\$')"

Read the diff in full and reproduce any claim you make. To compare with the version before the change, make a second folder with `git worktree add ../opal-before-300 38afc87e` and load each with `pkgload::load_all()` in its own R process.

How to run it: `e <- opal:::.opal_engine_inputs(cfg)` makes the engine's tables from a configuration, `o <- opal:::.opal_engine_object(e, opal:::.opal_engine_objective, e$parameters)` the model (`o$fn()`, `o$gr()`, `o$report()`, `o$simulate()`). `.opal_engine_composition_residuals()` and `.opal_index_residuals()` give residuals. tests/testthat/helper-engine-inputs.R, test-engine-objective.R (`objective_config()`) and helper-spec-300.R have small models.

What the PR does:
* R/engine-likelihood.R: one function per composition likelihood (multinomial, Dirichlet-multinomial, Dirichlet) that fits, simulates and gives residuals; R/engine-objective.R: index, deviations, priors, penalty and the sum of seven weighted terms; R/engine-predict.R: residuals of models with random effects by RTMB's oneStepPredict(). dev/ENGINE-SPEC.md section 6 describes them (R7, R30 to R35, R54 to R57).
* The prior of a value that several elements share counts once under the default preset (R57); this changes tables of #298.
* One new error of `opal_setup()` that reaches users now: `setup_dirichlet_zero`, a Dirichlet sample with an empty bin and `add_to_comp = 0` (the objective was infinite).
* Nothing else uses it: models still run on the 0.2.0 engine until #301.

Intended design decisions (do not report them as bugs, but do report code that does not implement them):
1. The legacy preset reproduces 0.2.0. The default preset differs on purpose: Dirichlet-multinomial on unrounded data; the constant `add_to_comp` added to predicted proportions and not to numbers; shared priors counted once.
2. The Dirichlet-multinomial is the saturating form: concentration theta, not theta times n.
3. Simulated samples have a whole number of fish; a fractional n is rounded up or down at random. A multinomial or Dirichlet-multinomial sample below one fish has no residual, with one message.
4. Simulated data and residuals follow the lambdas only where the weighted term is a known distribution (normal, multinomial); elsewhere a warning.
5. Residuals with random effects use TMB's own integration, not a sum of opal's own. They have the error of the Laplace approximation, which is documented, not corrected. An evaluation that fails must give a blank with a reason, never a number.
6. TMB ends its walk at a NaN without a message (https://github.com/kaskr/adcomp/issues/428). opal reads what `tmbprofile()` prints when its `trace` is above 1, tests once per session that the text is as expected, and gives no such residuals if it is not. A workaround until TMB warns.
7. Index residuals with random effects: two walks with fixed steps (half and a quarter of the index SD) must agree within 0.01, else the steps are halved, at last a blank. RTMB's own steps were too wide where the density bends (2.57 for an exact 0).
8. Known and accepted: Dirichlet residuals with random effects above 1 in size are calculated on two scales and are blank where these differ, which also blanks some right values beyond about 4; one far outlier in 1,474 extreme cases is still wrong (25.1 where 16.8 is exact); a wrong but finite minimum of the inner optimisation is not seen; some blanks for an index of recruits at a `sigma_R` of 1.
9. Held back until #301: the error `setup_share_conflict`, the message `setup_dirichlet_empty`, and everything that needs fits. `opal_osa()` itself comes with #312.
10. A random deviation cannot be simulated when it shares its value (#361) or has a prior; `simulate()` stops.

Already found and fixed (do not repeat): two indices that share a catchability version were centred together; Dirichlet with an empty bin and no constant; residuals of a model without compositions; the steps of index residuals; narrow Dirichlet peaks missed by `integrate()`; a chosen fleet's residuals that ignored the bins between.

Review areas (examples, not a checklist):
1. The likelihoods against dev/ENGINE-SPEC.md by your own calculation: write your own objective in plain R from the specification, without copying the code, and compare on random models: all distributions side by side, length and weight samples, rebinning, several samples in a step, constants, lambdas, `use = FALSE`, index creep, tau, centred and absolute catchability, versions shared by fleets, shared and fixed deviations, bias adjustment, all prior distributions.
2. Equality with 0.2.0 under the legacy preset, on the four bundled models and models of your own: each term, the sum, and the gradient of every parameter.
3. Simulation: means, variances and correlations against theory for each likelihood; what `simulate()` returns can be put back in as data; the same seed gives the same data.
4. Residuals without random effects: standard normal under the right model (many simulated samples, also with few fish, empty bins, and small and large theta); right for a chosen fleet or year; the last bin.
5. Residuals with random effects, by your own numerical integration over the random effects on small models: ordinary values, outliers, several observations, all four likelihoods. Please try hard to get a finite, ordinary-looking and wrong residual, and a good one that is blank: this is where the last three errors were found. On Windows and with your versions of TMB and RTMB: does the check of the printed steps work, and does it say so if not?
6. AD safety: does a tape made at one point give the values and gradients of a new tape at a distant one, also with theta very small or large, proportions near 0 and n = 0? Compare gradients with central differences.
7. Mutations (they found the most in earlier reviews). Break the code on purpose, one change at a time, in a copy, and run test-engine-likelihood.R, test-engine-objective.R, test-engine-predict.R and test-spec-300-likelihoods.R. For each change that no test notices, give the change and a test with values worked out by hand that would notice it. A comparison with 0.2.0 alone does not count. We tried over 200; think of your own first.
8. Do the expected values of the tests stand on their own, or is any taken from the code?
9. Changed behaviour of existing models: any configuration whose messages, inputs, objective or errors differ from 38afc87e, apart from `setup_dirichlet_zero`. Does that error stop any model that has a finite objective today?
10. Can a fisheries scientist read the three new files beside the specification? Which names or comments mislead? Is anything there that is not needed?
11. Sources: are the papers named at the top of each file right (equation, year, authors), and is anything taken from elsewhere without being named?

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean, what you did not run, and on which system, R, TMB and RTMB versions you ran it.
