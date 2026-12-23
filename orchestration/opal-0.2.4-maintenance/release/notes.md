# opal 0.2.4: port of the maintenance fixes to `main`

Branch `release-0.2.4` on the fork, on `upstream/main` 898a3853 (0.2.3). Model contract v6. No version, NEWS or README change (`news-draft.md` holds the NEWS section). #369 is not in it yet.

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

The first three commits do not work on their own: they call `.opal_abort()` and other helpers that fbaddd39 adds.

## Conflicts and resolutions

* PR 370: `R/opal-legacy.R`, `dev/CONFIG-SPEC.md`, `test-opal-legacy.R` are not on `main` (removed). `R/opal-multistart.R`, `test-multistart.R`: only the `init_bias_adj_a` note; #355's `attach_retried` left out.
* PR 372: `R/opal-legacy.R`, `R/opal-setup.R`, `dev/CONFIG-SPEC.md`, `test-opal-setup.R` removed. Help of the bundled data rewritten for `main`: its `opal_baseline*` data are another model (test values, not a fit), and there is no `opal_baseline_bounds`. Texts on `opal_obj_index_q_length`, `opal_bounds_layout` and `configuration$setup` left out.
* PR 374: `R/opal-setup.R`, `dev/CONFIG-SPEC.md`, `man/opal_catchability.Rd`, `man/opal_estimates.Rd`, `test-opal-setup-catalogue.R` removed. `NAMESPACE`: only `methot_taylor_ramp` and `opal_bias_adjust` added.

## Where `main` differs from dev, by decision

| # | dev | `main` | Reason |
| --- | --- | --- | --- |
| 1 | a list that defines no length grid is refused by `opal_obj()` and `opal_update(data = )` | accepted; error `opal_data_length_grid` when the model is built | 0.2.3 accepted it and failed at the build |
| 2 | missing length vectors are always filled | not filled if the needed vectors are variables in the user's workspace; `opal_build()` warns (`opal_data_length_grid_workspace`) | 0.2.3 used those variables; filling could change the numbers |
| 3 | `opal_update(x, data = x$data)` adds `len_mid` and clears a fit stored without it | nothing changes, the fit is kept | as 0.2.3 |
| 4 | a legacy fit whose map fixes random deviations drops the caller's object; if its `data` are not those of the object, `opal_fit_object()`, `opal_fit_report()` and `update_opal_fit()` then fail or report other values | rebuilt at first use, and used only if objective and report at the caller's parameters agree within 1e-8; else the caller's object with one warning (`opal_fit_object_not_rebuilt`) | those calls worked on 0.2.3 |
| 5 | a stored object with `-Inf` catch cannot be built, fitted or profiled | one warning per call, class `opal_data_catch_invalid`; the plots and `opal_attach_fit()`/`opal_attach_mcmc()` do not warn | 0.2.3 built and fitted it |
| 6 | start-of-fit warnings (#359, #368) | given once by `opal_profile()`, `opal_grid()` and `opal_grid_mcmc()` too; data the #368 check cannot read are skipped | on `main` every object comes from a data list, so each profile point would warn |
| 7 | any other checksum of `opal_model()` warns | the checksum of 0.1.5 to 0.2.3 is accepted | see "Found on the way" |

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

* `opal_model()` changed (#356), so its checksum changed for the first time since 0.1.5, and every stored fit gave "The model implementation checksum differs" 1 to 5 times per read and build. Objective, gradient and report are identical (below), so the last commit accepts the old checksum, only while `opal_model()` is the compared version. `test-model-signature.R` fails when `opal_model()` changes, as a reminder. **For `main-into-dev`:** dev's `opal_model()` has another checksum, so there that test must be dropped or both values set anew.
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
| `R/recruitment.R`, `R/model.R`, `R/opal-residuals.R`, `R/plots.R`, `R/opal-multistart.R` | ported parts are the same; the rest is stage 1a or #355. `plots.R` uses `.opal_build(catch = FALSE)` as dev does |
| `R/opal-fit.R` | decisions 4 and 7; no `opal_bounds_layout`, no refusal of duplicates |
| `R/opal-io.R` | decision 5; bundled names listed in the recovery code (no `.opal_stored_model()`) |
| `R/opal-object.R`, `R/opal-lifecycle.R`, `R/opal-mcmc.R`, `R/opal-sensitivity.R` | decisions 1, 3, 5, 6; no configuration code |
| `R/opal-validation.R` | decision 5: `.opal_warn_catch_observations()` |
| `R/data.R`, `R/get-data.R`, `R/prep-lf.R`, `R/prep-wf.R` | help for `main`'s data; the `truncate` sentences |
| `test-length-grid.R`, `test-spec-338-*.R`, `helper-spec-338.R`, `test-initial-devs.R`, `test-simulate-random-effects.R`, `test-fit-start-warnings.R` | adapted to the decisions, with new tests for each |
| `test-bias-adjustment-shared.R`, `test-spec-359-*`, `test-spec-368-*`, `test-composition-no-catch.R`, `test-multistart.R` | tests that need `opal_setup()` or #355 left out |
| `test-bias-adjustment-config.R`, `test-cleanup-338.R`, `test-spec-338-docs/errors/rename.R` | not ported (configuration, or points not ported); the recovery tests of `test-cleanup-338.R` moved to `test-spec-338-makeadfun-args.R` |

## Open questions

1. Decision 7 (accept the old checksum): keep the last commit, or let stored fits warn?
2. Decision 5 (`-Inf` catch warns, dev refuses): in which release should the refusal come to `main`?
3. `_test-times.csv` does not exist on `main`, so no rows were added.
