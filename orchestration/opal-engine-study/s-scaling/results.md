# Worker S: scaling of the Laplace fit with the number of random effects k (2026-12-19)

Question: how does the cost of a Laplace fit grow with k, the number of recruitment deviations (log R), beyond the ~300 measured so far, on opal's RTMB back end? Nothing was fitted; every cost is measured at fixed parameters. Statuses: **measured** (a number from `output/`), **estimated** (extrapolated).

## Plain answer

* **Memory is not the limit up to k = 2048; time is.** Peak memory grew as k^0.86 and was 8.4 GB at k = 2048 on the 15 GB machine (measured).
* **Every Hessian-based cost grows as k^2, not k^1.5.** First Hessian k^2.01 (95% interval 1.82-2.19), steady Hessian k^1.99 (1.87-2.11), tape k^0.98 (0.94-1.02); build k^2.09 (measured, four sizes 256-2048). The gradient and outer iteration were measured to k = 1024 and follow the same exponent (gradient k^2.15, interval 1.4-2.9 from three sizes; the gradient is about 7 steady Hessians at every size). The earlier "about k^1.5" was fitted over 32-256, where the Hessian is not yet the dominant term; over 256-2048 the exponent is 2.
* **Practical limit on this back end (estimated):** a Laplace fit is practical to about **k = 500** (one outer iteration 3 min at 512 measured; a 13-iteration fit of the io-yft kind about 40 min, the default 133 iterations 6.8 h; estimated from the iteration counts). At **k = 1000** one outer iteration costs about 10 min and a fast-driver fit (13 iterations) about 2.2 h (1.9-2.6 h), a default fit about 23 h: workable only with the fast driver and an overnight budget. At **k = 2000** one gradient is about 27 min (22-32; not measured: at the stop rule's 30 min), one outer iteration about 40 min, a 13-iteration fit about 9 h (7-10 h) and a default fit about 4 days. So "about 1000 random effects workable" holds only for the fast driver and patience; 2000 is not practical here.
* **What would change it:** only a change of order, not constants. The skip of zero-count composition cells is worth a constant factor (measured to k = 1024: tape -14%, steady Hessian -26 to -34%, gradient -9 to -22%, outer iteration -16 to -24%, memory -11 to -16%), and does not change the exponent. The cost is a dense RE Hessian (density 0.97-0.99, measured) built by about k reverse sweeps of a tape that is itself proportional to k. A state-space formulation with a banded or sparse RE Hessian, a reduced-rank recruitment basis (k_eff << k), or a Hessian built from fewer sweeps (colouring does not help a dense matrix; a smaller tape per random effect does) would change the exponent; parallel Hessian columns divide it by the core count.

## Machine

Intel Xeon @ 2.30 GHz, 4 cores, 15 GB RAM (16,087 MB), R 4.6.2, RTMB 2.0, TMB 1.9.25, opal upstream `dev` b69f483b installed from a local clone into a private library (`/home/user/work/lib`); the zero-skip variant is the same plus `dm-zero-cell.patch` in `/home/user/work/libz`. Everything ran at `nice` 10, one R process per run. Up to four runs shared the machine; the load average at the start of each run is in `output/table.csv` (`load_start`, `load_end`): 1.7-4.6 for the 256-1024 runs, 2.0 for k = 2048, which ran for 1.7 h next to one or two other runs. Timings under load are noisy: the same k = 256 run repeated at load 1 and load 3 gave a gradient of 9.6/12.2/23.0 s and 14.1/29.6/26.8 s, and the first gradient of a run is often the lowest (512: 57 s then 109-121 s). Medians of three reps (two at 1024 for the zero-skip run, one for the base run, one first-Hessian rep at 2048) are therefore ±30%; the exponents are fitted over a factor of 8 in k and are less sensitive. Total compute: 2.9 h wall (4 cores shared).

## Method

**Models.** The bundled `io_yft_data` and `io_yft_parameters` (256 quarterly time steps, 20 fisheries, 4 index series, 1,114 length compositions, 54 fixed effects with `log_sigma_r` fixed at 0.6, `bias_adj_y` = 1) as the anchor, k = 256 (`real-0256`). Larger sizes are **mirror-tiled extensions of the time series** (`scripts/00-build.R`): block 1 forward, block 2 reversed, block 3 forward, and so on, for m = 2, 4, 8 blocks (k = 512, 1024, 2048). Catch, index and composition data then keep the per-step density of io-yft exactly (the composition rows, zero cells and sample sizes are the same per block), and the catch history is continuous at the joins. Why this and not more recruitment steps per year: it leaves every per-step structure (tape per step, number of fisheries and ages, data density) fixed, so k changes and nothing else does; and plain repetition was rejected because it restarts the 1952 catch history from a depleted stock (with mirroring the k = 512 stock's depletion stays between 0.33 and 1 and the largest harvest rate is 0.19, against 0.13 in the original series). Observations (index values and compositions) are **simulated** from the model at the bundled estimates: true deviations are the mirror-tiled bundled `rdev_y`, index values lognormal with the data's own SEs, compositions multinomial with the data's sample sizes (seed 1). The k = 256 simulated model (`sim-0256`) is the first point of the fitted series so that all four sizes are the same kind of data; the bundled-data k = 256 (`real-0256`) is shown beside it. The k = 256 tiled build reproduces the bundled objective exactly (14920.57 both ways).

**Measurements** (`scripts/01-measure.R`), with `TMB::config(tmbad.sparse_hessian_compress = 1, DLL = "RTMB")`, `rdev_y` random, b = 1:
tape lines (`GetTape(obj)$print()`, as in earlier runs); build time (`MakeADFun`) and peak resident memory (`VmHWM`); first random-effect Hessian (`env$spHess(par, random = TRUE)`, includes taping the sparse Hessian) and the steady Hessian (median of 1-3 reps at perturbed deviations); RE Hessian density (nonzeros of the symmetrised matrix over k^2); TMB's inner Newton iterations from the true deviations and from 0 (inner trace captured; from 0 for k <= 1024 only; from the true deviations at all sizes); one outer step: `obj$fn(theta)` at theta jittered by N(0, 1e-3) (inner solve from the previous mode, then log-determinant) and then `obj$gr(theta)` (pure gradient at a solved inner problem), median of up to 3. The cost of one nlminb iteration is taken as fn + gr; at k = 256 this gives 35-41 s against the 36-38 s per iteration measured for the io-yft fits (4764 s / 133 and 493 s / 13, `report-revision.md` section 4), so it is a faithful per-iteration unit.

**Zero-count skip.** `dm-zero-cell.patch` (branch `claude/opal-milestone-1-engine-validation`) applies cleanly to b69f483b (`patch --dry-run`: 7 + 1 hunks, no fuzz) and the patched package installs. It is switched on with `options(opal.skip_zero_cells = TRUE)`; the multinomial path of the bundled data (`lf_switch = 1`) is exercised. Objective values with and without it agree (Laplace objective at the mode, to the printed digits: 14871.377 at the bundled k = 256, 17987.420 at the simulated 256, 35458.799 at 512 and 70740.969 at 1024, identical for both variants). It was run at k = 256 (real and simulated), 512 and 1024, **not at 2048** (memory 8.4 GB per run and the hard stop; see below).

## Table per k (measured; simulated series unless marked)

| k | tape lines | build s | peak mem GB | first Hessian s | steady Hessian s | density | inner its (true / 0) | fn s | gradient s | outer iteration s (fn+gr) |
|---|---|---|---|---|---|---|---|---|---|---|
| 256 (bundled data) | 954,300 | 21 | 1.33 | 42 | 3.8 | 0.992 | 10 / 13 | 14.8 | 26.8 | 41.5 |
| 256 | 948,691 | 17 | 1.43 | 41 | 3.9 | 0.992 | 11 / 11 | 12.3 | 22.9 | 34.5 |
| 512 | 1,842,986 | 59 | 2.36 | 146 | 14.7 | 0.965 | 11 / 11 | 64.8 | 109 | 185 |
| 1024 | 3,731,971 | 261 | 4.49 | 659 | 63.0 | 0.983 | 12 / 12 | 226 (1 rep) | 449 (1 rep) | 675 |
| 2048 | 7,208,136 | 1,337 | 8.35 | 2,548 | 235 (1 rep) | 0.991 | 13 / not run (2,971 s from true) | not run | not run | not run |

Zero-count skip (same measurements; zero/base ratios in `output/zero-skip-ratios.csv`):

| k | tape lines | peak mem GB | first Hessian s | steady Hessian s | gradient s | outer iteration s |
|---|---|---|---|---|---|---|
| 256 (bundled data) | 822,848 | 1.25 | 34 | 3.0 | 22.8 | 35.0 |
| 256 | 819,345 | 1.22 | 31 | 2.5 | 17.8 | 26.4 |
| 512 | 1,584,329 | 2.11 | 119 | 10.8 | 99.2 | 156 |
| 1024 | 3,214,986 | 3.79 | 490 | 44.4 | 356 (2 reps) | 541 |

Ratios (zero-skip / base, simulated): tape 0.86 at every size; steady Hessian 0.66-0.74; first Hessian 0.74-0.82; gradient 0.78-0.91; outer iteration 0.76-0.84; memory 0.84-0.89. The ratios do not trend with k, so the skip changes the constant, not the exponent. Inner iterations are identical (11-12; same objective). Not run at k = 2048.

Notes: Newton iterations from 0 equal those from the true deviations (11-12 at every size; at k = 256 on the bundled data 10 and 13): the inner problem converged from 0 here, so the NaN joint objective at `rdev_y` = 0 seen on the validation run's io-yft fit did not arise at these parameters. The number of inner iterations does not grow with k. Each Newton iteration costs one steady Hessian plus a Cholesky, so the inner solve is about 12 steady Hessians. fn (inner solve after a fixed-effect step plus log determinant) varies from 3 to 12 Hessians between reps because it depends on how far the previous mode is from the new one (first rep at 512: 177 s, later reps 55-65 s).

## Exponents (time ~ a k^b; `output/fits.csv`, `scripts/02-analyse.R`; log-log least squares on the simulated series, 95% interval of b)

| cost | base | sizes | zero-skip | sizes |
|---|---|---|---|---|
| tape lines | 0.98 (0.94-1.02) | 256-2048 | 0.99 (0.73-1.24) | 256-1024 |
| build time | 2.09 (1.69-2.50) | 256-2048 | 1.92 (1.29-2.55) | 256-1024 |
| first Hessian | 2.01 (1.82-2.19) | 256-2048 | 2.00 (1.71-2.29) | 256-1024 |
| steady Hessian | 1.99 (1.87-2.11) | 256-2048 | 2.06 (1.89-2.24) | 256-1024 |
| inner solve (true start) | 2.05 (1.79-2.32) | 256-2048 | 2.04 (0.69-3.39) | 256-1024 |
| fn | 2.10 (-0.11-4.31) | 256-1024 | 2.18 (-0.83-5.19) | 256-1024 |
| gradient | 2.15 (1.36-2.93) | 256-1024 | 2.16 (-0.16-4.49) | 256-1024 |
| outer iteration | 2.14 (0.09-4.20) | 256-1024 | 2.18 (-0.66-5.02) | 256-1024 |
| peak memory | 0.86 (0.72-0.99) | 256-2048 | 0.82 (0.60-1.03) | 256-1024 |

Intervals on the quantities with three points (fn, gradient, outer iteration) (one degree of freedom) are wide and say little by themselves; the four-point fits (tape, build, both Hessians, memory) are tight, and the gradient and outer iteration are tied to the steady Hessian by a ratio that is stable across sizes (below), which is the better constraint.

## Extrapolation (estimated; not measured)

Method: one outer iteration = r x (steady Hessian time at k), with the steady Hessian from the four-point power law (k^1.99) and r the range observed at k = 256-1024 (outer iteration / steady Hessian: 8.9-14.5 for base and zero-skip, median 11.5; gradient / steady Hessian: 5.9-9.2, median 7.3). Full fit = iterations x outer iteration, with io-yft's 13 (fast driver, warm start and scaling) and 133 (default driver) outer iterations (`report-revision.md`). The direct three-point power law for the outer iteration gives 684 s at 1000 and 3,025 s at 2000, in line with these but with prediction intervals too wide to use (`output/extrapolation.csv`); the ratio method is in `output/extrapolation-ratio.csv`.

| k | variant | steady Hessian s | gradient s (range) | outer iteration s (range) | fit, 13 iterations (range) | fit, 133 iterations (range) |
|---|---|---|---|---|---|---|
| 1000 | base | 58 | 410 (341-429) | 616 (515-727) | 2.2 h (1.9-2.6) | 23 h (19-27) |
| 1000 | zero-skip | 43 | 341 (298-391) | 518 (442-616) | 1.9 h (1.6-2.2) | 19 h (16-23) |
| 2000 | base | 228 | 1,626 (1,356-1,702) | 2,444 (2,043-2,888) | 8.8 h (7.4-10.4) | 90 h (76-107) |
| 2000 | zero-skip | 178 | 1,428 (1,247-1,634) | 2,165 (1,851-2,575) | 7.8 h (6.7-9.3) | 80 h (68-95) |

Caveats: the number of outer iterations is assumed independent of k (it depends on conditioning; 13 to 154 across the stocks measured so far, and a longer series with more weakly identified deviations could need more); sdreport, if used, adds far more (it was 50 min at k = 256 and would scale at least with the Hessian); the extrapolated gradient at 2000 (about 27 min) sits at the 30 min stop rule: it is below it by the ratio method and above it by the direct power law (32 min), so it is recorded as "about 30 min, not measured".

## Stop rules

* Gradient at k = 2000: not measured, because the projected gradient is about 30 min and a measured one would also need the inner solve (measured: 13 Newton iterations, 50 min) plus the Hessian tape (42 min) and a 22 min build: about 3.0 h of run time for the k = 2048 run alone, finishing 3.4 h after the start of work, beyond the 3 h hard stop. Recorded as the result: the k = 2048 run reached build, tape, memory, first and steady Hessian and RE density (inner solve from the true deviations: 13 Newton iterations, 2,971 s = 12.6 steady Hessians; the run was stopped there, before the outer step); the gradient and the zero-skip variant at 2048 are estimated.
* Memory: 8.4 GB at k = 2048 (peak, measured), under the machine's 15 GB. The power law (k^0.86) puts 15 GB at about k = 4,000 (estimated), so memory would bind next, before any time limit that is practical.

## Files

`scripts/00-build.R` (mirror tiling and simulation), `scripts/01-measure.R` (one run: `Rscript --no-init-file 01-measure.R <m> <base|zero> <sim|real>`; `SKIP0=1` skips the inner solve from 0), `scripts/02-analyse.R` (tables, fits, extrapolation, figure). `output/res-*.rds` (one per run, small), `output/rep/` (the first k = 256 run, at load 1), `output/table.csv`, `output/fits.csv`, `output/extrapolation*.csv`, `output/zero-skip-ratios.csv`, `output/scaling.png` (cost against k on log-log axes, base series; dotted lines are the power-law fits; open circles at 2000 are estimates). Needs the two opal libraries (b69f483b; the patched copy for `zero`) set up as in `CLAUDE.md` plus `R CMD INSTALL -l <lib>` of a clone at b69f483b and, for `zero`, of that clone with `dm-zero-cell.patch` applied.
