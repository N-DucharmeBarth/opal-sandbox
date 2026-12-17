# #319 Benchmark the R-side pipeline (data, configuration, setup, build), gated on pull requests

Part of milestone 1 (DESIGN.md §8.1). Closes #319.

## What changes
* `tests/testthat/helper-benchmark.R`: eight new cases, timed and with `mem_alloc`: `io_yft_{data,config,legacy,setup,build}` and `opaka_{legacy,setup,build}` (Opakapaka has no long tables, so no data/config case). `*_setup` also reports `adapter_seconds` (the internal adapter, traced during the measured runs) and `validation_seconds`; only the total is gated. `*_build` is `opal_obj(setup)`, before `MakeADFun()`.
* `io_yft_setup` and `opaka_setup` join the smoke profile, so `timing-ab` gates them BASE versus HEAD (10%, `performance-accepted` + `Performance rationale:` escape hatch as for the engine cases).
* BASE without the functions: a case whose exports or data sets a BASE lacks is skipped and listed in the A/B summary (shown on v0.2.1 as BASE: `opaka_fn` compared, both setup cases skipped, no failure); the same lack on HEAD fails the step. A split metric a library cannot measure is recorded, not failed.
* In the `timing-ab` layer the R-side cases skip the allocation probe (it costs several times the run for `io_yft_setup`); the `memory` job gates allocation against the baseline.
* `dev/update-benchmark-baseline.R`: a run of a subset of the cases keeps the baseline's top-level metadata and is recorded under `measurement_runs` (`benchmark_updated_metadata()`, tested).
* Baseline: memory rows for the new cases from a hosted run; the 136 existing rows are unchanged. The timing baseline is not refreshed (the smoke gate compares BASE with HEAD).
* Tests: case list and smoke profile, BASE-missing skip with fake libraries, the metadata rule, `test-performance-gates.R` (smoke list, 25 full cases).
* No change to the package code; the regular test suite is unchanged in time (the cases run only under `OPAL_BENCHMARK`).

## Verification
* Gate check on throwaway fork branches (run 50023515010, BASE 80a27ec): a HEAD-only +2 s on `opal_setup()` fails `timing-ab` (io_yft_setup 1.26x, CI lower bound 1.255; opaka_setup 9.8x) against the +10% limit; without the hook all pass (ratios 0.999 to 1.020, CI upper bounds at most 1.083).
* PR timing-ab step timeout raised from 20 to 30 min (user decision), since slow runners reached 15.9 min.
* Hosted A/B step with the new cases: 11.4 and 12.6 min (old smoke 8.9 min; 20 min limit on PRs). `io_yft_setup` runs once per round, cold, and the R-side cases skip the allocation probe in that layer (the memory job gates allocation). The `memory` job grows by about 3 min.
* Baseline rows measured at harness commit 4a64d07 (memory layer; later changes touch the timing A/B only).
* Full test suite (`NOT_CRAN=true`, `OPAL_SOURCE_ROOT` set): 0 failures. `R CMD check --no-manual --ignore-vignettes` (tests included): 0 errors, 0 warnings, 2 NOTEs, both existing (`.renvignore`, `tail`/`head` imports).

Performance rationale:` escape hatch as for the engine cases).
* BASE without the functions: a case whose exports or data sets a BASE lacks is skipped and listed in the A/B summary (shown on v0.2.1 as BASE: `opaka_fn` compared, both setup cases skipped, no failure); the same lack on HEAD fails the step. A split metric a library cannot measure is recorded, not failed.
* In the `timing-ab` layer the R-side cases skip the allocation probe (it costs several times the run for `io_yft_setup`); the `memory` job gates allocation against the baseline.
* `dev/update-benchmark-baseline.R`: a run of a subset of the cases keeps the baseline's top-level metadata and is recorded under `measurement_runs` (`benchmark_updated_metadata()`, tested).
* Baseline: memory rows for the new cases from a hosted run; the 136 existing rows are unchanged. The timing baseline is not refreshed (the smoke gate compares BASE with HEAD).
* Tests: case list and smoke profile, BASE-missing skip with fake libraries, the metadata rule, `test-performance-gates.R` (smoke list, 25 full cases).
* No change to the package code; the regular test suite is unchanged in time (the cases run only under `OPAL_BENCHMARK`).

## Verification
* Gate check on a throwaway fork branch: a HEAD-only +2 s on `opal_setup()` fails `timing-ab` (io_yft_setup +24.6%, opaka_setup +1116% against the +10% limit); without the hook all pass (ratios 1.01 and 1.00).
* Hosted A/B step: 16.8 min with the new cases (limit 20 min on PRs).
* Full test suite (`NOT_CRAN=true`, `OPAL_SOURCE_ROOT` set): 0 failures. `R CMD check --no-manual --ignore-vignettes` (tests included): 0 errors, 0 warnings, 2 NOTEs, both existing (`.renvignore`, `tail`/`head` imports).

Performance rationale: not applicable (no change to package code; the smoke timing of existing cases is unchanged).

## NEWS (under "opal 0.2.2" or the next heading, development tools)
- The benchmark harness now times the R-side pipeline before `MakeADFun()`:
  `opal_data()`, `opal_config()`, `opal_from_legacy()`, `opal_setup()` and
  `opal_obj()` on IO yellowfin and Opakapaka (#319). `opal_setup()` on both
  models is gated on pull requests by the BASE-versus-HEAD timing check, and
  a BASE that lacks a function is listed as skipped instead of failing. A
  baseline update that measures only some cases no longer replaces the
  baseline's top-level metadata.

## After the Gemini review (tmp-319-memory-fix at 89acf3f, on deac8b0)
* Hosted on that tree: full memory job (compare mode) run 50134848380 passed, memory step 12.7 min; timing-ab (BASE 80a27ec) run 50134848151 passed, step 14.8 min (an earlier run of the same code on a slower runner took 16.3 min; `io_yft_setup` now has 7 rounds, about +1 min).
* The R-side baseline rows come from the memory job in update mode (run 50118805517); `dev/update-benchmark-baseline.R` leaves the R-side cases out, since run as a script their peak RSS differs from the memory job's.
