You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-319 && cd opal-review-319
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 319-r-side-benchmarks
  git diff origin/dev...fork/319-r-side-benchmarks     # issue #319, head bb4c0ad
  git checkout fork/319-r-side-benchmarks
Read the diff in full: tests/testthat/helper-benchmark.R, dev/run-benchmark-ab.R, dev/update-benchmark-baseline.R, .github/workflows/benchmark.yaml, tests/testthat/_benchmark/baseline.rds (36 new rows), the benchmark tests, and .github/CONTRIBUTING.md. If R is available, run devtools::test(filter = "benchmark-models|performance-gates") with NOT_CRAN=true, and reproduce any claim you make. Benchmarks proper need OPAL_BENCHMARK=true; see CONTRIBUTING.

What the PR does:
* New benchmark cases time the R-side pipeline, with mem_alloc:
  * io_yft_{data, config, legacy, setup, build};
  * opaka_{legacy, setup, build}.
  For setup, adapter and validation time are reported separately.
* io_yft_setup and opaka_setup join the per-PR smoke profile, so timing-ab gates them BASE versus HEAD.
* Cases whose exported function is missing on BASE are skipped; missing on HEAD is an error.
* The baseline gains memory rows for the new cases, measured on a hosted runner.
* update-benchmark-baseline.R keeps the top-level metadata on a subset run.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. Only the setup totals are gated; the adapter/validation split is reported, and NA when BASE lacks the internal .opal_setup_inputs().
2. io_yft_setup runs without a warm-up iteration, to keep timing-ab within budget.
3. The PR timing-ab step timeout is 30 min (raised from 20; slow runners reached 15.9 min).
4. bet_fit is unchanged (it starts at the SC22 optimum); a perturbed start is deferred.
5. Regular (non-benchmark) test time does not change.

Already found and fixed (do not repeat):
* HEAD-missing exports skipped silently;
* an incomplete requirements table;
* NA split rows failing the memory compare;
* validation time from mismatched medians;
* stale CONTRIBUTING text;
* pre-trim numbers in the PR text;
* untested biology/requirements, validation-median and NA-skip paths.

Review areas (examples, not a checklist):
1. Bugs: case order and caching effects on cold timings; GC filtering; a BASE before opal_setup() existed (v0.2.1); a HEAD that renames an internal; benchmark runs on Windows/macOS if any.
2. Gate statistics: are the gate thresholds and the number of rounds enough to keep false failures rare on noisy hosted runners, while catching a real +2 s setup regression?
3. Downstream: the memory job, the weekly dev run, combine-benchmark-baseline.R at the end-of-milestone refresh, the timing-ab summary.
4. Tests: each new test fails with its code change reverted; no leaks; the tests run without OPAL_BENCHMARK where intended.
5. Forward compatibility (design questions, never blocking): stage 1b's new engine and setup, and more models in the smoke profile.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.
