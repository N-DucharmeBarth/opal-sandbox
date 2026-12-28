# opal 0.2.4: port of the maintenance fixes to `main`

Branch `release-0.2.4` on the fork, on `upstream/main` 898a3853 (0.2.3). Model contract v6. No version, NEWS or README change (`news-draft.md` holds the NEWS section). #369 is not in it: its port waits on the local branch `local-369` (last section).

## Commits

| Commit | Content |
| --- | --- |
| 532dcff5 | cherry-pick `-m 1 -x` of 8a046d15 (PR 370: #356, #358) |
| 1933ce6a | cherry-pick `-m 1 -x` of c0128cf5 (PR 372: #357, #349) |
| ec4aa01a | cherry-pick `-m 1 -x` of 1e212697 (PR 374: #359, #368) |
| fbaddd39 | release-only: `R/conditions.R`, messages, tests, no new refusals |
| e2652343 | #338 by hand from b69f483b (PR 346) |
| c22a6dd3 | help sentences (can be changed or dropped alone) |
| ac98f987 | stored fits of 0.1.5 to 0.2.3 read without a warning about the model code (can be dropped alone) |
| fcd9bf4d | review findings S1, S2, N1, N2, N4 (`review.md`): code, help and tests |
| f378c5d4 | one test: the CRLF checksum of 0.2.3 is stated by value (a mutation of it was not caught before) |
| 7d29525c | T2: `opal_attach_fit()` warns about a length grid from the workspace when the object is not built |

The first three commits do not work on their own: they call `.opal_abort()` and other helpers that fbaddd39 adds.

## Conflicts and resolutions

* PR 370: `R/opal-legacy.R`, `dev/CONFIG-SPEC.md`, `test-opal-legacy.R` are not on `main` (removed). `R/opal-multistart.R`, `test-multistart.R`: only the `init_bias_adj_a` note; #355's `attach_retried` left out.
* PR 372: `R/opal-legacy.R`, `R/opal-setup.R`, `dev/CONFIG-SPEC.md`, `test-opal-setup.R` removed. Help of the bundled data rewritten for `main`: its `opal_baseline*` data are another model (test values, not a fit), and there is no `opal_baseline_bounds`. Texts on `opal_obj_index_q_length`, `opal_bounds_layout` and `configuration$setup` left out.
* PR 374: `R/opal-setup.R`, `dev/CONFIG-SPEC.md`, `man/opal_catchability.Rd`, `man/opal_estimates.Rd`, `test-opal-setup-catalogue.R` removed. `NAMESPACE`: only `methot_taylor_ramp` and `opal_bias_adjust` added.

## Where `main` differs from dev, by decision

| # | dev | `main` | Reason |
| --- | --- | --- | --- |
| 1 | a list that defines no length grid is refused by `opal_obj()` and `opal_update(data = )` | accepted; error `opal_data_length_grid` when the model is built | 0.2.3 accepted it and failed at the build |
| 2 | missing length vectors are always filled | not filled if the needed vectors are variables in the user's workspace; the build warns, also for `len_mid` alone (`opal_data_length_grid_workspace`), once per call | 0.2.3 used those variables; filling could change the numbers |
| 3 | `opal_update(x, data = x$data)` adds `len_mid` and clears a fit stored without it | nothing changes, the fit is kept | as 0.2.3 |
| 4 | a legacy fit whose map fixes random deviations drops the caller's object; if its `data` are not those of the object, `opal_fit_object()`, `opal_fit_report()` and `update_opal_fit()` then fail or report other values | rebuilt at first use, and used only if objective and report at the caller's parameters agree within 1e-8; else the caller's object with one warning (`opal_fit_object_not_rebuilt`) | those calls worked on 0.2.3 |
| 5 | a stored object with `-Inf` catch cannot be built, fitted or profiled | one warning per call, class `opal_data_catch_invalid`; the plots and `opal_attach_fit()`/`opal_attach_mcmc()` do not warn | 0.2.3 built and fitted it |
| 6 | start-of-fit warnings (#359, #368) | given once by `opal_profile()`, `opal_grid()` and `opal_grid_mcmc()` too; data the #368 check cannot read are skipped | on `main` every object comes from a data list, so each profile point would warn |
| 7 | any other checksum of `opal_model()` warns | the checksum of 0.1.5 to 0.2.3 is accepted, with LF and with CRLF line ends | see "Found on the way" |

Messages: `opal_bias_adjust_below_one` and `opal_init_bias_adj_default` name only the data-list route. `opal_setup_bias_adjustment` and the help section on keeping the adjustment in a configuration are left out (they need `opal_setup()`). `R/bias-adjustment.R` called `.opal_diagnose_tolerances()`, which `main` did not have; added to `R/opal-validation.R` (the only undefined function found).

## Refusals and behaviour not ported

* From #357: `opal_from_legacy()` and `opal_setup()` errors (no such functions).
* From PR 346, not points of #338, and most would refuse what 0.2.3 accepts: the `log_cpue_q` length check (`opal_obj_index_q_length`); default `q` resized to the index count; the class `opal_bounds_layout` and the check of the names of `upper`; the refusal of duplicate `makeadfun_args` in `opal_obj()`/`opal_update()` (the build still fails, as before); wording of `opal_fit()`'s failure line; benchmark tooling; `summary()` help. The names check of `upper` would catch bounds that 0.2.3 silently relabels: worth a warning in a later release.

New errors on `main`, all where 0.2.3 already failed: `opal_data_length_grid` at the build, and a legacy fit with `-Inf` catch in `opal_from_fit()`, `opal_save()` and `opal_read()` (same class as 0.2.3, new text). The errors of `methot_taylor_ramp()` and `opal_bias_adjust()` belong to new functions.

One visible change without a refusal: `include` of `opal_osa()`'s residual table is now `FALSE` for rows without a residual (#349). Code that counted `include` gets a smaller number; residuals and SDNR are the same.

## Help sentences

* **1/m** (#358): in `opal_check()`'s message and help.
* **`sigma_R`** (#377): confirmed. Opakapaka (`opaka_quickstart_inputs()`, penalised, `log_sigma_r` freed, its lower bound is 0.10):

  | Data | True value | Penalised estimate | Random-effect estimate |
  | --- | --- | --- | --- |
  | bundled | (fixed at 0.52 in the example) | 0.21 (0.215 from a start 1.5 times higher) | 0.46 |
  | 12 simulated sets | 0.52 | 0.10 (at the bound) in 6 sets, 0.17 to 0.35 in 6; mean 0.18 | 0.48, 0.62, 0.50, 0.39, 0.45 (first 5 sets) |

  Simulated with recruitment and initial deviations from N(0, 0.52), a bias adjustment of 1, and the example's own ramp in the penalised fits, starting at the true values. Random-effect fits had an adjustment of 1. One model only.
* **`tails = "truncate"`**: confirmed in `.opal_composition_registry()` and with an example (17 bins, `lf_minbin` 3, `lf_maxbin` 15, prediction equal to the data): observed end bins 60 and 7 of 100, predicted 60 and 7 with `"accumulate"`, 30 and 3 (before renormalising) with `"truncate"`. It needs a minimum or maximum bin inside the grid; compositions on their own bins are not pooled, so they are not concerned. The sentences say so.
* **`simulate()` sizes**: re-measured on `main`: opakapaka lengths -0.4%, `io_yft_data` lengths -5.1%, `main`'s `opal_baseline_data` 0.0% (its sample sizes are large; 1 of 210 length samples is empty). dev's -44% is not quoted, because `main` does not have those data.

## Found on the way

* `opal_model()` changed (#356), so its checksum changed for the first time since 0.1.5, and every stored fit gave "The model implementation checksum differs" 1 to 5 times per read and build. Objective and report are identical and the gradient is the same up to rounding (below; the reviewer measured a relative difference of 4e-16 where `sigma_R` is estimated), so ac98f987 accepts the old checksum, only while `opal_model()` is the compared version. `test-model-signature.R` fails when `opal_model()` changes, as a reminder. **For `main-into-dev`:** dev's `opal_model()` has the same checksum (the reviewer checked 1e212697 and b2fa93c0), so the list and its test can go to dev as they are. The commit text of ac98f987 says "identical" for the gradient; it was not rewritten.
* `opal_grid(directory = , resume = TRUE)`: the key of a checkpoint includes the checksum of `opal_model()`. For an object made again with 0.2.4, the scenarios are fitted again (same results); for an object read from a 0.2.3 file, the checkpoints are reused. Tested with the example model.

## Checks

* Search of `R/`, `man/`, `tests/`, `vignettes/`, `NAMESPACE`, `_pkgdown.yml`, README for dev-only names: none left. `codetools`: no undefined function.
* Every classed message and error that was ported is raised by at least one test on `main` (18 ids).
* Full suite from the source, `NOT_CRAN=true OPAL_EXTENDED_TESTS=true`, at c22a6dd3: 792 tests in 81 files, 6647 expectations, 0 failed, 0 errors, 4 skipped, 44 warnings. The last commit's test file and the `opal-fit` and `opal-object` tests were run after it: 357 expectations, 0 failed, 1 skipped.
* Skipped there: 2 self-tests (`OPAL_SELFTEST`), 1 benchmark (`OPAL_BENCHMARK`), and the fresh-process test, which needs an installed package (it can run under R CMD check). The self-tests and the benchmark were not run.
* `R CMD check --no-manual --ignore-vignettes` at the head, with the extended tests: 0 errors, 0 warnings, 2 NOTEs, those of `main` (hidden files; `head`/`tail`). Tests there: 6565 passed, 0 failed, 7 skipped, 35 warnings. The hidden-files NOTE also lists `.git`, because the tarball was built in a git worktree.
* Against installed 0.2.3 (same script in both libraries, `identical()`):
  * objective, gradient (at the start and at a nearby point) and full report of opakapaka, opakapaka with 16 random deviations, `io_yft`, `wcpo_bet` (grid supplied, `log_B0 = 15`), `opal_baseline` and `opal_example_inputs()`: identical;
  * default fits of opakapaka and the example model: same end point, objective, iterations and check metrics; a legacy fit: same report;
  * six files written by 0.2.3 (unbuilt, built with random effects, fitted twice, legacy, converted legacy) and the three bundled fits, read with `integrity` portable and exact, also with `rebuild = TRUE`: same values, same warnings;
  * `wcpo_bet_data` without the grid: fails on 0.2.3, builds now;
  * exported functions: all there; new are `methot_taylor_ramp()` and `opal_bias_adjust()`; only `get_recruitment_prior()` has a new argument, at the end (`fixed`). Bundled data identical.
* Fits stored by 0.2.0 to 0.2.2 were covered only through the bundled files, not through files made with those versions.
* `roxygenise()` leaves no change.

## Differences from dev's files

Compared with 1e212697. Files with no difference: `helper-bias-small.R`, `helper-spec-359.R`, `test-bias-adjustment.R`, `-defaults`, `-fixed`, `-one-refit`, `test-osa-residuals.R`, `test-spec-349-osa-include.R`, `test-spec-356-*`, `test-spec-358-*`, `test-spec-359-ramp.R`, `test-spec-359-refits.R`, `test-makeadfun-args-reserved.R`, `vignettes/assessment-tools.qmd`, and the help pages of `opal_osa`, `opaka_data`, `opaka_parameters`, `get_recruitment_prior`. The others:

| File | Why it differs |
| --- | --- |
| `R/conditions.R` | header comment only |
| `R/length-grid.R` | decisions 1 and 2 |
| `R/bias-adjustment.R` | no `opal_setup()` message or configuration help; `.opal_say_once()` (decision 6); `sigma_R` help |
| `R/composition-no-catch.R` | comment; unreadable data are skipped |
| `R/lambdas.R` | no configuration commands; 1/m; dev's other changes |
| `R/recruitment.R`, `R/model.R`, `R/opal-residuals.R`, `R/plots.R`, `R/opal-multistart.R` | ported parts are the same; the rest is stage 1a or #355. `.opal_build(catch = )` of dev is `.opal_build(warn = )` here since fcd9bf4d, because it now covers two warnings (three callers: `plots.R`, `opal-lifecycle.R`, `opal-mcmc.R`) |
| `R/opal-fit.R` | decisions 4 and 7; no `opal_bounds_layout`, no refusal of duplicates |
| `R/opal-io.R` | decision 5; bundled names listed in the recovery code (no `.opal_stored_model()`) |
| `R/opal-object.R`, `R/opal-lifecycle.R`, `R/opal-mcmc.R`, `R/opal-sensitivity.R` | decisions 1, 3, 5, 6; no configuration code |
| `R/opal-validation.R` | decision 5: `.opal_warn_catch_observations()` |
| `R/data.R`, `R/get-data.R`, `R/prep-lf.R`, `R/prep-wf.R` | help for `main`'s data; the `truncate` sentences |
| `test-length-grid.R`, `test-spec-338-*.R`, `helper-spec-338.R`, `test-initial-devs.R`, `test-simulate-random-effects.R`, `test-fit-start-warnings.R` | adapted to the decisions, with new tests for each |
| `test-bias-adjustment-shared.R`, `test-spec-359-*`, `test-spec-368-*`, `test-composition-no-catch.R`, `test-multistart.R` | tests that need `opal_setup()` or #355 left out |
| `test-bias-adjustment-config.R`, `test-cleanup-338.R`, `test-spec-338-docs/errors/rename.R` | not ported (configuration, or points not ported); the recovery tests of `test-cleanup-338.R` moved to `test-spec-338-makeadfun-args.R` |

## Open questions

1. Decision 7 (accept the old checksum): ruled, ac98f987 stays.
2. Decision 5 (`-Inf` catch warns, dev refuses): ruled, the refusal comes with 0.3.0; 0.2.x only warns.
3. `_test-times.csv` does not exist on `main`, so no rows were added.

## Review fixes (fcd9bf4d, f378c5d4)

| Finding | What was done |
| --- | --- |
| S1 | `.opal_equivalent_signatures` holds the LF and the CRLF checksum of 0.2.3 and of this version. The four values were calculated anew from the installed 0.2.3 and the head by writing the text with each line end; they equal the reviewer's. All pairs match, so a file of 0.2.4 from Windows also reads without the warning elsewhere. The comment and the commit say that Windows was not tried. The way the file is written is unchanged |
| S2 | the warning also comes when only `len_mid` is read from the workspace ("the model may read it from your workspace") |
| N1 | the warning moved from the runtime data to `.opal_build()`, next to the one about catch: once per `opal_build()`, `opal_fit()`, `opal_profile()`, `opal_grid()`, `opal_multistart()`, `opal_mcmc()` and `opal_read(rebuild = TRUE)` (tested). `opal_report()`, `opal_rtmb()`, the plots and the two `opal_attach_*()` functions no longer give it, as for the catch |
| N2 | an element that is in the list as `NULL` is filled, as without the workspace variable, and gives no warning; for an object not built yet the warning comes after the model is built, so a build that fails gives none; the text names only the vectors that are read from the workspace |
| N4 | comment and notes: "up to rounding" |
| S3, N3, N6 | NEWS draft: "Scripts that stop at warnings" with the classes and an example; `opal_fit_object_not_rebuilt`; the grid checkpoints under their own heading near the top |
| N5 | corrected above |

## #369 on `local-369` (f06ac44b, not pushed, not merged)

One commit on 7d29525c, from `origin/369-dm-rounding-message` at 50dbdaaa. PR 382 is now at 7a2d6e0a, where only the "= 1" sentence changed; nothing to port from that. If the head of PR 382 changes, compare `git diff 7a2d6e0a <new head> -- R/composition-schemes.R R/prep-lf.R R/prep-wf.R`.

* Ported: `.opal_dm_rounding()` with its constant, unchanged but for two comments; the message for direct calls; the help of both functions; tests. Left out: everything about configurations, imports, `weights()`, and the option `opal.dm_report_fisheries`.
* The class stays `opal_setup_dm_integerization`, although `main` has no `opal_setup()`: a script that catches it keeps working in the next minor release (ruled).
* **Differences from dev's text.** `lf_switch = 1` instead of `lf_switch = "multinomial"`. dev's "with lf_var_adjust = 1 and no lf_cap" (at 50dbdaaa; since corrected there) was not usable as written: `lf_var_adjust` needs one value per fishery, and `lf_var_adjust = 1` stops with "Variance adjustments must be finite and positive." The text here says "(counts in lf_wide that are not scaled down, lf_var_adjust 1 for these fisheries, no lf_cap)", and names `lf_var_adjust` and `lf_cap` only where they were used.
* It replaces "integerization skipped", which 0.2.3 prints for all three likelihoods.
* Each way out, run on `main` with `opaka_lf` scaled down by 50: (1) the fish measured, theta estimated for fisheries 1 and 3: message gone, fit converges (code 0), theta 774 and 50; (2) four bins combined into one: median loss 63% to 24% and 70% to 36%, still named, as the message says; with sizes of whole fish not scaled down it is gone (test); (3) `lf_switch = 1`: no message, fit converges.
* Against installed 0.2.3 (`identical()`): opakapaka data lists, objective and gradient at the start for 3 likelihoods x scaled or not x with or without a cap; `wcpo_bet` length and weight data lists for the multinomial and the Dirichlet-multinomial; 300 random small length data sets with random likelihood, adjustment, cap, `addtocomp` and minimum bin: all the same, no call stops.
* Bundled data at their full sizes: `opaka_lf` and `wcpo_bet_wf` none named; `wcpo_bet_lf` fishery 9 (1 of 88 left out), as on dev.
* Tests: `test-spec-369-dm-rounding.R` (dev's specification tests; those that used a configuration now make the same samples by a direct call; imports, model years and `use = FALSE` left out) and `test-dm-rounding-message.R` (from dev's `test-setup-start-messages.R`, plus the ways out).

## Checks of 2026-12-23 at b09765e2 (review fixes and #369)

* Full suite from the source on `local-369` (`NOT_CRAN=true OPAL_EXTENDED_TESTS=true`): 834 tests in 84 files, 6876 expectations, 0 failed, 0 errors, 4 skipped (the same four), 37 warnings. After that only two test files changed (the test of f378c5d4, and a muffled warning in `test-dm-rounding-message.R`); those files and `test-length-grid.R` were run again: 0 failed.
* The full suite was not run on `release-0.2.4` alone; the touched files and those of the object, fit, plot, file and cache functions were: 0 failed.
* `R CMD check --no-manual --ignore-vignettes --no-tests` on `local-369`: 0 errors, 0 warnings, the 2 NOTEs of `main`.
* `roxygenise()`: no change.
* 11 mutations of the new code: 10 failed a test at once, the 11th (the CRLF value of 0.2.3) since f378c5d4.
* The `suppressWarnings(classes = )` example of the NEWS draft was run, also with `options(warn = 2)`.

## Delta check (T1 to T5)

| Finding | What was done |
| --- | --- |
| T2 | `opal_attach_fit()` gives the length warning when the object has no build; one new test (all three vectors, `len_mid` alone, attaching again, built first). Not done as the reviewer suggested: `warn = is.null(x$build)` also gives the warning about `-Inf` catch, and `opal_check()` inside the same call then warns about the same cells again. With the change made here each route gives the length warning once, and the catch warnings are as before. On the user's own optimiser route with `check = FALSE`, `-Inf` catch stays without a warning, as before |
| T1 | the last way out ends with "lf_switch = 1, with log_lf_tau fixed in the map (NA)" (`wf` likewise) |
| T3 | a sentence in the help of both functions and in NEWS (inside the #369 entry) |
| T4 | "combine length bins of the composition data (can help)"; where scaled: "(can help, but no cure where var_adjust or a cap has scaled the sizes down)" |
| T5 | NEWS names `opal_setup_dm_integerization`, marked as waiting for #369 |

The third way out, run as printed on opakapaka with 200 simulated fish a sample scaled down by 40, starting from a map that estimated tau for fisheries 1 and 3 (3 Newton steps, check on):

| | tau still estimated | tau fixed, as printed |
| --- | --- | --- |
| lengths | converged, check passed (tau has no meaning; only its prior holds it) | converged, check passed |
| weights | converged, check **failed** (`log_wf_tau` "Bad") | converged, check passed |

dev: see `dev-t1.md`.

**Final checks.** Full suite at the head of `local-369`, f06ac44b (`NOT_CRAN=true OPAL_EXTENDED_TESTS=true`): 836 tests in 84 files, 6885 expectations, 0 failed, 0 errors, 4 skipped, 35 warnings. `roxygenise()`: no change on either branch. On `release-0.2.4` (7d29525c) the touched files and those of the object, fit, multistart, sensitivity and catch functions: 0 failed. R CMD check was not repeated after b09765e2.

## #380 on `local-380` (from f06ac44b)

The warning about `tails = "truncate"` with fish outside the size range, ported from `380-truncate-warning`: the direct route only, with its help, tests and vignette paragraph. It replaces the `truncate` sentences of c22a6dd3. Details and checks: `../prs/380-truncate-warning/notes.md`, last section.

## Gemini review fixes (`tmp-024-gemini-fixes`, 471e56ed, from 8012cb8d)

| Finding | Reproduced | What was done | Commit |
| --- | --- | --- | --- |
| 1 | yes (0.2.3 fits, objective 240.378323061; 8012cb8d stops) | steps and fleets read as subscripts; computation and text of every informing check inside `.opal_informing()`, the condition raised outside | ece0f0db, 8ac2eaff, 710c6856 |
| 6 | yes | `[[` in the #358 note, the length grid, the catch check, the removal switch and the record of `opal_bias_adjust()` | ece0f0db, 8ac2eaff, 710c6856, 86369428 |
| 9 | yes | `.opal_fishery_fitted()`: switch `NA` or 0, and lambda not 0; used by #368, #369, #380 | 710c6856 |
| 7 | yes (edges 1, 11, 12) | the message for weights says "with wf_upper_edge the upper edge of the last bin"; test follows it (1, 11, 21) | 37e9f263 |
| 4 | yes | class `opal_makeadfun_args_duplicate`, in the NEWS table | 2f6e6103 |
| 5 | yes, by the new test | warning in `.opal_from_fit()`: `opal_from_fit()`, `opal_read()`, `opal_save()` of a legacy fit, once; not for plots; projections once | 9b1445ef |
| 10 | yes, by a test on the report | wording in message, `?opal_build`, NEWS | c8907c17 |
| 2 | yes | the build before the refit does not check `x$parameters` against the bounds (`.opal_build(check_bounds = FALSE)`); `opal_build()` unchanged | 35634126 |
| 3 | yes | written whenever the block is estimated | 86369428 |
| 8 | yes | a prior counts only with a weight above 0 on an estimated element, read from the data the model was built with | 4040d2ce |
| Question 1 | no bundled case | the warning covers b above 1/m | 471e56ed |

**Sweep.** 263 calls with real bad input (fractions, NA, factors, characters, logicals, wrong lengths, missing and `NULL` fields, similar names, functions) on installed 0.2.3, 8012cb8d and the new head: 187 run in 0.2.3. At 8012cb8d 8 of these stopped: a fractional step (2 kinds) and a fractional fleet, each for two likelihoods (#368), and `prep_wf_data()` with an unusable `removal_switch_f` for two likelihoods (#380). At the head all 187 run with identical values. Also found: a factor as step gave R's own unclassed warnings (#368); a field such as `removal_switch_f_old` silenced #369 and #380. No failure found in #357, #359 or #338, which are protected now too. `test-informing-checks.R` keeps the cases.

**Classes.** A script compared all `warning()`, `.opal_warn()`, `message()` and `.opal_inform()` calls with 898a3853: no new warning without a class, and the NEWS table has exactly the 7 classes in the code. Three messages of `opal_bias_adjust()` itself (`bias_adjust_approximate`, `_tolerance`, `_fixed`) are not in NEWS; the function is new.

**Question 1.** Shared deviations: none in the bundled data and maps, the stored fits in `inst/extdata`, the articles or the help examples (only `NA` or one each), so the warning was added. It keeps the class `opal_bias_adjust_below_one`. Only with a recruitment lambda of 1: with another lambda, 1/m is not the value needed. A test runs the check on the bundled models. `test-bias-adjustment-shared.R` asserted no warning for b = 1 on a shared deviation; changed to one warning.

**dev** (b7be73e9): no commit applies without conflicts. Relevant there: ece0f0db, 710c6856 (its #380 part after PR 386), 37e9f263, 2f6e6103, c8907c17 (wording), 35634126, 86369428, 4040d2ce, 471e56ed. Not 8ac2eaff and 9b1445ef: dev has neither the workspace nor the catch warning.

**Checks** (extended). The test files of the wave and of the touched functions: 360 tests, 4662 expectations, 2 failures, both the assertion in `test-bias-adjustment-shared.R` above; that file after the change: 0 failed. 1 skipped (needs the installed package). `roxygenise()`: no change. Not run: full suite, R CMD check, the 0.2.3 comparison scripts.
