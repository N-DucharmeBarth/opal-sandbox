# #321 worker notes

Branch `321-wcpo-bet-baseline` (fork), from upstream `dev` 249d89c. R 4.6.2, opal `dev` loaded with `pkgload::load_all()`.

## What was built

`data-raw/generate-wcpo-bet-baseline.R` rebuilds the SC22 retained model ("directional_moderate") from `wcpo_bet_data/lf/wf/parameters` with the settings written into the script as literals. The cache is read only when `OPAL_SC22_CACHE` is set, as a check.

Checked against the cache (`wf_index_results.rds[[1]]`):

| Object | Result |
|---|---|
| objective at the stored estimates | 4087.164083 (script stops if it differs by 1e-5) |
| `opal_baseline_map` | `identical()` |
| `opal_baseline_parameters` | `identical()` (cache's `check.passed` attribute dropped) |
| `opal_baseline_bounds` (`$lower`, `$upper`) | `identical()` once unnamed; shipped named by the estimated parameters |
| `opal_baseline_data` | identical in every field except `catch_obs_ysf` (the -1 set to 0), `lf_obs_ints`, `wf_obs_ints`; and the fields below are new |

Things found while porting (nothing guessed):

* **Fixed selectivity slots are not the `wcpo_bet_parameters` values.** In columns 3 and 4 SC22's fixed `par_sel` slots are the `wcpo_bet_parameters` values shifted by -4.0098066 (rule not recorded; the 21 estimated slots are replaced anyway). The script writes the stored 15 x 6 matrix as a literal (`par_sel_fixed`, NA where estimated).
* **`log_cpue_q` lower bound is `log(0.1)`**, not `-log(10)` (differs in the last bit); the script uses `log(0.1)`.
* **Composition integers and extra fields.** The cache data predates today's `prep_lf_data()`/`prep_wf_data()`. The rebuilt data has `lf_obs_ints`/`wf_obs_ints` differing from the cache (Dirichlet-multinomial integerisation, 1 for 55 mean relative) and the newer fields (`lf_n_int`, `lf_tails`, `wf_obs_data`, ...). Neither is read by the legacy multinomial: the objective with the cache's integers is the same, 4550.986 with the wrong par_sel and 4087.164083 with the right one (checked both ways).
* **Size.** `data/opal_baseline_data.rda` is 3.2 MB (was 0.5 MB): 1194 weight samples x 200 bins, in `wf_obs_in`, `wf_obs_data`, `wf_obs_flat`, `wf_obs_prop`, `wf_obs_ints`. `opal_baseline.rda` 1.9 MB (was 2.1).
* `opal_baseline_parameters` holds the **stored estimates** (the cache has no start values); a refit converges at once. The refit test below starts from them.

## Decisions from the orchestrator

* `wcpo_bet_data` stays raw with its -1 (one-line `@note` added in `R/data.R`); #242's -1 restore stays tested on `wcpo_bet` (`test-opal-legacy.R` "missing-catch codes ...").
* `get_data("opal_baseline")` keeps its return shape; the bounds are documented in `?opal_baseline_bounds` and `?get_data`.
* Benchmark helper: bounds added to the `bet_*` cases only (`benchmark_inputs("bet")$bounds`, `benchmark_fit(bounds = )`); the `bet_*` memory rows were later refreshed in this PR (see Review fixes, B1); the timing baseline is refreshed at the end of the milestone.
* **For #319:** `bet_fit` timing now starts at the optimum (the parameters are the stored estimates), so the two nlminb passes converge almost at once. The old fixture started far from its optimum. #319 should start the fit from a perturbed or default start if it wants a cost-of-a-fit case. `bet_fn`/`bet_gr` are 4-6x slower (fn/gr about 19/48 ms here against 5.7/10.8 ms before).

## Test-change table

Every changed expectation. No tolerance loosened (after review S5 none remains), assertion removed or skip added.

| File:line (before -> after) | Old | New | Reason |
|---|---|---|---|
| `test-opal-legacy.R` `legacy_recompute_exceptions$opal_baseline` (l.39) | 6 fields (`lf_obs_flat`, `lf_obs_prop`, `lf_obs_data`, `wf_obs_flat`, `wf_obs_prop`, `lf_obs_ints`) | `character()` | the old fixture was prepared by an earlier prep function; the new one is built by today's, so every field matches at 1e-12 (`lf_obs_in`/`wf_obs_in` only by attributes, ignored as before). Stricter than before |
| `test-opal-legacy.R` recompute test, `lf_var_adjust`/`wf_var_adjust` (l.~72) | compared on every fleet | compared on fleets with composition samples; fleets with none must be exactly 1 | the tables hold var_adjust per sample; SC22 sets 400 and 10000 on fleets with no samples (old fixture had 1 everywhere). Added assertion for the rest |
| `test-opal-legacy.R` recompute test, `cpue_data` columns (l.~98) | source order | source ordered by (index, ts) via new `legacy_index_order()` | the recomputed index table is grouped by index; the source interleaves four seasonal indices by step. Single-index models are unchanged (order = source) |
| `test-opal-legacy.R` recompute test, priors (l.~110) | `expect_setequal(names(out), names(src))` | the same with `names() %||% character()` | `opal_baseline` has no priors; `names(list())` is NULL |
| `test-opal-legacy.R` "a mirror written as version_map rows ..." (l.~312) | `par_sel` count `2L` | `2L + sum(!is.na(others))` = 21 | the old fixture estimated no other selectivity; SC22 estimates 19 more slots on fleets 3-15 |
| `test-opal-legacy.R` "an index row keeps its own month ..." recompute line (l.~418) | month in source order | month ordered by `legacy_index_order()` | as above. The record path (`cfg$data$indices$month`, source order) is unchanged |
| `test-opal-legacy.R` recompute test, parameters (l.~128) | `expect_identical(out$parameters[...], src$parameters)` | identical for every parameter except `log_cpue_q` of `opal_baseline`, which is `expect_identical(out, log(exp(source)))` (review S5) | the tables hold q = exp(log_cpue_q); the recompute path returns `log(exp(source))`, up to 6 ulps of q from the source for the four estimated values. An exact assertion: **no tolerance remains** |
| `test-config-parameters.R:262` "tables hold every parameter ... bit for bit" | `expect_identical(as.double(rebuilt), as.double(source))` | same, except `opal_baseline`'s `log_cpue_q`: `expect_identical(rebuilt, log(exp(source)))` | same cause; exact, no tolerance |
| `test-opal-legacy.R` unsampled-fleet var_adjust (review N4) | | for the three other models also `src$data[[field]][!keep] == 1` | keeps them as strict as before |
| `test-opal-object.R` "bundled baseline and a fixed -Inf ..." (review S4) | | retitled; the -Inf copy is built on the default-map path and with the bundled map, and each is saved and read back (`opal_save`/`opal_read(rebuild = TRUE)`, identity equal) | restores the save/read coverage of a fixed -Inf parameter |
| `test-opal-object.R:414-419` "bundled defaults retain valid fixed zero-variance parameters" | `log_cpue_tau` identical to `-Inf`; `opal_obj(data, parameters, list())` errors "must be fixed" | `log_cpue_tau` identical to `rep(log(1e-8), 4)`; the fixed `-Inf` is kept on a copy (`log_cpue_tau[] <- -Inf`): the error "must be fixed" for `list()`, and a build and finite `fn()` with `opal_baseline_map` | the old fixture encoded a zero CPUE variance with a fixed -Inf; SC22 fixes tau at 1e-8. Every old assertion about -Inf stays, on the copy; the rest (build, identical parameters, origin `default`, finite `fn()`, save/read round trip) is unchanged on the bundled model |

## Review fixes (branch `tmp-321-review-fixes`, a8267b2 and 20387e4)

* **B1:** `tests/testthat/_benchmark/trajectories/bet.rds` regenerated (`dev/update-benchmark-trajectories.R bet`, against a library installed from the branch; 69 calls, 23 iterations). **The `bet_*` rows of `baseline.rds` are refreshed in this PR (fix check, eb14244 and 0c32ea4), on a hosted runner**:
  * A throwaway fork branch `tmp-321-memory-baseline` (from 702494f) with a push-triggered workflow that ran `dev/update-benchmark-baseline.R` (the repo's memory-only path: it measures only the cases in `OPAL_BENCHMARK_CASES` and replaces their rows) for `bet_makeadfun, bet_fn, bet_gr, bet_trajectory, bet_fit, bet_sdreport`, with `OPAL_BENCHMARK_LAYER=memory`, the `memory` job's R setup (`setup-opal-env`), the HEAD package installed in a library, one thread. Run https://github.com/N-DucharmeBarth/opal/actions/runs/49798772430 (success); artifact `tmp-321-baseline`.
  * Runner: ubuntu-22.04, Intel Xeon Platinum 8573C, kernel 6.8.0-1077-azure (the old baseline was an AMD EPYC 9V74 on 6.8.0-1073-azure). The measured commit is 1c27b29 (702494f plus the temporary workflow, which never went into a PR branch).
  * Result: 44 of 136 rows changed, all `bet_*`; the 91 other rows are identical (`identical()` after sorting). Tape sizes x3.5-3.7, `bet_fn` median 4.8 -> 13.2 ms, `bet_gr` 10.4 -> 35.9 ms, `bet_fit` now 43 fn / 26 gr evaluations (it starts at the optimum).
  * The update script replaces the baseline's top-level metadata with the bet-only run's, which dropped `opaka_count_measurement` and `memory_measurement` (the committed-baseline coverage test then failed). Commit 0c32ea4 keeps the previous metadata, records both runs in `measurement_runs`, and appends the run URL to `hosted_artifacts`. The `instruction_measurement` is untouched (no instruction row changed).
  * Local check: the memory layer for the bet cases against the new baseline passes (`FAIL 0`). Local peak RSS against the hosted rows: x1.010 to x1.104 (`bet_sdreport` highest), inside the 20% gate.
  * The branch `tmp-321-memory-baseline` could not be deleted from here (git and `gh api` deletes are refused); the user deletes it with the `N-DucharmeBarth` account. Pushing to it again re-runs the workflow.
* **S1:** the builder takes `report` at `obj$par` (it was at the last perturbed timing vector); `opal_baseline.rda` regenerated, the other four files are byte-identical. New test: stored report equals the report at the estimates (1e-12), `par_values` equal. `baseline.qmd` passes.
* **S2:** `.resolve_bundled_model()` returns `opal_baseline` for the 15/268/95/40 shape with `n_index` 4, `wcpo_bet` with 1 (or NULL), else the existing "Could not infer" error. Test: the edited copy (`lf_var_adjust[5] <- 1`) gets four q and a finite objective; `n_index = 3` is refused. No q-length check in `opal_obj()` (to be logged for cleanup).
* **F1 (fix check, 702494f):** the bundled-defaults rule keys on the model, not on whether the parameters were defaulted. For `model = "baseline"` a map that is not supplied is `opal_baseline_map` (when the parameters have the bundled layout, new `.opal_has_baseline_shape()`), and bounds that are not supplied are `opal_baseline_bounds` when the map is that one; each is decided separately and anything supplied wins. So `opal_obj(d, opal_baseline_parameters, model = "baseline")`, `opal_update(x, parameters = p2)` and `opal_update(x, bounds = NULL)` (which `opal_update()` documents as re-deriving the default, here the bundled one) all keep 294 parameters and the SC22 bounds; a supplied map or bounds wins, and a parameter list of another layout gets the generic map. New test in `test-opal-baseline.R`; `?opal_obj`, `?get_data` updated.
* **S3:** a bundled `model = "baseline"` with no parameters, map or bounds builds `opal_baseline_map` and uses `opal_baseline_bounds` (the existing default-bounds path is `opal_build()`'s `get_bounds()`; the bundled bounds replace it only in that case). A supplied map or parameters keep the default rules. Documented in `?opal_obj`, `?get_data`, `?opal_baseline_data`. Tests: map and bounds identical, objective 4087.164083, a supplied default map gets default bounds.
* **S4, S5:** see the table. **S6:** CONFIG-SPEC 5.12 and 8.5 reworded as proposed and the 8.5 exceptions row added; the earlier "Contract" list is resolved in this PR.
* **N1-N5:** builder comment on fixed slots; `profile.qmd` priors sentence; the at-bounds warning matched by class `opal_converged_at_bounds`, and its three slots asserted (`par_sel[6]`, `[16]`, `[19]`); unsampled-fleet check also on the source; #288 (not #292) in the PR text. **N6 skipped:** `report$sel_fya` kept.

Unchanged and passing on the new fixture (checked): `test-opal-setup.R`, `test-opal-setup-fuzz.R` (the `opal_baseline` weight 0.02 and every mutation's expected error), `helper-opal-setup.R`, `test-opal-structure.R`, `test-opal-config.R`, `test-opal-data.R`, `test-data-accessors.R`, `test-plot-opal-data.R`, `test-benchmark-models.R`. Comment only: `helper-opal-data.R` -1 comment.

New: `tests/testthat/test-opal-baseline.R`: objective 4087.164083 at the stored estimates (and equal to `opal_baseline$nll`); no negative catch, wcpo_bet_data keeps its -1; bounds contain the estimates; a quickstart refit with `opal_baseline_bounds` (about 3 min, `skip_on_cran()`) stays at 4087.164083, converges, passes `opal_check()` (with the converged-at-bounds warning counted, three slots), biology check passes.

## Other files touched

`R/data.R`, `man/*.Rd`, `R/get-data.R`, `_pkgdown.yml`, `dev/CONFIG-SPEC.md` (8.1 table, 8.2 catch rows, 8.5 exceptions table), `dev/vignettes/{baseline,bet,profile,lf_benchmark}.qmd`, `dev/update-benchmark-trajectories.R`, `tests/testthat/helper-benchmark.R`. `profile.qmd` and `lf_benchmark.qmd` rep()'d the single-index q over `n_index`; with four indices they would have built 16 q's, so that is removed. `baseline.qmd` is now only the comparison against the saved run (the build moved to the script). `inst/extdata/seasonal-cpue-impact/bundled-inputs.csv` is unchanged (n_year 268, one season, ts 1-268 for the new model too). NEWS.md is not edited here: the entry is in pr-draft.md.

## Not done

* #246's WCPO-bigeye A/B (defaults under Dirichlet-multinomial) is not rerun on the new model: its script was scratch. The report asks the replacement PR to do it; say if you want it, as a separate run.

## Contract: places that promise a bit-exact rebuild of every parameter (not edited; for the orchestrator to route)

* `dev/CONFIG-SPEC.md` l.1216 (5.12): "for the four bundled models every conversion above round-trips bit-for-bit (checked for this specification)". False for `opal_baseline`'s `log_cpue_q` now (1 ulp); the sentence goes on to say the adapter's identity does not rely on it, which stays true.
* `dev/CONFIG-SPEC.md` l.1741 (8.5 exceptions table, `opakapaka`, `wcpo_bet`: "parameters round-trip bit-for-bit"): still true for those two.
* `dev/CONFIG-SPEC.md` l.1747 (8.5): "every conversion of section 5.12 round-trips bit-for-bit for the four models, so the parameter list and map have no recompute exception". Now has one (`opal_baseline` `log_cpue_q`, 1 ulp).
* `R/opal-legacy.R` l.84 (roxygen of `opal_from_legacy()`): "the lists are reproduced bit for bit": true through the record (tested with `identical()` for all four models); only the recompute path after an edit is affected.
I changed CONFIG-SPEC 8.1, 8.2 and the 8.5 exceptions table for the fixture (not these sentences).

## Sizes (xz)

| | base (upstream/dev 249d89c) | this PR |
|---|---|---|
| `data/opal_baseline_data.rda` | 506,181 B | 3,209,908 B |
| `data/opal_baseline.rda` | 2,107,936 B | 1,921,896 B |
| `opal_baseline_{map,parameters}.rda` | 265 + 2,902 B | 888 + 2,868 B |
| `opal_baseline_bounds.rda` | | 380 B |
| built source tarball (`R CMD build --no-build-vignettes`) | 52,323,021 B | 54,861,466 B (**+2.54 MB**) |

All `.rda` are saved by the script with `compress = "xz"`, version 2. **The tarball grows by more than 1 MB**, for the user to decide. The weight compositions are kept (1194 samples x 200 bins, stored five ways: `wf_obs_in`, `_data`, `_flat`, `_prop`, `_ints`). (The base tarball is 52 MB for other reasons: the committed benchmark files.)

`DESCRIPTION` gets `LazyDataCompression: xz`: the lazy-load data DB was 7.5 MB without it, and `R CMD check` (a WARNING at over 5 MB) failed. With it, check has no warning.

## Verification

* Full suite (`NOT_CRAN=true`, `OPAL_SOURCE_ROOT=/home/user/opal`): see the report message for the final run. First full run: 1013 tests, 4 failures (the 2 ulp expectations, 2 in `test-opal-object.R`), all re-derived above.
* `R CMD check --no-manual --ignore-vignettes` of the build with `--no-build-vignettes` (as CI): no ERROR and no WARNING after the `LazyDataCompression` line; 2 NOTEs that exist on base (hidden `.renvignore`; `head`/`tail` imports from utils).


## Copilot fixes (branch `tmp-321-copilot-fixes`, on 0c32ea4)

* **Random-effect baseline (High):** with `model = "baseline", random = "rdev_y"` (or `opal_update(x, random = )`) the map is still the bundled one, so the 294 bundled bounds were loaded while `object$par` lacks the random block: "Stored bounds do not match `opt$par`". Reproduced on 0c32ea4 with `random = "log_cpue_q"`: `opal_build(opal_obj(opal_baseline_data, model = "baseline", random = "log_cpue_q"))` fails with that error. `random = "rdev_y"` itself could not be built in this 16 GB container (the Laplace runtime of the full model was killed for memory at about 12 GB, before the bounds step), so the tests use `log_cpue_q`; the code path is the same (blocks by name). Fix: `.opal_bundled_baseline_bounds(names(object$par))` keeps the bundled bounds of the blocks present, in order. Tests (`test-opal-baseline.R`): the random-effect baseline builds with 290 bounds equal to the SC22 bounds of the fixed blocks, the same through `opal_update(random = )`, and the fixed-effect path keeps all 294. Mutation (the old full load restored): the test errors with "Stored bounds do not match `opt$par`".
* **NEWS (Low):** no change (entries live in the PR text).
* **Docs (Low):** `?opal_baseline_bounds`, `?get_data` and CONFIG-SPEC 8.1 no longer tell users to pass the bounds to `opal_fit()`; they say `opal_obj(model = "baseline")` uses them and give `opal_update(x, bounds = opal_baseline_bounds)` (unevaluated `\dontrun` example; I ran its code: 294 parameters, refit objective 4087.164). Rd regenerated.
