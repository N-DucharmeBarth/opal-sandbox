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
  git fetch fork 298-engine-inputs 298-engine-records
  git checkout fork/298-engine-records
  git rev-parse HEAD             # must be 3069dc76a4c56e856a75cec401a83c3deeb88505; stop and say so if it is not
  git diff fe93a767...HEAD       # issue #298, part 2; fe93a767 is part 1, that it is stacked on

If packages are missing, restore the project's library as .github/CONTRIBUTING.md describes.

Run the tests of the change (a few minutes). Set NOT_CRAN, because the tests that build configurations are skipped without it.

PowerShell:
  $env:NOT_CRAN = "true"
  & $rscript -e "testthat::test_local(filter = '^(engine-inputs|engine-records|spec-298-state|spec-298-tables|spec-298-records|length-grid|opal-setup|opal-setup-catalogue|opal-config|opal-legacy|setup-start-messages|silent-changes)$')"

Git Bash:
  NOT_CRAN=true "$RSCRIPT" -e "testthat::test_local(filter = '^(engine-inputs|engine-records|spec-298-state|spec-298-tables|spec-298-records|length-grid|opal-setup|opal-setup-catalogue|opal-config|opal-legacy|setup-start-messages|silent-changes)\$')"

Read the diff in full and reproduce any claim you make. To compare behaviour with the version before the change, make a second folder with `git worktree add ../opal-before-298 fe93a767` and load each with `pkgload::load_all()` in its own R process.

What the PR does:
* `.opal_engine_inputs()` also returns the tables of time and data (new file R/engine-records.R): events, removals, settlement, deviation_map, accumulators, index_records, index_obs, composition_records, comp_obs, schemes. dev/ENGINE-SPEC.md sections 3.1, 3.2, 3.4, 6 and 7 describe them.
* `opal_setup()` makes them for every configuration, so that errors come at setup, and does not store them.
* Model years that do not start in January take annual data rows (`stage_year_start` is gone).
* Under the default preset, weight compositions without the weight_bin_* settings pass setup with `inputs` NULL; `opal_obj()` stops with the reason.
* New conditions: `setup_catch_interval`, `setup_composition_snapshot` (dev/CONFIG-SPEC.md 9.4).
* `opal_config()` warns when the catch covers only part of the first or last model year that it took from the data (`config_years_incomplete`). It changes no default.
* The 0.2.0 adapter no longer repeats the structure check that `opal_setup()` makes first.
* Models still run on the 0.2.0 engine. Engine inputs, messages, objective and gradient of every model that ran before should be the same, apart from the new warning and the reworded `config_year_start` message, which now counts observations only.

Intended design decisions (do not report them as bugs, but do report code that does not implement them):
1. `setup$engine_inputs` does not exist before #301; use `opal:::.opal_engine_inputs(setup$config)`.
2. The tables are sorted by time and name, so the order of rows in the configuration changes only `index_records$row`.
3. Tails (#380): "accumulate" puts fish outside min_size and max_size in the end bins and "truncate" drops them, in data and prediction; under "truncate" n is that of the fish inside, before n_cap and var_adjust. The legacy preset keeps 0.2.0's rule under the name "truncate_predicted". `opal_obj()` uses 0.2.0's rule under both presets until #301, so the warning `setup_truncate_tails` is unchanged. A model with `inputs` NULL does not get it.
4. Under the default preset the size range applies to every sample, also when its bins are not the model's; 0.2.0 ignores it there. A bin partly inside is kept whole.
5. Under the default preset the Dirichlet-multinomial has unrounded counts without the constant add_to_comp; the legacy preset has both, as 0.2.0. The legacy Dirichlet adds the constant twice, as 0.2.0.
6. Under the default preset a sample in a step without catch is a snapshot. Under the legacy preset its accumulator exists with `open` and `close` NA.
7. `setup_composition_snapshot` is left out by opal_setup() while the model still runs on the 0.2.0 engine, where it is not true.
8. The interval checks other than the first are reached only by calling the builder: catch_method "continuous" is still refused by setup.
9. Spawning and settlement are always at the end of the step; other times are refused by setup until stage 7.
10. `creep_step` counts in order of time, also for imported models (decided by the maintainer on 2026-12-23; the message on import comes with #301).
11. The deviation map is the identity until #361. Bias adjustment without a row is 1 for recruitment.
12. The items on the state tables in the review of part 1 (K multipliers, catchability_unit, priors of shared values) are settled.
13. `config_years_incomplete`: a fishing month is one with catch, of any fleet, in at least half of the model years with catch. The warning asks only whether the first fishing month of the first year and the last one of the last year have a catch row; the suggested years pass the same test. One fleet's data that stop early while another's go on give no warning (accepted). Incomplete years stay in by default, without an option (decided by the maintainer on 2026-12-24).
14. `creep_step` follows the midpoints of the rows. The 0.2.0 inputs can have another order within a step and stay as they are until #301.
15. The builder keeps catch_method "pope" at fraction 0 until stage 6; setup refuses it.
16. Times of catch, indices and compositions in `timing`, interval ends included, that agree to 1e-9 are one time in the tables (ENGINE-SPEC R10): 0 or 1 when they are that near to it, else the smallest. The rule looks at all steps together. All other times stay exactly as given.
17. The builder does not read the `group` of likelihood rows, thetas and bias adjustments; setup refuses such models until stage 11a (ENGINE-SPEC 13.2).

Already found and fixed (do not repeat): creep_step out of time order within a step; a legacy-preset model with weight compositions and no weight grid that passed setup; no word about incomplete model years; suggested model years that were incomplete themselves; a warning for single empty months in monthly catch.

Review areas (examples, not a checklist):
1. Changed behaviour: any configuration whose 0.2.0 inputs, messages, objective or errors differ from fe93a767, apart from the changes above. Also: can a configuration with a broken structure now reach the adapter?
2. Wrong tables: compare with `opal_setup(cfg)$inputs$data` and with hand calculations. Try mixed units, split and several pulses of catch, first_catch_step, samples of length and weight in one step, several bin schemes, n_cap with var_adjust, use = FALSE, tails with all three rules, sample bins that do not match the model's.
3. Model years: starts in other months, annual, seasonal and monthly rows mixed, rows partly outside the calendar. Is each row in the right step?
4. Events (call the builder directly): order within a time, gaps or overlaps of survival, catch intervals (catch_method "continuous", edited `timing`), dt = 0.25 and 1/12, fractions such as 1/3.
5. Errors: unclassed errors from the builder on a configuration that setup accepts otherwise, and texts that differ from dev/CONFIG-SPEC.md 9.4 and 9.5.
6. Mutations (please do these; in part 1 they found the most). Break the code on purpose, one change at a time, in a copy, and run test-spec-298-records.R and test-engine-records.R. A change that no test notices is a finding: give the change and a test with values worked out by hand that would notice it. We tried 192 and a reviewer 32 more, of which 9 needed new tests (the list is not in the repository; think of your own first). Try especially: model years and fractions (start months, midpoints on a boundary, dt = 1/12); units and scale factors (catch, indices, bin edges, weight at length); the pointers between tables (event, ref, accumulator, scheme, obs_start and obs_end, dispersion, biology, settlement, deviation map); empty tables and tables with one row; two things wrong at once that cancel in the adapter comparison.
7. Kinds of error found in part 1; look for each here: times or quotients that are equal but for rounding; shuffled rows of the configuration and the data; keys that ignore the `group`; tables without rows; messages that are lost when `inputs` is NULL.
8. Test integrity. Is any expected value taken from the code instead of worked out by hand? Which tables are compared only with code that shares the same helper? tests/testthat/test-spec-298-records.R is by a separate author: `git fetch fork tmp-298-spec-tests`, then `git diff 0b5e99f3 -- tests/testthat/test-spec-298-records.R`. Does it differ from the author's file in anything that the PR text does not list?
9. Is R/engine-records.R readable for a fisheries scientist? Is anything there that the engine will not need?

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean, what you did not run, and on which system and R version you ran it.
