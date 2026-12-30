# #307 design: reference harness against opal 0.2.1

Phase 1, for review. Base `upstream/dev` b69f483b; reference tag `v0.2.1` = `e02006d04cbbada890f7998604c41b2588a0e879`.

**Tried locally** (R 4.6.2, RTMB 2.0; both versions installed in their own library, each evaluated in a child process):

* 0.2.1 installs in a few seconds from the commit (`git fetch --depth 1` by SHA works without the tag), and both versions accept the same `data`/`parameters`/`map` for all four bundled models.
* Objective, gradient, the whole `report()` and the ADREPORT values are `identical()` between 0.2.1 and dev at both vectors for all four models (n = 127, 310, 294, 270), and for Opakapaka with `rdev_y` random. For the first three models, one or two BLAS threads, and child or in-process, made no difference.
* A copy of the current model whose unfished recruitment ignores the deviates has an identical objective and gradient, and moves dynamic depletion by up to 18%. This is the end-to-end "must fail" test.
* ADREPORT and `report()` of the same series differ by about 1e-15 relative, so each is compared with its own counterpart, never with the other.

## 1. Files

| File | Content |
|---|---|
| `tests/testthat/helper-benchmark.R` (edit) | The `callr::r()` call inside `run_benchmarks()` moves to `benchmark_child_process()`; same behaviour |
| `tests/testthat/helper-reference.R` (new) | The harness (section 2); functions only |
| `tests/testthat/test-reference-harness.R` (new) | Tests of the harness: failures caught, skips, messages |
| `tests/testthat/test-reference-0.2.1.R` (new) | Current engine against 0.2.1, one test per bundled model |
| `tests/testthat/_reference/opal-0.2.1.rds` (new) | Stored fallback |
| `dev/install-reference-library.R`, `dev/update-reference-values.R` (new) | Install 0.2.1; write the fallback |
| `.github/workflows/reference.yaml` (new) | CI job |
| `.github/CONTRIBUTING.md` (edit) | A short section under "Tests" |

Nothing under `R/`, no NEWS. None of these files is in the open PRs 337-followup, 347 or 350.

## 2. Functions

```r
benchmark_child_process(fun, args = list(), env = character())      # helper-benchmark.R
```
`callr::r()` with the harness's settings: `.libPaths()`, one BLAS/OpenMP thread, no profiles; `env` adds or overrides. The library is loaded in the child by the existing `benchmark_load(library)`.

```r
reference_library()
```
Path of the 0.2.1 library, or `NA_character_` with attribute `"reason"`. Order: `OPAL_REFERENCE_LIBRARY`; then `reference_default_library()`, which is `file.path(tools::R_user_dir("opal", "cache"), "reference", "opal-0.2.1-R<major.minor>")`. A usable library has `opal/DESCRIPTION` with `Version: 0.2.1` and `RemoteSha:` equal to the SHA above (the install script writes it). Tests never install anything.

```r
reference_run(fun, args = list(), library = reference_library())
```
Runs `fun` in a child with opal 0.2.1 loaded; returns its value. `fun` is self-contained and calls `opal::` (or `opal:::`); both helper files are sourced in the child. Errors in `fun` propagate.

```r
reference_models()                  # c("opaka", "io_yft", "opal_baseline", "wcpo_bet")
reference_inputs(model)             # list(data, parameters, map, random = NULL)
reference_points(par)               # list(start = par, perturbed = par + 0.05 * sin(seq_along(par)))
reference_quantities()              # the 14 names of section 4
```
`reference_inputs()` uses `benchmark_inputs()` for the first three. `wcpo_bet` cannot run as shipped (no composition grid), so it gets `wcpo_bet_lf` for fisheries 8 and 9 through `prep_lf_data()` and `log_B0 = 15`, as `test-biological-validation.R` does. The current package builds the inputs and **the same objects go to both versions**: the harness compares engines, not data preparation.

```r
reference_objective(inputs, model = opal::opal_model)               # RTMB object, 0.2.0 call form
reference_record(obj, points = reference_points(obj$par), read = reference_read)
reference_read(obj)
```
`reference_record()` evaluates `obj` at each point in order and returns a **record**: `list(opal_version, par_names, points)`, where each point is `list(par, values)` and `values` is a named list. It sets `objective` (`fn`) and `gradient` (`gr`, unnamed) itself; `read(obj)`, called after them, returns the rest. `reference_read()` returns section 4's quantities, then every element of the report as `report$<name>`. A new engine supplies its own `read` returning the same names.

```r
reference_values(model = NULL, inputs = reference_inputs(model), points = NULL)
```
The 0.2.1 record, live from the child. `points = NULL` means `reference_points()` of 0.2.1's own `par`. Cached for the session when only `model` is given.

```r
reference_stored(model)             # the stored record, or NULL
reference_compare(current, reference, quantities = reference_quantities(), tolerance = 0)
```
Data frame, one row per point and quantity: `point`, `quantity`, `n`, `n_different`, `max_abs`, `max_rel`, `pass`, `note`. `quantities = "all"` takes every name in `reference`. A quantity absent from `current` or `reference`, or of another length, is `pass = FALSE` with note `"missing in current"`, `"missing in reference"` or `"length <a>, reference <b>"`. Different point names, or different `par` at a point, are an error. Extra quantities in `current` are ignored. Non-numeric report elements (e.g. `lambdas`) are compared whole with `identical()`, `n = 1`, at any tolerance.

```r
expect_matches_reference(current, model = NULL, inputs = NULL, points = NULL,
                         quantities = reference_quantities(), tolerance = 0)
```
The function tests call. `current` is a record, or a function without arguments returning one, so that a skipped test never builds the model. Give `model` (bundled) or `inputs` (any 0.2.0 list); both or neither is the error `Give either model or inputs.` One failure per call, listing every failing row. Returns the comparison invisibly.

## 3. Skips, fallback and errors

`<what>` is the model name, or `"a model without stored values"` when `inputs` is given. "Skip" means the test shows as skipped.

| Case | Behaviour and text |
|---|---|
| Library usable | Live comparison at `tolerance`; no skip |
| On CRAN (`NOT_CRAN` not true, not interactive) | Skip, nothing evaluated: `Not compared with opal 0.2.1 (<what>): on CRAN.` |
| No library, stored values exist | Compare with them at `max(tolerance, reference_stored_tolerance())` (1e-6), **then** skip: `Not compared with opal 0.2.1 itself (<what>): <reason> Compared with stored 0.2.1 values only (relative tolerance 1e-06).` |
| No library, no stored values | Skip: `Not compared with opal 0.2.1 (<what>): <reason>` |
| `quantities` not stored (e.g. `"all"`) | As stored, for the stored ones; adds ` Not compared: <names>.` (`"all"`: ` Not compared: the rest of the report.`) |
| Heavy model without `OPAL_EXTENDED_TESTS=true` | Skip: `Not compared with opal 0.2.1 (<what>): set OPAL_EXTENDED_TESTS=true to run this model.` |
| `OPAL_REFERENCE_REQUIRED=true`, no library | Error: `The opal 0.2.1 reference library is required (OPAL_REFERENCE_REQUIRED=true): <reason>` |
| `OPAL_REFERENCE_LIBRARY` set but unusable | Error, never a skip: `OPAL_REFERENCE_LIBRARY (<path>) is not an opal 0.2.1 library: <found>. Run Rscript dev/install-reference-library.R.` |
| Child loads another opal | Error: `The reference child loaded opal <version> from <path>, not 0.2.1 from <library>.` |

`<reason>` is one of `no reference library; run Rscript dev/install-reference-library.R.` or `the callr package is not installed.` `<found>` is `no opal package`, `opal <version>` or `opal 0.2.1 without the v0.2.1 commit`.

testthat 3.3.2 reports a skip after passing expectations as skipped, and keeps failures raised before it (checked). So plain `devtools::test()` lists each model not compared, and a fallback mismatch still fails.

Failure text: `Differs from opal 0.2.1 (<what>):`, then per row `  <point> <quantity>: <n_different> of <n> values differ (max abs <x>, max rel <y>)`, or the note.

## 4. Quantities

Both versions use the same names today, so one reader serves both.

| Name | Read from |
|---|---|
| `objective`, `gradient` | `obj$fn(par)`, `obj$gr(par)` |
| `spawning_biomass`, `spawning_biomass_unfished` | `report$spawning_biomass_y`, `report$spawning_biomass0_y` |
| `depletion_static`, `depletion_dynamic` | `report$static_depletion_y`, `report$dynamic_depletion_y` |
| `recruitment`, `recruitment_unfished` | `report$number_ysa[, 1, 1]`, `report$number0_ysa[, 1, 1]` (not reported on their own) |
| `catch_predicted` | `report$catch_pred_ysf` (year, season, fishery) |
| `B0` | `report$B0` |
| `adreport_spawning_biomass`, `adreport_spawning_biomass_unfished`, `adreport_depletion_static`, `adreport_depletion_dynamic` | ADREPORT `spawning_biomass_y`, `spawning_biomass0_y`, `static_depletion_y`, `dynamic_depletion_y` |

`report()` is evaluated at `obj$env$last.par`, so random effects are included. ADREPORT values come from one ADREPORT tape per object (what `sdreport()` builds internally), without a Hessian. Standard errors are not compared: they need a Hessian, and #303 can get them through `reference_run()`. The current-engine tests use `quantities = "all"`.

## 5. Tolerance

* **Live: 0.** Values must be `identical()` after dropping attributes. Same machine, R, RTMB and BLAS, so any difference comes from opal.
* **`tolerance` > 0:** `max|current - reference| <= tolerance * max|reference|` per point and quantity. Not `expect_equal()`, whose mean difference hides one bad year. It is a number, or a named vector by quantity (unnamed quantities stay at 0), for the CONFIG-SPEC §8.5 exceptions.
* **Stored: 1e-6** (`OPAL_REFERENCE_TOL`, as the golden test), because the platform and BLAS differ.

## 6. Stored fallback

`list(meta, models)`; `models[[model]]` is a record with section 4's quantities at both points. `meta`: SHA, R, RTMB and platform, date, and `rlang::hash()` of each model's inputs. About 160 kB (xz) for four models. Written only by `dev/update-reference-values.R`, which needs the library. With the library present, a test checks the stored values against live ones at 1e-6, so they cannot go stale unnoticed.

## 7. Tests

* `test-reference-0.2.1.R`: four models, `quantities = "all"`, tolerance 0. Opakapaka always runs; the other three are heavy.
* `test-reference-harness.R` (Opakapaka or hand-made records, no heavy model):
  * the mutant above fails, naming `spawning_biomass_unfished`, `depletion_dynamic`, `recruitment_unfished` and their ADREPORT values, while `objective` and `gradient` pass; the same against stored values;
  * one unit in the last place in one year of `spawning_biomass_unfished` fails at tolerance 0;
  * missing quantity, wrong length, different `par`; each row of section 3.

## 8. CI

New job `reference` in `reference.yaml`, on pull requests and pushes to `dev` and `main`: checkout, `setup-opal-env`, `Rscript dev/install-reference-library.R "$OPAL_REFERENCE_LIBRARY"`, then `testthat::test_local(filter = "^reference")`, with `OPAL_REFERENCE_REQUIRED`, `OPAL_EXTENDED_TESTS` and `NOT_CRAN` true. **A failed install fails the job.** `contents: read`, no secrets, so fork PRs run it.

Cost: 55-60 s per heavy model and version here (mostly the two tapes), so about 6 min of tests, plus environment set-up; hosted time not measured. It runs beside the other jobs. The release check gains only Opakapaka (about 5 s) and `test-coverage` one current-engine build per heavy model (about 3 min here, more under covr).

The install script takes the commit from the local clone if present, else fetches it by SHA from upstream; it creates no tag and does not touch the working tree. It exports the commit to a temporary folder, adds `RemoteSha` and runs `R CMD INSTALL --library=<path>`. No argument means the default library.

## 9. What later issues call

Name their files `test-reference-<topic>.R`, so the CI filter finds them.

| Issue | Call |
|---|---|
| #298 | `reference_inputs(model)` as the 0.2.0 list |
| #299, #300 | `expect_matches_reference(function() reference_record(new_obj, read = <their reader>, par_names = <0.2.1's names>, index = <positions>), model = ...)`. `index` gives, for each parameter of 0.2.1, its position in `new_obj$par`; both are left out when names and order are 0.2.1's. Points, `par` and `gradient` are then in 0.2.1's order. The reader returns the names of section 4 it can give, with 0.2.1's order of dimensions (only values and lengths are compared), and `quantities` names those; `"all"` is for the 0.2.0 engine's report. #299 without likelihoods has no comparable objective, so it leaves `objective` and `gradient` out |
| #308 | `expect_matches_reference(..., inputs = <two-season or sel_fa_external list>)`; live only |
| #309-#312 | `reference_run(function(inputs) ..., list(reference_inputs(model)))` for projections, simulation, residuals, MSY. They set the seed inside `fun`, compare themselves, and call `skip_if_no_reference()` first |

After #309 removes `opal_model()`, `reference_objective()` still works in the child; only the current-engine tests change, to the new builder.

## 10. Open questions (default in bold)

1. The issue lets CI skip when the library cannot be built. **The job fails instead**, since a green job that compared nothing looks like a pass.
2. **A separate workflow**, or a step in an existing check? A step saves the set-up but adds the heavy models to a check already over its time budget.
3. Heavy models **only with `OPAL_EXTENDED_TESTS=true`**, named in the skip message otherwise.
4. On CRAN, **skip without the stored comparison**, to save check time.
5. `perturbed` step: **0.05 on every estimated parameter**, finite for all four models. It ignores bounds.
6. A stored-values mismatch when bundled inputs change: **fail with `Stored 0.2.1 values are for other inputs (<model>); run Rscript dev/update-reference-values.R.`**, from the input hash.
7. #309-#312 need a common skip for `reference_run()`: **add `skip_if_no_reference(what)` with section 3's texts now**, used by `expect_matches_reference()` too?

## 11. Accepted (orchestrator, 2026-12-22)

Accepted as written, with every default of section 10 (1 to 7). In addition:

* `skip_if_no_reference(what)` (question 7): skips with section 3's "no library, no stored values" text; errors under `OPAL_REFERENCE_REQUIRED=true` or an unusable `OPAL_REFERENCE_LIBRARY`; returns `invisible(TRUE)` otherwise. On CRAN it gives the CRAN text.
* The CI job failing when the library cannot be built departs from the text of #307 (skip). `pr-draft.md` says so and why; the skip remains for local runs.
* `reference_record()` keeps `objective` and `gradient` first and evaluates `read()` at the same parameters; a test covers a `read` that is called after another point was evaluated.
* `notes.md` gives the measured time the tests add to `test-coverage.yaml` (`OPAL_EXTENDED_TESTS` is true there, without the library). If it is more than 3 minutes, leave the heavy current-engine tests out of that job and say how.

## 12. Changes in phase 2

No message text or skip of sections 2 and 3 changed, and the only signature that did is `reference_record()`, which gained two arguments after the review. Behaviour the design left open or did not foresee:

* **`reference_run()` without a library** is an error: `The opal 0.2.1 reference library is not available: <reason>`. The environment of `fun` is dropped, since sending a test's environment would load the current opal in the child.
* **Nothing requested is stored** (all the named quantities, or `points` other than the stored ones): the "no library, no stored values" skip, and the model is not built.
* **`par` at tolerance > 0** may differ by 1e-12 relative, because stored parameters come from another platform. At tolerance 0 it must be identical.
* **Input hash** is taken on a normalised copy (`design-clarifications.md`, point 7), with numbers rounded to 10 significant digits because some inputs are computed with `log()` and `exp()`.
* **Changed stored inputs** (question 6) are a test failure, not an R error, and nothing is compared.
* **Order of checks:** CRAN skip, library errors, heavy-model skip, comparison.
* **Argument errors** come from one checker, `benchmark_check_arg()`: `` `<argument>` must be <what>. ``, for every argument a test author gives (`test-reconciliation.md`, finding 1). They come before the CRAN skip and the library checks.
* **Threads:** `reference_run()` gives the child the caller's `OMP_NUM_THREADS`, `OPENBLAS_NUM_THREADS` and `MKL_NUM_THREADS`, unset ones included; `benchmark_child_process()` keeps one thread for the benchmarks. Section 5's "any difference comes from opal" needs this: with one thread in the child and four in the caller, the gradient of Opakapaka with `rdev_y` random differs by 3.7e-13.
* **Other added errors:** an unknown `model`; a `tolerance` that is negative or names a quantity not compared; a `read()` that returns `objective` or `gradient`; an install into a folder that holds another opal.
* **Coverage job** (section 11): `test-reference-0.2.1.R` skips the three heavy models when covr runs the tests (`R_COVR=true`): `Not compared with opal 0.2.1 (<what>): left out of the coverage run; the reference job runs it.` The harness itself does not look at `R_COVR`. It was measured at about 2 minutes, under the 3-minute limit of section 11 (`notes.md`).

After the review (`review.md`):

* **A point where 0.2.1's own objective or gradient is not finite fails** (S1), live or stored, at any tolerance, with the note `reference not finite`. If `quantities` leaves the objective out and it is not finite, `reference_compare()` adds a failing `objective` row. Other quantities keep the NaN rule of clarification 3.
* **`reference_record(obj, points, read, par_names = names(obj$par), index = seq_along(obj$par))`** (S4); see section 9. An `index` that is not a permutation, or `par_names` or a point of another length, is an error naming the argument.
* **CI fails on any skipped test** (S2). testthat's results leave out a `skip()` outside `test_that()`, so a harness test forbids those in `test-reference-*.R`.
* **A test searches the test files** for calls of the harness outside `test-reference-*.R` (N5).
* **An empty comparison** is a failure, `nothing was compared` (N2).
* **The install script** loads the library in a child and, if that fails, says to delete the folder (N1).

After the Gemini review (`gemini-triage.md`):

* **`OPAL_REFERENCE_TOL`** is read by `reference_stored_tolerance()`: empty means 1e-6, and a value that is not a finite non-negative number is an error that names the variable.
* **An element that is NULL in both records is equal**; one that is in only one record is missing and fails. `reference_read()` leaves out a quantity the report does not have, so that also fails.
* **The child's library** must be the tagged commit, not only version 0.2.1: `The reference child loaded opal 0.2.1 without the v0.2.1 commit from <library>.`
* **A `tolerance` for a quantity that does not exist** is an error with the stored values and `quantities = "all"` too. `current` is evaluated before that check.
