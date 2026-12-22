# Review: 357-raw-inputs-osa-include (#357, #349)

Head c418504d, base `upstream/dev` b69f483b, R 4.6.2. Reviewed 2026-12-22. Report only; nothing pushed or committed.

**Counts: 0 blocking, 4 should-fix, 5 nits, 0 design questions.** The two code changes do what the decisions ask. The should-fix findings are two wrong statements in `?get_data`, two untested behaviours, and the port to `main`.

Process note: the PR's test files were displayed to me while I was still on pass 1, so pass 1 was not fully blind to the tests. The notes, `pr-draft.md` and `test-reconciliation.md` were read only after the pass-1 findings.

## Should-fix

### S1. `?get_data` says the `"opakapaka"` data list is ready for `opal_obj()`; it cannot be built (verified)

`R/get-data.R:38-42` (`@return`, rewritten here): "For `"opal_baseline"` and `"opakapaka"` the data list is ready for `opal_obj()`".

```r
z <- get_data("opakapaka", include_parameters = TRUE)
opal_build(opal_obj(z$data, z$parameters))
#> Error: Prior name and parameter index disagree in prior 2.
opal_build(opal_obj(z$data, model = "opakapaka"))
#> Error: Prior name and parameter index disagree in prior 2.
z$data$priors <- get_priors(z$parameters, z$data)
opal_build(opal_obj(z$data, z$parameters))
#> Error: Initial objective or gradient is not finite.
```

`opal_obj()` alone succeeds; the build fails. The first two calls fail the same way on b69f483b and on `main`, so the behaviour is not new. But this is the defect #357 reports for `wcpo_bet`, and the PR now restates it for opakapaka. The issue text makes the same wrong claim. `opaka_quickstart_inputs()` shows what the raw list needs: new priors, ages, compositions, converted selectivity, a map. `"opal_baseline"` does build (4087.164).

Fix: say that only `"opal_baseline"` is ready, that `"opakapaka"` is raw inputs too, and point to `opaka_quickstart_inputs()`. Add a test that builds what the text calls ready. No existing test would catch this.

### S2. `?get_data` points to a "bigeye article on the package website" that the site does not have (verified)

`R/get-data.R:32-33`. `_pkgdown.yml` lists no bigeye article and `vignettes/` has none. The source is `dev/vignettes/bet.qmd`, which pkgdown does not build. The site branch still holds an orphan `articles/bet.html`, last deployed 2026-09-15 for opal 0.0.3; the articles index and the sitemap do not link to it.

Fix: refer to `dev/vignettes/bet.qmd` in the repository, or drop the reference (the example is complete without it).

### S3. Port to `main` (0.2.4): the #357 commit does not run there as it is (verified)

I cherry-picked the three commits onto `upstream/main` 898a3853 in a scratch clone.

* **Missing functions.** `R/length-grid.R` calls `.opal_abort()` and `.opal_enumerate()` (`R/conditions.R`), which only `dev` has. With the conflicts resolved, the package installs, but the classed error becomes `could not find function ".opal_abort"`. `main` already builds such a condition by hand in `.opal_validate_catch_observations()`.
* **Conflicts in 19129c8b.** Content: `R/data.R`, `R/get-data.R`, `R/opal-object.R`, `man/get_data.Rd`, `man/opal_obj.Rd`, `man/wcpo_bet_data.Rd`. Files `main` does not have: `R/opal-legacy.R`, `dev/CONFIG-SPEC.md`, `tests/testthat/test-opal-setup.R`.
* **Dev-only text in the conflict hunks.** `opal_obj_index_q_length`, `opal_bounds_layout` and `resized <- FALSE` must not be carried over.
* **A dev-only test.** "an imported list without the grid gets it through opal_setup()" uses `opal_from_legacy()` and `opal_setup()`.
* **Documentation that is false on `main`.** "`opal_baseline_data` has it set to 0": there the cell is `-1` (`catch_obs_ysf[265, 1, 12]`). `main` also has a different baseline model, so check the baseline sentences in `?get_data`, `?wcpo_bet_data` and `?wcpo_bet_parameters`.

81891f7a and c418504d (#349) apply cleanly. In the resolved clone, the length-grid and OSA tests gave 291 expectations and 3 errors, all from the points above. `wcpo_bet` with `log_B0 = 15` builds there with the same objective as on `dev` (92971.2601224).

Fix: a separate commit for `main`, with the condition built as `main` does it.

### S4. Two stated behaviours have no test (verified by mutation)

* **"A complete grid is never checked or changed"** (decision 1). In `.opal_fill_length_grid()` I replaced the early return for a complete grid, so that complete grids are checked and refilled. All 42 expectations of `test-length-grid.R` pass, as do 2975 in the selectivity, growth, schemes, likelihoods, string-options, utils, legacy, object and OSA files. The code is right: a complete list with `len_lower + 1` gives 67576.0635517 at base and head.
* **An index residual that is infinite becomes `NA`** (`R/opal-residuals.R:289`, stated in `pr-draft.md`). With `residual[!include] <- NA_real_` restored, `test-osa-residuals.R` (157) and `test-spec-349-osa-include.R` (108) all pass. The mock returns `NaN`, for which `is.na()` is already `TRUE`.

Fix: one test that a complete, off-grid list keeps its vectors and objective; and `Inf` instead of `NaN` for the mocked index failure.

## Nits

* **N1. "No list that builds today changes" (`pr-draft.md`) has two exceptions (verified).** Both need a list without `len_mid`, with weight and selectivity at age supplied. I used the bundled `io_yft_age_sf_fit.rds` without `len_mid`.
  * With `len_upper` one element longer than `len_lower`, base builds it (15601.9871526, because `get_pla()` reads only `len_upper[n_len]`); head raises `opal_data_length_grid`.
  * For a stored fit of such a list, `opal_update(x, data = x$data)` kept the fit at base. At head the added `len_mid` makes the data differ, so the fit is cleared.
  * No objective value changes. Suggested fix: say so in the PR text, or in `opal_update()` compare against the filled old data.
* **N2. Both edges given with a length other than `n_len`, and no `len_mid`** (`R/length-grid.R:30`, verified). Ten edges with `n_len = 17` are accepted, then fail in the build with `non-conformable arguments`. The fill could check the length against `n_len` where that is given.
* **N3. `?opal_update` and `?opal_build` do not mention the fill or `opal_data_length_grid`**, although both can raise it. They do document `opal_data_catch_invalid`.
* **N4. `?wcpo_bet_parameters` still calls `log_L2` "Log of asymptotic length"** (`R/data.R:162`), while `?wcpo_bet_data` now says that `A2 = 40` is the age of the length `exp(log_L2)`. The second is right.
* **N5. `pr-draft.md` is out of date.** It says "One commit per issue" (there are three commits). The suite and check counts are from a2658c7f; use those below. "Each new test fails with its fix reverted" does not hold for the two "SDNR summary does not change" tests, which are regression guards, nor for the `Inf` case in S4.

## Entry paths

| Path | Result at head |
| --- | --- |
| `opal_obj()` on a raw list, then `opal_build()` | opakapaka quickstart without the grid: 67665.4722335, equal to the full list. `wcpo_bet`, `log_B0 = 15`: 92971.2601224 |
| `?get_data` example with both compositions | builds at `log_B0` 14, 15 and 16; not finite at 12 and 13. `prep_wf_data()` warns about narrow bins |
| `opal_from_legacy()` -> `opal_setup()` -> `opal_obj()` | `wcpo_bet` and `opal_baseline` equal the direct build |
| Filled list imported again with `opal_from_legacy()` | same objective |
| New configuration (`opal_config()` and verbs) | the adapter always writes the grid, now through the shared function; covered by the suite, not probed separately |
| `init_from()`, `opal_estimates()` | read `len_mid` from the fit, which is now present more often; by reading only |
| `opal_read()` of a stored, unbuilt object | unchanged on reading, filled at build (PR test, confirmed by mutation) |
| Stored fit without `len_mid` | `opal_rtmb()` gives the stored objective; see N1 for `opal_update()` |
| `opal_from_fit()` of a legacy fit | goes through `opal_obj()`, so the converted object gets the grid; by reading only |
| Bundled models | `opal_baseline` builds; opakapaka does not (S1); `io_yft` age fit unchanged; `wcpo_bet` as above |
| Invalid fields (`n_len` missing or text, width negative, start `Inf`) | classed error naming the field |
| Sandbox converters | write the grid through `prep_lf_data()`; by reading only |
| `opal_osa()`: quickstart, assessment example, zero lambdas, IO yellowfin C2 | `include` is `TRUE` exactly where the residual is finite. C2: 24963 included, 17545 exhausted, 1114 final bins, as in the issue |
| `opal_osa()` with random effects | real `oneStepPredict()` runs in the PR's spec test. My own run on the quickstart fit was stopped at base for lack of memory, so I have no base comparison of latent residuals |

## Caller sweep

| Item | Readers and writers | Verdict |
| --- | --- | --- |
| `.opal_fill_length_grid()` | `opal_obj()`, `.opal_build()`, `opal_update(data = )`, `.opal_runtime_data()` | all four needed: removing each one fails a test |
| `.opal_runtime_data()` | `opal_rtmb()`, `opal_mcmc()`, phases, `opal_profile()` | a complete list passes through untouched |
| `opal_fit_object()` (legacy fits) | builds from `x$data` without the fill | not affected: such a fit had to build to exist |
| `opal_model()` called directly with `cmb()` | `opal_example_inputs()`, tests, `dev/vignettes` | not filled; a raw list still gives `object 'len_lower' not found` there. The docs now point to `opal_obj()` |
| `.opal_uniform_length_grid()` | adapter in `R/opal-legacy.R`, the fill | same arithmetic as before |
| `.resolve_bundled_model(data = )` | `get_parameters()` at build | a filled `wcpo_bet` list is no longer identical to the bundled one, but is still recognised by its dimensions and index count |
| `len_mid`, `len_lower` in checks | `R/opal-estimates.R:150`, `R/opal-legacy.R:151` and `:981`, `R/opal-setup.R:1040` | not affected |
| residual table `include` | none in `R/` | `plot_osa_residuals()` and `bet.qmd` filter on finite residuals; the SDNR summary uses `reason` |
| `include` of `.opal_composition_rows()` | `plot_composition()`, rounding message, `opal_osa()` | a different, per-row flag; correctly left alone |
| `assessment_example.rds` | assessment-tools article | keeps the old `include` (decision 3); the article does not print it |

## Pass 2: tests and claims

* **Mutations.** Removing each of the four fill calls, the off-grid check, the midpoint formula, or either `include` assignment fails at least one test. The two survivors are in S4.
* **Would existing tests have caught the findings?** S1, S2, N1 and N2: no. S3: only when run on `main`.
* **Reconciliation table: correct.** The spec commit c3ef62d6 has 10 tests. The PR keeps 8, unchanged, and drops the two listed duplicates. At b69f483b, 8 of the 10 fail and the two SDNR guards pass, as stated; both worker tests fail there too. The worker's versions of the two dropped tests are at least as strong, apart from the `NaN` point in S4.
* **OSA output against base.** On four objects (quickstart, assessment example, zero lambdas, C2), every residual column except `include` and the whole summary are identical, and no row went from `FALSE` to `TRUE`.
* **`?wcpo_bet_data`.** 25 elements, 8 `cpue_data` columns, fishery 15 and unit 2 in every row: all correct.
* **`man/`** matches a fresh roxygen run.
* **Unstated approximations.** None found. The midpoint for non-uniform edges and the 1e-8 tolerance are both in the notes.
* **Not checked:** the notes' merge checks against other branches, and an `opal_fit()` of `wcpo_bet` from `log_B0 = 15` (only the build was run).

## Suite and check at c418504d

| Run | Result |
| --- | --- |
| Full suite, `NOT_CRAN=true` | 13931 expectations, 0 failed, 0 errors, 20 skipped, 36 warnings |
| Full suite, no environment variables | 13428 expectations, 0 failed, 0 errors, 57 skipped, 36 warnings |
| `R CMD check --no-manual --ignore-vignettes`, `_R_CHECK_FORCE_SUGGESTS_=false` | 0 errors, 0 warnings, 2 notes |
| Tests inside the check (without `NOT_CRAN`) | 13132 passed, 0 failed, 89 skipped, 36 warnings |

The suite was run with `testthat::test_dir()` on an installed copy, not `devtools::test()`. The notes are `.renvignore`, and `head`/`tail` without an import in functions this PR does not touch. None of the PR's new tests is skipped in the plain run. `test-length-grid.R` took 12 s and the new spec file 48 s.

## Fix check (5b0bbd05 on `tmp-357-review-fixes`, 2026-12-22)

**Clean: 0 blocking, 0 should-fix, 2 new nits.** S3 is left for the release, as ruled.

| Finding | Result | Check |
| --- | --- | --- |
| S1 | fixed | `?get_data` calls only `"opal_baseline"` ready and points to `opaka_quickstart_inputs()`. `opal_baseline` built from its two lists in the review (4087.164), and existing tests build it (`helper-opal-baseline.R`, `test-cleanup-338.R`) |
| S2 | fixed | the article reference is gone; the other two help pages have none |
| S4, complete grid | fixed | mutant that checks and refills a complete grid: the new test fails |
| S4, `Inf` index residual | fixed | mutant with `residual[!include] <- NA_real_`: the test now fails |
| N1, N2 (corrected rule) | fixed as ruled | mutants without the edge-length test, without the `n_len` test, and with a refusal instead of leaving the list alone: the new test fails for each |
| N3, N4, N5 | fixed | text read; `man/` matches a fresh roxygen run |

**Does anything that builds at b69f483b change?** I built 23 variants of `opal_example_inputs()` (weight and selectivity at age supplied) at base and at the fix:
* edges of different lengths, `n_len` wrong, absent, `NA`, text or of length 2;
* `NA`, uneven, integer, matrix, named and `Date` edges; one bin; no `len_bin_*`; one or all vectors absent; compositions on.

Every variant that builds at base builds now with the same objective to 10 decimals. The only differences are the three lists without an edge vector, which failed and now build.

Stored fits written at base without `len_mid` (plain, `len_upper` one longer, `n_len` one higher) are read and rebuilt with the same objective, unchanged. `opal_update(x, data = x$data)` clears the fit only for the plain one, as `pr-draft.md` says.

**New nits**
* **N6. One accidental exception (verified).** At base, a grid vector missing from the list is taken from the user's workspace if a variable of that name exists there. With other edges in the workspace, the list without a grid gave 111.7910 at base and gives 111.6151 now, from its own `len_bin_*`. A list whose `len_bin_*` are not usable would now be refused (from the code, not run). With `len_mid` absent, no weight supplied and another `len_mid` in the workspace, 111.2645 became 111.1610. The new behaviour is the right one, since such a result depended on the session. No code change; at most, qualify "No list that builds today is refused" and "No objective value changes" in `pr-draft.md`.
* **N7. `R/length-grid.R:19`**: the edited comment line is over 100 characters; rewrap it.

**Runs, one R job at a time.** `length-grid`, `osa-residuals`, `data-accessors` and `biological-validation`: 370 expectations, 0 failed. No full suite: the fix changes one branch of the fill, reached only by lists without `len_mid`. I did not repeat the `R CMD check` without tests that `pr-draft.md` reports at this commit. Apart from N6, `pr-draft.md` agrees with the code.

## Fix check 2 (Gemini) (a4654576..1b64fd0f on `tmp-357-gemini-fixes`, 2026-12-22)

**Clean: 0 blocking, 0 should-fix, 2 nits.** The later documentation-only commits on the branch are not part of this check.

### 1. B1, the import (verified)

I ran each list through import, `opal_setup()`, build, `opal_estimates()`, and a rebuild with `cfg$legacy` dropped, at b69f483b and at 1b64fd0f. The lists are variants of `opaka_quickstart_inputs()`.

| List | b69f483b | 1b64fd0f |
| --- | --- | --- |
| Gemini 1 (last bin wider), 2 (one shifted edge), 3 (`len_upper` too long) | import, then a raw error at build | refused at import, naming the vector |
| Gemini 4 (`n_len`, `len_bin_width` or `len_bin_start` missing) | raw or misleading error | refused at import, naming the field |
| Right `len_mid`, both edges shifted | builds 67575.969, silently 67665.472 once `cfg$legacy` is recomputed | refused, naming both edges |
| Any of the three vectors missing, the rest uniform (7 lists), and `len_mid = NULL` | raw error at build | 67665.4722335 on every path |
| Integer, rounding error (1e-15 relative), named, one-row matrix, 1-d array, `n_len` as double | import | import, 67665.4722335 on every path |

* **Agreement.** For every list the import takes, `opal_setup()`, `opal_obj()`, the direct build and the recomputed build give the same objective, and `opal_estimates()` accepts the configuration.
* **Direct check against a filled copy: they refuse the same lists** (reasoned from the code). Absent vectors are filled from the uniform grid only when the given ones are on it, and midpoints of uniform edges are uniform.
* **Bundled data.** `opal_baseline` (4087.164), `wcpo_bet` with `log_B0 = 15` (92971.260) and `io_yft` (14920.569) import and build as directly.
* **Stored fits.** The quickstart fit and the IO yellowfin age fit import, and `opal_setup()` returns their data unchanged. `assessment_example.rds` is refused for `sel_fa_external`, as at base.
* **Sandbox converters' output.** I searched the case studies' stored fit files under 40 MB. The five distinct data lists found (epo-bet, npo-bsh, npo-swo, swpo-alb, io-yft age) give the same result at base and head. Four stop on `sel_fa_external` before the grid check, so they do not exercise it; the fifth passes the import and stops in `opal_setup()` on selectivity bounds, the same at both.
* **Newly refused, as ruled.** The age-selectivity fit with `len_upper` one longer imported at base and is refused now. The PR text covers this ("other edges than the uniform grid").

### 2. S1, a configuration without a length grid (verified)

* Gemini's configuration gives the setup problem `setup_setting`.
* **Neither check, or both? I found no such case.** I tried selectivity at age and at length, each with one or all three settings removed; length selectivity without rows; and an unused length version with and without rows. Each gives exactly one problem. With one setting missing, the existing check "come together" reports it.
* **The calls in the message work.** `opal_config(data, ..., length_bins = c(start = 0, width = 10, count = 12), biology = )` and `opal_config(data, ..., biology = )` both give a model that builds (8.219124). They are for rebuilding the configuration: `opal_config(cfg, length_bins = )` is refused with its own clear message.

### 3. S2 and lists that build at b69f483b (verified)

* 22 values of `n_len` (empty, `NA`, `NaN`, `Inf`, 0, negative, 2.5, two values, lists, text, logical, complex, factor, function, symbol, `NULL`, `Date`, matrix, named, and 3), each with length compositions on and off, without `len_mid`: base and head give the same objective or the same error in all 44 cases.
* The 23 variants and three stored fits of the first fix check give the same output as at 5b0bbd05. Against base, the only differences are the known ones: lists without an edge vector now build, the workspace variables of N6, and the cleared fit.

### 4. S3, N1, N2, N4

* **S3:** both help sentences are correct; the cleared fit is tested.
* **N1:** the `skip_if()` is gone. The `wcpo_bet` identity checks still run.
* **N3:** `?wcpo_bet_data` has no lost braces. `?opaka_data` and `?opaka_parameters` still do at 1b64fd0f; the later documentation commit addresses them.
* **N4:** tested through `opal_save()` and `opal_read()`.
* **N2:** each statement in the two new notes agrees with `opaka_quickstart_inputs()`, except for the omission in N8.

### Nits

* **N8. `?opaka_parameters`, new note (still so at the branch tip 53015712):** it says the first recruitment deviation goes to `init_rdev_a`, but not that the rest then move one year earlier and the last year is set to 0 (`rdev_y = c(rdev_y[-1], 0)`).
* **N9. Named scalars at import (not new).** `n_len = c(a = 17L)` or `len_bin_width = c(w = 5)` pass the new field check, then fail in `opal_config()` with a message about `length_bins`. Base fails too, with `subscript out of bounds`. `unname()` on the three values in `R/opal-legacy.R` would accept them.

### 5. `pr-draft.md` and NEWS

They agree with the code. NEWS does not mention the import or `opal_setup()`; that is right, since both are new since 0.2.3. I did not repeat the 19-file run or the `R CMD check` that the draft reports.

### Mutations and tests (one R process at a time)

* **Eight mutants, all caught by `test-length-grid.R`:** import without the vector check; import without the field check; only `len_mid` checked; no setup problem; setup problem also with length selectivity; the adapter without the classed backstop; the old `n_len` comparison; no fill in `opal_build()`.
* **Touched test files, `NOT_CRAN=true`:** `test-length-grid.R` (102) and `test-opal-setup.R` (766), together 868 expectations, 0 failed, 0 errors.
* `man/` matches a fresh roxygen run at 1b64fd0f.
