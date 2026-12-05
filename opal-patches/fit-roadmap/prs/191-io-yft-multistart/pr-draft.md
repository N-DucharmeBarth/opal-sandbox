Issue: #191 (part of #171)

## What this changes

`data-raw/generate-io-yft-fits.R` now fits every model in the IO yellowfin
bridge with `opal_multistart()` (#194), so the stored fits no longer depend
on which minimum `nlminb()` happens to reach from one start (#171, #170).

* **Starts** (all in the canonical object's `obj$par`, so every fit is
  attached to the object the generator defines): `ss3` (SS3's solution),
  `age` (AGE's estimates; AGE-SF and AGE-SF-NP), `age_minimum_<k>` (AGE's
  other minima; AGE-SF and AGE-SF-NP), `stored` (the AGE-SF optimum in
  `io_yft_age_sf_fit.rds` before the run) and
  `opal_jitter(n = 8, scale = c(log_B0 = 0.25, par_sel = 0.5), seed = 191)`
  around the canonical start. LEN goes through the same multi-start, to
  check rather than assume that it has one minimum.
* **Fits**: two `nlminb()` passes and `opal_fit(newton_steps = 5L)`, checked
  with a gradient tolerance of 1e-4. `io_yft_fit_polished()` (its own Newton
  loop) is removed from `data-raw/io-yft-setup.R`.
* **Selection**: each model keeps `opal_multistart()`'s fit (lowest
  objective passing `opal_check()`), and the next model starts from it.
  AGE-SF-NP (no priors) is the exception: most of its free fits stop with
  `nlminb()` code 1 in the flat directions, which `opal_multistart()` leaves
  out of its minima, and which of them return code 0 depends on the CPU. Its
  lowest-objective free fit is refitted whatever its code (as when it was
  fitted once), with the unchanged hold-and-refit rounds. Its final fit
  takes no Newton steps: the Hessian is positive definite but nearly
  singular (eigenvalues 2e-4 to 1e8), and the steps lowered the objective by
  1e-4 while raising the max gradient from 0.005 to 5 or more.
* **Comparison arm** (`arm_b`): the chain fitted as before (LEN, AGE and
  AGE-SF-NP once each from the model before), with only AGE-SF
  multi-started. Recorded, not stored as fits.
* **New file `inst/extdata/io_yft_multistart.rds`**: per model the per-start
  `table` (objective, convergence, max gradient, Hessian, check, elapsed,
  minimum, B0, terminal depletion, weighted likelihood components), the
  `minima`, each minimum's optimum (`par` and the full parameter list; every
  start's for AGE-SF-NP), the machine (CPU, BLAS, R); the comparison arm;
  fitting hours per arm; the settings. Input for #192.
* `OPAL_IO_YFT_CHECKPOINTS` and `OPAL_IO_YFT_MODELS` split a run into jobs
  (LEN, AGE and the comparison arm; then AGE-SF and AGE-SF-NP; then the
  rest) and let a rerun reuse finished multi-starts. `OPAL_REBUILD_FROM` is
  kept for report-only changes.
* New test `tests/testthat/test-io-yft-multistart.R`: the stored AGE-SF fit,
  the bridge table and the multi-start file agree (reads the files only).

The files were made on hosted runners with one thread, through a temporary
push-triggered workflow on the fork (not part of this PR): fork runs
47491069844 (LEN, AGE), 47500842141 (comparison arm), 47504125290
(AGE-SF) and 47506004473 (AGE-SF-NP, assembly, vignette cache). Fitting
time, one thread: 0.68 h for the multi-start chain, 0.32 h for the
comparison arm; about a minute per fit.

### What the starts found

| Model | Starts | Minima (objective, starts reaching it, B0, terminal depletion) |
| --- | --- | --- |
| LEN | 9 | 14406.5848 (9; 4.10 Mt; 0.307) |
| AGE | 10 | **14625.2860** (9; 3.90 Mt; 0.298); 14650.0452 (1, jitter_7; 4.38 Mt; 0.343) |
| AGE-SF | 12 | **15601.9872** (11; 4.10 Mt; 0.364); 15625.3591 (1, age_minimum_2; 4.62 Mt; 0.398) |
| AGE-SF-NP (free fit) | 12 | 14912.41 (10 starts, code 1; 4.23 Mt; 0.374); 14917.07 (age_minimum_2, code 1); 14933.35 (ss3, code 0; 4.73 Mt; 0.405) |

AGE's second minimum (+24.8, B0 +12%) is the AGE end point of #170's R 4.6.2
refit, and AGE-SF started from it reaches AGE-SF's second minimum (+23.4,
B0 4.62 Mt), #170's 15625.36. From AGE's best minimum, every AGE-SF start
reaches the stored optimum. The comparison arm selects the same optima for
LEN, AGE and AGE-SF, because AGE's `ss3` start reaches AGE's best minimum.

## Numerical impact

- [ ] No change to model output
- [x] Changes model output (described above)

No change to model code or package data. The stored files are regenerated:

* `io_yft_age_sf_fit.rds`: same optimum. Objective 15601.9871525636, as
  committed (difference 0), parameters identical to 1e-11. Reproduces the
  committed AGE-SF objective within 1e-6 (#191's acceptance).
* `io_yft_bridge.rds`: LEN, AGE and AGE-SF rows unchanged (B0, depletion,
  checks; max gradients differ at 1e-11). AGE-SF-NP: B0 4232549 (was
  4232521), terminal depletion 0.374335 (0.374341), 38 free selectivity
  parameters (unchanged), max gradient 0.022 (was 0.117), Hessian now
  positive definite (was not); `opal_check()` still fails, on the gradient
  (tolerance 1e-4), as before. The article reports it as "failed".
* `io_yft_vignette_cache.rds`: regenerated from the stored fit; its model
  entries and inputs fingerprint are `all.equal()` to the committed ones.
* New `io_yft_multistart.rds` (see above).

`data/io_yft_*.rda` are unchanged, so the benchmark cases, trajectories
and baselines are unaffected (no baseline refresh). The smoke timing A/B is
expected to be unchanged: no package code changes.

## Checklist

- [x] `devtools::check()` passes locally (`devtools::test()`: see below; no R/ changes, so `R CMD check` not re-run)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded
- [x] Backward compatibility considered, and any breaking change documented
- [x] Roxygen documentation regenerated if signatures changed (no-op)

Local (R 4.6.2): `devtools::document()` no-op; full `devtools::test()`
0 failed, 0 errors, 4 skipped, 4718 passed (after the rebase onto
`a01ff39`; 4445 on `3ce4743`); `vignettes/io-yft-ss3-comparison.qmd` renders from the
new cache.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2FD3Ln4EcvysxqHucF
