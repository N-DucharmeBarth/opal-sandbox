# opal with RTMB 3.0 and TMB 1.9.27: results

Tested 2026-12-29: opal 0.2.4 (`9e5a958`) and `dev` (`07db2d71`), RTMB 2.0 / TMB 1.9.25 (old) against RTMB 3.0 / TMB 1.9.27 (new). Same machine, R 4.6.2, gcc and flags; `/opt/renv46` not changed; RTMB, TMB, RTMBdist 1.2.1 and opal built again in libraries of their own; every run checked the loaded versions.

## Answer

- **(a) 0.2.4 is fine with the new packages: no wrong numbers, no error, no new warning. No 0.2.5 is needed.**
- **(b) `dev` needs no change.** One optional CI job (below).
- **(c) Raise `renv.lock` on `dev`, but not urgently:** at the next baseline refresh or stage close.

## (a) What was compared

| Check | Result |
| --- | --- |
| Test suite, 0.2.4 (89 files) | old and new: 10688 passes, 0 failures, 0 errors, 35 warnings, 4 skips |
| Test suite, `dev` with extended tests (174 files) | old and new: 48852 passes, 0 failures, 0 errors, 38 warnings, 12 skips |
| Warnings, file by file | same in old and new (numbers in the messages ignored) |
| Opakapaka, `io_yft`, `opal_baseline`, `wcpo_bet`, both versions: objective, gradient and report at two points; fit; report, Hessian, `sdreport` | **bit for bit identical** |
| With random effects: fit, `sdreport`, `simulate()` (three composition families and Opakapaka) and `opal_osa()` (the three families) | rounding only: largest relative difference 8e-10 (Opakapaka fit, parameters 3e-10 apart) |
| `opal_osa()` without random effects; short Opakapaka MCMC (20 + 20) | identical |
| `opal_save()` / `opal_read()`, old to new and new to old, `portable` and `exact`, `rebuild` or not | reads with no error or message; objective and report identical; gradient identical without random effects |
| Raw `MakeADFun` object saved with `saveRDS()` and used in the other version | same as above |

- `wcpo_bet` does not converge from its start with the default bounds (gradient about 1e5) in old and new alike.
- With random effects, at the same parameters the gradient differs by about 6e-14 (objective, inner mode, joint gradient, sparse Hessian and finite differences identical). The likely cause is that TMB 1.9.27 lays out a replayed tape slightly differently (`ConstOp`), which changes the order of sums; this was not proven.
- The 12 skips on `dev`: 9 comparisons with an installed opal 0.2.1, 2 self-tests, 1 benchmark.

## Time and memory (`io_yft`, `dev`, single thread, 5 alternating runs, median old / new)

| | all fixed (310 parameters) | 20 random recruitment deviations |
| --- | --- | --- |
| Making the tape, s | 18.7 / 17.6 | 17.4 / 17.9 |
| Gradient, ms | 9.2 / 8.0 | 336 / 343 |
| Hessian, s (`obj$he`; `optimHess`) | 5.6 / 5.1; 5.1 / 4.9 | `optimHess` 42.0 / 41.1 |
| Peak memory after the tape, MB | 548 / 538 | 618 / 620 |
| Peak memory at the end, MB | 658 / 673 | 2680 / 2681 |

The ranges of old and new overlap in every row: no difference that this can show.

## What changed in the packages, as far as opal is concerned

- RTMB 3.0: `dsn()` and `dSHASHo()` removed (opal and RTMBdist 1.2.1 do not use RTMB's); simulators added for `dbinom_robust()`, `dnbinom_robust()`, `dnbinom2()`, `dlgamma()`; fixes to `uniroot()`, `integrate()`, `expAv()`, `solve()` (opal uses none). OSA code, `OBS()` and `MakeADFun()` arguments unchanged.
- TMB 1.9.27: R changes only in `SR()`, `config()` (new `tmbad.sparse_hessian_compress`, off by default) and a clearer error for a reloaded object. `oneStepPredict()` and `tmbprofile()` are unchanged, so **the trace that `.opal_predict()` reads is the same and the workaround for the TMB bug (kaskr/adcomp#428) is still needed.**
- TMB 1.9.27 fixes: `spHess()` segfault on reloaded objects; wrong `pbeta` shape derivatives (RTMB's `pbeta`; opal uses `stats::pbeta`); a `pgamma` derivative at x <= 0; sequential reduction, sparse matrix exponential, COM-Poisson and OpenMP fixes (unused).

## (b) `dev`

Nothing is required: `DESCRIPTION` (`RTMB (>= 2.0)`) and the code stay.

Optional, about 20 lines in `.github/workflows/`: the workflows restore `renv.lock`, so CI never runs what a new user installs. A weekly job with the latest CRAN RTMB and TMB would have answered this question by itself.

## (c) `renv.lock`

- Change: the RTMB and TMB entries. Then the sandbox's `r-env-recipe.txt` if its environment should follow.
- Gains: CI tests what new users get; the `spHess()` and derivative fixes; stored reference values need no change, as fixed-effects results are identical.
- Risks: small. The benchmark gate's memory and instruction baselines may need a refresh (not tested); keep it out of an engine PR so a change in a benchmark is attributable.

## (d) Not tested

- Windows, macOS, other R versions or compilers, an optimised BLAS, more than one thread.
- Mixed pairs (RTMB 3.0 with TMB 1.9.25, or RTMB 2.0 with 1.9.27).
- Newer versions of other packages a new user would also get (only RTMB and TMB were raised).
- Self-tests, the benchmark suite, the live comparison with opal 0.2.1, vignettes.
- `opal_osa()` with random effects on the whole Opakapaka model: stopped after about 45 minutes with the old packages; covered by the small models and the test files.
- `io_yft` with all recruitment deviations random: runs out of memory on a 15 GB machine with the old packages too, so timed with 20.
- Long MCMC.

## Reproduce

`scripts/`: `env.sh` (libraries), `run-one.sh` (one test file), `compare.R` and `diff.R` (four models), `part3.R` (random effects, OSA, MCMC), `part4.R` (saved fits), `timing.R`; `timing.txt` has the timing runs (columns in `timing.R`'s last line).
