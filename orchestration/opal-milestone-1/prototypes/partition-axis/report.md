# Partition axis: flat versus separate dimensions (prototype report)

Evidence for decision D1 (issue draft 01). Sandbox research only; no opal
change. Brief: `brief.md`. Date: 2026-12-10.

## Summary

* **The representation does not reach the tape.** For every configuration,
  forms A (age only), F (flat `N[age, p]`) and D (`N[age, sex, area]`) give
  the *identical* RTMB tape (same operation, value and input counts) and
  bit-identical objective and gradient. So do S0, S1 and S2 (time in the
  state). The run-time cost of `obj$fn`/`obj$gr` is the same within timer
  noise (±5%).
* **Axis overhead for one partition** (F or D versus A): tape ×1.000;
  `fn` 0.95-1.03, `gr` 1.00-1.09 (noise); `MakeADFun` build +1-5% (shark) and
  +19-21% (tuna), an R-level cost paid once per build.
* **F versus D at 2/4/8 partitions** (tuna, D/F): tape 1.000 throughout;
  `gr` 0.97 / 0.96 / 0.94, `fn` 0.97 / 1.03 / 0.97, build 0.89 / 1.20 / 1.03.
  No systematic difference; build ratios swing both ways (run-to-run noise).
* **Time in the state:** S1 (copy N into a history each step) costs 0-7% build,
  nothing at run time. S2 (opal 0.2.0's in-place `number_ysa` pattern) costs
  7-38% build, growing with partitions (+38% at 8), nothing at run time.
  Building the history on request after the fit is one plain-R pass,
  45-440 ms (about 4-15 gradient evaluations), once.
* **Recommendation:** the flat axis F from stage 1b, state-only S0, history
  reported on request. Details and caveats at the end.

## Setup

* Machine: cloud container, 4 cores, Intel Xeon @ 2.10 GHz, 15 GB RAM;
  R 4.6.2, RTMB 2.0, TMB 1.9.25; `OMP_NUM_THREADS=1`. Each timing case ran
  alone in a fresh `Rscript --no-init-file` process, one after another, on an
  otherwise idle machine (after the R install had finished).
* Engine (`engine.R`): a minimal event walk (DESIGN.md §5.2-5.4). Each step:
  settlement at f = 0 (Beverton-Holt from the previous step's spawning output,
  recruits split over partitions by sex ratio and area share, L), M over
  every gap, Pope pulses at 0.3 (odd fleets) and 0.7 (even fleets) with the
  catch solved by 3 fixed iterations of a smooth harvest-rate cap, an index
  record per fleet at its pulse, spawning output from mature females at 0.5
  (W), movement at 0.9 (one area-by-area matrix per sex; only with > 1 area),
  ageing with a plus group at 1.0. Sex-specific growth and M; length-based
  logistic selectivity per fleet with a female a50 offset; age-length keys at
  each event fraction; one length composition per fleet (summed over
  partitions; fleet 1 sex-by-length when there are two sexes). Fleets are
  assigned to areas round-robin. No parameter-dependent branching; all
  schedules, cells and index sets are built in R.
* Biology is computed once per evaluation per sex and shared by all forms; the
  forms differ only in the state layout and the operators (`ops_A`, `ops_F`,
  `ops_D`). The partition table `expand.grid(sex, area)` has sex varying
  fastest, so F's column p is D's (sex, area) in memory order.
* Time variants (`state_holder()`): S0 carries N; S1 also writes N into
  `hist[step, age, p]` at the start of each step; S2 keeps
  `Nall[step, age, p]` and every operator reads and writes `Nall[t, , ]`.
* Data: generated from the model (form F, S0) at the starting values with
  lognormal index noise (CV 0.2) and multinomial compositions (n = 100);
  catch set from the unfished vulnerable biomass with a ramp. 81 (shark 1) to
  338 (tuna 8) parameters.
* Configurations: shark-like 31 annual ages, 50 steps, 6 fleets, P = 1, 2;
  tuna-like 41 quarterly ages, 280 steps, 15 fleets, P = 1, 2 (sex),
  4 (sex × 2 areas), 8 (sex × 4 areas); comps every step from step 11 (shark)
  and every 4th step from step 121 (tuna).
* Timing (`timing-one.R`, after opal's `helper-benchmark.R`): warm-up, `gc()`,
  then medians of repeated samples (build: ≥ 10 shark / 5 tuna builds with a
  `gc()` before each; `fn`, `gr`: ≥ 30 samples and ≥ 2 s, each sample
  batching calls to ≥ 20 ms, alternating two nearby points because `obj$fn`
  caches the last point); tape counters from RTMB's `InfoADFunObject`; peak
  RSS from `/proc/self/status`. `run-timings.sh` runs all 30 cases (23 min).

## Equality checks (`equality.R`, `equality.csv`)

At the starting values and at a perturbed point (N(0, 0.02) on every
parameter), against F-S0: D-S0, F-S1, F-S2 on all six configurations, and
A-S0/S1/S2 at P = 1. **All 48 comparisons: relative difference exactly 0 in
objective and gradient** (tolerance 1e-12). The plain-R (non-AD) run of the
engine agrees with the tape to ≤ 1.6e-15. All values finite.

## Timings, S0 (`results.csv`)

| config | P | form | build s | fn ms | gr ms | tape ops (M) | peak RSS MB |
| --- | --- | --- | --- | --- | --- | --- | --- |
| shark | 1 | A | 0.46 | 2.0 | 4.5 | 0.70 | 340 |
| shark | 1 | F | 0.48 | 1.9 | 4.5 | 0.70 | 342 |
| shark | 1 | D | 0.47 | 2.0 | 4.5 | 0.70 | 341 |
| shark | 2 | F | 0.76 | 3.6 | 9.3 | 1.38 | 429 |
| shark | 2 | D | 0.78 | 3.8 | 9.0 | 1.38 | 425 |
| tuna | 1 | A | 4.30 | 18.5 | 46.0 | 4.79 | 807 |
| tuna | 1 | F | 5.20 | 19.0 | 48.0 | 4.79 | 662 |
| tuna | 1 | D | 5.12 | 19.0 | 50.0 | 4.79 | 662 |
| tuna | 2 | F | 8.02 | 39.0 | 96.0 | 9.44 | 1041 |
| tuna | 2 | D | 7.13 | 38.0 | 93.0 | 9.44 | 1041 |
| tuna | 4 | F | 7.46 | 39.0 | 100.0 | 9.72 | 1062 |
| tuna | 4 | D | 8.98 | 40.0 | 96.0 | 9.72 | 1062 |
| tuna | 8 | F | 9.43 | 46.5 | 115.5 | 10.80 | 1158 |
| tuna | 8 | D | 9.71 | 45.0 | 109.0 | 10.80 | 1186 |

Tape values and inputs counts follow the opstack (all in `results.csv`).
Ratios: `summary.md` (from `summarise.R`).

### Axis overhead, one partition (ratio to A)

| case | form | build | fn | gr | tape |
| --- | --- | --- | --- | --- | --- |
| shark 1 | F | 1.046 | 0.950 | 1.000 | 1.000 |
| shark 1 | D | 1.012 | 1.000 | 1.000 | 1.000 |
| tuna 1 | F | 1.210 | 1.027 | 1.043 | 1.000 |
| tuna 1 | D | 1.191 | 1.027 | 1.087 | 1.000 |

The tuna build overhead (~0.9 s on 4.3 s) is R-level work while taping
(matrix indexing with `drop = FALSE`, column-index sets); F and D pay it
alike. It is paid once per `MakeADFun`, not per evaluation.

### F versus D (ratio D/F)

| case | build | fn | gr | tape |
| --- | --- | --- | --- | --- |
| shark 1 | 0.968 | 1.053 | 1.000 | 1.000 |
| shark 2 | 1.027 | 1.042 | 0.964 | 1.000 |
| tuna 1 | 0.984 | 1.000 | 1.042 | 1.000 |
| tuna 2 | 0.890 | 0.974 | 0.969 | 1.000 |
| tuna 4 | 1.204 | 1.026 | 0.960 | 1.000 |
| tuna 8 | 1.030 | 0.968 | 0.944 | 1.000 |

Where the cost goes: one sex to two doubles the tape (biology, age-length
keys and compositions are per sex), while 1 → 2 → 4 areas adds only
+3% and +11% (the state operators on extra cells). The partition operators are
a modest share of a realistic tape.

## Time in the state (forms A and F)

| case | form | variant | build s | build ratio | fn ms | gr ms | tape ratio | peak RSS MB | history on request ms |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| shark 1 | A | S0 | 0.46 | 1.000 | 2.0 | 4.5 | 1.000 | 340 | 45 |
| shark 1 | A | S1 | 0.48 | 1.034 | 2.0 | 4.5 | 1.000 | 338 |  |
| shark 1 | A | S2 | 0.52 | 1.125 | 1.9 | 4.6 | 1.000 | 339 |  |
| shark 1 | F | S0 | 0.48 | 1.000 | 1.9 | 4.5 | 1.000 | 342 | 67 |
| shark 1 | F | S1 | 0.51 | 1.066 | 1.9 | 4.5 | 1.000 | 342 |  |
| shark 1 | F | S2 | 0.55 | 1.142 | 1.9 | 4.5 | 1.000 | 342 |  |
| shark 2 | F | S0 | 0.76 | 1.000 | 3.6 | 9.3 | 1.000 | 429 | 64 |
| shark 2 | F | S1 | 0.79 | 1.047 | 3.7 | 9.3 | 1.000 | 429 |  |
| shark 2 | F | S2 | 0.84 | 1.106 | 3.6 | 9.0 | 1.000 | 445 |  |
| tuna 1 | A | S0 | 4.30 | 1.000 | 18.5 | 46.0 | 1.000 | 807 | 174 |
| tuna 1 | A | S1 | 4.31 | 1.003 | 19.0 | 47.0 | 1.000 | 810 |  |
| tuna 1 | A | S2 | 4.68 | 1.088 | 19.0 | 49.0 | 1.000 | 823 |  |
| tuna 1 | F | S0 | 5.20 | 1.000 | 19.0 | 48.0 | 1.000 | 662 | 402 |
| tuna 1 | F | S1 | 5.32 | 1.022 | 20.0 | 49.0 | 1.000 | 665 |  |
| tuna 1 | F | S2 | 5.55 | 1.066 | 20.0 | 49.0 | 1.000 | 680 |  |
| tuna 2 | F | S0 | 8.02 | 1.000 | 39.0 | 96.0 | 1.000 | 1041 | 420 |
| tuna 2 | F | S1 | 7.80 | 0.973 | 39.0 | 96.0 | 1.000 | 1050 |  |
| tuna 2 | F | S2 | 8.20 | 1.023 | 38.0 | 94.0 | 1.000 | 1359 |  |
| tuna 4 | F | S0 | 7.46 | 1.000 | 39.0 | 100.0 | 1.000 | 1062 | 444 |
| tuna 4 | F | S1 | 7.59 | 1.017 | 41.0 | 101.0 | 1.000 | 1076 |  |
| tuna 4 | F | S2 | 9.02 | 1.208 | 41.0 | 105.0 | 1.000 | 1102 |  |
| tuna 8 | F | S0 | 9.43 | 1.000 | 46.5 | 115.5 | 1.000 | 1158 | 432 |
| tuna 8 | F | S1 | 9.99 | 1.059 | 46.0 | 112.0 | 1.000 | 1195 |  |
| tuna 8 | F | S2 | 13.02 | 1.381 | 45.0 | 109.0 | 1.000 | 1198 |  |

* Storing history never adds AD operations: a copy of an advector into an R
  array only copies pointers to tape values. The cost is R-level copying
  while taping: whole-array copy-on-modify for each `[<-` into the history
  (S1, once per step) or into `Nall` (S2, once per operator, ~8 per step), so
  S2 grows with the array size (+38% build at tuna 8). The S2 `Nall[t, , ]`
  slices are also strided (step first), as in `number_ysa`.
* "History on request" is one plain-R run of the S1 engine at the fitted
  parameters (`run_engine(..., "S1", report = TRUE)`), 45-444 ms. Plain-R F
  is slower than plain-R A (402 vs 174 ms, tuna 1) for the same R-level
  indexing reason. Doing this once after a fit is negligible next to a fit's
  hundreds of gradient evaluations. (An `obj$report()` path would behave the
  same way: no history on the fitted tape.)

## Readability (`readability.R`, `readability.csv`)

Non-blank, non-comment lines per operator:

| operator | A | F | D |
| --- | --- | --- | --- |
| setup (expansions, index sets) | 1 | 10 | 8 |
| init | 1 | 6 | 7 |
| settle | 4 | 4 | 4 |
| survive | 1 | 1 | 1 |
| spawn | 1 | 1 | 1 |
| pulse (Pope, 3 iterations, comps) | 18 | 24 | 20 |
| move | 1 | 8 | 8 |
| age | 6 | 6 | 6 |

Movement and spawning side by side:

```r
# F: N[age, p]; the rows of one sex (cfg$sex_cols, from the partition table)
move = function(N) {
  for (s in seq_len(cfg$nsex)) {
    j <- cfg$sex_cols[[s]]
    N[, j] <- N[, j, drop = FALSE] %*% bio$Mov[[s]]
  }
  N
}
W <- ex(bio$W)                     # setup: [age, sex] -> [age, p] by column index
spawn = function(N) sum(N * W)

# D: N[age, sex, area]
move = function(N) {
  for (s in seq_len(ns)) {
    X <- N[, s, , drop = FALSE]; dim(X) <- c(nA, na)
    N[, s, ] <- X %*% bio$Mov[[s]]
  }
  N
}
W <- ex(bio$W)                     # setup: [age, sex] -> [age, sex, area] array
spawn = function(N) sum(N * W)
```

The two are equally short. D reads closer to the mathematics for one
operator at a time (`N[, , r]` is "area r"), but needs `drop = FALSE` plus
`dim<-` around every slice so that length-one dimensions do not collapse
(the `slab()` helper; without it the 1-sex or 1-area configurations would
receive vectors where matrices are expected). F needs
index sets (`fleet_cells`, `sex_cols`, `fleet_agg`) built once in R from the
partition table; the operators then never mention sex or area by name except
through those sets. F's pulse is 4 lines longer: composition predictions
aggregate a fleet's cells to sexes with a constant matrix, which D gets free
from the slice.

## Extensibility: a third partition dimension (growth morph)

Not implemented; assessed against the code.

* **F:** add a `morph` column to the partition table. Biology gains a
  "biology group" per row (sex × morph instead of sex); `ex()` indexes by that
  group. Movement groups become "rows that share every key except area"
  (today `sex_cols`); fleet cells stay "rows in the fleet's area";
  settlement shares become a column of the table; composition aggregation is
  a constant matrix from the table. **No operator body changes**: init,
  settle, survive, spawn, pulse, move and age are unchanged. Natal origin is
  the same again. `version_map` partition groups map directly to row sets.
* **D:** a fourth array dimension. Every operator that indexes N changes
  (`N[1, , ]` → `N[1, , , ]`, `N[, , r]` → `N[, , r, ]`, `N[shift, , , ]`,
  movement loops over sex × morph), as do `ex()`, `slab()` and the
  expansion arrays, and each needs the length-one guard. Code is written for
  a fixed rank, so each new dimension is a pass over the whole engine (or a
  move to generic `aperm`-based code, which is effectively the flat form).

## Recommendation and caveats

**Use the flat partition axis F (`N[age, p]` over the rows of a partition
table) from the first stage 1b commit, with a length-one axis in every
current model; carry state only (S0) and build stored history on request.**

* Cost: none at run time (identical tape, `fn`/`gr` within noise of the
  age-only engine). Build time +5% (shark) to +20% (tuna) for one partition,
  once per `MakeADFun`; worth tracking in stage 1b's benchmark against 0.2.0.
* D has no performance advantage over F in RTMB (the same scalar operations
  are taped either way), is rank-specific, and makes each new partition
  dimension a pass over every operator. F turns a new dimension into table
  rows and index sets built in R, which matches DESIGN.md §5.4 (mappings are
  data) and §7 (no hard-coded single sex or area; planned partitions fit the
  output and table layouts without a breaking change).
* Do not carry time in the state (S2): it buys nothing on the tape and its
  build cost grows with the state size. History (`get_numbers()`) can be
  rebuilt after the fit in one plain-R pass (§5.8, "report large arrays only
  when asked").

Caveats:

* RTMB tapes scalar operations, so the representation only matters at the R
  level (build time, plain-R runs). F must keep transitions on index sets; a
  dense P × P movement matrix with structural zeros, or block-diagonal
  products, would add real operations. Keep "specialise transitions" (§5.8).
* Timer resolution is 1 ms; tuna `fn`/`gr` samples were single calls of
  19-116 ms, so ratios carry ~±5% noise. Build medians come from 5 (tuna) or
  10 (shark) builds; run-to-run swings of ±10-20% appear (D/F build 0.89 at
  tuna 2, 1.20 at tuna 4), so build differences below ~20% between F and D
  are not resolved. Tape counts are exact. Peak RSS includes R and RTMB's own
  allocations and is indicative only (tuna 1 A's 807 MB vs F's 662 MB is
  `gc` timing, not the form).
* One machine (a 4-core cloud container); no Cachegrind instruction counts.
* The model is a simplified engine: the initial state ignores movement, the
  age-length key uses a fixed CV, selectivity is length-based only, and the
  comp schedule is fixed. Biology and compositions dominate the tape here
  as they would in opal; a model with many more partitions per sex (e.g.
  10+ areas) would put more weight on the state operators, but those were
  identical between F and D in every case measured.

## Files

`engine.R` (configurations, data generation, biology, forms A/F/D, S0-S2,
`run_engine()`, `make_obj()`), `equality.R` → `equality.csv`,
`timing-one.R` + `run-timings.sh` → `results.csv`, `summarise.R` →
`summary.md`, `readability.R` → `readability.csv`. Run with
`Rscript --no-init-file <script>` after `shared/setup/install-r-opal.sh`.
