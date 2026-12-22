# #319 Benchmark the R-side pipeline (data, configuration, setup, build), gated on pull requests

Part of milestone 1 (DESIGN.md §8.1). Closes #319.

## What changes
* **New cases** in `tests/testthat/helper-benchmark.R`, timed and with `mem_alloc`: `io_yft_{data,config,legacy,setup,build}` and `opaka_{legacy,setup,build}` (Opakapaka has no long tables, so no data or config case). `*_build` is `opal_obj(setup)`, before `MakeADFun()`. `*_setup` also reports `adapter_seconds` (the internal adapter, traced during the measured runs, no extra run) and `validation_seconds` (setup minus adapter); only the total is gated, and the split rows exist only when the adapter was traced.
* **Gate:** `io_yft_setup` and `opaka_setup` join the smoke profile, so `timing-ab` gates them BASE versus HEAD at 10%, with the usual `performance-accepted` label and `Performance rationale:` line as escape hatch. `io_yft_setup` runs once per round, cold, for 7 rounds (the others 5); in `timing-ab` the R-side cases skip the allocation probe (the memory job gates allocation).
* **BASE without the functions:** a case whose exports or data sets only a BASE lacks is skipped and listed in the A/B summary (shown with v0.2.1 as BASE: `opaka_fn` compared, both setup cases skipped, no failure). The same lack on HEAD fails the step. A renamed or removed adapter shows as "Not measured" and a timing-ab warning, not as a silent pass.
* **Baseline:** 36 memory rows for the new cases, measured by the memory job in update mode (run 50118805517); the 136 existing rows are unchanged. The timing baseline is not refreshed (the smoke gate compares BASE with HEAD). `dev/update-benchmark-baseline.R` leaves the R-side cases out and refuses them by name, because run as a script their peak RSS differs from the memory job's; a run of a subset of the cases keeps the baseline's top-level metadata and is recorded under `measurement_runs` (`benchmark_updated_metadata()`).
* **Docs:** CONTRIBUTING's benchmark section (cases, counts, timings, the 30 min limit, the refresh path).
* **CI:** the PR `timing-ab` step timeout is raised from 20 to 30 min (user decision), since slow runners reached 16 min.
* No change to the package code.

## Verification
* Gate check on throwaway fork branches (run 50023515010, BASE 80a27ec): a HEAD-only +2 s on `opal_setup()` fails `timing-ab` (`io_yft_setup` 1.26x with a CI lower bound of 1.255, `opaka_setup` 9.8x, against the +10% limit); without it everything passes (ratios 0.999 to 1.020, CI upper bounds at most 1.083).
* Final tree (89acf3f), hosted: `timing-ab` step 14.8 min against the 30 min limit (run 50134848151); full memory job passed (run 50134848380), step 12.7 min.
* Test time: the regular suite is unchanged apart from `test-benchmark-models.R`, about +0.5 s warm (1.1 s on dev, 1.6 s), about +1.2 s on the first run. The benchmark cases run only under `OPAL_BENCHMARK`.
* Full test suite (`NOT_CRAN=true`, `OPAL_SOURCE_ROOT` set): 78 files, 0 failures. `R CMD check --no-manual --ignore-vignettes` (tests included, at an earlier head): 0 errors, 0 warnings, 2 NOTEs, both existing (`.renvignore`, `tail`/`head` imports).

Performance rationale: not applicable. The PR changes no package code and no existing case's measurement; it adds cases and gates, so there is no slowdown of existing behaviour to accept.

## NEWS (under "opal 0.2.2" or the next heading, development tools)
- The benchmark harness now times the R-side pipeline before `MakeADFun()`:
  `opal_data()`, `opal_config()`, `opal_from_legacy()`, `opal_setup()` and
  `opal_obj()` on IO yellowfin and Opakapaka (#319). `opal_setup()` on both
  models is gated on pull requests by the BASE-versus-HEAD timing check, and
  a BASE that lacks a function is listed as skipped instead of failing. A
  baseline update that measures only some cases no longer replaces the
  baseline's top-level metadata.
