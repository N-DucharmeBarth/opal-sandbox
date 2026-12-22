# P1: event-walk engine prototype (report)

Evidence for decision B1 (what `opal_setup()` hands the stage-1b engine).
Sandbox research only; no opal change. Brief: `brief.md`. Date: 2026-12-15.
Base: opal upstream `dev` 549945f (package version 0.2.1).

## Summary

* **Exact.** An event walk (`p1_model()`, state `N[age]` with no time
  dimension, a per-step event list built in R and dispatched by operator
  type) reproduces `opal_model()` on all three bundled models (Opakapaka,
  io_yft, WCPO bigeye baseline) and a two-season Opakapaka variant. With
  compositions batched after the walk the **objective is bit-identical**
  (difference 0) at the start values, a perturbed point (N(0, 0.02) on every
  parameter) and, for Opakapaka, the optimum. Gradients agree to at most
  8e-11 absolute, 5e-15 of the largest gradient element, i.e. accumulation-
  order rounding only. Per-event compositions: objective within 2.5e-16
  relative, gradient within 8e-13 relative per element.
* **Tape: the same.** Batched p1 and `opal_model()` have the same tape:
  identical counts on Opakapaka, and within 4 operations, 4 values and 8
  inputs of ~0.9-1.0 million on io_yft and bigeye. opal's unfished
  trajectory, time-indexed arrays and REPORTs leave no trace on the
  optimised tape.
* **Run time: identical** (interleaved same-process A/B, `ab-runtime.csv`):
  batched/opal `fn` 0.99-1.00, `gr` 1.00-1.02.
* **Build time: 5-9x faster on the large models.** `MakeADFun` (event list
  included): io_yft 3.4 s vs 16.7 s (0.21), bigeye 2.3 s vs 19.7 s (0.12),
  Opakapaka 0.36 vs 0.37 s (0.98, noise). The saving is R-level: opal's
  `do_dynamics()` (52% of its build) and `get_selectivity()` /
  weight replication (~45%) write into `[year, season, age]` and
  `[fishery, year, age]` AD arrays with `[<-`, copying the array each time.
* **Per-event composition likelihood costs more and buys nothing:** `gr`
  1.47 / 1.49 / 1.68x, `fn` 1.22 / 1.48 / 1.51x (Opakapaka / io_yft /
  bigeye), tape inputs 1.42 / 1.60 / 1.91x, peak RSS +10% on the large
  models; build time about equal. The cause is one atomic matrix product per
  observation instead of one per fleet.
* **Recommendation for the engine input (B1):** `opal_setup()` hands the
  engine (1) a step-indexed event list of integer-coded events, each
  pointing by `ref` into typed side tables; (2) a table of observation
  **accumulators** (slots), each with a form (snapshot or catch-weighted),
  an opening and closing event, and the observations it feeds. The walk
  stores only slot vectors and scalar index records. All composition
  likelihoods are evaluated after the walk, batched per fleet (and scheme),
  with opal's existing kernels. Details below.

## Setup

* Machine: cloud container, 4 cores, Intel Xeon @ 2.30 GHz, 15 GB RAM;
  R 4.6.2, RTMB 2.0, TMB 1.9.25, RTMBdist 1.2.1; opal installed from upstream
  `dev` 549945f (`R CMD INSTALL --no-docs`). `OMP_NUM_THREADS=1`,
  `OPENBLAS_NUM_THREADS=1`. R run with `--no-init-file`.
* Models (`p1_inputs()`): `opaka_quickstart_inputs()` (75 annual steps,
  44 ages, 3 fleets, 2 indices, 82 length compositions with rebinning schemes,
  127 free parameters); `io_yft_*` (256 steps, 28 ages, 20 fleets, 176 index
  rows, 1114 length compositions, 310 parameters); `opal_baseline_*` (WCPO
  bigeye; 268 steps, 40 ages, 15 fleets with weight and numbers catch units,
  268 index rows, 210 length and 112 weight compositions with legacy bin
  pooling, 270 parameters). All three have `n_season = 1`, hence the
  two-season variant (`equality-seasonal.R`: catch split 40/60 across
  seasons, fleet 3 in season 2 only, index 2 in season 2).
* Engines: `opal` = `opal::opal_model`; `p1_batched` and `p1_event` =
  `p1_model` with `p1_comp_mode` "batched" or "event". Same data, parameters
  and map; `MakeADFun(..., silent = TRUE)`.

## The prototype (`engine-loop.R`)

* `p1_events(data)` (plain R) turns the legacy data list into:
  * `steps[[t]]`: a data.frame of events (`kind`, `fraction`, `op`, `ref`) in
    execution order. For 0.2.0 the schedule per step is: at f = 0 records
    (`index` per CPUE row; `comp_snapshot` in season 1 for fleets with no
    catch at all), then `pulse` (Pope pulse, all fleets with catch in the
    step, simultaneous), then `mortality` (M over [0, 1)); in the last
    season, at f = 1: `comp_close` for catch-weighted compositions of the
    year, `ageing` (transition with plus group), `spawning` (record) and
    `settlement` (inflow, `ref` = recruitment-deviation index). This is
    CONFIG-SPEC §4.4's order.
  * side tables: `pulses` (fleets, catch, units, accumulator slot per fleet),
    `acc` (slot = distinct fleet × year needed by a composition, with form
    `catch_weighted` or `snapshot`), `obs` (each composition in opal's
    fishery-grouped order, pointing to its slot).
* `p1_model()`: biology and selectivity time-invariant (opal's
  `get_growth`, `get_sd_at_age`, `get_pla`, `resolve_bio_vector`,
  `get_selectivity` on a one-year copy), `get_initial_numbers()`, then the
  walk over steps and events with a `kind` switch; `posfun`,
  `get_recruitment`, `get_recruitment_prior`, `evaluate_priors`,
  `.opal_weight_likelihood` reused. Stored during the walk: one scalar per
  index row (vulnerable sum), one age vector per slot, the latest spawning
  output, the running penalty. Nothing indexed by time.
* Batched mode fills a `[fishery, year, age]` array only at the slots and
  calls opal's `get_length_like()` / `get_weight_like()` unchanged (this is
  why the objective is bit-identical). Per-event mode computes each
  composition's likelihood at its slot's closing event (`p1_comp_lp()`, the
  inner loop of those functions with a one-row atomic product).
* The index likelihood is `get_cpue_like()` after its sums (creep,
  centring, sigma), from the recorded sums.

## Equality (`equality.R`, `equality-seasonal.R`, `equality.csv`)

| model | point | engine | nll diff | max abs gr diff | max abs gr | elements differing |
| --- | --- | --- | --- | --- | --- | --- |
| opaka | start | batched | 0 | 7.1e-15 | 2.8e4 | 5 / 127 |
| opaka | perturbed | batched | 0 | 3.6e-12 | 2.8e4 | 7 |
| opaka | optimum | batched | 0 | 3.7e-15 | 4.6e-3 | 13 |
| opaka | start / perturbed / optimum | event | 0 | 4.4e-13 / 3.6e-12 / 1.0e-13 | | 70-122 |
| opaka 2 seasons | start / perturbed | batched | 0 | 2.3e-13 / 1.4e-14 | 2.8e4 | 11-12 |
| opaka 2 seasons | start / perturbed | event | 0 | 6.4e-14 / 4.5e-13 | 2.8e4 | 75-77 |
| io_yft | start / perturbed | batched | 0 | 4.3e-13 / 3.4e-13 | 1.4e3 | 140-150 / 310 |
| io_yft | start / perturbed | event | 3.6e-12 / 1.8e-12 (2e-16 rel) | 1.1e-13 / 6.3e-13 | 1.4e3 | 208-223 |
| bet | start / perturbed | batched | 0 | 4.1e-11 / 8.2e-11 | 1.5e4 | 165-175 / 270 |
| bet | start / perturbed | event | 4.7e-10 (2.5e-16 rel) | 3.2e-11 / 4.0e-11 | 1.5e4 | 192-201 |

* Largest per-element relative gradient difference: 8.4e-13 (io_yft, a
  small element); at Opakapaka's optimum, where elements are ~1e-3 and
  below, 3e-10 (batched) and 7e-9 (event) relative, 1e-13 absolute.
* The gradient differences are rounding in the reverse sweep: the tapes have
  the same size but the operations are recorded in a different order, so
  adjoints are summed in a different order. Per-event mode also changes the
  forward values slightly (a one-row product sums in a different order from
  a block product).
* "Optimum": two `nlminb` passes on `opal_model` without bounds (relative
  convergence, max |gr| 4.6e-3, objective 1832.41).

## Cost (`timing-one.R`, `run-timings.sh`, `results.csv`, `summary.csv`; `ab-runtime.R`, `ab-runtime.csv`)

Fresh `Rscript` per case, engines interleaved, 5 repeats each (45 runs).
Build: median of ≥ 5 builds with `gc()` before each; includes `p1_data()`
(event list) for the p1 engines. Tape counts from RTMB's
`InfoADFunObject`. Medians over the 5 repeats, range in brackets.

| model | engine | build s | event list s | tape ops | tape values | tape inputs | peak RSS MB |
| --- | --- | --- | --- | --- | --- | --- | --- |
| opaka | opal | 0.370 (0.31-0.43) | | 74,009 | 75,401 | 143,309 | 490 |
| opaka | p1_batched | 0.361 (0.35-0.38) | 0.10 | 74,009 | 75,401 | 143,309 | 466 |
| opaka | p1_event | 0.386 (0.32-0.44) | 0.11 | 74,089 | 75,401 | 203,309 (1.42x) | 460 |
| io_yft | opal | 16.7 (15.9-20.0) | | 911,044 | 954,475 | 1,796,045 | 632 |
| io_yft | p1_batched | 3.44 (3.32-3.66) | 0.57 | 911,040 | 954,471 | 1,796,037 | 602 |
| io_yft | p1_event | 2.44 (2.11-2.54) | 0.54 | 887,801 | 927,511 | 2,875,385 (1.60x) | 704 |
| bet | opal | 19.7 (17.4-20.8) | | 947,283 | 989,630 | 1,836,383 | 672 |
| bet | p1_batched | 2.30 (2.02-2.55) | 0.36 | 947,281 | 989,628 | 1,836,383 | 610 |
| bet | p1_event | 2.52 (2.09-3.15) | 0.36 | 947,710 | 989,738 | 3,515,421 (1.91x) | 732 |

Tape counts are deterministic (identical in all 5 repeats).

Run time. The per-process medians in `results.csv` carry ±50% noise at the
millisecond scale (e.g. io_yft `gr` 6.7-13 ms for opal, 6.3-15 ms for
batched, with identical tapes), so `fn` and `gr` were re-measured in one
process per model with the three objects interleaved (`microbenchmark`,
random order, 2000 calls Opakapaka, 300 others; ms, median [IQR]):

| model | call | opal | p1_batched (ratio) | p1_event (ratio) |
| --- | --- | --- | --- | --- |
| opaka | fn | 0.227 [0.20-0.26] | 0.225 (0.99) | 0.276 (1.22) |
| opaka | gr | 0.466 [0.44-0.49] | 0.467 (1.00) | 0.686 (1.47) |
| io_yft | fn | 4.58 [4.1-5.0] | 4.54 (0.99) | 6.80 (1.48) |
| io_yft | gr | 13.6 [12.6-14.6] | 13.5 (1.00) | 20.2 (1.49) |
| bet | fn | 4.70 [4.5-5.1] | 4.71 (1.00) | 7.08 (1.51) |
| bet | gr | 12.4 [11.6-13.7] | 12.6 (1.02) | 20.8 (1.68) |

Where opal's build time goes (`Rprof`, bigeye, one build, 22.9 s):
`do_dynamics()` 11.9 s (52%; `[<-` into `number_ysa`, `number0_ysa`,
`hrate_ysfa`, `catch_pred_fya` each step), `get_selectivity()` 5.2 s (22%;
replicating each fleet's curve into `[fishery, year, age]`), most of the
rest the `weight_fya_mod` replication in `opal_model()`; `[<-.advector`
61% in total. p1 (1.6 s of `MakeADFun` + 0.5 s event list under the
profiler): the walk is cheap; `p1_events()`'s per-step `rbind` of small
data.frames is now the largest single R cost (0.36-0.57 s) and is easy to
vectorise.

## Recommendation: what the engine input should hold

1. **Event list, step-indexed, integer-coded.** One row per event: step,
   fraction, kind (inflow / survival / record / transition subtypes as an
   integer code), `ref` into the side table of that kind. Order within a step
   is resolved by setup (CONFIG-SPEC §4.4), so the engine never sorts. A
   long table with a per-step start/end index is enough; the walk reads it
   in R at tape time, so its cost is build time only (here ≤ 0.6 s with a
   naive per-step data.frame; a flat integer matrix will be far less).
2. **Side tables the events point to.** Pulses: fleets, catch values, catch
   units, and for each fleet the accumulator slot it feeds (0 = none).
   Gaps: start and end fraction (the M fraction). Settlement: deviation
   index, bias adjustment, partitions entered (L). Spawning: pool and W.
   Index records: fleet/index, units, observation row. Biology/selectivity
   versions by index, not copied per year (copying is what makes opal's
   build slow).
3. **Observation accumulators ("slots"), not point records.** Under 0.2.0 a
   fishery composition is the catch summed over all of the year's pulses
   (catch-weighted), so a composition's expectation is a *window*: opened
   at its first pulse, closed after its last, accumulated by the pulses
   in between. A slot table (fleet, form = snapshot | catch_weighted,
   open/close event, partitions summed) with an observation → slot map
   covers snapshot compositions (survey-like fleets with no catch, recorded
   at f = 0), catch-weighted ones (CONFIG-SPEC §4.6), and LF and WF of the
   same fleet-year sharing one slot. Index rows are scalar records (the
   vulnerable sum) whose likelihood still needs all rows (centring), so
   they too are evaluated after the walk.
4. **Evaluate likelihoods after the walk, batched.** Store slot vectors as
   `[slot, age]` grouped by fleet (and scheme) and call the existing kernels
   once per group. Per-event evaluation is 1.5-1.7x the gradient time and
   1.4-1.9x the tape inputs for no gain; the engine still *records* at
   events (the walk keeps nothing indexed by time).
5. **No time dimension in the state, no time-replicated biology.** This
   keeps the tape the same and makes the build 5-9x faster on the
   larger bundled models.

## Caveats

* Run-time ratios are from one machine; the interleaved A/B is the reliable
  comparison, the per-process medians only for build time and tape counts.
* p1 does not compute what only REPORT/ADREPORT use: the unfished
  trajectory (`number0_ysa`), `spawning_biomass_y` and depletion series,
  `catch_pred_ysf`, harvest-rate arrays. They do not reach the optimised
  tape (equal tape counts), but `sdreport()` needs the four ADREPORTed series:
  the engine would record spawning output (and the unfished shadow) per year
  as records, which costs build time and the ADREPORT tape, not the main
  tape. Not measured here.
* Paths exercised: catch in weight and numbers, index units 1 and 2, init F,
  init rec deviations, bias ramp, priors, multinomial compositions with
  rebinning schemes (Opakapaka) and legacy bin pooling (io_yft, bigeye),
  weight compositions (bigeye), snapshot compositions (Opakapaka fleet 3),
  two seasons (synthetic). Not exercised: Dirichlet and Dirichlet-multinomial
  (`lf_switch` 2, 3; the code paths are copies of opal's), time-varying
  external selectivity (`sel_fa_external` as a 3-D array: p1 stops),
  `first_yr_catch > first_yr`, growth cessation or Richards (reused
  functions, untested here), more than one partition.
* The event `kind` dispatch uses R strings; it is build-time only, but the
  stage-1b engine should use integer codes resolved in setup (invariant 9
  allows strings in configuration, not in the hot loop).
* Per-event mode used a one-row atomic product per observation; a
  non-atomic per-observation product would trade inputs for operations and
  was not measured. Batching is simpler and matches opal exactly.
