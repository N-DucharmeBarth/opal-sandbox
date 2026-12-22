# #307 review: `307-reference-harness` at 5662d2c5

Base `upstream/dev` b69f483b. R 4.6.2, own 0.2.1 library from `dev/install-reference-library.R`.

**Verdict: no blocking finding. Ready for the pull request after the five should-fix findings.** For the four bundled models I found no wrong pass at their own points. With the library, every engine change I made to Opakapaka was caught and named.

Counts: 0 blocking, 5 should-fix, 7 nits.

## Should-fix

### S1. A comparison in which everything is NaN passes

`tests/testthat/helper-reference.R:364-372` (rule), `:488-493` (expectation). Reproduced, live, tolerance 0.

* `inputs` = Opakapaka with `parameters$log_B0 <- 800`: the objective is NaN in both versions, `expect_matches_reference(..., inputs = inputs)` passes, with no skip and no message.
* The same with `points` that are all NaN, or one point with a first parameter of -800: objective, gradient and nearly every series NaN, and it passes.

Clarification 3 makes NaN equal to NaN, which is right for one element of the report. A point whose objective is NaN tests nothing. The bundled models are protected, because the stored-file test requires finite values. Models given as `inputs` or `points` are not, and #308 will use exactly those.

Fix: in `reference_compare()`, a row for `objective` or `gradient` with a non-finite reference value does not pass (note `reference not finite`); keep the NaN rule for the other quantities. If `quantities` leaves both out, check the reference's objective anyway. Add a test. The two toy tests of the NaN rule call `reference_compare_value()` and are not affected.

### S2. The CI job is green when tests skip

`.github/workflows/reference.yaml:45-47`. Reproduced with the job's command and `OPAL_REFERENCE_REQUIRED=true`:

| Case | Exit |
|---|---|
| No file matches the filter | 1, `No test files found.` |
| No library | 1, the required-library error |
| `NOT_CRAN=false`: all four models skip | **0** |
| `OPAL_EXTENDED_TESTS` missing: three of four skip | **0** |
| `OPAL_REFERENCE_REQUIRED=1` and no library: nothing live | **0** (only the text `true` counts) |

Today the job sets the variables correctly, so it does compare. But one lost line, or a `skip()` in a later `test-reference-<topic>.R`, gives a green job that compared less, and this job is the only place where 0.2.1 itself is compared. The complete run has no skip (240 expectations, 0 skipped), so the job can require that. Tried here, exits 1 and names the skipped tests:

```r
results <- as.data.frame(testthat::test_local(filter = "^reference", stop_on_failure = TRUE))
if (!nrow(results) || any(results$skipped)) {
  stop("Tests skipped in the reference job: ", paste(results$test[results$skipped], collapse = "; "))
}
```

### S3. On Windows every live comparison would be an error

`tests/testthat/helper-reference.R:105-108`. `normalizePath()` returns backslashes on Windows, and `file.path(normalizePath(library), "opal")` joins with `/`. So `C:\lib\opal` is compared with `C:\lib/opal`, and the right library is refused with "The reference child loaded opal 0.2.1 from C:\lib\opal, not 0.2.1 from C:\lib".

Not run on Windows. Reproduced by giving `reference_check_child()` a `normalizePath()` that returns backslashes: the correct library is refused; with the real function it is accepted. It fails loudly, so it is no false pass, but a contributor on Windows cannot use the library. CI (Ubuntu) will not show it, and the test "refuses a child that loaded another opal" would pass for the wrong reason.

Fix: compare with `normalizePath(file.path(library, "opal"))`.

### S4. The call that design section 9 gives #299 stops with an error

`tests/testthat/helper-reference.R:217-233` and `:389-406`; design.md section 9, row #299. Reproduced with 0.2.1's model wrapped so that `rdev_y` is called `rdev_est`:

* `expect_matches_reference(function() reference_record(new_obj), model = "opaka")` stops with `The records have different parameter names (par_names).`
* Parameters in the same order, `par_names` overwritten by hand in the record: passes.
* Another order of the parameter list, `par_names` overwritten: `different parameters at point start`. `par` and `gradient` must be put back in 0.2.1's order, and the points given in the new order. With those steps all 14 quantities were identical at tolerance 0.

So the harness can be used, but each author has to edit a record by hand, and an edit of `par_names` alone switches off the check that the parameters are the same ones. Report shapes are no obstacle: #299 writes its own `read()` returning the 14 names, dimensions are ignored, `reference_adreport()` can be reused, and only the lengths must match. `quantities = "all"` is not usable for a new engine.

Fix, one of:

1. Two arguments of `reference_record()`: `par_names` (0.2.1's names) and `index` (for each parameter of 0.2.1, its position in `obj$par`). Points are given in 0.2.1's order; the record stores `par`, `par_names` and `gradient` in that order. About six lines and one test with a renamed and reordered object.
2. Leave it to #299, and correct design section 9 and the header of the helper to say what the record must hold.

The first is better: #299, #300, #302 and #308 all need it.

### S5. No test in the branch checks the reader for a model with random effects

`tests/testthat/helper-reference.R:240-242`. The code is right: with `rdev_y` random, recruitment in the record is that of `obj$report(obj$env$last.par)`. But I changed `reference_read()` in a copy to set the random effects to 0 before the report, and all tests of `test-reference-harness.R` still passed, with the library. The live test with `rdev_y` random (`test-reference-harness.R:472-477`) uses the same reader on both sides, so it cannot see this.

The specification test "§4 a record with random effects: fixed par, report at last.par" covers it. The reconciliation marks it "passes, new" but does not propose it. Fix: add it (one Opakapaka object, no library needed).

## Nits

* **N1. A broken library cannot be repaired.** `dev/install-reference-library.R:16`. A folder with only the right `opal/DESCRIPTION` counts as usable. The tests then stop (`Cannot load opal from the supplied library.`), which is right, but the script answers "opal 0.2.1 is already installed". Reproduced. Test with `requireNamespace("opal", lib.loc = library)` in a child, or say in the error to delete the folder.
* **N2. Zero rows count as a pass.** `helper-reference.R:421, 491`. For a reference without values and `quantities = "all"`, `reference_compare()` returns NULL and `all(NULL$pass)` is TRUE. Reproduced on a hand-made record; not reachable with records from `reference_record()`. `isTRUE(nrow(comparison) > 0L) && all(comparison$pass)` closes it.
* **N3. Partial names.** `helper-reference.R:244-251`. `report$B0` takes `B0_other` when `B0` is missing. Reproduced with a hand-made report. Use `report[["B0"]]`.
* **N4. A misspelt quantity only skips without the library.** `helper-reference.R:509, 519`. `quantities = c("B0", "spawning_biomas")` gives `Not compared: spawning_biomas.` Live it fails with `missing in reference`. True and visible, so minor. A name that is neither in `reference_quantities()` nor starts with `report$` could be an error.
* **N5. The file name is only a convention.** A test that calls `expect_matches_reference()` in a file not named `test-reference-*.R` is never compared with 0.2.1 in CI; elsewhere it shows as skipped. A short test can search the test files for the call.
* **N6. Same length, other dimensions passes.** Reproduced with the dimensions of `catch_predicted` reversed. This is the accepted rule (design section 5) and useful for a new engine, but neither the helper's comments nor CONTRIBUTING says it to the author of a `read()`.
* **N7. CONTRIBUTING.md:127** leaves out B0, which the pull request text lists.

## Simplicity

The helper is long, but most of it is the accepted interface and its messages. What could go:

* `helper-reference.R:502-506`, stored points given by hand (and its test): treat any `points` as not stored. About 8 lines. Live comparison is unchanged; without the library such a call skips instead of comparing with stored values.
* `:474-480` repeats checks that `reference_values()` and `reference_compare()` make. They are needed only for an error before the skip, which section 12 asks for, so this is a choice, not an oversight.

I would not cut more.

## Check of the reconciliation

**The five tests.** The added and removed lines of aae7fc3b and 215d994 are identical, and 5662d2c5 does not change those five tests.

**Rows marked "duplicate"**, read side by side:

| Spec test | Covered by the implementer's test? |
|---|---|
| reference_library: default path, then the variable | yes |
| the child loads 0.2.1 from the library | yes; version in the test, path by `reference_check_child()` in every call; the SHA by `reference_library()` |
| reference_run returns a value intact | mostly: a list of a string and a number, not NA, NaN, factors |
| reads at its own point after another was evaluated | yes, stronger (reversed order, `sdreport()`) |
| a live difference fails once, listing every row | yes (mutant live, counts in the stored test) |
| on CRAN, nothing evaluated; before every other case | yes, with a required and unusable library; not with `inputs` |
| quantities not stored are named | yes |
| no stored values: skip, nothing built | yes |
| unusable library before required and heavy | partly: heavy yes, not together with `OPAL_REFERENCE_REQUIRED=true`. The error is in `reference_library()`, called first, so no gap in behaviour |
| heavy without the switch before the stored comparison | yes, for all three models |
| tolerance 0, one unit in the last place, `max_rel` | yes |
| missing on either side, extra ignored | yes |
| non-numeric elements compared whole | yes, at tolerance 0.5 |
| input hash in two processes | together with "stored file covers": the implementer's test sends the inputs to the second process and does not build them there; the stored hash comes from another session |
| `inputs` given instead of a model | yes, through the random effect; the label in the failure text is not tested |
| a model with random effects, live | partly: 14 quantities instead of the whole report |

The "duplicate" labels are fair. The one gap that matters is among the tests marked "new" and not proposed (S5).

## Checked and found clean

* **CI command, all four models, library, one thread:** 31 tests, 240 expectations, 0 failed, 0 skipped, 4 min 46 s. The checkout and the temporary folder were clean afterwards.
* **Changed engine** (in a copy, through `test-reference-0.2.1.R`): ADREPORTed static depletion times 1 + 1e-9, an ADREPORT dropped, an ADREPORT changed by 0.1% with the report unchanged. Live, all three fail and name the quantity. Against stored values the last two fail; the first is below 1e-6 and passes, shown as skipped, as designed.
* **Changed record:** an element of the report dropped, B0 empty, a misspelt quantity: each fails live with the right note.
* **Changed inputs:** a record from the bundled inputs against 0.2.1 with catches 1% higher fails. A stale stored file fails by its hash (the branch's own test).
* **Wrong child:** an opal function among `args` loads the installed opal first, and the child is refused.
* **Skips:** every skip I saw said truthfully what was not compared, with the tolerance used.
* **Workflow, by reading:** `contents: read`, no secrets, no stored credentials. A depth-1 checkout lacks the commit and the script fetches it by SHA from the public upstream. `.libPaths()` is passed to the child without profiles, so renv's library is found. The reference library is not cached, so it cannot be stale. 60 minutes is ample for 5 minutes of tests.
* **`helper-benchmark.R`:** `run_benchmarks()` is the only earlier caller of the moved code, with the same variables and settings. `run_benchmarks("opaka_fn")` with the 0.2.1 library works, and the benchmark, performance and test-times test files pass. `dev/update-benchmark-trajectories.R` and `dev/run-benchmark-instructions.R` use only `benchmark_load()`, which is unchanged.
* **Install script:** quoting is right on Windows by reading (`shQuote()` changes its type there); no tag, branch or file left in the clone.
* **Texts:** apart from N7, CONTRIBUTING.md and `pr-draft.md` match the code. The statement about what changed after the first commit is right. NEWS.md is not edited.

## Not checked

* The workflow on a hosted runner, and the install under the renv library.
* Windows and macOS.
* `R CMD check`, the full test suite and the coverage run; the numbers in `notes.md` are the implementer's.
* The 20 runs with several BLAS threads.
* Changed engines on the three heavy models.
* The values in `_test-times.csv`.

## Fix check (089b6096)

`git diff 5662d2c5` read in full, except the stored `.rds`, which it does not change. Own 0.2.1 library, one BLAS thread. The full suite, `R CMD check` and the four-model run were not repeated.

**Verdict: ready for the pull request after one small fix (F1).** 0 blocking, 1 should-fix, 4 nits. S1-S5 are fixed; so are the nits, except N4, which stays on purpose.

### The findings

| Finding | State | Evidence |
|---|---|---|
| S1 all NaN passes | fixed | `log_B0 = 800` and a point with -800 now fail with `reference not finite`, also when only `spawning_biomass` is asked for |
| S2 green on skips | fixed | the job's own script exits 1 for no matching file, `NOT_CRAN=false`, no `OPAL_EXTENDED_TESTS`, and `OPAL_REFERENCE_REQUIRED=1` without a library. One rare case is left, F2 |
| S3 Windows paths | fixed | by reading, and the new test with backslash paths passes; not run on Windows |
| S4 renamed or reordered parameters | fixed | an object with `rdev_est` and the reversed parameter list equals 0.2.1 live at tolerance 0 with `par_names` and `index` |
| S5 random effects in the reader | fixed | the reader that sets random effects to 0 now fails the new test, on spawning biomass and recruitment, without the library |
| N1 broken library | fixed | the script stops, gives the reason and names the folder to delete |
| N2 zero rows | fixed | `nothing was compared` |
| N3 partial names | fixed | `[[ ]]` throughout, by reading |
| N4 misspelt quantity | unchanged on purpose | agreed: clarification 1 |
| N5 file names | fixed | new test, see F3 |
| N6 dimensions | fixed | stated in the helper and in CONTRIBUTING |
| N7 B0 in CONTRIBUTING | fixed | |

### New findings

* **F1, should-fix. The new random-effects test runs on CRAN and takes 12-13 s.** `test-reference-harness.R:717`. It has no `skip_on_cran()`; every other test that builds Opakapaka has one. Reproduced with `NOT_CRAN=false`: not skipped, 13.0 s, the next slowest test 0.4 s. `pr-draft.md` says "On CRAN nothing is evaluated", which is no longer true, and design section 10 (4) wants to save that time. Fix: `skip_on_cran()` as its first line. It is also about half of the file's time everywhere else (11.7 of 24.7 s). One object is evaluated at two points and then at one again; it could be reduced to one point.
* **F2, nit. A skip outside `test_that()` that is wrapped is not seen.** `test-reference-harness.R:645-655`. `if (TRUE) skip("x")` and `local({ skip("y") })` at the top of a file pass this test, and the CI job then exits 0 while the file's tests never run. Reproduced. The summary lists the skip, but the job is green. `skip_if(...)` alone at the top is caught. Fix: search each top-level expression for calls to `skip*`, without entering `test_that()` or function definitions; the `for` loop in `test-reference-0.2.1.R` must stay allowed.
* **F3, nit. Both scans can misfire on ordinary code.** Reproduced:
  * `test-reference-harness.R:676` has no word start, so a call `io_reference_values(1)` is reported. So are `reference_run()` in a string and in a comment at the end of a line. No current file does this. `all.names(parse(file))` would match exact names and ignore strings and comments.
  * `:650` takes any top-level call whose name starts with `skip`, e.g. `skipjack_inputs()`. In an assessment package that name is possible. Match `skip`, `skip_if`, `skip_on_*` and similar: `(^|:)skip($|_)`.
  * Not seen: `expect_matches_reference (x)` with a space.
* **F4, nit. The two spec helpers are not needed.** `test-reference-harness.R:704-715`, see below.
* **F5, nit. One comment says more than the code does.** `helper-reference.R:409-411`: a point where the gradient is not finite "fails, also when `quantities` leaves the objective out". A NaN gradient fails only when `gradient` is among the quantities. Reproduced: `quantities = "objective"` with a finite objective and a NaN gradient passes. That rule is reasonable; correct the comment.

### Wrong mappings (`par_names`, `index`)

Tried live, tolerance 0, on Opakapaka, and on Opakapaka with all recruitment deviations at 0 (equal start values):

| Wrong mapping | Default points | Given points |
|---|---|---|
| Two deviations swapped, different values | error, `different parameters at point start` | fails on the values |
| Two deviations swapped, equal at the start | fails: gradient at the start, objective and gradient at `perturbed` | the same with the two standard points |
| Deviations shifted by one within the name | error; with equal start values fails as above | fails on the values |
| `index` right, `par_names` in the object's own order | error, `different parameter names` | the same |

**What the harness cannot see:**

1. **Only the start point, the gradient not compared, and equal start values.** The swap and the shift both pass. With the gradient or the `perturbed` point they are caught.
2. **Parameters that do not affect the quantities compared.** With the eight report quantities and without objective and gradient, the two `log_cpue_q` can be swapped and it passes at both points (given points). This is the subset an engine without likelihoods (#299) would use. With the default points the swap is an error, because the start values differ. With the objective or the gradient it is caught.

`par_names` only states 0.2.1's names; nothing checks it against the names of the object. A wrong `index` is therefore found by the start values or by the results, never by the names. No change is needed in this pull request, but #299 should use the default points, and #300 should repeat the comparison with objective and gradient, which closes case 2. One sentence in the comment of `reference_record()` would tell them.

### The two scans under R CMD check

They read `reference_helper_dir()`, which is the working directory when the helper files are there. That is the case for the copied tests under R CMD check, and the clean check at 089b6096 agrees. Both also run on CRAN, where they only read files.

### The two helpers of the S5 test

The test is the specification test, unchanged, but `spec_opaka_inputs()` returns exactly `reference_inputs("opaka")` (`identical()` is TRUE). `spec_random_inputs()` adds `random = "rdev_y"` and removes the map entry of `rdev_y`. That entry is the identity, and the points of the record are identical with and without it. The branch's own live test already writes this in two lines. Fix: in the test, `inputs <- reference_inputs("opaka"); inputs$random <- "rdev_y"`, and drop both helpers.

### The rest of the diff

Correct, and no new way to pass wrongly beyond the two mappings above. The default `par_names` and `index` leave the earlier behaviour unchanged. A reader sees the object's own parameters, in its own order and with its own names.

### After the fix check (orchestrator, 0d096b8b)

F1-F5 done, tests and comments only: `skip_on_cran()` and one point in the random-effects test (the two helpers are gone, so it now differs from the specification test in its first lines), the skip scan looks inside `if`, `for` and `local()` but not `test_that()`, the call scan uses `all.names()`, the comment on non-finite gradients is right, and the comment of `reference_record()` tells later authors to use the default points with objective and gradient. The reader that sets random effects to 0 still fails the test. All four models live: 39 tests, 0 failed, 0 skipped. CRAN setting: 1.4 s.

## Fix check (13aaad5e)

`git diff 0d096b8b` and `git diff 089b6096 0d096b8b` read in full. Own 0.2.1 library. The full suite, `R CMD check` and the four-model run were not repeated. The `^reference` tests with Opakapaka only were: with the library 44 tests, 317 expectations, 0 failed, 3 skipped (the heavy models); without it 311, 0 failed, 9 skipped; CRAN setting 204, 0 failed, 25 skipped.

**Verdict: ready for the pull request after one small fix (G1).** 0 blocking, 1 should-fix, 3 nits. All seven Gemini findings and design question 2 are fixed. F1-F5 are done as described above.

### The Gemini findings

| # | State | Evidence |
|---|---|---|
| 1 | fixed, by reading | R's source (`utils/R/packages2.R`): on Windows only, a package on `search()` of the calling session is dropped with a warning. The `callr` child has no opal attached, so it is installed. If the installation fails for another reason, the test still fails, with `No installed opal package in library` |
| 2 | fixed; Windows by reading | see below |
| 3 | fixed | empty is 1e-6; `x` is an error that names the variable, before the model is built |
| 4 | fixed, with a side effect | G1 and G2 |
| 5 | fixed | a library without `RemoteSha`, or with the commit in `GithubSHA1`, is refused by `reference_run(library = )`; for the message see G3 |
| 6 | fixed | the text matches the code |
| 7 | fixed | `c(typo = 1)` with `quantities = "all"` and the stored values is an error |
| Q2 | fixed | CONTRIBUTING gives year, season, fishery |

**Finding 2 on Windows**, from R's source (current trunk, not the 4.6.2 tag):

* **`R` found.** `R.home("bin")` holds `R.exe`, and `system2()` quotes the command.
* **`--no-init-file` before `CMD`.** `R.exe` looks for `CMD` at any position, and for `--no-init-file` before it sets `R_PROFILE_USER`, as on Linux.
* **renv.** `R CMD` sets `R_CMD` and the function sets `R_LIBS`. `renv/activate.R` does not load when both are set, so the profile is switched off twice.
* **Quoting.** `shQuote()` uses double quotes on Windows. `--library="C:\a b"` is one argument, and `R.exe` quotes it again for `Rterm.exe`.
* **`R_LIBS`.** Separated by `.Platform$path.sep`, `;` on Windows. It is set in the process because `system2(env = )` only pastes the variable into the command there. It is restored on exit, also after an error.
* **Failure.** A failed install gives a status other than 0, so the script stops with `R CMD INSTALL failed: <package folder>`. R's own output, with the reason, is printed above it.

### New findings

* **G1, should-fix. A quantity that is NULL on both sides now passes, also when it is named in `quantities`.** `helper-reference.R:479-492`. Reproduced: a `read()` with a misspelt element, `list(msy = obj$report()$msy_typo)`, used for the current engine and, through `reference_run()`, for 0.2.1. `reference_compare(a, b, "msy")` gives `n = 1`, `pass = TRUE` and an empty note at both points. On 0d096b8b this was `missing in reference`. `expect_matches_reference()` is not affected: its reference comes from `reference_read()` or the stored file, which leave such a quantity out. But #309-#312 compare records or values they read themselves (design section 9), and there a misspelt name looks like a pass.
  Fix: let NULL equal NULL only for `quantities = "all"`, which is Gemini's case. A quantity named by the author that is empty in the reference (NULL or length 0) fails with a note such as `empty in reference`. With `"all"` and a reader of one's own the misspelling still passes, so the comment on `read` should say that a missing element must be left out, not returned as NULL.
* **G2, nit. NULL in `current` only gives an unclear message.** `helper-reference.R:416-420`. It fails, live and stored, but as `start recruitment: 1 of 1 values differ (max abs NA, max rel NA)`; before it was `missing in current`. This is what the author of a new `read()` sees after a misspelt element. A note `NULL in current` would say it.
* **G3, nit. The message for a library installed another way does not lead to the solution.** `helper-reference.R:131-134` and `:47-49`. Reproduced:
  * `reference_run(library = )` says what is wrong (`opal 0.2.1 without the v0.2.1 commit`), not what to do.
  * `OPAL_REFERENCE_LIBRARY` says to run `Rscript dev/install-reference-library.R`. Without an argument that installs in the default folder, and the variable still points to the refused one. With the same folder the script stops and asks for an empty folder.
  
  One sentence in both: `Run Rscript dev/install-reference-library.R <empty folder> and set OPAL_REFERENCE_LIBRARY to it.`
* **G4, nit. The install script needs one line for a missing callr.** `dev/install-reference-library.R:29`. Simulated by making the child process fail as it does without callr: after a complete installation the script ends with `there is no package called 'callr'`. That does not say that 0.2.1 is installed, nor that the project's packages are missing, and running it again ends the same way. Check at the start of `install_reference_library()`, before anything is fetched:

  ```r
  if (!requireNamespace("callr", quietly = TRUE)) {
    stop("The callr package is not installed; restore the project's packages first ",
         "(Rscript .github/scripts/setup-r-env.R).", call. = FALSE)
  }
  ```

### No other new false pass

**Finding 4**, Opakapaka with `recruitment` changed, each asked for with the default quantities, with `"all"` and by name:

| Case | Live | Stored |
|---|---|---|
| NULL in `current` | fails (G2) | fails (G2) |
| Absent from `current` | fails, `missing in current` | the same |
| Absent from both, or from the reference only | fails, `missing in reference` (the branch's tests) | not among the stored values: named in the skip |
| NULL in both | passes (G1), only with a reader of one's own | not possible: the stored file must hold all 14 names with finite values |

An element of the report that is NULL in 0.2.1 and absent from `current` fails under `"all"`.

**Finding 7, order**, with a `current` that stops if it is built and an unknown name in `tolerance`:

1. `NOT_CRAN=false`: the CRAN skip, nothing built.
2. `OPAL_REFERENCE_REQUIRED=true` without a library: the error, nothing built.
3. A heavy model without `OPAL_EXTENDED_TESTS`: the skip, nothing built.
4. Nothing requested is stored: the skip, nothing built.
5. Then the input hash, `OPAL_REFERENCE_TOL`, `current`, and the names in `tolerance`.

This is the order of design section 12. With quantities given by name, a wrong `tolerance` name is still an error before `current` is built.

### Not checked

Windows itself, and a clone whose renv library was never restored (CRAN is blocked here; G4 is simulated).

### After the second fix check (b8568bf3)

G1-G4 are right; **ready for the pull request**. A quantity asked for by name that is NULL or of length 0 on both sides now fails with `empty in reference`, also through `expect_matches_reference()`; with `"all"` it is still equal, as intended. Every element of the Opakapaka report passes when named, so no comparison there is refused. The rule goes by length: a table without rows, or `list(NULL)`, equal on both sides still passes by name. The harness itself never makes one, but an author who compares tables (#309-#312) should check that they have rows.
