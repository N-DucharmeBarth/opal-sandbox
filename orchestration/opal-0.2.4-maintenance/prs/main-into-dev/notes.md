# `main-into-dev`: code and help (`mid-content`)

Base: c4926d37 (dev with PRs 385 to 401). Branches in `/home/user/opal-mid`, not pushed: `mid-content-2` (f0d98c61, this file), `mid-docs-2` (5fb89f54). The originals `mid-content` (cac328b9) and `mid-docs` (7fecf53f) start from 59bd47ab and are unchanged. Compared with the release at 58750fe7. This file has the SHAs of `mid-content-2`, except in "Checks", where each check names the commit it ran on (branch `mid-content` or its state before a rebase).

## Commits

| Commit | Item | Content |
| --- | --- | --- |
| 66ab952c | 1 | fits stored by 0.1.5 to 0.2.3 read without a warning about the model code |
| 652bc9aa | 3 | rounding message of direct calls, help, CONFIG-SPEC |
| 63bc674c | 4 | help sentences (1/m, `sigma_R`, simulated sizes) |
| d5da0a31 | 5 | help of `opal_profile()` and `opal_mcmc()` |
| 5788198a | 6 | version 0.2.9000 |
| 75680359 | 6 | no version warning for a legacy fit whose model code is the same (needs 66ab952c) |
| 6b97b62d | 2 | a legacy fit that cannot be rebuilt keeps the caller's object, with a warning |
| 4e30e5fb | 3 | `opal_setup()`'s rounding message also says "can help" |
| fc88b653 | G | checks that only inform never stop a preparation, a setup or a fit (ece0f0db and dev's own checks) |
| adbb02af | G | one rule for the fitted fleets (710c6856) |
| 6ad7c387 | G | `wf_upper_edge` in the message and help (37e9f263) |
| ee1f4ab5 | G | class `opal_makeadfun_args_duplicate` (2f6e6103) |
| 98ef33f9 | G | wording on `-Inf` catch (c8907c17) |
| 2e1879a5 | G | refit of a legacy fit just outside a bound (35634126) |
| ee273623 | G | adjustments that are all 0 are written (86369428) |
| cdc733a1 | G | a prior without weight is no reason to refuse (4040d2ce) |
| 06fde344 | G | warning above 1/m; class `opal_bias_adjust_value` (471e56ed, a582724a) |
| f1276c0f | 7 | the short import test of `test-truncate-tails.R` names its fisheries |
| 6f40f15e | M1 | a profile or grid gives each warning of the start of a fit once |
| 56649b01 | M5 | comment on the rebuilt legacy fit: the same to 1e-8 |
| 592b07b9 to 9d96aeea (12) | OSA | the fix of `opal_osa()` for random effects, one commit for each of the release (section 10) |
| e00dafcc | OSA | test: `opal_osa()` of a configured fit |
| f0d98c61 | 7 | times of the test files that dev has no row for or that changed |

G: fixes of the Gemini review (round 3, section 8). The two rows before them were added after the rulings of 2026-12-23.

## 1. Accepted checksums of `opal_model()` (66ab952c)

* **#297 did not change `opal_model()`.** `R/model.R` differs from 1e212697 only in `opal_globals()` (two entries added). The formals and body give the same checksums at 1e212697, 8012cb8d and here:

  | | LF | CRLF |
  | --- | --- | --- |
  | this version (`current`) | `edd474ef83b700dd17ebdd15d6a3bcfc` | `4b96f17387d3a12be2fff771344c4d7f` |
  | 0.2.3 (`earlier`) | `2474a488ded56f0666bc51793ce127fb` | `aa398708a97d185c3bed357074a7b8bc` |

* The two versions were compared again on dev, in two ways: the `opal_model()` of v0.2.3 inside dev's package, and the installed 0.2.3 against the installed b7be73e9. 17 models: opakapaka (penalised, random `rdev_y`, `sigma_R` estimated with both), `io_yft`, `opal_baseline`, `wcpo_bet` with its compositions and `log_B0` 15, the three example models, the three bundled fits, and four of these through `opal_from_legacy()` and `opal_setup()`. Objective, gradient, joint gradient and report, each at the start and at a nearby point.
  * Objective and report: `identical()` in all.
  * Gradient: `identical()` in 13. In the other four (`sigma_R` estimated, `wcpo_bet`) the largest absolute difference is 1.4e-13 (opakapaka) and 2.9e-11 (`wcpo_bet`, objective 5.5e6): rounding, as the comment in the code says.
* 0.1.5 itself was not compared; the release's comment ("0.1.5 to 0.2.3") is kept. The bundled fits of 0.1.4 and 0.1.5 hold the accepted checksum. The CRLF values were calculated, not tried on Windows.
* Effect on dev: before, reading a fit of 0.2.3 or a bundled fit warned 1 time, 3 times with `rebuild = TRUE`. Now no warning.
* Code and test are those of the release. Without the code, all 3 tests fail.

## 2. Legacy fits whose map fixes random deviations (6b97b62d)

* **Confirmed on dev** (small model, first of the random `rdev_y` fixed by the map, legacy `opal_fit(data, obj, opt)`):

  | Stored `data` | dev | 0.2.3 | 0.2.4 |
  | --- | --- | --- | --- |
  | those of the object | same report | same | same |
  | catch x 1.01 | **another report, no warning** (largest difference 4468) | caller's report | caller's report, one warning |
  | catch x (1 + 1e-7) | another report, no warning (0.045) | caller's | caller's, one warning |
  | catch missing | error "object 'catch_obs_ysf' not found" in all three functions | caller's | caller's, one warning |

* **An earlier ruling is replaced.** The review of PR 370 found this (G2), and it was accepted because such a fit "now stops with an error" (`STATUS.md` 2026-12-22, PR text). It does not always stop: where the two objectives agree within 1e-6, the functions return the values of another model in silence. Ruled 2026-12-23: a wrong answer in silence, so the solution of 0.2.4 is taken.
* Code and test are those of the release, plus a CONFIG-SPEC row `fit_object_not_rebuilt` in "Conditions of fitting, checking and plotting". The table's cases now behave as 0.2.4. Without the code, 4 expectations fail.

## 3. Rounding message of direct calls, #369 (652bc9aa)

* The multinomial: `lf_switch = "multinomial", with log_lf_tau fixed in the map (NA)` (`wf` likewise).
* Combining bins: always "(can help)", or "(can help, but no cure where var_adjust or a cap has scaled the sizes down)".
* Help of both functions: give the switch in the call. CONFIG-SPEC row updated.
* `opal_setup()` (4e30e5fb, ruled 2026-12-23): also "(can help)", or "(can help, but no cure ...)" instead of "(helps, but no cure ...)": counts scaled down before opal gets them cannot be seen there either. Two assertions are stricter and fail without the change.
* Not taken over: the release names `lf_var_adjust` only where it was used, and says "counts in lf_wide that are not scaled down". dev's sentence is another one and was not in the item.
* Three assertions are stricter; one new test (the gradient of an estimated `log_lf_tau` is 0 with the multinomial, and the parameter is gone once fixed). The assertions fail without the change; the new test describes the engine, so it passes without it.

## 4. Help sentences (63bc674c)

1/m (`opal_check()`: message and help), `sigma_R` (`methot_taylor_ramp()`, `opal_bias_adjust()`), sizes in `simulate()` (`opal_build()`).

* Added to the release's text: 44% fewer fish for `opal_baseline_data`, because dev has these data. Measured by simulating: lengths 207 of 367.5, weights 495 of 881.8; opakapaka 11353 of 11396.7 (0.4%), `io_yft_data` 5.1%.
* `sigma_R` on the bundled opakapaka data: 0.212 on dev, lower bound 0.10, as in the release notes. The 12 simulated sets were not run again.
* The assertion in `test-initial-devs.R` is stricter and fails without the change.

## 5. Penalty for infeasible catch (d5da0a31)

Checked: it is in `do_dynamics()` (`R/dynamics.R`; `R/model.R` only adds it to the objective): `sum_F <- sum(F_f)`, then `posfun(1 - sum_F)`. `F_f` is a fleet's rate before selectivity, so ages do not count. `opal_baseline` with `log_B0` lowered by 0.05: penalty 109.2, largest rate at age 0.487 (0 and 0.419 before), as DESIGN section 9 says. A paragraph of one sentence in each help page. No test (help only).

## 6. Version 0.2.9000 (5788198a, 75680359)

| Where | Reaction |
| --- | --- |
| legacy `opal_fit` files (`read_opal_fit()`, `opal_read()`, `rebuild_opal_object()`) | **new warning** "The saved fit used opal 0.2.3; the current version is 0.2.9000." for every such file saved so far, on dev too; twice with `rebuild = TRUE`. Fixed in 75680359 |
| objects of `opal_obj()`, the bundled fits | none: they compare contract and checksum, not the version |
| `opal_grid(resume = TRUE)` | none: the key has no version |
| `print()`, `summary()`, benchmark metadata, `data-raw/` scripts | record or print the version |
| benchmark baselines | `packages` is metadata, not compared |
| reference harness | names 0.2.1 itself; its tests read the running version |
| workflows | none reads the version. `R CMD check` does not use `--as-cran`, which would note the large version component |
| pkgdown | release or development mode comes from the branch name (`pkgdown.yaml`), not from the version. The dev site will show 0.2.9000 |
| renv | `opal` is not in `renv.lock` |
| sandbox scripts | test `>= "0.1.1"` only |
| README | says "current release 0.2.3" (`README.Rmd`, `README.md`). A merge with `-s ours` keeps that; nobody has this in the list |

**75680359** (can be dropped alone): `opal_fit_compatibility()` gives the version message only beside the warning about another `opal_model()`. The result still holds both versions (`saved`, `current`). This also silences it for fits of 0.2.0 to 0.2.4 with the same model, for which `main` 0.2.4 still gives it. What is lost: a hint that other engine code may have changed; the rebuild still compares the objective (1e-6). The new test fails without it.

## 7. `_test-times.csv` (f0d98c61)

**Outdated by dev:** dev refreshed the file from a hosted run at 59bd47ab, so only the 11 rows of f0d98c61 are ours now, and dev shortened the import test itself. What follows is the history.

* Measured as the release leg does: `tests/testthat.R` with `OPAL_TEST_TIMES_FILE`, the installed package, `NOT_CRAN=true`, no extended tests, one process. CONTRIBUTING wants the numbers from the hosted `test-times` artifact, which needs a push; a header line says that these are local, as #307 and #337 did.
* 28 rows: all test files without a row. Besides those of 370, 372, 374, 382, 386 and this branch: `form-registry` (383), `setup-start-messages` (354, changed by 382), `io-yft-matches-0.2.0`, `io-yft-new-interface-part1`, `-refined` (332), `verb-gaps` (341).
* Ten files that have a row were run too, to compare: this machine took 1.23 times as long in total. Not scaled.
* Over the 60 s that the report warns about for a new file: `setup-start-messages` 152 s, `truncate-tails` 98 s. The report will also say so for the merge PR if these files are in its diff.
* `benchmark-models` had 2 errors in this run only, because it stood outside a checkout (`OPAL_BENCHMARK_ROOT`); it is one of the ten and got no new row.

**Why `test-truncate-tails.R` takes 98 s:** 90 s are one test, "an import is checked, unchanged and with its compositions prepared again". It builds no model. It imports `opal_baseline` twice (10 s each) and sets up four different configurations (13 to 15 s each), with 292,760 composition rows. Nothing is made twice, so there is nothing to share; left as it is. Measured only: with the first 5 samples of each fishery (10,325 rows) an import takes 0.4 s and a setup about 2 s, so the test would take about 10 s with the same model, fisheries and assertions, but less data.

**Shortened on `mid-content` in 08937e7c; dev's own version replaces it** (98 s to 15 s). Not the first five samples of each fishery, as proposed: with those only fishery 10 has fish outside the length bins, and fishery 8, which an assertion removes, has none. Now five samples per fishery, those with fish below the first bin first. The same fisheries are named as with all samples (length 8, 9, 10, 14; weight 1, 2, 3, 4, 6, 7, 15), and the test asserts these lists.

## 8. Gemini fixes (round 3)

**Differs from the release on purpose:** a stored `-Inf` catch stays an error on dev, and a list without a length grid stays refused. 8ac2eaff and 9b1445ef are not brought over.

**The checks that only inform, with bad input (finding 1).** 39 data fields, the maps, the parameters and the tables of a configuration were each changed in up to 26 ways (text, fractions, factors, missing, infinite, empty, other lengths, absent and so on). Each case ran three times: as is, without the checks, and without all messages of `opal_setup()`. A case counts as stopped when it runs only without the checks.

| | cases | run without the checks | stopped by a check | R's own unclassed warnings |
| --- | --- | --- | --- | --- |
| before (dev with rounds 1 and 2) | 5125 | 2632 | 79 | 17 |
| after | 5125 | 2632 | 0 | 0 |

* Before, 70 of the 79 were in `opal_setup()` of an import and 9 in a fit started from a data list. The checks were #368 (`lf_year_fi`, `lf_n_f`, `lf_fishery_f`, `first_yr` and the weight fields) and #380 (`lf_minbin`, `lf_maxbin`, `lf_n`), and `log_lf_tau` or `log_wf_tau` in the map with a wrong length.
* Most realistic: a fraction in `lf_year_fi`, `lf_fishery_f` or the weight fields, which the likelihood cuts to a whole number. The error was "invalid format '%d'".
* No result differed with or without the checks. The other messages of `opal_setup()` stopped nothing.
* Two cases crash the engine itself (`lf_addtocomp` as a factor or a date in a data list), with and without the checks. Not changed.

**Question 1, warning above 1/m:** no bundled data list, stored fit, configuration, example or article gets it. None shares a recruitment or initial deviation; the sharing in the articles is of selectivity. A test covers the bundled models and configurations.

**Figures of the penalty (d5da0a31):** right on dev: 0 to 109.2 for `log_B0` lowered by 0.05, largest harvest rate at age 0.42 to 0.49. The release has other data under the name `opal_baseline` (`log_B0` 20, largest rate 1e-4), so the penalty there is 0. The commit message now names dev's data.

**#348 (PR 387):** no conflict. It adds names to the `opal_setup()` result and a catalogue test that every id in the code has a CONFIG-SPEC row and the reverse; the new ids pass it.

**#379, tested at 2c475f9f before it was on dev** (now merged; the conflicts are in section 10):

* `git merge-tree`: two conflicts, both of lines added at one place. `R/opal-object.R`, `opal_build()`: keep #379's block, then this branch's `if (check_bounds && ...)`. `dev/CONFIG-SPEC.md`: keep this branch's three rows and add #379's `obj_bundled_map_unused`; its own `init_bias_adj_default` row still has the old class name.
* The tree merged this way in a scratch folder: 20 test files (9 of this branch, 11 of #379), 0 failed.
* `.opal_setup_message_bias_fixed` (`opal_setup()`): stopped none of 1196 cases with changed maps and parameters rows.
* `init_from()`: its new code stops 10 of 468 calls that dev accepted (12 on c4926d37), when `bias_adj_y`, `init_bias_adj_a`, `lf_switch` or `wf_switch` of the fitted object is text or a list. The bias adjustment part also sets values, so it is not only a message. The engine is unlikely to have fitted such data, so this is minor.
* `.opal_init_lost()` has its own rule for a fitted fleet: only a removal switch of 1 leaves it out, and a lambda of 0 does not. It could use `.opal_fishery_fitted()`.
* `.opal_message_bundled_unused()` runs in `opal_build()` without protection; not tested with bad input.

## 9. Review of the assembled branch (M1, M5)

**M1 (6f40f15e):** `.opal_say_once()` as in 0.2.4, in `opal_profile()`, `opal_grid()` and `opal_grid_mcmc()`. It covers `opal_bias_adjust_value`, `opal_composition_no_catch` and the note `opal_init_bias_adj_default`; the other two classes of 0.2.4 are errors on dev.

* It compares the full text, so a message that differs between scenarios comes for each. Tested with scenarios of other data, and with a posterior grid.
* `opal_setup()` route: a grid or profile of a configured fit gives the bias warning and the note (with its commands for `cfg`) once, and does not repeat the warning about samples without catch that `opal_setup()` gave (except a profile with `prior_mapped_only`, or a scenario with new data, where dev drops the setup record: then once).
* As in 0.2.4 since 8d4e4465, with `options(warn = 2)` nothing is held back. There a warning stops its fit, and holding back the later ones made only the first two of three scenarios fail.
* `opal_bias_adjust()` keeps dev's own way, which already warns once.
* Warnings of the check (parameters at a bound, lambdas) still come for each scenario, as in 0.2.4.
* The release's test is there, extended; three of its tests fail with the old `R/`.

**M5 (56649b01):** comment only.

## 10. Onto c4926d37, with the OSA fix (2026-12-24)

**Conflicts of the rebase.** `mid-docs`: none. `mid-content`:

| File | dev changed | we changed | Resolved | Second pair of eyes |
| --- | --- | --- | --- | --- |
| `R/opal-mcmc.R` | references of SparseNUTS after the details | a paragraph on the catch penalty at the same place | our paragraph, then dev's references | no |
| `R/opal-object.R`, `opal_build()` | #379's message on the bundled map, before the bounds check | `check_bounds` in that check | dev's block, then `if (check_bounds && ...)` | **yes** |
| `dev/CONFIG-SPEC.md`, table of `opal_fit()` ids (4 commits) | rows `fit_attach_failed`, `obj_bundled_map_unused` | rows `fit_object_not_rebuilt`, `makeadfun_args_duplicate`; text of `init_bias_adj_default` | all rows, `init_bias_adj_default` in our text | no |
| `tests/testthat/test-truncate-tails.R` | its own short import test (3 samples with most and 2 with least below the range), and a check on the whole tables | our short import test | dev's version, plus our assertion that the 4 and 7 fisheries are named | **yes**: our commit became this assertion |
| `tests/testthat/_test-times.csv` (3 commits) | refreshed from a hosted run | local rows | dev's file; our two times commits dropped, one new commit at the end | no |

**Ported from a582724a..58750fe7:** the 12 commits of #393, one for one. Conflict: the help of `opal_osa()` (dev's references stay, after the new text on the SDNR). `NEWS.md` is left out, it comes with the merge. 8d4e4465 (`warn = 2`) was already in 6f40f15e. One test needed a change: "opal_globals covers every package function and object the model uses" found dev's function `priors()`, where the model means its data `priors`; that name is left out of the check (**second pair of eyes**).

**Remaining differences from 58750fe7 in the OSA code:**

* `R/osa-distributions.R`: none.
* `R/likelihoods.R`: help of `lf_addtocomp` and `wf_addtocomp` only (dev, #352).
* `R/model.R`: `opal_globals()` has dev's nine extra helpers.
* `R/opal-residuals.R`: only dev's names and calendar for configured models (`dataset`, `year`, `season`, `time`), the help on them, the references, and the plots' theme, axis and panel order. All code that calculates a residual or a reason is the same.
* Measured: five small models (multinomial with fractions, Dirichlet, Dirichlet-multinomial, an index outlier of 19, lambdas), each with fixed and with random effects: residuals, summary and messages `identical()` to 58750fe7. The same models through `opal_from_legacy()` and `opal_setup()`: the same residuals and reasons, under the configuration's names. e00dafcc tests this.

**Other places on dev:** nothing in `R/` calls `oneStepPredict()` or a composition density past the new code. Two texts are not changed:

* `dev/vignettes/bet.qmd` (line 1552, also in 0.2.4) calls `oneStepPredict()` itself for the index residuals of a fixed-effect fit, with the default walk that gives 3 to 4 for every larger outlier. The `type == "cpue"` rows of `opal_osa()`, which the article calls anyway, are exact there.
* `dev/ENGINE-SPEC.md` (section 3, line 178) proposes one `oneStepPredict()` call for the whole-count cells and one for the Dirichlet cells. The fix needs more: longer walks for outliers, the sample size as data, logit shares. #300 and #312 should take this from 0.2.4.

**PR 404 (#388):** no text conflict with `mid-content-2`, `mid-docs-2` or the trial (`git merge-tree`, at d7964147). On the merged tree nine test files (its three, names, estimates, catalogue, bounds, OSA) have 0 failures.

**Trial:** `assemble.sh 58750fe7 c4926d37` in `/home/user/opal-mtd`, branch `local-main-into-dev`; the trial before it is kept as `local-main-into-dev-1` (14c63730). It differs from `mid-content-2` only in `NEWS.md`, the README, `dev/DESIGN.md` and `.github/CONTRIBUTING.md`.

**On the day of the release:**

1. Port what the release gets after 58750fe7 (`git cherry-pick`, without `NEWS.md`).
2. If dev has moved, rebase both branches and set `BASE` in `assemble.sh`.
3. Run `assemble.sh` with the merge commit of 0.2.4 on `upstream/main` in place of 58750fe7.
4. Check the date in NEWS, run the suite, and refresh the 11 local rows of `_test-times.csv` from the hosted run. `test-osa-random-effects.R` takes 478 s without the extended tests; the decision to move its slow test is still open.

## Checks

On c4926d37 (state of `mid-content-2`, extended tests):

* The affected test files (47 for the resolutions, 9 for the port): 0 failed, 0 errors at the end. `test-model-weight-integration.R` failed once, on the name `priors` (section 10), and passes since.
* **No result changes:** engine inputs, objective, gradient, joint gradient and report of the 17 models against c4926d37: all `identical()`.
* `roxygenise()`: no change.
* Not run: the full suite, R CMD check, vignettes, benchmark, Windows.

After the review, at cac328b9: 29 test files (fit start, profile, grid, multistart, MCMC, bias adjustment, catalogue; extended tests): 0 failed, 1 skipped (needs an installed package). `roxygenise()`: no change. The full suite was not run again.

Round 3, at ed770ace:

* **No result changes:** engine inputs, objective, gradient, joint gradient and report of the 17 models against 59bd47ab: all `identical()`. Run at 08937e7c; ed770ace changes only `_test-times.csv`.
* **Full suite** (`NOT_CRAN=true OPAL_EXTENDED_TESTS=true`, two processes): 128 files, 1771 tests, 19126 passed, 0 failed, 0 errors, 13 skipped, 35 warnings.
* **Each commit of the Gemini fixes** (before the rebase), its touched test files: 0 failed with it; failures or errors with the `R/` of the commit before it.
* `roxygenise()`: no change.
* Not run: R CMD check, the self-tests, the benchmark, vignettes, Windows, and the comparisons with opal 0.2.1 (run in round 1 only).

Rounds 1 and 2:


* **No result changes:** engine inputs, objective, gradient, joint gradient and report of the 17 models of item 1 at 685020c6 against b7be73e9: all `identical()`.
* **Full suite** at 685020c6 (`NOT_CRAN=true OPAL_EXTENDED_TESTS=true`, two processes): 118 files, 1657 tests, 16580 expectations passed, 0 failed, 0 errors, 13 skipped, 35 warnings. The warnings are in four files and are the same in number at 442ac136.
* Skipped: 9 comparisons with an installed opal 0.2.1 (run separately, next line), 1 fresh-process test (needs an installed package), 1 benchmark, 2 self-tests.
* **With opal 0.2.1 installed** (own library, `OPAL_REFERENCE_REQUIRED=true`): `test-reference-harness.R` 328 and `test-reference-0.2.1.R` 4 passed (the four bundled models), 0 failed, 0 skipped.
* After it only `_test-times.csv` changed: `test-test-times-report.R` 64 passed, 0 failed.
* Touched test files alone: `model-signature` 25, `setup-start-messages` 410, `spec-369-dm-rounding` 133, `initial-devs` 27, `spec-358-init-bias-adj` 17, `opal-fit` 45 passed; 0 failed.
* `roxygenise()` at the head: no change.
* After cd66139a and 465085c6 only the touched files were run: `setup-start-messages` 410, `spec-369-dm-rounding` 133, `simulate-random-effects` 53, `opal-fit` 45, `model-signature` 25 passed; 0 failed. `roxygenise()`: no change.
* Not run: R CMD check, the self-tests, the benchmark, vignettes, Windows.

## Rulings of 2026-12-23

Item 2 applied; 685020c6 stays; the orchestrator takes the README in the merge; "can help" also in `opal_setup()`.

## Open

* `opal_osa()` texts in `bet.qmd` and `ENGINE-SPEC.md`, see section 10.
* `.opal_init_lost()` (#379) still has its own rule for a fitted fleet (a lambda of 0 does not count as left out).

## 11. Rebase onto dev b5d3d735 (PRs 402, 404), orchestrator, 2026-12-24

Branches `mid-content-3` (25dc083c), `mid-docs-3`; trial 720b171a (`tmp-main-into-dev-0.2.4-trial`).

* `R/bias-adjustment.R`: #298 gives `.opal_setup_message_bias_adjustment()` the new engine's inputs (`.opal_bias_engine_inputs()`); ours protects the computation with `.opal_informing()`. Both kept.
* `dev/CONFIG-SPEC.md`: #298's row `setup_parameter_unused` and our text of `setup_bias_adjustment`.
* **Not a text conflict (second pair of eyes):** `.opal_bias_has_prior()` built the runtime data, which stops for the new engine's inputs (no length grid); `.opal_informing()` hid that, so the message on the bias adjustment was lost. It now reads the priors directly (`prior_mapped_only` only matters for elements that the map fixes, which do not count), and `.opal_bias_engine_inputs()` passes the priors' lambdas and the lambda of all priors. `test-engine-inputs.R` found it; a case with `weights(cfg, "prior", lambda = 0)` is added to `test-bias-adjustment-config.R`.

## 12. Rebase onto dev 3a12ea7d (PR 405), orchestrator, 2026-12-24

Branches `mid-content-4`, `mid-docs-4`; trial 132939a5, with 1fe78a25 as the release. The tests of the second Gemini review (1fe78a25) are ported.

* `R/bias-adjustment.R`: #298 part 2 reads the recruitment adjustment from the `settlement` table and drops `cfg`; our protection and the priors' lambdas are kept on top.
* `dev/DESIGN.md` section 9: dev now has its own rows for the decisions of #377, #380 and #384. Dev's rows are kept and ours dropped, except the row on the version scheme (0.2.9000, 0.2.9001, 0.3.0), which dev did not have. What only our dropped rows said: `opal_tune_sigma_r()` returns a fit with sigma_R fixed at the answer, or says that there is none, and the counts of the 600 simulated data sets; the bias of B0 at 5, 15 and 30% of the fish outside; fits mark a user's own form, keep a fingerprint of its function, and opal never runs code stored in a file.
