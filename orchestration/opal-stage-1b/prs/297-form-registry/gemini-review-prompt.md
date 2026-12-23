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
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-297
  cd opal-review-297
  git remote add fork https://github.com/N-DucharmeBarth/opal
  git fetch fork 297-form-registry
  git checkout fork/297-form-registry
  git rev-parse HEAD             # must be 81f25afe; stop and say so if it is not
  git diff origin/dev...HEAD     # issue #297

If packages are missing, restore the project's library as .github/CONTRIBUTING.md describes.

Run the tests of the change (a few minutes). Set NOT_CRAN, because the tests that build configurations are skipped without it.

PowerShell:
  $env:NOT_CRAN = "true"
  & $rscript -e "testthat::test_local(filter = '^(form-registry|length-grid|string-options|selectivity-units|opal-legacy)$')"

Git Bash:
  NOT_CRAN=true "$RSCRIPT" -e "testthat::test_local(filter = '^(form-registry|length-grid|string-options|selectivity-units|opal-legacy)\$')"

Read the diff in full and reproduce any claim you make. To compare behaviour with the version before the change, make a second folder with `git worktree add ../opal-before-297 origin/dev` and load each with `pkgload::load_all()` in its own R process. If #297 is already merged there, use commit b2fa93c0 instead of origin/dev.

What the PR does:
* Every fact about a functional form (parameters, named slots with starts, bounds and default estimation, option rows, number of elements, its functions, its stage) is one entry of `.opal_forms` in R/opal-forms.R. Lists that repeated these facts in the verbs, defaults, setup and adapter are removed; that code now uses accessors such as `.opal_form_names()`, `.opal_form_slots()` and `.opal_form_count()`.
* A selectivity form needs only its entry and its functions, with any number of slots, or a number set by option rows. Tests register toy forms with 1, 2 and 8 slots and with knots.
* Tables, messages, engine inputs, objective and gradient should be the same as before, with one exception (decision 1).
* The last commit changes dev/ENGINE-SPEC.md only (legacy models: SD and bias adjustment of a recruitment deviation shared by several steps). Check its statistics too: under the legacy preset the density of a deviation shared by m steps is counted m times.

Intended design decisions (do not report them as bugs, but do report code that does not implement them):
1. `opal_from_legacy()` with an invalid `growth_model` (a number, a factor, NA, an unknown name) stops with the classed error `opal_legacy_argument`. A number or factor used to be read as a position.
2. The 0.2.0 adapter still reads six selectivity slots per fleet and refuses a form without a 0.2.0 code. Setup and the verbs have no such limit.
3. `.opal_growth_curve()` still lists the growth forms, because it calls 0.2.0's `get_growth()`; #299 removes it.
4. The curve functions named in `engine` are not called from the registry yet; #298 and #299 do that.
5. The registry is internal. Users cannot register forms, and a test registers one by replacing `.opal_forms` for its duration.
6. `width_checks` is kept apart from `check`, because `opal_estimates()` reports the width findings alone.
7. `R/` is longer than before: branches of a `switch()` became named functions, and the fields are described.
8. The guard tests catch lists, `switch()`, data objects and a constant 6 in functions that handle selectivity. They do not catch chains of `if`, a 6 held in a data object, or second lists of slot or parameter names.
9. The spline forms are reserved names for a later stage (#305). Nothing runs them.

Already found and fixed, or decided (do not repeat):
* a second form of a vector quantity switched off setup's length check of its vectors, and `form(basis = )` was refused;
* "subscript out of bounds" for an invalid `growth_model`;
* guard tests that missed `n * 6L` and nested data lists;
* missing credit for the spline options;
* open questions for later issues: which options of a form are required, default priors of forms counted by option rows (#305), and starts of new forms of other quantities (#299).

Review areas (examples, not a checklist):
1. Changed behaviour: any configuration, import, verb call or fit whose tables, messages (text, class, order), engine inputs or estimates differ from before, apart from decision 1. Try unusual input: several versions per fleet, mirrors, blocks and seasons, age selectivity, unequal length bins, missing or extra rows, no length grid, dt = 0.25.
2. Facts still kept in two places, or a branch on a form's name that should read the registry.
3. New forms: register one of your own (other slot kinds, option rows, other quantities) and find where it fails before the adapter, or passes a check it should not.
4. Entries that are wrong: compare parameters, slots, starts, bounds, default estimation, optional parameters, stages and citations with dev/CONFIG-SPEC.md 5.9, 5.12, 5.12a, 7.2 and 9.5, and with the help pages of `get_growth()`, `sel_double_normal()` and `sel_double_richards()`.
5. Load order and platform: objects built while the package loads, `R CMD check`, Windows line endings and locale. If you run on Windows, say so; nobody has yet.
6. Tests: each fails when the code it covers is reverted or broken; no toy form is left behind after a test.
7. Is the registry readable for a scientist who wants to add a form? Is the header comment enough?

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean, what you did not run, and on which system and R version you ran it.
