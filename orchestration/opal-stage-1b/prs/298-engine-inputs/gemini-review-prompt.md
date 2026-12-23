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
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-298
  cd opal-review-298
  git remote add fork https://github.com/N-DucharmeBarth/opal
  git fetch fork 298-engine-inputs
  git checkout fork/298-engine-inputs
  git rev-parse HEAD             # must be fb360819; stop and say so if it is not
  git diff 59bd47ab...HEAD       # issue #298, part 1; 59bd47ab is the dev it starts from

If packages are missing, restore the project's library as .github/CONTRIBUTING.md describes.

Run the tests of the change (a few minutes). Set NOT_CRAN, because the tests that build configurations are skipped without it.

PowerShell:
  $env:NOT_CRAN = "true"
  & $rscript -e "testthat::test_local(filter = '^(engine-inputs|spec-298-state|length-grid|opal-setup|opal-setup-catalogue|opal-config|opal-legacy)$')"

Git Bash:
  NOT_CRAN=true "$RSCRIPT" -e "testthat::test_local(filter = '^(engine-inputs|spec-298-state|length-grid|opal-setup|opal-setup-catalogue|opal-config|opal-legacy)\$')"

Read the diff in full and reproduce any claim you make. To compare behaviour with the version before the change, make a second folder with `git worktree add ../opal-before-298 59bd47ab` and load each with `pkgload::load_all()` in its own R process.

What the PR does:
* `.opal_engine_inputs()` (new file R/engine-inputs.R) turns a configuration into the tables of the new engine: partitions, length bins, versions, biology, parameters with map, bounds, priors and phases, initial state, options. dev/ENGINE-SPEC.md section 3 describes them. Events, catch and observations come in part 2.
* `opal_setup()` calls it for every configuration, so that errors come at setup. It does not store the result.
* A model needs length bins only when something in it is at length. Such a model without bins, and one with biology vectors at length on a grid with as many bins as age classes, pass setup with `inputs` NULL; `opal_obj()` stops with the reason.
* Setup reports growth settings that the growth curves cannot take.
* Shared helpers are faster: `.opal_catch_steps()` and the unit conversions.
* Models still run on the 0.2.0 engine. Engine inputs, messages, objective and gradient of every model that ran before should be the same, except where K multipliers were read at the wrong ages (decision 12).

Intended design decisions (do not report them as bugs, but do report code that does not implement them):
1. `setup$engine_inputs` does not exist before #301; use `opal:::.opal_engine_inputs(setup$config)`.
2. The tables are sorted by name, so the order of rows in the configuration changes nothing.
3. A mirrored selectivity version is held once. `par_sel` is a vector, not a fleets x 6 matrix.
4. Growth counts its ages from 1 whatever `min_age` is, as in 0.2.0 (#360).
5. Cessation growth with a reference age between age classes is an error.
6. Priors have one row per element; whether a shared value has one prior is #300.
7. `biology()` and `opal_config()` still refuse vectors at length when bins equal age classes.
8. A growth reference age within 1e-8 of a whole number of steps is that number.
9. `catchability_unit` is "centred" until #302.
10. The `index` of a K multiplier counts from the model's first age (`min_age`), the ages of growth from one step.
11. When `inputs` is NULL, catch without `timing` rows passes setup. Part 2 reports it. The warning about `tails = "truncate"` is not given then either.
12. Intended change of results, in its own (last) commit: the 0.2.0 adapter cut the decimals off `min_age / dt`, which can be just below a whole number, and so used the wrong K multipliers or put them one age too low (0.9, 1.1, 1.2 read as 0.9, 0.9, 1.1 with `min_age` 5/12 years by months). It now rounds. This changes only models with K multipliers, steps of 1, 2 or 4 months and a `min_age` of certain numbers of steps, such as 5, 7 or 10, also imported models that are then changed with a verb. Do check that no other model changes (objective within 2e-13), and that every affected model is now right.
13. `random` and `mode` of `.opal_engine_map_constants()` are not used before #361.

Already found and fixed (do not repeat): K multipliers one age class too late when `min_age` is 0; a fleet without selectivity that passed setup in a model without length bins; unused versions counted as vectors at length.

Review areas (examples, not a checklist):
1. Changed behaviour: any configuration whose engine inputs, messages, objective or errors differ from 59bd47ab, apart from the changes above. Try split catch rows, several pulses, missing timing, mixed units, dt = 0.25 and 1/12.
2. Wrong tables: values, map, bounds, priors or phases that differ from `setup$inputs`. Try mirrors, shares within and across versions, age selectivity, all growth forms, K multipliers, prior_mapped_only, random effects, and tables with shuffled rows.
3. Below setup (call the builder directly): versions that change by step, several partitions, missing optional rows.
4. A model that needs length bins but passes setup without them, or the reverse.
5. Errors: unclassed errors from the builder on a configuration that setup accepts otherwise, and texts that differ from dev/CONFIG-SPEC.md 9.4 and 9.5.
6. Tests: does each fail when the code it covers is broken? Which tables are compared only with code that shares the same helper?
7. Is R/engine-inputs.R readable for a fisheries scientist? Is anything there that the engine will not need?

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean, what you did not run, and on which system and R version you ran it.
