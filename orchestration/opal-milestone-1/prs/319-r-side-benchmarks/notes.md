# #319 R-side benchmarks: worker notes

Fork branch `319-r-side-benchmarks`, base upstream `dev` 80a27ec. Orchestrator accepted the design message (Opakapaka without data/config cases; setup split NA on a BASE without the adapter; `bet_fit` unchanged).

## Cases (by model)
| model | cases |
| --- | --- |
| io_yft | `io_yft_data`, `_config`, `_legacy`, `_setup`, `_build` |
| opaka | `opaka_legacy`, `_setup`, `_build` (no long tables, so no data/config case) |

* `io_yft_data`: `opal_data(io_yft_obs)`; `_config`: `opal_config(io_yft_obs, ..., biology())`; `_legacy`: `opal_from_legacy()` of the bundled list; `_setup`/`_build` start from the config (io_yft) or the legacy config (opaka). `_build` is `opal_obj(setup)`, before the tape. Inputs and all earlier steps are built outside the timed step.
* `*_setup` reports `adapter_seconds` (internal `.opal_setup_inputs()`, traced during the measured runs: no extra run) and `validation_seconds` = total - adapter. Only the total is gated; the split is NA when the library has no adapter.
* Smoke profile: `io_yft_setup`, `opaka_setup` (gated 10%, same as the engine cases).
* BASE-missing functions: `benchmark_case_exports()` + the library's `NAMESPACE`; `benchmark_missing_datasets()` now reports missing data sets and functions, and the A/B summary lists the case under "Skipped cases". Real BASE run on v0.2.1 (local, `base-v0.2.1-ab-summary.md`): `opaka_fn` compared, `io_yft_setup` (missing io_yft_obs, opal_config, biology, opal_setup) and `opaka_setup` (opal_from_legacy, opal_setup) skipped, no failure.
* `dev/update-benchmark-baseline.R`: `benchmark_updated_metadata()`; a case-subset run keeps the top-level metadata and appends to `measurement_runs` (used for the hosted rows below: top-level metadata identical, `measurement_runs` 2 -> 3).

## Measured (hosted ubuntu-22.04, installed package)
| case | median s | mem_alloc MB | adapter s | validation s |
| --- | --- | --- | --- | --- |
| io_yft_data | 0.39 | 54 | | |
| io_yft_config | 5.2 | 706 | | |
| io_yft_legacy | 1.4 | 370 | | |
| io_yft_setup | 7.4 | 1644 | 6.3 | 1.1 |
| io_yft_build | 0.035 | 9.5 | | |
| opaka_legacy | 0.11 | 10 | | |
| opaka_setup | 0.24 | 14.5 | 0.087 | 0.15 |
| opaka_build | 0.008 | 0.5 | | |

## Baseline
Memory rows for the 8 new cases (36 rows, incl. median_seconds, recorded not gated, and the split) added from the hosted run of `tmp-319-memory` (workflow run 50008904131, artifact 17095281197); the 136 existing rows are identical (checked value by value). No timing baseline refresh: the smoke gate is BASE versus HEAD.

## Gate check and CI time (run 50023515010, `tmp-319-trim-exp` = PR head b4c84fb + hook + matrix; BASE 80a27ec)
| variant | A/B step | no-hook ratios (CI upper) | +2 s hook |
| old smoke only | 533 s | n/a | n/a |
| opaka_setup only gated | 588, 483 s | 1.001 (1.017), 0.983 (1.047) | fails, 11.9x |
| both (PR head) | 686, 754 s: +2.5 to +3.7 min | io_yft_setup 0.999 (1.033), 1.019 (1.030); opaka_setup 1.008 (1.038), 1.020 (1.083) | fails: io_yft_setup 1.26x (CI lower 1.255), opaka_setup 9.8x |
Earlier (pre-trim, runs 50011148123 / 50011154968 / 50017063861): the step took 20.7 min with the allocation probe, 16.8 min without it; the trim (no warm-up run for `io_yft_setup`) brought it to 11.4 and 12.6 min.
* Regular test suite: unchanged (benchmark cases run only under `OPAL_BENCHMARK`).
* `memory` job: the 8 cases add 3.2 min (hosted measure step of `tmp-319-memory`, run 50008904131; a lower bound for the PR memory job). Left as is: one timed iteration would save ~0.5 min, dropping the warm-up would change the baseline's allocation rows.

Throwaway fork branches for the user to delete: `tmp-319-memory`, `tmp-319-ab`, `tmp-319-slowdown`, `tmp-319-ab-trim`, `tmp-319-trim-exp`, `tmp-319-review-fixes`, `tmp-319-review-ab`.

## Review fixes (tmp-319-review-fixes, on b4c84fb)
S1 HEAD-missing stops (`benchmark_base_skips()`); S2 requirements table per case, derived once (`benchmark_r_side_requirements()`), tested against a list, inputs load only the case's data sets and `biology()` only inside the config; S3 NA split passes with a "Not comparable" note in the summary; S4 validation is the per-iteration total minus adapter, over the iterations bench kept (opaka_setup, 4 local runs, old -> new validation seconds: 0.146 -> 0.149, 0.135 -> 0.122, 0.207 -> 0.201, 0.156 -> 0.144; all iterations had a collection, so none filtered); S5 CONTRIBUTING; S6 this file and pr-draft. Nits: N1 done (`benchmark_single_run_cases()`), N2 done (`benchmark_full_case_set()`), N3 done (`hosted_artifacts` gets the run URL, baseline updated; pr-draft names the measured commit 4a64d07), N4 HEAD-missing test added, the A/B NA-skip/`enforced` branch and the per-layer warm-up choice are not unit-tested (inline in `run-benchmark-ab.R`, covered by the hosted runs), `exportPattern()` caveat not commented.

## Design questions (not in this PR)
* D1 (§8.1): the split traces `.opal_setup_inputs`, which stage 1b removes. Either `opal_setup()` records its phase times itself, or the split goes with the adapter (S3 makes that safe).
* D2: the issue also names the verbs and `prep_lf_data()` / `prep_wf_data()`; follow-up issue?
* D3: with five pairs the bootstrap CI under-covers (one no-hook `opaka_setup` lower bound was 1.010); the 10% margin protects the gate. More iterations for `opaka_setup` (e.g. 10 instead of 3) cost about 2 s per measure.
* D4: `timing-ab` measures `io_yft_setup` cold while the memory job and baseline measure it warm (stated in CONTRIBUTING).

## Memory rows re-measured (PR 334 memory job failed, +20% peak RSS)
Cause: the 36 rows came from `dev/update-benchmark-baseline.R` run as a plain script, but the CI memory job runs the same harness through `testthat::test_local()`. For the R-side cases the peak RSS differs between the two paths on hosted runners (same harness commit b73adb4: script `io_yft_data` 7.3e7, `opaka_build` 1.2e7; test run 1.7e8, 1.2e8; reproduced again at the PR head, run 50111613018 and 50114952527). The old cases agree in both paths, and a local check (script, with `TESTTHAT` set, inside `test_that`) shows no difference, so the exact mechanism is not isolated. Fix: new rows from a hosted run of the full memory job in update mode (`OPAL_BENCHMARK_UPDATE=true`, all cases, CI's env; run 50118805517); the 136 old rows are `identical()`. Branch `tmp-319-memory-fix` (one commit on bb4c0ad); compare-mode run of the full memory job on it (as `tmp-319-memory-fix-run`) passes: run 50122514635, 10.8 min. Lesson for the end-of-milestone refresh: measure baseline rows through the test, never through the update script, for any new case.
Extra throwaway branches: `tmp-319-memory-fix-run`, `tmp-319-memory-fix-clean`.

## Gemini review fixes (tmp-319-memory-fix, on deac8b0)
B1 the biology test mocks `opal_data`, `opal_from_legacy`, `opal_config` (forcing `biology`), `opal_setup`, `opal_obj`, `opaka_quickstart_inputs` and `utils::data`, all five operations; reverting S2 is caught. S1 `benchmark_ab_main()` sets `OPAL_BENCHMARK_LAYER=timing-ab`; CONTRIBUTING's command has it. S2 `run_url` guarded (NA, empty, absent), `opaka_count_measurement` updated by a subset run that includes `opaka_fit`; tests include `workflow`. S3 split rows exist only when the adapter was traced; `benchmark_check_baseline()` accepts them absent or NA; `compare_to_baseline()` lists baseline split rows a run lacks ("Not measured", summary note); the timing A/B warns when HEAD lacks them and BASE has them; tested through the baseline tools. S4 `filter_gc = !benchmark_is_r_side(case)`, all iterations count. S5 tests of `benchmark_trace_adapter()` (records both, `stop()` restores both, idempotent, NULL without the adapter) and of `benchmark_child()`'s layer logic (probe, warm-up, iterations, filter, split rows); each fails when its code is reverted (probe, warm-up, filter_gc, stop, total trace, eager biology, split rows). S6 CONTRIBUTING (instruction counts cover only fn/gr; setup creep shows at refreshes and `base_ref` runs); `io_yft_setup` has 7 rounds in timing-ab (`benchmark_case_rounds()`). N1 `on.exit()`; N2 `pmax(0, total - adapter)` per iteration; N3 `OPAL_BENCHMARK_CASES` isolated; N4 the four strings. Orchestrator item: `dev/update-benchmark-baseline.R` leaves the R-side cases out of its default selection and refuses them in `OPAL_BENCHMARK_CASES` (`benchmark_script_cases()`, tested), documented in CONTRIBUTING's refresh section.

### Design questions (not in this PR)
1. Stage 1b removes the adapter: retire `adapter_seconds`, or rename it (e.g. `inputs_seconds`) and keep it? Renaming `.opal_setup_inputs()` is now visible (no split rows, a "Not measured" note, a timing-ab warning) rather than silent.
2. The R-side helpers branch only on io_yft and opaka; a per-model registry before bet or blue shark R-side cases arrive.
3. Smoke budget as models are added: build each library's cfg once per run instead of every round; `catch_method` is pinned to "harvest_rate", so the Pope and continuous-F setup paths are not covered.
