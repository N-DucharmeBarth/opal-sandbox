# Has MakeADFun become slower in opal since the benchmark baseline?

Worker report, 2026-12-14. Investigation only: no PR, nothing pushed to opal.

## Question

On 2026-12-14, CI's `memory` job (`benchmark.yaml`, layer `benchmark-models`)
compared both milestone-1 PRs with the committed baseline. It showed these
`median_seconds` ratios:

* `opaka_makeadfun` 1.12-1.14
* `bet_makeadfun` 1.24
* `io_yft_makeadfun` 1.54-1.57 (11.9 s -> 18.3 s)

Over the same comparison, `fn`, `gr`, `fit` and `trajectory` were 12-25%
faster, and the tape sizes and `mem_alloc_bytes` were identical. Is the
slowdown in opal's code on `dev` (3efc6f8), or does it come from the runners?

## Answer

It comes from the runners, not from opal's code. On one machine, with the
same harness and the same dependencies, MakeADFun at dev 3efc6f8 takes the
same time as at the commit the baseline was measured at:

* io_yft: ratio 1.00
* bet: ratio 0.98-1.05
* opaka: ratio +5-10%, inside its ±10% run-to-run spread

The opal code that MakeADFun runs is unchanged between those commits, and so
are the dependencies. The time profiles at both commits are the same.

It is safe to refresh the baseline. No fix issue is needed.

## How the baseline was recorded

`tests/testthat/_benchmark/baseline.rds` was last committed at `410dc75`
(2026-12-03, "Refresh the benchmark baseline from hosted run 47075265259
(#174)"). Its metadata:

| field | value |
| --- | --- |
| measured | 2026-12-03 09:23:52 UTC, `memory` job, run 47075265259 |
| git_sha | `eee199a` (opal 0.1.5) |
| R / RTMB / TMB / bench | 4.6.2 / 2.0 / 1.9.25 / 1.1.4 |
| CPU | AMD EPYC 9V74 80-Core (hosted ubuntu-22.04) |
| baseline medians | opaka 0.397 s, bet 9.71 s, io_yft 11.90 s |

The harness is `benchmark_child()` in `tests/testthat/helper-benchmark.R`.
For a `*_makeadfun` case it builds the inputs and then times
`RTMB::MakeADFun(cmb(opal_model, data), parameters, map, silent = TRUE)` with
`bench::mark`. That is one allocation probe plus only **3** timed iterations,
with `filter_gc = TRUE`, in a fresh `callr` process with one BLAS/OMP thread.

`compare_to_baseline()` records `median_seconds` against the committed
baseline but never gates it. Only same-runner A/B timing is gated.

## Method

* **Machine:** one cloud container (Intel Xeon @ 2.30 GHz, 4 cores).
* **R and dependencies:** R 4.6.2 from `shared/setup/install-r-opal.sh`, with
  every dependency at the version in opal's `renv.lock`. The baseline commit
  and dev have the same `renv.lock`, and `setup-opal-env` and `benchmark.yaml`
  have not changed since.
* **opal builds:** opal at four commits, each installed with `R CMD INSTALL`
  (and `R_KEEP_PKG_SOURCE=yes`, as in CI) into its own library under
  `/home/user/libs/<sha>`.
* **Versions:** every library sees R 4.6.2, RTMB 2.0, TMB 1.9.25,
  Matrix 1.7-6, RcppEigen 0.3.4.0.2 and Rcpp 1.1.2 (`versions.txt`). Only
  opal differs.
* **Timing:** `run-timing.R` calls the harness's own `benchmark_child()`,
  taken from the dev checkout as CI's A/B does, with `library = <lib>`. Each
  case runs in a fresh `callr` process, and the commits are shuffled in
  interleaved rounds, so drift on the machine falls on every commit equally.
* **Statistics:** each row below is the median over rounds of the harness's
  `median_seconds`, with the min-max range and MAD/median as spread
  (`summarise.R`).

The commits:

| label | sha | what |
| --- | --- | --- |
| (a) | `eee199a` | commit the baseline was measured at (opal 0.1.5) |
| (a') | `410dc75` | commit that committed the baseline |
| (b) | `02a0ad2` | v0.2.0 |
| (c) | `3efc6f8` | v0.2.1 / dev tip |

## Results

### Five interleaved rounds, all four commits

Times are in seconds, from `summary.txt`.

| case | eee199a | 410dc75 | 02a0ad2 | 3efc6f8 | ratio dev/eee199a | spread (MAD/median) |
| --- | --- | --- | --- | --- | --- | --- |
| opaka_makeadfun | 0.372 | 0.399 | 0.406 | 0.411 | 1.10 | 4-20% |
| bet_makeadfun | 13.81 | 13.76 | 13.71 | 14.51 | 1.05 | 3-5% |
| io_yft_makeadfun | 15.22 | 15.19 | 16.76 | 15.15 | **1.00** | 3-7% |
| opaka_fn | 2.23e-4 | 2.25e-4 | 2.22e-4 | 2.16e-4 | 0.97 | 3-8% |
| bet_fn | 2.75e-3 | 2.71e-3 | 2.71e-3 | 2.74e-3 | 1.00 | 2-3% |
| io_yft_fn | 2.77e-3 | 2.87e-3 | 2.77e-3 | 2.82e-3 | 1.02 | 2-16% |
| io_yft_gr | 7.68e-3 | 7.30e-3 | 7.80e-3 | 7.82e-3 | 1.02 | 6-14% |

Min-max ranges are in `summary.txt`. For io_yft makeadfun, every commit's
range overlaps every other's (14.0-17.3 s). The v0.2.0 median of 16.8 s is a
high draw; dev, which contains v0.2.0, is back at 15.2 s.

### Focused A/B, baseline commit against dev

| case | rounds | eee199a | 3efc6f8 | ratio | spread |
| --- | --- | --- | --- | --- | --- |
| opaka_makeadfun | 15 | 0.388 (0.320-0.509) | 0.409 (0.378-0.502) | 1.05 | MAD/median 8-12% |
| bet_makeadfun | 6 | 13.06 (11.89-14.08) | 12.79 (12.53-14.25) | 0.98 | 3-8% |

There is no material difference between the commits; the only effect is
opaka's +5%, about 0.02 s, inside its noise. None of the cases comes near the
1.12-1.57 ratios CI reported. Bisecting was therefore not needed.

## What MakeADFun spends its time on

`profile-makeadfun.R` runs `Rprof` over one io_yft MakeADFun after a warm-up
(`profile-3efc6f8.txt`, `profile-eee199a.txt`):

| | eee199a | 3efc6f8 |
| --- | --- | --- |
| elapsed | 15.96 s | 15.91 s |
| `<GC>` self time | 61% | 59% |
| `NextMethod` (advector S3 dispatch) self time | 16% | 17% |
| `do_dynamics` self time | 6.5% | 7.3% |
| `[<-` (total time) | 54% | 53% |

Taping runs the model's R code once with `advector` arguments. Every
element-wise `[<-` and arithmetic call dispatches through S3 and allocates
new R objects. About 60% of the wall time is R's garbage collector, and most
of the rest is S3 dispatch in the R interpreter. `fn` and `gr`, by contrast,
replay the finished tape in compiled C++.

## Why the runners explain the CI result

1. **The baseline is from another machine.** It was measured on an AMD EPYC
   9V74 runner on 2026-12-03, and the 2026-12-14 PR runs were compared with it
   on whatever hosted machine they were given. GitHub's `ubuntu-22.04` pool
   mixes CPU models.
2. **MakeADFun depends on the hardware in a different way from fn/gr.** It is
   bound by GC and the interpreter (memory allocation, pointer chasing over
   the heap, cache size and memory latency). fn/gr run a tight compiled loop
   that depends on core speed. A runner can therefore be faster for fn/gr and
   slower for MakeADFun at the same time, which is the 2026-12-14 pattern:
   fn/gr/fit 12-25% faster, makeadfun 12-57% slower. io_yft has the largest
   heap during taping and shows the largest effect.
3. **Nothing the code would change, changed.** Tape sizes (`tape_*_size`) and
   `mem_alloc_bytes` were identical in CI, so the same work and the same
   allocations were done. A code regression in MakeADFun would show up as
   extra R work or extra allocation; the runner differences above would not.
4. **Both PRs moved in the same way, and dev reproduces the baseline commit's
   timing here.** A slowdown from dev would show on one machine; it does not.
5. **Each CI value is noisy.** It is a median of only 3 iterations, and
   single MakeADFun runs here vary by ±5-10% between processes on one
   machine.

I could not read the 2026-12-14 runs' recorded CPU model: this session has
no GitHub API access to upstream. Checking the `cpu` field of those runs'
`results.rds` (in the `memory` artifacts) against `AMD EPYC 9V74` would
confirm point 1 directly.

## Recommendation

* **Safe to refresh the benchmark baseline.** No code regression was found,
  and no fix issue is needed. CI does not gate `median_seconds` against the
  committed baseline, so this is about keeping the trend record readable.
* **Optional harness improvement (not a bug):** cross-runner `*_makeadfun`
  medians will keep drifting by tens of percent. If the trend record matters,
  record the runner's CPU model next to each value (it is already in the
  metadata) and compare like with like, or rely on the same-runner
  `timing-ab` job for MakeADFun. Raising the 3 iterations would reduce the
  noise but not the hardware dependence.

## Files

| file | what |
| --- | --- |
| `install-libs.sh` | installs opal at each sha into `/home/user/libs/<sha>` |
| `run-timing.R` | interleaved rounds of `benchmark_child()` per library and case |
| `summarise.R` | medians, ranges and ratios |
| `profile-makeadfun.R` | Rprof of one io_yft MakeADFun |
| `versions.R`, `versions.txt` | R and dependency versions per library |
| `results.rds`, `results-ab-*.rds`, `summary.txt`, `timing*.log`, `profile-*.txt` | raw outputs |
