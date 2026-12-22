# opal 0.2.3 release: over-arching pre-PR review

Branch `release-0.2.3` (fork) at `c9c1637`, base `upstream/main` b9c12b4 (v0.2.2). The reviewer did not build it. Clean read-only clone in `/tmp/relrev`, now removed. R 4.6.2, `NOT_CRAN=true`, `OPAL_SOURCE_ROOT` set. Comparison runs used `devtools::load_all()` worktrees of `upstream/main` (0.2.2) and of dev `5911102`.

**Verdict:** no blocking findings. There are 2 should-fix findings, both about wording or documentation; neither changes code behaviour on normal data. There are 3 nits and 3 design questions. The release can be opened once the two should-fix texts are corrected, or after the user accepts them as they are.

## Blocking

None.

## Should-fix

### S1. NEWS says "nothing that worked is newly rejected", but `-Inf` catch is now rejected (verified)

* Where: `NEWS.md:26` (also the PR 330 text and the release PR draft table). The cause is in `R/opal-validation.R:148`: every non-finite value, `-Inf` included, gets the kind `"non-finite"`.
* Input: `opaka_quickstart_inputs()` with `data$catch_obs_ysf[5, 1, 1] <- -Inf`.
  * On 0.2.2 (`upstream/main`), `opal_obj()` works and `opal_fit()` converges: objective 1833.295, convergence 0. The check fails only on `catch_reconstruction` (`max_relative_catch_error = Inf`). The engine skips the cell because it is not > 0, and the fleet's total becomes `-Inf`, so the fleet is treated as having no catch.
  * On 0.2.3, `opal_obj()` stops with `opal_data_catch_invalid`.
* Effect: the NEWS claim is true for NA, NaN and `+Inf`. Those fail on 0.2.2 with "missing value where TRUE/FALSE needed" or "Initial objective or gradient is not finite" (verified). It is false for `-Inf`. A second, minor case: a legacy `opal_fit` file with non-finite catch is now rejected by `opal_read()`, through `opal_from_fit()` → `opal_obj()`. So the NEWS statement that `opal_read()` skips the check holds only for `rebuild = TRUE` of `opal_obj` files.
* Fix (text only; rejecting `-Inf` is defensible because the fit silently dropped the fleet's catch-based compositions): "...NA, NaN or `+Inf` failed before with the engine's unclassed error at the first evaluation; `-Inf`, which the model treated as no catch for its whole fleet, is now rejected too." Optionally also: "`opal_read()` of a legacy `opal_fit` file runs the check (it goes through `opal_obj()`)". Carry the same wording into the dev NEWS when the PR texts are reused.

### S2. `R/opal-io.R` brings in a hunk from a stage 1a fix commit, and it changes 0.2.2's recovery advice for non-bundled `model` labels (verified)

* Where: `R/opal-io.R:173-182`, the `m <- y$configuration$model; bundled <- c(...)` guard. `notes.md:18,30` and `release-pr-draft.md:30` ("The PR diffs are identical to `dev`'s except the items above").
* Origin: this file is byte-identical to dev's `5911102`. That makes it PR 331's diff *plus* the pre-PR hunk from dev commit `eb25e1d` ("#321 fix check 4: stored model labels ..."). That commit is a stage 1a review fix. Its rationale, "opal_obj() keeps the strict check for new objects", is dev-only: main's `opal_obj()` stores any `model` label without validating it (`R/opal-object.R:393`).
* What the hunk does not bring: no stage 1a function, argument or advice. There is no `opal_setup`, `parameter_values`, `opal_baseline_bounds`, `.opal_stored_model` or contract change. Every name in the advice exists on main: `opal_obj()`, `opal_update()`, `get_parameters()`, `.opal_bundled_model_aliases()`.
* Input: `opal_obj(inputs$data, inputs$parameters, inputs$map, model = "my_stock")`, saved as an old file with `makeadfun_args = list(intern = TRUE)`, then the printed example run as written.
  * 0.2.2: the recovered `x$configuration$model` is `"my_stock"`.
  * 0.2.3: it is `NULL`.
* Effect: functionally harmless on main. `configuration$model` is read only when `parameters` is NULL (`R/opal-object.R:773`), and the example always passes parameters. Nothing in opal, `dev/`, the vignettes or the sandbox uses a non-bundled label. Still, it is an undocumented change from 0.2.2 behaviour. The test name `test-makeadfun-args-reserved.R:298` ("when opal_obj() accepts it as a bundled alias") and the comment describe dev, not main.
* Fix: in `notes.md` and the release PR text, list `R/opal-io.R` as "PR 331 plus the `eb25e1d` (#321) alias guard, taken because the PR's hunk is built on it". Add one line saying that on 0.2.x it only drops a non-bundled label from the example, which is harmless because `parameters` are always passed. Keeping the code is fine (it is forward-compatible with dev). The alternative is to drop the guard on main, but that would re-diverge the file from dev and add a merge conflict.

## Nits

* **N1** `NEWS.md:18`: "the bundled `opal_baseline` and `wcpo_bet` data hold [the -1]" is true on 0.2.3 (verified: `get_data()` of both gives fleet 12, step 265, kind `negative`). After main is merged into dev, the 0.2.3 section will sit beside a dev `opal_baseline` that has 0 there (#324). The dev release's #324 entry should say so; nothing to change here.
* **N2** Effects of the new biology result that NEWS does not mention (plausible, from code, not run):
  * `opal_reference_points()` (`R/opal-reference-points.R:56`) and `opal_sensitivity()` (`R/opal-sensitivity.R:84`) use the biology `passes`. A source with only a "warning" `-1` (such as `opal_baseline`) failed there on 0.2.2 (`catch_reconstruction` was Inf) and now passes.
  * `vignettes/assessment-tools.qmd:134` prints the raw `opal_diagnose()` list, which now ends with an empty `$warnings` and `$invalid_catch`.
  * Optional half-sentence in NEWS: "...so reference points and sensitivity runs of such data no longer stop on the biology check".
* **N3** `release-pr-draft.md` follow-up step 3: the trial merge of `c9c1637` into `upstream/dev` conflicts exactly in `R/get-data.R`, `R/opal-validation.R` and `test-biological-validation.R`, as predicted. Every other file merges with no change to dev's content apart from DESCRIPTION, NEWS and README. The note could also say "dev's DESCRIPTION becomes 0.2.3", as 0.2.2's did.

## Design questions (not blocking)

1. `-Inf` (S1): should it be a "negative" kind (removed as 0, and a fleet-status change when the fleet has positive cells) rather than "non-finite"? The engine does evaluate it, unlike NA and NaN. Rejecting it is simpler and arguably safer; it is a choice for dev.
2. `invalid_catch` and the messages use "fleet" with array indices for `year` and `season` (1-based). DESIGN §6/7's user-terms rule (tables and labels, not positions) may later want calendar year and season labels. Partitions (area, sex) would add dimensions to `catch_obs_ysf`, and the 3-D `arr.ind` mapping in `.opal_catch_observation_issues()` assumes year × season × fleet.
3. `opal_condition` exists on 0.2.x only for this one error. That is fine, and forward-compatible with dev's `.opal_condition()` (same class vector, fields and order).

## Checked and clean

* **Cherry-pick fidelity** (`upstream/main..c9c1637` vs `80a27ec..5911102`, compared by changed lines per file):
  * Identical changes: `R/opal-lifecycle.R`, `R/opal-mcmc.R`, `R/opal-object.R`, `man/opal_{check,diagnose,obj,update}.Rd`, `test-blas-check.R`, `test-converged-at-bounds.R`, `test-makeadfun-args-reserved.R`.
  * Differing, and each difference justified:
    * `dev/CONFIG-SPEC.md` dropped (absent on main).
    * `R/get-data.R`: no `fn`/`.opal_abort`. `.opal_bundled_model_aliases()` equals main's former inline vector, the same 7 aliases and targets; the resolver is otherwise unchanged.
    * `R/opal-validation.R`: only the error construction.
    * `test-biological-validation.R`: the bundled tests rebuilt for main, plus the class-vector test.
    * `R/opal-io.R`: see S2.
  * Release-only commit 45c3bfa is one commit, and its message gives the reasons.
* **Stage 1a leak sweep**: `git grep` of R/, man/, tests/, NEWS.md, README.*, NAMESPACE, vignettes/, DESCRIPTION for `opal_setup|opal_config|opal_from_legacy|parameter_values|.opal_abort|.opal_condition|CONFIG-SPEC|baseline_obj|opal_baseline_bounds|stage 1a|fn_option|.opal_stored_model|conditions.R`. The only hits are comments that name dev's `.opal_abort()`/`conditions.R` as the reason for the release-only code, and unrelated `.opal_warn_*` helpers already on main. NAMESPACE is unchanged, and `roxygenise()` changes nothing.
* **`opal_data_catch_invalid` condition**: from `opal_obj()` and from `opal_update(data =)`, for NA, Inf and `array(NA, dim)`. Release and dev `5911102` give the same class vector (`opal_data_catch_invalid`, `opal_condition`, `error`, `condition`), `id = "data_catch_invalid"`, `call = NULL` and message text, compared character for character. `tryCatch(opal_data_catch_invalid = )` catches it.
* **Contract and consumers on main's paths**: `opal_check(scope = "fit")` was run on 0.2.2 and on 0.2.3 for the `opal_check` example and for the extdata `assessment_example`, `io_yft_age_sf_fit` and `opaka_quickstart_fit`. Records are `identical()` apart from the new `biology$warnings`, `invalid_catch` and `catch_observations_valid`. An MCMC check of a 2-chain SNUTS posterior saved under 0.2.2 is identical apart from the same new fields. The consumers (`opal_compare`/`opal_multistart` columns, `summary()`, `.opal_optimise_report_end`, `.opal_fit_at_bounds`) handle the errored-check `metrics = list(status = "check failed")`. The model contract is still `opal_model_contract_v6`, with no signature warning on read.
* **Changed paths, run on the release**:
  * A `-1` in a positive opakapaka cell, added with `opal_update(data =)` and refitted: one catch warning from `opal_fit()` and from `opal_check()`; biology passes; `max_relative_catch_error` 6.7e-10 (Inf on 0.2.2). The objective is identical to the fit with 0 in that cell (1862.31657277917).
  * The same with `random = "log_cpue_q"`: the check runs and the warning is emitted.
  * Supplied bounds and parameters putting `log_B0` at its upper bound: `at_bounds` is listed and there is no `hessian_error`. `opal_mcmc()` says "The fit check lists..." with a current check and "The fitted point has parameters at bounds" without one. A bad `sampler` errors before any at-bounds warning.
  * `opal_baseline` through `opal_obj(..., model = "baseline")`: `opal_diagnose()` passes with 1 warning (fleet 12, step 265). Raw `get_data()` `wcpo_bet` and `opakapaka` are not runnable without LF or priors set-up, on main as on the release (not a regression).
* **Saved fits**: an opakapaka fit saved with 0.2.2 (`opal_save`) reads on 0.2.3 with identical validation. A refit gives `identical()` parameters to a 0.2.2 refit (objective 1832.41). The extdata fits read as before; `mcmc_fit.rds` and `opaka_mcmc_fit.rds` are not opal files on either version.
* **NEWS 0.2.3**: each claim was checked against the code or a run (#322 apart from S1; #328 items 1-5; the #284 completion: BLAS probe in `opal_check()`, the warning on a passing check, `hessian_error`, the Newton-polish note at `R/opal-lifecycle.R:381-384`). The version is 0.2.3 in DESCRIPTION, README.Rmd and README.md, with no stale 0.2.2 mention. Fit-check records stay valid because the validation version is unchanged (`opal_validation_v3`).
* **Full suite** (`devtools::test`): FAIL 0, ERROR 0, SKIP 4, WARN 32, PASS 5603. The warnings are all existing WF-bin and cross-R ones; no catch warning leaks.
* **`R CMD check --no-manual --ignore-vignettes`** (`_R_CHECK_FORCE_SUGGESTS_=false`): Status 2 NOTEs (`.renvignore`; `head`/`tail` globals), both already on main. Examples OK. Tests FAIL 0 | WARN 32 | SKIP 7 | PASS 5560.
* **Test integrity**: the replaced dev assertions ("opal_baseline has none") are dev-only (#324) and correctly dropped. The new class-vector test fails without the release-only construction (`.opal_abort` absent).
