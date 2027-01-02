# Benchmark of Stock Synthesis and opal

Time and memory of SS3 (3.30.23.1) and opal (0.2.9001) for the same stock model.

| Stock | SS3 | opal |
| --- | --- | --- |
| `satl-alb` | `07-age-selectivity` | O1 of `04-convert-fit-satl-alb-opal.r` |
| `atl-bet` | `09-age-selectivity` | O1 of `04-convert-fit-atl-bet-opal.r` |

Data, fixed values, estimated parameters and likelihood are the same; opal's configuration is built from SS3's output
by the code of the case study's script 04, which is evaluated up to its first model evaluation.

```bash
Rscript --no-init-file shared/benchmark/benchmark-ss3-opal.r satl-alb
Rscript --no-init-file shared/benchmark/benchmark-ss3-opal.r atl-bet
```

Run it on an otherwise idle machine (Linux only: memory is read from `/proc`). Settings are environment variables,
listed at the top of the script. `opal-worker.r` makes one opal measurement in an R process of its own.

## Measurements

One process at a time, one thread each, SS3 with its default buffers. Each number comes from a new process.

* **Set-up.** SS3: start of the program to its first evaluation. opal: configuration to the start of the optimiser
  (`opal_setup()`, `opal_obj()`, `opal_build()` and the second tape that `opal_fit()` makes). Starting R and loading
  packages is a row of its own.
* **Optimisation.** From a common start: SS3's estimates with all recruitment deviations 0 and unfished recruitment (B0)
  1.4 (albacore) or 1.2 times (bigeye) as high, all parameters free. SS3 stops at a largest gradient of 1e-4; opal runs `nlminb` twice and up to
  three Newton steps, as in script 04. Two rows use one criterion for both or opal's time to SS3's criterion.
* **Standard errors**, from each program's own solution. SS3: a run with the Hessian minus one without. opal: Hessian
  and `sdreport()`. For bigeye SS3 calculates only the last two quarters' derived quantities, and the time for all 1,483 is
  an estimate from its time per quantity (`settings$ss3_se_estimated`; the measured time is in its own row). For
  albacore the same estimate is 3% below the measured time. For bigeye one run with all quarters (`BENCHMARK_REPS=1
  BENCHMARK_EVALS=10 BENCHMARK_SE_YEARS=all`, `atl-bet-benchmark-all-quarters.rds`) took 3,421 s for the standard errors, against
  an estimate of 3,410 s; the report uses the measured run.
* **Total**: start of the program, set-up, optimisation and standard errors, without SS3's report files and opal's checks
  after the fit (own rows).
* **One evaluation** of objective and gradient. SS3: time between two evaluations of the fit. opal: `fn` and `gr` at new
  parameter values.
* **Memory**: largest resident memory (`VmHWM`) of the process. SS3's temporary files (`*.tmp`) are listed separately.

## Output

`case-studies/<stock>/vignettes/data/<stock>-benchmark.rds`, a list of tables: `summary` (median, min, max), `runs` and
`evaluations` (replicates), `solutions` (objective, gradient, B0, SSB of each fit), `ssb` (by year), `traces` (objective
against time), `machine`, `settings`, and `busy`: cores in use during each run. Above 1.3 something else was running
and the script warns that the times are not valid.
