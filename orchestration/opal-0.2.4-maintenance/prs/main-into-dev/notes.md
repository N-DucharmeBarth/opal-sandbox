# `main-into-dev`: code and help (`mid-content`)

Base: 442ac136 (dev b7be73e9 with PR 386). Checkout `/home/user/opal-mid`, not pushed. Compared with the release at 8012cb8d.

## Commits

| Commit | Item | Content |
| --- | --- | --- |
| 8f549a6c | 1 | fits stored by 0.1.5 to 0.2.3 read without a warning about the model code |
| 87f5ef25 | 3 | rounding message of direct calls, help, CONFIG-SPEC |
| 46835a49 | 4 | help sentences (1/m, `sigma_R`, simulated sizes) |
| 62973f88 | 5 | help of `opal_profile()` and `opal_mcmc()` |
| b8acab6d | 6 | version 0.2.9000 |
| 208cfddf | 6 | no version warning for a legacy fit whose model code is the same (needs 8f549a6c) |
| 8d7ec16f | 7 | 28 rows in `_test-times.csv` |

Item 2 is **not committed**; it needs a ruling (below).

## 1. Accepted checksums of `opal_model()` (8f549a6c)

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

## 2. Legacy fits whose map fixes random deviations: stopped, needs a ruling

* **Confirmed on dev** (small model, first of the random `rdev_y` fixed by the map, legacy `opal_fit(data, obj, opt)`):

  | Stored `data` | dev | 0.2.3 | 0.2.4 |
  | --- | --- | --- | --- |
  | those of the object | same report | same | same |
  | catch x 1.01 | **another report, no warning** (largest difference 4468) | caller's report | caller's report, one warning |
  | catch x (1 + 1e-7) | another report, no warning (0.045) | caller's | caller's, one warning |
  | catch missing | error "object 'catch_obs_ysf' not found" in all three functions | caller's | caller's, one warning |

* **Why stopped:** dev does this on purpose. The review of PR 370 found it (G2), and `STATUS.md` (2026-12-22) records "accepted and stated in the PR text"; the PR text says that such a fit "now stops with an error". The brief asks for `main`'s solution, the prompt says to stop where dev decided differently.
* **What that ruling did not see:** the text says that the fit stops. Where the two objectives agree within 1e-6 it does not stop, and `opal_fit_report()` gives other values in silence.
* **Ready to apply:** `/tmp/claude-0/s/191430816612/scratchpad/mid/item2-legacy-fit.patch` (`git apply` on the head of `mid-content`, checked): the code and test of the release, and a CONFIG-SPEC row `fit_object_not_rebuilt` in "Conditions of fitting, checking and plotting". With it `test-simulate-random-effects.R` passes (53 expectations); without the code 4 fail; the table's cases behave as 0.2.4.

## 3. Rounding message of direct calls, #369 (87f5ef25)

* The multinomial: `lf_switch = "multinomial", with log_lf_tau fixed in the map (NA)` (`wf` likewise).
* Combining bins: always "(can help)", or "(can help, but no cure where var_adjust or a cap has scaled the sizes down)".
* Help of both functions: give the switch in the call. CONFIG-SPEC row updated.
* The texts of `opal_setup()` are unchanged. They say "combine length bins" without "can help", or "helps, but no cure ..." where scaled. The reason for "can help" (counts scaled down before opal sees them) holds there too; not changed, because the item is about direct calls.
* Not taken over: the release names `lf_var_adjust` only where it was used, and says "counts in lf_wide that are not scaled down". dev's sentence is another one and was not in the item.
* Three assertions are stricter; one new test (the gradient of an estimated `log_lf_tau` is 0 with the multinomial, and the parameter is gone once fixed). The assertions fail without the change; the new test describes the engine, so it passes without it.

## 4. Help sentences (46835a49)

1/m (`opal_check()`: message and help), `sigma_R` (`methot_taylor_ramp()`, `opal_bias_adjust()`), sizes in `simulate()` (`opal_build()`).

* Added to the release's text: 44% fewer fish for `opal_baseline_data`, because dev has these data. Measured by simulating: lengths 207 of 367.5, weights 495 of 881.8; opakapaka 11353 of 11396.7 (0.4%), `io_yft_data` 5.1%.
* `sigma_R` on the bundled opakapaka data: 0.212 on dev, lower bound 0.10, as in the release notes. The 12 simulated sets were not run again.
* The assertion in `test-initial-devs.R` is stricter and fails without the change.

## 5. Penalty for infeasible catch (62973f88)

Checked: it is in `do_dynamics()` (`R/dynamics.R`; `R/model.R` only adds it to the objective): `sum_F <- sum(F_f)`, then `posfun(1 - sum_F)`. `F_f` is a fleet's rate before selectivity, so ages do not count. `opal_baseline` with `log_B0` lowered by 0.05: penalty 109.2, largest rate at age 0.487 (0 and 0.419 before), as DESIGN section 9 says. A paragraph of one sentence in each help page. No test (help only).

## 6. Version 0.2.9000 (b8acab6d, 208cfddf)

| Where | Reaction |
| --- | --- |
| legacy `opal_fit` files (`read_opal_fit()`, `opal_read()`, `rebuild_opal_object()`) | **new warning** "The saved fit used opal 0.2.3; the current version is 0.2.9000." for every such file saved so far, on dev too; twice with `rebuild = TRUE`. Fixed in 208cfddf |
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

**208cfddf** (can be dropped alone): `opal_fit_compatibility()` gives the version message only beside the warning about another `opal_model()`. The result still holds both versions (`saved`, `current`). This also silences it for fits of 0.2.0 to 0.2.4 with the same model, for which `main` 0.2.4 still gives it. What is lost: a hint that other engine code may have changed; the rebuild still compares the objective (1e-6). The new test fails without it.

## 7. `_test-times.csv` (8d7ec16f)

* Measured as the release leg does: `tests/testthat.R` with `OPAL_TEST_TIMES_FILE`, the installed package, `NOT_CRAN=true`, no extended tests, one process. CONTRIBUTING wants the numbers from the hosted `test-times` artifact, which needs a push; a header line says that these are local, as #307 and #337 did.
* 28 rows: all test files without a row. Besides those of 370, 372, 374, 382, 386 and this branch: `form-registry` (383), `setup-start-messages` (354, changed by 382), `io-yft-matches-0.2.0`, `io-yft-new-interface-part1`, `-refined` (332), `verb-gaps` (341).
* Ten files that have a row were run too, to compare: this machine took 1.23 times as long in total. Not scaled.
* Over the 60 s that the report warns about for a new file: `setup-start-messages` 152 s, `truncate-tails` 98 s. The report will also say so for the merge PR if these files are in its diff.
* `benchmark-models` had 2 errors in this run only, because it stood outside a checkout (`OPAL_BENCHMARK_ROOT`); it is one of the ten and got no new row.

## Checks

* **No result changes:** engine inputs, objective, gradient, joint gradient and report of the 17 models of item 1 at 208cfddf against b7be73e9: all `identical()`.
* **Full suite** at 208cfddf (`NOT_CRAN=true OPAL_EXTENDED_TESTS=true`, two processes): 118 files, 1657 tests, 16580 expectations passed, 0 failed, 0 errors, 13 skipped, 35 warnings. The warnings are in four files and are the same in number at 442ac136.
* Skipped: 9 comparisons with an installed opal 0.2.1 (run separately, next line), 1 fresh-process test (needs an installed package), 1 benchmark, 2 self-tests.
* **With opal 0.2.1 installed** (own library, `OPAL_REFERENCE_REQUIRED=true`): `test-reference-harness.R` 328 and `test-reference-0.2.1.R` 4 passed (the four bundled models), 0 failed, 0 skipped.
* After it only `_test-times.csv` changed: `test-test-times-report.R` 64 passed, 0 failed.
* Touched test files alone: `model-signature` 25, `setup-start-messages` 410, `spec-369-dm-rounding` 133, `initial-devs` 27, `spec-358-init-bias-adj` 17, `opal-fit` 45 passed; 0 failed.
* `roxygenise()` at the head: no change.
* Not run: R CMD check, the self-tests, the benchmark, vignettes, Windows.

## Open questions

1. Item 2: apply the patch, or keep dev's behaviour?
2. 208cfddf: keep, or let legacy files warn about the version as 0.2.4 does?
3. README on dev: who changes "current release 0.2.3"?
4. Should `opal_setup()`'s rounding message also say "can help" for combining bins?
