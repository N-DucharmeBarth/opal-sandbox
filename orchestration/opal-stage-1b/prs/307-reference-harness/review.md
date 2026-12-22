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
