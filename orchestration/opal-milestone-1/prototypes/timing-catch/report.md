# Event fractions, catch pulses, movement and atomic products (prototype 2 report)

Evidence for D3 (issue draft 03, points 1, 5, 6) and D4 (continuous F).
Sandbox research only; no opal change. Brief: `brief.md` (parts M, K, P2,
P3, and part U added by the orchestrator). Date: 2026-12-10.

## Summary

* **Checks.** 68 equality checks pass: scalar and atomic products,
  movement forms, on-grid snapping/interpolation versus exact, plain R versus
  tape. Objective differences are at most 2e-16 relative, gradients at most
  5e-15. All tapes have a fixed structure: no parameter-dependent branches,
  fixed iteration counts.
* **M, movement:** not a cost driver (1-4% of the tuna tape at 4-8
  partitions). Per-sex `.opal_matmul()` removes movement from the
  opstack; the dense block-diagonal atomic matrix costs the same; the
  times are within noise. Age-varying movement as scalar vector sums tapes
  exactly as many operations as age-invariant scalar movement. Atomic per
  age is the one bad form (build 1.9-2.2×, gr +6 to +37%).
* **K, age-length-key products:** atomic everywhere.
  * Tuna: tape -28 to -47%, gr -7 to -43%.
  * Shark: tape -41 to -68%, gr -30 to -72%.
  * The gain is largest with few biology versions and many compositions.
* **P2, fractions.** Exact fractions are cheap when the distinct
  fractions are few: tuna gr 74 / 90 / 116 ms at 1 / 4 / 12 fractions
  (atomic). They are expensive when catch-weighted months vary by year and
  fishery: 967 versions, gr 407 ms, 20M ops, build 19 s.
  * Snapping to a 1/24-year grid (6 versions): gr 87 ms, but the objective
    moves by 0.1-5 units, indices by up to 1.4% and SSB by up to 0.9%. The
    error comes mostly from moving the events, not from the biology.
  * Interpolating the products between the two grid versions, with the
    event kept at its exact time: gr 172 ms. The objective is within 0.02
    (0.17 for the fixed modes), compositions within 5e-5, indices within
    1.2e-4, SSB within 3.5e-5.
* **P3, catch.** Baranov with k = 3 coupled Newton steps matches the
  converged catch to machine precision. With k = 2 the catch is within
  4e-13 to 6e-9, and the last value is at F up to 0.2. The Newton
  Jacobian needs atomic products: tuna k = 3 gr 130 ms and 6.8M ops,
  against 449 ms and 43M ops scalar. Pope costs in proportion to its
  pulses (tuna 1 / 4 / 12 pulses: gr 84 / 324 / 741 ms, tape 6 / 25 / 73M
  ops, peak 6.4 GB).
  * Pope does not converge to Baranov as the number of pulses grows. SSB
    plateaus about 1e-3 away at F ≈ 0.05-0.07 per step. At F ≈ 0.2 per
    step it is 5e-3 (shark) and 1.2e-2 (tuna, objective still 91 units
    apart at 12 pulses). Equal-split pulses tend to a constant catch rate,
    not a constant F.
  * Compositions do converge (catch-weighted: 8e-4 → 5e-5 from 1 to 48
    pulses).
* **U, sdreport.** Time grows with the number of ADREPORTed values: about
  0.06 s per value at P = 8.
  * Opal's set (a), 841 values: 21 / 43 / 50 / 61 s at P = 1 / 2 / 4 / 8.
  * (c), with recruitment and numbers by partition: 31 / 95 / 153 / 336 s.
  * Full N (d): 243 s at P = 1. At P = 2, 4 and 8 it is stopped at
    10 min; the estimate at P = 8 is about 1.6 h.
  * SEs of (a) agree to ≤ 5e-15 across (a)-(c).
  * 100 MVN draws with the full history rebuilt in plain R take 36-48 s
    (about 0.4 s per draw) at any P.

## Setup

* **Machine:** cloud container, 4 cores, Intel Xeon @ 2.30 GHz, 15 GB
  RAM. Software: R 4.6.2, RTMB 2.0, TMB 1.9.25, `OMP_NUM_THREADS=1`. Each
  timing case ran alone in a fresh `Rscript --no-init-file` process, one
  after another, on an otherwise idle machine after the R install had
  finished (`run-all.sh`, `run-timings.sh`). The equality and accuracy
  scripts are not timings; some of them ran while the install was still
  going.
* **Engine (`engine.R`):** the partition-axis engine (flat form F,
  state-only S0), with these changes:
  * Each step's event schedule is built in R from per-fishery catch
    fractions `pf[t, f]`. Ties are ordered as in draft 03 point 7
    (settlement, records, catch, transitions).
  * Biology versions: one per distinct fraction, holding the age-length
    key (ALK), weight, and selectivity at age for the fleets that use the
    version. Selectivity at age is one K product per (version, sex) over
    those fleets. Compositions are one K product per (pulse group, sex)
    over the group's fleets.
  * The K products use base `%*%` (TapeConfig `matmul = "plain"`) or
    opal's `.opal_matmul()`, copied from opal's `R/utils.R`.
  * Spawning is at 0.5; movement at 0.9 with more than one area; ageing at 1.
* **Configurations** (as prototype 1):
  * Shark-like: 31 annual ages, 50 steps, 6 fleets.
  * Tuna-like: 41 quarterly ages, 280 steps, 15 fleets.
  * P = 2 (two sexes) for K, P2 and P3; tuna P = 4 and 8 (sex × 2 or
    4 areas) for M; tuna P = 1, 2, 4, 8 for U.
  * **Change:** the shark catch scale `h_tot` is lowered from 0.08 to
    0.03. At 0.08 the shark stock collapsed in every fraction mode (SSB
    near 0 by year 40), and the jittered mode reached NaN.
* **Fraction modes:**
  * `fixed1`: all fleets at 0.5.
  * `fixed4` and `fixed12`: fractions (2k-1)/(2K), rotated over fleets and
    steps, so the model has K distinct fractions.
  * `jitter`: catch-weighted months drawn per year and fishery around each
    fishery's season (N(0, 0.08), clamped to [0.02, 0.98]). Shark has 280
    distinct fractions, tuna 967.
* **Methods:**
  * `exact`.
  * `grid`: the fraction, and with it the event, snapped to the nearest
    1/24-year point (6 per tuna quarter, 24 per shark year).
  * `interp`: the event stays at its exact time; selectivity at age and
    the composition products are linearly interpolated between the
    versions at the two neighbouring grid points.
* **Catch engine (`run_catch()`).** Each step: settlement and spawning at
  0; catch over the step; the index and snapshot compositions at 0.5;
  ageing at 1. One biology version (0.5) for all catch, so the methods
  differ only in how catch is taken.
  * Pope: n pulses at (k-0.5)/n, the step's catch split equally, all
    fleets at once. The solver is prototype 1's smooth harvest-rate cap
    with 3 iterations.
  * Baranov: constant F over the step, solved in log F by k Newton steps
    coupled across all fleets, from Pope's mid-step approximation (as SS3's
    hybrid method). The Jacobian is I + diag(1/B) K diag(F), with
    K = (sw·N·G'(Z))ᵀ S; `solve()` on the 15 × 15 or 6 × 6 system.
  * Catch-weighted compositions: the catch at age removed, summed over the
    pulses, or F s N G(Z) under Baranov. Snapshot compositions: s N at 0.5.
    Lengths are at 0.5 in both.
* **Data** are generated from the reference form at the start values:
  exact scalar for M/K/P2, converged Baranov (25 Newton steps) for P3.
* **Timing method (`timing-one.R`, as prototype 1).** Warm-up, then
  `gc()`. Medians of repeated samples: builds ≥ 5 (tuna) or ≥ 10 (shark),
  3 when one build takes > 20 s. fn and gr: ≥ 30 samples and ≥ 2 s.
  Tape counters come from RTMB's `InfoADFunObject`, peak RSS from
  `/proc`. Timer noise is about ±10% on fn/gr and ±20% on builds; tape
  counts are exact.

## Checks (`equality.R`, `equality.csv`; `accuracy.R`, `accuracy.csv`)

Each check is run at the start values and at a perturbed point
(N(0, 0.02) on every parameter). The objective column is the maximum
relative difference.

| check | cases | max rel. objective | max rel. gradient |
| --- | --- | --- | --- |
| K: scalar = atomic (fixed 1/4/12, shark and tuna) | 12 | 0 | 3.7e-15 |
| P2: scalar = atomic (jitter; exact, grid, interp) | 12 | 0 | 5.2e-15 |
| P2: on-grid fraction, grid and interp = exact | 12 | 0 | 0 |
| M: atomic, dense, dense scalar = scalar (P 4, 8) | 12 | 0 | 2.1e-15 |
| M: age-varying with age slope 0 = invariant | 4 | 0 | 1.6e-15 |
| M: age-varying scalar = atomic (slope ≠ 0) | 4 | 0 | 3.9e-16 |
| P3: scalar = atomic (Newton and composition products) | 8 | 0 | 3.5e-15 |
| plain R = tape (jitter interp; Baranov k = 3) | 4 | 2.1e-16 | – |

The P3 reference is converged: 25 Newton steps reproduce the catch to
≤ 1.3e-15 (relative, every step and fishery).

## Part M: movement (tuna, fixed1, scalar K)

| P | form | build s | fn ms | gr ms | tape ops (M) | Δ ops vs none (k) | peak RSS MB |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 4 | none (no movement) | 5.90 | 43 | 109 | 9.49 | 0 | 1047 |
| 4 | scalar per sex | 6.20 | 43 | 101 | 9.62 | 131 | 1056 |
| 4 | atomic per sex | 6.16 | 41 | 93 | 9.49 | 0 | 1048 |
| 4 | atomic dense P × P | 6.36 | 40 | 107 | 9.49 | 0 | 1049 |
| 4 | scalar dense P × P | 5.75 | 43 | 103 | 9.62 | 131 | 1056 |
| 4 | age-varying, scalar sums | 6.52 | 48 | 99 | 9.62 | 131 | 1056 |
| 4 | age-varying, atomic per age | 11.47 | 51 | 138 | 9.51 | 20 | 1342 |
| 8 | none (no movement) | 6.88 | 50 | 128 | 10.17 | 0 | 1122 |
| 8 | scalar per sex | 8.22 | 58 | 131 | 10.61 | 441 | 1166 |
| 8 | atomic per sex | 7.05 | 48 | 113 | 10.17 | 0 | 1124 |
| 8 | atomic dense P × P | 7.09 | 56 | 116 | 10.17 | 0 | 1124 |
| 8 | scalar dense P × P | 7.18 | 57 | 130 | 10.61 | 441 | 1166 |
| 8 | age-varying, scalar sums | 7.16 | 48 | 123 | 10.61 | 441 | 1474 |
| 8 | age-varying, atomic per age | 18.25 | 56 | 139 | 10.20 | 33 | 1178 |

* RTMB's plain `%*%` skips constant zeros. The block-diagonal dense matrix
  therefore tapes exactly what the per-sex products tape, and the
  structural zeros cost nothing in either form.
* An atomic matmul is one opstack entry whatever its size, so movement
  disappears from the operation count. Its work moves into the atomic's
  own forward and reverse, which the fn/gr times include. Those times are
  within noise across forms, apart from atomic per age.
* Age-varying movement, written as N_new[, r] = Σ_k N[, k] · A_k,r with
  vectors over age, is the cheapest correct form. Its tape is no larger
  than the age-invariant scalar product.
* Atomic per age (41 tiny 1 × n by n × n atomics per sex and step) has
  call overhead: build 1.9-2.2× and gr +6 to +37%. No useful atomic form
  of age-varying movement was found. A block-diagonal (age × area)²
  matrix would be 328 × 328 at P = 8 and was not built.

**Movement form:** per partition group (sex), with `.opal_matmul()` for
age-invariant matrices. Age-varying matrices use scalar vector sums. A
dense P × P matrix is not worse, but not needed.

## Parts K and P2: biology versions, fractions and K products (P = 2)

gr is in ms. Atomic/scalar is the ratio of the atomic case to the scalar
case.

| config | fractions | method | versions | gr scalar | gr atomic | atomic/scalar gr | tape scalar (M) | tape atomic (M) | build s (sc/at) | peak RSS MB (sc/at) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| shark | fixed1 | exact | 1 | 10.3 | 4.0 | 0.39 | 1.33 | 0.43 | 0.78 / 0.52 | 430 / 316 |
| shark | fixed4 | exact | 4 | 12.0 | 7.7 | 0.64 | 1.54 | 0.57 | 1.02 / 0.87 | 461 / 348 |
| shark | fixed12 | exact | 12 | 28.0 | 13.5 | 0.48 | 1.85 | 0.71 | 1.51 / 1.04 | 522 / 390 |
| shark | jitter | exact | 280 | 89.5 | 63.0 | 0.70 | 4.68 | 2.78 | 3.45 / 2.42 | 848 / 651 |
| shark | jitter | grid | 24 | 25.0 | 11.0 | 0.44 | 1.85 | 0.79 | 1.27 / 0.97 | 486 / 386 |
| shark | jitter | interp | 25 | 40.0 | 16.5 | 0.41 | 2.92 | 0.95 | 1.77 / 1.12 | 541 / 415 |
| tuna | fixed1 | exact | 1 | 109.5 | 74.0 | 0.68 | 9.12 | 6.13 | 5.95 / 4.94 | 1020 / 832 |
| tuna | fixed4 | exact | 4 | 116.0 | 89.5 | 0.77 | 10.23 | 7.03 | 7.35 / 7.37 | 1451 / 1167 |
| tuna | fixed4 | grid | 4 | 146.5 | 93.0 | 0.63 | 10.23 | 7.03 | 7.88 / 7.04 | 1450 / 1167 |
| tuna | fixed4 | interp | 7 | 157.5 | 90.0 | 0.57 | 13.49 | 7.19 | 10.52 / 7.84 | 2051 / 1367 |
| tuna | fixed12 | exact | 12 | 155.5 | 115.5 | 0.74 | 13.11 | 9.33 | 10.93 / 9.98 | 1572 / 1206 |
| tuna | fixed12 | grid | 6 | 131.0 | 98.5 | 0.75 | 10.91 | 7.56 | 8.15 / 7.34 | 1200 / 997 |
| tuna | fixed12 | interp | 7 | 164.5 | 127.0 | 0.77 | 15.72 | 9.43 | 13.52 / 12.16 | 2325 / 1851 |
| tuna | jitter | exact | 967 | 436.5 | 407.0 | 0.93 | 27.45 | 19.83 | 19.93 / 18.65 | 2905 / 2178 |
| tuna | jitter | grid | 6 | 126.0 | 87.0 | 0.69 | 10.60 | 7.48 | 8.07 / 6.99 | 1533 / 1239 |
| tuna | jitter | interp | 7 | 205.5 | 172.0 | 0.84 | 16.73 | 10.62 | 16.75 / 14.02 | 1924 / 1626 |

The remaining fixed4/fixed12 shark rows (grid and interp) are on-grid and
equal to exact; they are in `results.csv`.

Accuracy against exact fractions, at the perturbed point (`accuracy.csv`;
the start values give the same picture):

| config | fractions | method | Δ objective | max abs. Δ composition proportion | max rel. Δ index | max rel. Δ SSB |
| --- | --- | --- | --- | --- | --- | --- |
| shark | jitter | grid | -0.12 | 2.3e-4 | 9.6e-3 | 8.7e-3 |
| shark | jitter | interp | -0.008 | 5.2e-6 | 5.8e-6 | 2.1e-6 |
| tuna | fixed4 | grid | 0.37 | 7.0e-5 | 2.0e-3 | 4.1e-6 |
| tuna | fixed4 | interp | -0.17 | 4.7e-5 | 1.1e-4 | 3.3e-5 |
| tuna | fixed12 | grid | 3.30 | 1.8e-4 | 8.7e-3 | 6.6e-3 |
| tuna | fixed12 | interp | -0.15 | 4.5e-5 | 1.1e-4 | 3.3e-5 |
| tuna | jitter | grid | 5.31 | 2.2e-4 | 1.4e-2 | 7.3e-3 |
| tuna | jitter | interp | 0.020 | 5.3e-5 | 1.2e-4 | 2.8e-5 |

Fractions on the grid (shark fixed4 and fixed12) are exact under both
methods.

* **Atomic K products** cut the tape in every case. With many versions
  each product is small (one fleet per version), so the per-call overhead
  eats most of the gain: tuna jitter exact, gr 0.93. With one version, the
  batched products over 15 fleets give gr 0.68 (tuna) and 0.39 (shark).
* **Cost of exact fractions.** Per tuna biology version: one ALK of
  41 × 30 `pnorm` per sex, plus the K products. That is about 14k tape ops
  per version (scalar). Going from 1 to 4 or 12 versions costs +6% to
  +56% gr. At 967 versions it is 4.0-5.5× the gr, 3.0-3.2× the tape and
  3.3-3.8× the build time.
* **The grid's error is mainly temporal.** Snapping moves the catch event
  and its index record, so mortality before the event changes: index
  1-1.4% and SSB 0.7-0.9% with jittered fractions. Interpolation keeps
  the events exact, and its remaining error, the linear interpolation of
  the biology, is 1e-4 or less.
* Interpolation as prototyped costs about 2× grid, because each pulse
  interpolates its own vectors and doubles its composition product.
  Caching the interpolated selectivity per distinct (fleet, fraction)
  would cut that; it was not tried.

**Fractions:** keep exact fractions as the default (D3 point 1); they are
cheap when distinct fractions are few. D3 point 5 (one pulse per fishery
and step at the catch-weighted month) produces hundreds to thousands of
distinct fractions when that month varies by year. Benchmarks show a
material cost there (tuna gr ×5.5), so add the planned setting as
"biology on a grid, interpolated, events exact" (1/24 year). Setup could
switch to it, with a message, above a version count (e.g. 24). Do not use
plain snapping: it costs objective units through event times.

## Part P3: catch

Timings (P = 2; atomic Newton and composition products unless stated):

| config | method | composition | gr ms | fn ms | tape ops (M) | build s | peak RSS MB |
| --- | --- | --- | --- | --- | --- | --- | --- |
| shark | Pope 1 pulse | catch-wt | 4.0 | 1.4 | 0.43 | 0.51 | 320 |
| shark | Pope 4 | catch-wt | 19.0 | 8.0 | 1.66 | 1.62 | 474 |
| shark | Pope 12 | catch-wt | 52.0 | 29.5 | 4.83 | 5.35 | 676 |
| shark | Baranov k 2 | catch-wt | 7.7 | 1.5 | 0.41 | 0.52 | 325 |
| shark | Baranov k 3 | catch-wt | 8.2 | 2.3 | 0.50 | 0.65 | 338 |
| shark | Baranov k 4 | catch-wt | 9.7 | 3.4 | 0.60 | 0.65 | 350 |
| shark | Baranov k 6 | catch-wt | 14.0 | 4.0 | 0.79 | 0.86 | 397 |
| shark | Baranov k 3, scalar Newton | catch-wt | 30.0 | 11.3 | 2.20 | 1.17 | 543 |
| shark | Pope 4 | snapshot | 21.0 | 7.7 | 1.44 | 1.44 | 407 |
| shark | Baranov k 3 | snapshot | 6.0 | 2.8 | 0.47 | 0.55 | 334 |
| tuna | Pope 1 pulse | catch-wt | 84.0 | 30.0 | 6.15 | 5.76 | 1015 |
| tuna | Pope 4 | catch-wt | 323.5 | 148.0 | 24.85 | 22.00 | 2358 |
| tuna | Pope 12 | catch-wt | 741.0 | 345.5 | 72.92 | 65.66 | 6369 |
| tuna | Baranov k 2 | catch-wt | 79.0 | 42.0 | 5.29 | 5.50 | 985 |
| tuna | Baranov k 3 | catch-wt | 130.0 | 53.0 | 6.82 | 7.15 | 1339 |
| tuna | Baranov k 4 | catch-wt | 149.0 | 54.0 | 8.36 | 8.61 | 1543 |
| tuna | Baranov k 6 | catch-wt | 212.0 | 73.0 | 11.44 | 11.08 | 1709 |
| tuna | Baranov k 3, scalar Newton | catch-wt | 449.0 | 195.0 | 43.29 | 19.60 | 4990 |
| tuna | Pope 4 | snapshot | 294.0 | 128.0 | 24.16 | 20.80 | 2310 |
| tuna | Baranov k 3 | snapshot | 156.5 | 56.0 | 6.72 | 7.07 | 1331 |

Accuracy at the perturbed point against converged Baranov (25 steps) with
catch-weighted compositions. The catch error is the maximum relative error
over steps and fisheries. "×1.5" scales every catch by 1.5 (max F ≈ 0.2
for shark).

| config | catch | method | catch error | Δ objective | max rel. Δ SSB | max rel. Δ index | max abs. Δ composition |
| --- | --- | --- | --- | --- | --- | --- | --- |
| shark | ×1 | Baranov k 2 | 2.3e-12 | 0 | 4e-13 | 5e-13 | 2e-14 |
| shark | ×1 | Baranov k ≥ 3 | ≤ 1.1e-15 | 0 | 2e-16 | 4e-16 | 4e-17 |
| shark | ×1.5 | Baranov k 2 | 3.6e-9 | -2.9e-7 | 7.8e-10 | 1.2e-9 | 3.7e-11 |
| shark | ×1.5 | Baranov k ≥ 3 | ≤ 1.0e-15 | ≤ 1.5e-11 | 2e-16 | 2e-16 | 4e-17 |
| tuna | ×1 | Baranov k 2 | 3.6e-13 | 5.8e-11 | 1.5e-13 | 2.2e-13 | 5.4e-15 |
| tuna | ×1 | Baranov k ≥ 3 | ≤ 1.3e-15 | 0 | 2e-16 | 4e-16 | 6e-17 |
| shark | ×1 | Pope 1 | 1.4e-5 | 3.67 | 1.2e-3 | 3.1e-2 | 8.0e-4 |
| shark | ×1 | Pope 4 | 6.4e-8 | -0.51 | 1.1e-3 | 1.3e-4 | 2.2e-4 |
| shark | ×1 | Pope 12 | 8.1e-10 | -0.22 | 1.0e-3 | 1.6e-4 | 9.0e-5 |
| shark | ×1 | Pope 48 | 3.2e-12 | -0.11 | 1.0e-3 | 2.0e-4 | 4.5e-5 |
| shark | ×1.5 | Pope 1 | 7.0e-4 | -35.8 | 6.8e-3 | 8.9e-2 | 2.9e-3 |
| shark | ×1.5 | Pope 4 | 4.3e-6 | 4.75 | 5.4e-3 | 2.8e-4 | 8.4e-4 |
| shark | ×1.5 | Pope 12 | 5.8e-8 | 2.03 | 4.8e-3 | 8.9e-4 | 3.7e-4 |
| shark | ×1.5 | Pope 48 | 2.3e-10 | 1.01 | 4.6e-3 | 1.2e-3 | 2.0e-4 |
| tuna | ×1 | Pope 1 | 5.1e-6 | 33.0 | 2.1e-3 | 2.3e-2 | 6.9e-4 |
| tuna | ×1 | Pope 4 | 2.3e-8 | -1.20 | 1.3e-3 | 7.1e-4 | 2.0e-4 |
| tuna | ×1 | Pope 12 | 2.9e-10 | -0.74 | 1.1e-3 | 5.7e-4 | 8.5e-5 |
| tuna | ×1.5 | Baranov k 2 | 2.1e-9 | -6.7e-6 | 1.7e-9 | 2.9e-9 | 5.3e-11 |
| tuna | ×1.5 | Baranov k ≥ 3 | ≤ 1.1e-15 | 0 | 2e-16 | 4e-16 | 6e-17 |
| tuna | ×1.5 | Pope 1 | 5.8e-4 | -660 | 2.9e-2 | 5.8e-2 | 3.3e-3 |
| tuna | ×1.5 | Pope 4 | 3.4e-6 | 130 | 1.5e-2 | 1.7e-2 | 1.1e-3 |
| tuna | ×1.5 | Pope 12 | 4.5e-8 | 91 | 1.2e-2 | 1.3e-2 | 5.9e-4 |

Max F (per step, highest age): shark 0.07 (×1) and 0.20 (×1.5) per year;
tuna 0.05 (×1) and 0.21 (×1.5) per quarter.

Composition forms (Δ against the catch-weighted form of the same method,
perturbed point):

| config | method | max abs. Δ composition | Δ objective |
| --- | --- | --- | --- |
| shark ×1 | Baranov k 25: snapshot vs catch-wt | 1.5e-5 | -0.03 |
| shark ×1.5 | Baranov k 25: snapshot vs catch-wt | 8.6e-5 | 0.46 |
| tuna ×1 | Baranov k 25: snapshot vs catch-wt | 1.3e-5 | -0.03 |
| tuna ×1.5 | Baranov k 25: snapshot vs catch-wt | 7.5e-5 | 2.7 |

The rows "Pope n snapshot" in `accuracy.csv` compare with the Baranov
catch-weighted reference.

* **Newton steps.** Two steps from Pope's mid-step start already leave
  catch errors of 4e-13 to 6e-9. From three steps the solve is converged
  to machine precision at every catch level tried. Cost per extra step:
  tuna gr +20-50 ms (atomic).
* **The Jacobian must be atomic.** Taped as scalar products, the
  15 × (41·2) by (41·2) × 15 product per step and Newton step is 85% of
  the tuna tape: 43M against 6.8M ops, gr 449 against 130 ms. `solve()` on
  the small system is cheap either way.
* **Pope versus Baranov.** Equal-split Pope pulses converge, as the number
  of pulses grows, to constant catch per unit time within the step.
  Baranov takes a constant F, so catch per unit time falls as numbers fall
  through the step. The limits differ: SSB plateaus about 1e-3 from
  Baranov at F ≈ 0.05-0.07 per step, and 5e-3 (shark) to 1.2e-2 (tuna)
  at F ≈ 0.2 per step, where the objectives still differ by 1-91 units at
  12-48 pulses. Indices and
  compositions do approach Baranov (composition 9e-4 → 5e-5 from 1 to 48
  pulses).
  * One pulse at mid-step puts the index (a record before the catch at the
    same instant) 2-9% off Baranov's mid-step value. That gives objective
    differences of 1-660 units; with four pulses they are 0.5-1.2 units at
    the base catch and 5-130 units at ×1.5.
  * Pope's smooth-cap solve (3 iterations) also misses the catch by
    5e-6 to 1e-3 with one pulse; that shrinks with more, smaller pulses.
* **Cost.** Pope pays per pulse: tuna gr 84 / 324 / 741 ms and tape
  6 / 25 / 73M ops at 1 / 4 / 12 pulses; build 66 s and 6.4 GB at
  12 pulses. Baranov k = 3 costs 1.5-2× one Pope pulse and less than
  half of four pulses.
* **Composition forms** cost the same within noise: tuna Baranov 130 vs
  157 ms, Pope 4 pulses 324 vs 294 ms. They differ by 1e-5 to 1e-4 in
  proportions and up to 2.7 objective units at the higher F.

**Catch (D3 point 5, D4):**
* One Pope pulse per fishery and step is the right default for Pope.
  Monthly pulses cost about linearly (×4 gr for 4 pulses, ×9 for 12, on
  tuna) and do not buy agreement with Baranov. They buy a different
  within-step model.
* Continuous F is affordable for the D4 prototype: k = 3 coupled Newton
  steps (k = 4 as a margin at high F), atomic Jacobian products, no
  branching. It is exact to the catch, and cheaper than any multi-pulse
  Pope.
* For D3 point 6, the default catch-weighted compositions under several
  pulses or Baranov add no measurable cost.

## Part U: sdreport cost (tuna, F, S0, fixed1)

Fit: nlminb from the start values (350-477 iterations, relative
convergence, max |gr| 0.16-1.0), then `optimHess()`. The Hessian is shared
by every set at a given P. 2-11 eigenvalues are near zero (parameters
unidentified at that P, e.g. movement at P = 1); they were clamped to
1e-8 × the largest so that SEs are finite. Timing does not depend on
this. Each set ran in a fresh process; set (d) was stopped at 10 min.

| P | set | ADREPORT values | sdreport s | build s | peak RSS MB | max rel. Δ SE(a) vs (a) |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | (a) SSB, S0, static and dynamic depletion | 841 | 21.4 | 5.4 | 791 | 0 |
| 1 | (b) + recruitment by partition | 1121 | 24.8 | 5.7 | 792 | 3.3e-15 |
| 1 | (c) + numbers by partition | 1401 | 30.9 | 6.0 | 791 | 3.3e-15 |
| 1 | (d) + N[step, age, p] | 12881 | 242.7 | 5.2 | 1953 | 3.3e-15 |
| 2 | (a) | 841 | 42.8 | 8.3 | 1296 | 0 |
| 2 | (b) | 1401 | 71.9 | 8.9 | 1296 | 9.7e-16 |
| 2 | (c) | 1961 | 95.3 | 8.3 | 1297 | 9.7e-16 |
| 2 | (d) | 24921 | stopped > 600 | | | |
| 4 | (a) | 841 | 49.9 | 7.9 | 1368 | 0 |
| 4 | (b) | 1961 | 102.5 | 8.8 | 1356 | 1.6e-16 |
| 4 | (c) | 3081 | 152.8 | 8.3 | 1372 | 6.3e-16 |
| 4 | (d) | 49001 | stopped > 600 | | | |
| 8 | (a) | 841 | 61.3 | 9.0 | 1531 | 0 |
| 8 | (b) | 3081 | 200.4 | 10.6 | 1563 | 4.6e-15 |
| 8 | (c) | 5321 | 336.3 | 10.6 | 1573 | 4.4e-15 |
| 8 | (d) | 97161 | stopped > 600 (≈ 1.6 h at 0.06 s/value) | | | |

Plain-R history for 100 MVN draws from the same Hessian (N[step, age, p]
for every draw, all finite): 38.5 / 35.8 / 47.8 / 43.4 s at
P = 1 / 2 / 4 / 8, about 0.4 s per draw. Fit and Hessian: 62-173 s.

* sdreport time is close to linear in the number of ADREPORTed values: one
  reverse sweep per value. The cost per value grows with the tape, from
  about 0.02 s (P = 1) to 0.06 s (P = 8). Peak memory moves little except
  for (d) (1.95 GB at P = 1).
* The SEs of opal's set are the same whatever else is reported (to
  floating-point rounding, ≤ 5e-15), as expected.
* Full N through sdreport is impractical beyond P = 1. History with
  uncertainty is cheap by simulation: plain-R runs of the engine from MVN
  draws, about 0.4 s per draw, independent of P here.

**Reporting:** keep the default ADREPORT set to opal's (a). Make
per-partition recruitment and numbers an opt-in report: at P = 8, (b)
adds 139 s and (c) 275 s per sdreport over (a). Build stored or uncertain history
(`get_numbers()`) after the fit in plain R, from the point estimate or
from draws, not through ADREPORT (DESIGN §5.8, "report large arrays only
when asked").

## Caveats

* One machine, a 4-core cloud container; no Cachegrind counts. fn/gr
  noise is ±10% (tuna single calls of 30-740 ms; 1 ms timer); build noise
  ±20%. Tape operation counts are exact, but an atomic op's work is not
  counted, so compare atomic forms by time.
* The engine is simplified: fixed-CV growth, length-based selectivity
  only, no initial-state movement, one area for P3. Spawning in P3 is at
  0, so P3 Pope and Baranov differ only through the catch. P3's Pope
  solver is prototype 1's smooth cap (3 iterations), not an exact
  harvest-rate solve. At very high F the Newton start can be poor: the
  tuna 2× catch case collapsed the stock and made the converged Jacobian
  singular, so the stress level is 1.5×.
* Interpolation is prototyped as interpolating each pulse's selectivity
  vectors and composition products. An implementation that interpolates
  once per distinct (fleet, fraction) would be cheaper.
* Part U's Hessian comes from a converged nlminb fit, with near-zero
  eigenvalues clamped. The fit time is not part of the comparison.
* Memory: an earlier accuracy run with a 48-pulse tuna Pope and a scalar
  25-step Newton reference exceeded the container's memory (killed). The
  final runs use the atomic Jacobian and stop tuna Pope at 12 pulses.

## Files

| file | contents |
| --- | --- |
| `engine.R` | configurations, fractions and schedules, biology versions, the form F engine (`run_engine()`, ADREPORT sets), catch engine (`run_catch()`, `baranov_solve()`), data |
| `common.R` | case builder and helpers |
| `equality.R` | `equality.csv` (68 checks) |
| `accuracy.R` | `accuracy.csv` (P2 grid/interp vs exact; P3 Newton, Pope, composition forms) |
| `timing-one.R`, `run-timings.sh` | `results.csv` (parts M, K/P2, P3) |
| `timing-sdreport.R` | `results-sdreport.csv` (part U) |
| `run-all.sh` | the sequential run on a frozen copy of the scripts |
| `summarise.R` | `summary.md` |

Run with `Rscript --no-init-file <script>` after
`shared/setup/install-r-opal.sh`.
