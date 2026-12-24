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
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-299
  cd opal-review-299
  git remote add fork https://github.com/N-DucharmeBarth/opal
  git fetch fork 298-engine-records 299-engine-core
  git checkout fork/299-engine-core
  git rev-parse HEAD             # must be 6985d4535878501c50949d1a9cbd5c1c6e69f51f; stop and say so if it is not
  git diff 3069dc76...HEAD       # issue #299; 3069dc76 is part 2 of #298, that it is stacked on

If packages are missing, restore the project's library as .github/CONTRIBUTING.md describes.

Run the tests of the change (several minutes). Set NOT_CRAN, because many tests are skipped without it, and OPAL_EXTENDED_TESTS for the comparison with 0.2.0 on the largest models.

PowerShell:
  $env:NOT_CRAN = "true"; $env:OPAL_EXTENDED_TESTS = "true"
  & $rscript -e "testthat::test_local(filter = '^(engine-inputs|engine-records|engine-curves|engine-removal|engine-walk|engine-equality|spec-298-tables|spec-299-cap|spec-299-engine|form-registry|opal-setup-catalogue)$')"

Git Bash:
  NOT_CRAN=true OPAL_EXTENDED_TESTS=true "$RSCRIPT" -e "testthat::test_local(filter = '^(engine-inputs|engine-records|engine-curves|engine-removal|engine-walk|engine-equality|spec-298-tables|spec-299-cap|spec-299-engine|form-registry|opal-setup-catalogue)\$')"

Read the diff in full and reproduce any claim you make. To compare with the version before the change, make a second folder with `git worktree add ../opal-before-299 3069dc76` and load each with `pkgload::load_all()` in its own R process.

How to run the engine: `e <- opal:::.opal_engine_inputs(cfg)` makes its tables from a configuration, and `opal:::.opal_engine(e$parameters, e, keep_history = TRUE)` runs it. tests/testthat/helper-engine-inputs.R and helper-engine-walk.R have small models.

What the PR does:
* Adds the population model of the new engine: curves (R/engine-curves.R), the catch and its cap (R/engine-removal.R), and the initial state and the walk over the table of events (R/engine-walk.R). dev/ENGINE-SPEC.md sections 3.3, 4 and 5 describe them, with rules R12, R15, R22 to R29 and R53.
* The form registry (R/opal-forms.R) names the function of each form; the engine has no list of forms.
* Adds columns and options to the tables of #298: `accumulators$selectivity`, `settlement$spawning_record`, `initial_removals$source`, `options$catch_method`, `penalty_reads`, `spawning_classes`, `cap_eps`, `catch_penalty_eps`.
* opal_setup()'s checks of growth at the start values use the new curves.
* Nothing else uses the engine: models still run on the 0.2.0 engine until #301. Objective, gradient, messages and results of every model should be the same as before. There are no likelihoods yet (#300).

Intended design decisions (do not report them as bugs, but do report code that does not implement them):
1. Cap (#351): one factor per removal event scales the rates of all its fleets, so that the largest harvest rate at age, summed over fleets, stays below 1, under both presets. The sharpness (eps = 0.001) is open and belongs to #351.
2. Penalty on catch that cannot be taken: the default preset reads that same largest rate, before the cap; the legacy preset reads the sum of the fleets' rates, as 0.2.0.
3. The gradient has a kink where a second fleet takes only some of the ages that tie for the largest rate. It matters only where the cap acts.
4. Youngest age class (decided by the maintainer on 2026-12-24): under the default preset it does not count in spawning output, neither in B0 nor in the walk. The legacy preset keeps 0.2.0's rule: it counts in B0 only.
5. Catch not taken is the catch in the data minus the catch taken, per fleet and removal, listed when it is more than 1e-6 of the catch. It includes catch lost to the 1e-6 in the denominator of the harvest rate.
6. The default penalty does not see catch that is lost to that 1e-6, so a selectivity can move off all fish at no cost. Known; it goes to #351.
7. Under the legacy preset a fleet without an initial F has the 1e-8 of 0.2.0, a constant. Under the default preset it has none.
8. Stops and messages that come with #301, when opal_setup() will call them: biology that differs by partition (`.opal_engine_one_biology()`), and the youngest class as the only one that spawns, or with more than 0.1% of the spawning output (`.opal_engine_spawning_message()`). The message about catch not taken comes with #301 too. The engine itself makes no such checks (R51).
9. The engine checks lengths and names of what the functions of forms and removals return, never values, because the values may be on RTMB's tape.
10. A stock-recruit form must return `R0`, `recruits` and `equilibrium`. `B0`, `alpha` and `beta` are reported only when it returns them.
11. Selectivity functions are `f(x, par)` with `par` a vector (and `options` for a form that has some); all others are `f(x, par, options)` with `par` a list. Whether to make them the same is open (#305).
12. A form cannot be registered from a user's script yet (#305, #384). For a test, change a copy of `.opal_forms` and use `testthat::local_mocked_bindings()`, as test-engine-walk.R does.
13. Only `"harvest_rate"` runs. A removal over an interval exists in tests only.
14. The ages of growth count from 1, whatever the model's first age (#360). A biological vector with one value and no `basis` holds at every age.
15. There is one stock-recruit curve and one biology for all partitions; spawning is at the end of the step (stages 7 and 11a).

Already found and fixed (do not repeat): catch not taken reported as 0 when a fleet finds almost no fish; functions of forms that return a curve of the wrong length, which R recycled; a removal without `catch_at_age` that ran with empty compositions; the wrong biology row for a step after partitions part; first ages such as 5 / 12 of a year that missed a whole step by rounding; a snapshot without a selectivity version; stock-recruit forms that had to invent `alpha` and `beta`.

Review areas (examples, not a checklist):
1. Equations against dev/ENGINE-SPEC.md, by your own calculation. Write your own small model in plain R from the specification, without copying the engine, and compare on random models: several fleets and pulses, index and composition times within the step, initial F, deviations, partitions with shares, catch in weight and in numbers, catch that cannot be taken.
2. Equality with 0.2.0 under the legacy preset, on the four bundled models and models of your own, at the start values and with every parameter changed: numbers at age, spawning output, catch, index quantities, compositions, penalty, and the gradient of every parameter. The remaining differences should be rounding (tests/testthat/helper-engine-equality.R has the comparison).
3. AD safety. Is there a branch, a comparison or an index that depends on a value on the tape? Does a tape made at one point give the values and gradients of a new tape at a distant one, also with the cap acting, with fish almost gone, and with a high initial F? Compare gradients with central differences. Does the engine give the same with `random` deviations (Laplace)?
4. Mutations (please do these; in #298 they found the most). Break each operator on purpose, one change at a time, in a copy, and run the tests test-engine-curves.R, test-engine-removal.R, test-engine-walk.R, test-spec-299-cap.R and test-spec-299-engine.R: survival, removal, cap, penalty, ageing, settlement, spawning output, initial state, each curve, accumulators, snapshots, index quantities, history. For each change that no test notices, give the change and a test with values worked out by hand that would notice it. A comparison with 0.2.0 alone does not count. We tried 132 (the list is not in the repository; think of your own first).
5. Forms written by a user from dev/ENGINE-SPEC.md and the comment at the top of R/opal-forms.R alone, without reading the engine: a selectivity curve, natural mortality that depends on age or length, a growth curve, a stock-recruit curve, and a catch method. What did you have to guess? Then try wrong ones: is the message clear?
6. Do the expected values of the tests stand on their own? Is any taken from the code instead of worked out by hand, or calculated with the same helper as the code? The PR text lists every expected value of the specification tests that changed for catch not taken: does the last commit change anything else?
7. Changed behaviour of existing models: any configuration whose 0.2.0 inputs, messages, objective or errors differ from 3069dc76.
8. Tables: are the new columns right for shuffled rows, blocks of selectivity, several pulses, samples in steps without catch, and fleets with and without an initial F under both presets?
9. Can a fisheries scientist read R/engine-walk.R, R/engine-removal.R and R/engine-curves.R beside the specification? Which names or comments mislead? Is anything there that is not needed?
10. Sources: each new file names its sources at the top, and dev/ENGINE-SPEC.md section 14 lists the papers. Are they right (equation, year, authors), and is anything taken from elsewhere without being named?

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean, what you did not run, and on which system and R version you ran it.
