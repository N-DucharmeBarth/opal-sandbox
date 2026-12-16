Benchmark the R-side pipeline (data, configuration, setup, build), gated on pull requests

Part of milestone "Configuration contract and stage 1a" (dev/DESIGN.md §8.1).

## Problem

The benchmark harness (`tests/testthat/helper-benchmark.R`) times only the engine: `makeadfun`, `fn`, `gr`, `trajectory`, `fit`, `report` and `sdreport` for Opakapaka, WCPO bigeye and IO yellowfin, plus `opal_model_plain`. Every case starts from the bundled 0.2.0 data lists, so nothing upstream of `MakeADFun()` is measured:

* `opal_data()`;
* `opal_config()` with `biology()`;
* the verbs;
* `opal_from_legacy()`;
* `opal_setup()` (validation and the adapter);
* `opal_obj(setup)` before the tape;
* `prep_lf_data()` and `prep_wf_data()`.

The per-PR smoke A/B (`timing-ab`) runs only `fn` and `gr`.

This stage 1a work is growing, and nothing would flag a slowdown. Two examples from milestone 1:

* An early version of #285's catchability conversion added about 20 s per call (a full model tape). It was noticed only because a test file went from 135 s to 375 s.
* `opal_setup()` on IO yellowfin takes about 7.6 s, about 5 s of it in the adapter. Each new validation rule adds to that silently.

## Proposed

1. New benchmark cases, timed and with R memory allocation (`bench::mark()` `mem_alloc`), on IO yellowfin (largest) and Opakapaka (fast):
   * `*_data`: `opal_data()` from the long tables (`io_yft_obs`);
   * `*_config`: `opal_config()` with `biology()` (default preset);
   * `*_legacy`: `opal_from_legacy()` of the bundled data list;
   * `*_setup`: `opal_setup()`, reported as validation time and adapter time separately;
   * `*_build`: `opal_obj(setup)` up to, but not including, `MakeADFun()`.
2. Add `io_yft_setup` and `opaka_setup` (seconds each) to the smoke profile, so `timing-ab` compares them BASE versus HEAD on every PR. Gate them the way the engine cases are gated, with the `performance-accepted` label and a `Performance rationale:` line as the escape hatch.
3. Include the new cases in the memory job and the baseline (`dev/combine-benchmark-baseline.R`), and refresh the baseline once at the end of milestone 1.
4. The harness runs from the HEAD checkout for both libraries (see `timing-ab`). The R-side cases must therefore call only exported functions, or skip with a clear message on a BASE that lacks them (e.g. a BASE before `opal_setup()` existed).

## Acceptance

* The new cases run in the memory and timing jobs and appear in the benchmark summary.
* `timing-ab` gates `io_yft_setup` and `opaka_setup` on PRs, and a deliberate slowdown on a throwaway branch fails the gate.
* The harness handles a BASE without the new functions.
