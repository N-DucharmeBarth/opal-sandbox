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

## Gate check (hosted, `tmp-319-slowdown`, HEAD-library-only +2 s on `opal_setup()`, BASE 80a27ec)
Run 50011148123: `timing-ab` failed: io_yft_setup +24.6% (8.08 vs 6.48 s), opaka_setup +1116%, limit +10%. Same workflow without the hook (`tmp-319-ab`, run 50011154968): all pass, io_yft_setup ratio 1.02 (CI upper 1.09), opaka_setup 1.00, adapter/validation 1.01. Throwaway branches for the user to delete: `tmp-319-memory`, `tmp-319-ab`, `tmp-319-slowdown`.

## CI time
* Regular test suite: unchanged (benchmark cases run only under `OPAL_BENCHMARK`). Full suite locally 24 min, no failures after the `test-performance-gates.R` update (smoke list and the 25 full cases); `test-opal-setup-fuzz.R` 88 s, nothing else changed.
* `timing-ab`: the first hosted measure (with the allocation probe) took 20.7 min for the A/B step (limit 20 min on PRs; the smoke step was 7-11 min before). The probe profiles gigabytes for `io_yft_setup`, so in the timing-ab layer the R-side cases now skip it (`mem_alloc_bytes` NA, skipped in the comparison; the memory job gates allocation). Re-measured (run 50017063861, BASE 80a27ec): step 16.8 min, so the new cases add about 8 min on hosted runners (`io_yft_setup` ~7 min of it, 10 measures of ~40 s). That is over the ~2 min guide and leaves 3 min below the step limit; if it must shrink, drop the warm-up run or the rounds for `io_yft_setup` only.
* `memory` job: the 8 cases add about 3 min (5 + 1.4 + 7.4 s at 3 timed iterations plus warm-up and allocation probe; the largest, io_yft_config/setup, ~1-2 min each).
