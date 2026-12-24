# #320: npo-swo (North Pacific swordfish B7) through the stage 1a interface

## Final run (2026-12-24)

Date 2026-12-24. opal `dev` 59bd47ab, private library, R 4.6.2. The scripts in `scripts/` ran **unchanged**: no interface change since 12864ad3 broke one. The first run's tables are in `first-run/` subfolders; the new ones are at the old paths. By-name outputs: `../named-outputs.R` (tables `10-*`).

**Result: replicates, as in the first run.** O2 and O2b (both sex treatments) identical; O1 and D are the same gaps.

| Figure | First run | Final run |
|---|---|---|
| Legacy round trip, four fits | identical | identical |
| Refit O2b objective, B0, depletion | 2442.687, 80,714, 0.3047 | the same |
| Verb-built at the stored estimates, difference | 2.5e-12 | the same |
| Verb-built refit objective, bounds | 2444.303, 2 | the same |
| Simulated refit, OSA values | as below | the same; dataset names are now fleet names |

**By name** (verb-built fit, against SS3): recruitment deviation years align with SS3's (correlation 0.955 at lag 0, below 0.32 at every other lag; the fixed last year has no row). Selectivity peaks are near SS3's (`10-selectivity-vs-ss3.csv`; largest difference F3, 191 against 166 cm). Catchability ratios to SS3 (`10-q-vs-ss3.csv`) are 0.99-1.11 for S3, S4, S6, S7, 0.92 S2, 0.84 S2_1994_97 and 0.73 S1; the verb model is not SS3's B7 to the digit, and index-to-fleet names are right. `F1_1994_97:descending_width` (near 2000 cm) has no standard error. Ages are labelled one high in the verb build (#360). `B0` has no unit (the fecundity is user-given).

**Messages:** width beyond the grid span, S6 peak outside the grid, grid ending below mean length + 2 SD, and the defaults message are each true. No bias-adjustment message, correctly (the SS3 ramp is set).

---

The first run (2026-12-18, opal 12864ad3) follows as it was written.

Worker report, 2026-12-18. Base: opal upstream `dev` 12864ad3 (0.2.3), installed in a private library; R 4.6.2.
Scripts in `scripts/` (`01`, `02`, `03a`-`03d`), tables in `tables/`, one figure in `figures/`.
Stored fits: `case-studies/npo-swo/vignettes/data/npo-swo-opal-fits{,-sexavg}.rds`, 12 fits, all contract v6 (no refit needed).

## Summary

| Fit (single sex and `-sexavg`) | Seasons | Legacy round trip (step 1) | Refit through `opal_setup()` (step 2) | OSA, simulated refit (step 4) |
|---|---|---|---|---|
| O2, O2b | 1 | exact | exact | run |
| O1, O1-noLF, O1-noS6 | 1 | **gap**: `sel_fa_external` not imported | not reachable | not run |
| D | 4 | **gap**: seasons within a step (out of scope, user decision 2026-12-18) | not run | not run |

* Where the legacy import works (O2, O2b, both sexes) it is exact: `identical()` data, parameters and map, and an objective and gradient difference of exactly 0 at the stored estimates. `min_age = 0` is kept (see Findings).
* The configuration built with the verbs (the handover review's from-scratch B7, `03a`-`03d`) reproduces the legacy objective at the stored O2/O2b estimates to 3e-12 once those estimates are copied into its parameter table. Its own refit differs from the stored fit by 1.6 objective units (the handover review's finding; reasons below).
* Gaps: the three O1 variants (S6 as fixed selectivity at age), D (four seasons), and the bookkeeping gaps listed in section 5.

## 1. Fit diagnostics first

`opal_check()` on the refits, `tables/02-refit.csv`:

| Fit | objective | max gradient | parameters | at bounds | positive-definite Hessian | check |
|---|---|---|---|---|---|---|
| O2 (stored = legacy refit = setup refit) | 2442.687 | 1.62 | 92 | 4 (`par_sel[4]`, `[8]`, `[13]`, `[21]`) | no | fails |
| O2b | 2442.687 | 7.6e-12 | 84 | 0 | yes | passes |
| O2-sexavg | 2445.365 | 0.089 | 92 | 2 | no | fails |
| O2b-sexavg | 2445.365 | 3.0e-10 | 85 | 0 | yes | passes |

The sandbox's own conclusion carries over unchanged: O2 ends with selectivity parameters on bounds and a flat direction, and O2b fixes them (eight for the single-sex fit). The setup route introduces no new failure.

OSA (`opal_osa()` on the setup refit of O2b; `tables/02-osa-*.csv`, `figures/osa-sdnr-O2b.png`): runs on all four refits, with the message that fractional multinomial counts are rounded for the PIT residuals. SDNR 0.61-0.91 for CPUE 1-5 (CPUE 6 and 7 have 6 and 4 values: 0.14 and 0.27) and 0.72-1.08 for the nine length compositions (LF 20 the highest, 1.08). Labels are `CPUE n` and `LF n`, with n the position among the fleets, not the fishery name.

## 2. Step 1: legacy round trip

`opal_from_legacy(f$data, list(first_year = 1975, dt = 1), f$fit$parameters, f$map, bounds, random, phases)`, then `opal_setup()` and `opal_obj()`; compared with `opal_obj(f$data, f$fit$parameters, f$map, bounds)` at the same estimates (`tables/01-legacy-roundtrip.csv`).

| Fit | `identical()` data / parameters / map | active parameter vector | objective difference | max gradient difference |
|---|---|---|---|---|
| O2, O2b, O2-sexavg, O2b-sexavg | TRUE / TRUE / TRUE | identical | 0 | 0 |

Setup messages on import are the ones the sandbox already knows: a selectivity width above the 250 cm grid span (fleets 20, 21, 32; 3462 cm single sex, 3774 cm sex-averaged), the S6 peak at -1 yr outside the grid midpoints (0-15 yr), and a length grid ending at 265 cm below mean length + 2 SD of the oldest age (the sandbox's own grid; length-at-age is renormalised over the grid).

## 3. Step 2: refit

Both routes start from the same deterministic perturbed start (log B0 + 0.3, all recruitment and initial deviations set to 0), `opal_fit(newton_steps = 5)`.

* Setup route and legacy route give the same fit to the last digit: parameter difference 0, spawning biomass trajectory difference 0 (`tables/02-trajectory-diffs.csv`), 3-4 s each.
* Against the stored fit: O2b and O2b-sexavg agree to 3e-11 in the parameters and 1e-11 in spawning biomass. O2 and O2-sexavg stop at the same non-converged point (maximum gradient 1.62 and 0.089) but the parameter vector differs by up to 0.2 and 0.3 in the flat directions, with spawning biomass within 1.4e-5 and depletion 1.4e-5 relative. That is the flat direction of the bound-limited fit, not the interface.

| Quantity | Stored O2b | Setup refit O2b | Stored O2b-sexavg | Setup refit |
|---|---|---|---|---|
| Objective | 2442.687 | 2442.687 | 2445.365 | 2445.365 |
| B0 | 80,713.8 | 80,713.8 | 74,232.0 | 74,232.0 |
| Spawning biomass, first / last year | 21,795.5 / 24,593.7 | same | 35,557.0 / 34,756.5 | same |
| Depletion, last year | 0.3047 | 0.3047 | 0.4682 | 0.4682 |
| Maximum harvest rate | 0.3738 | 0.3738 | 0.2563 | 0.2563 |

## 4. Step 3: verb-built configuration

The handover review's build (`03a` runs the sandbox converter for inputs, `03b` builds with `opal_data()`, `biology()`, `opal_config()`, the verbs and `opal_setup()`; the scripts are copies with the library path and output directory made configurable). It reproduces the handover result: sets up with four messages, fits in 3 s.

* **At the stored estimates**: the stored O2 and O2b estimates are copied into the verb configuration's parameter table by name (legacy `fleet_k` to the verb fleet, `index_k` to the verb index; S6's peak moves by +1 age class; the legacy bounds widen the verb defaults where the stored estimate lies outside them, e.g. an F1 1994-97 width of 3462 cm). 249 rows copied, no estimated parameter unmatched. Objective 2442.68716268 (verb) against 2442.68716268 (legacy), difference 2.5e-12 (`tables/03-verb-vs-legacy-at-stored.csv`). So the verb configuration expresses the stored model exactly.
* **Refit** (`tables/03-verb-refit.csv`):

| | Objective | Max gradient | B0 | Spawning biomass, first / last | Depletion, last | Check |
|---|---|---|---|---|---|---|
| Verb-built B7 | 2444.303 | 0.012 | 80,258 | 22,311 / 24,465 | 0.3048 | fails (2 at bounds) |
| Stored O2 | 2442.687 | 1.62 | 80,714 | 21,796 / 24,594 | 0.3047 | fails (4 at bounds) |
| Stored O2b | 2442.687 | 2.9e-9 | 80,714 | 21,796 / 24,594 | 0.3047 | passes |

The 1.6 units are in the compositions (4974.23 against 4971.63) and come from the defaults of the verb build, not from the engine: its bounds and its start values for SS3's `-999` levels differ from the converter's, so it ends in a different local solution of the same model; the estimates copied into it reproduce the stored objective exactly. It has no refit of its own that passes `opal_check()`; O2b's fixing of eight selectivity parameters is not expressed in it (not attempted).

**Why the verb-built refit ends 1.6 units higher** (`scripts/03e-verb-refit-diagnosis.R`, `tables/03-verb-refit-diagnosis.csv`, `tables/03-verb-vs-stored-bounds.csv`). It is a local minimum reached from a different start, with the bounds a minor part. Refits of the verb-built configuration, each with `opal_fit(newton_steps = 5)`: (C) opal's default start and default bounds, 2444.303, maximum gradient 0.012, 2 parameters at bounds; (B) default start with the stored fit's bounds, 2444.284, gradient 0.95, 3 at bounds (the bounds account for 0.02 of the 1.6); (A) the stored estimates as start with the stored fit's bounds, 2442.687, gradient 1.62, 4 at bounds, i.e. it stays at the stored O2 point and fails the check exactly as the stored fit does. The default start differs from the stored fit's in B0 (161,000 against the stored 80,700), all deviations (0) and the catchabilities; the stored O2 was started from O1's fit. Of the 92 estimated rows, 33 have different bounds: 26 selectivity parameters (opal's default bounds are derived from the grid and the start, e.g. a peak range of -383 to 658 cm against the stored 53-257 cm, a width of 1.87-2049 cm against 0.11-336 cm for F1) and the 7 catchabilities. The objective surface has a flat direction along the selectivity widths, so the two starts end at different points of nearly equal objective; neither is a defect in the defaults, so no issue-draft candidate.

## 5. Step 4: simulation

One simulated data set per refit (`obj$simulate()`, seed 11), put back through the engine route (`opal_update(data = )`, as the handover review did; internal level, acceptable today) and refitted (`tables/02-simulation.csv`):

| Fit | Objective | B0, relative | Depletion, last year, relative |
|---|---|---|---|
| O2 | 2531.8 | +2.0% | +10.0% |
| O2b | 2531.9 | +2.0% | +9.9% |
| O2-sexavg | 2512.0 | +5.0% | +9.9% |
| O2b-sexavg | 2512.5 | +2.2% | +6.3% |

All four refit without error. The estimates are shifted in the direction the handover review saw (B0 +2.6%, depletion +9.5%); this is one realisation, not a test of recovery.

## 6. Gaps and findings

| Item | Where | Stage that adds it |
|---|---|---|
| O1, O1-noLF, O1-noS6 (and `-sexavg`): the recruitment index S6 uses fixed selectivity at age (`sel_fa_external`); `opal_from_legacy()` stops with a message naming the field. O2 replaces it with an age-based double normal pinned to the first class, which imports | step 1, 2 | stage 5 (form `"fixed"`) |
| D, D-sexavg: four seasons within a step (`n_season = 4`) | listed, not run | out of scope (user decision 2026-12-18); stage 6 |
| Selectivity blocks: the stored fits use the SS3 bridge's block fleets (F1 1994-97, F2 2004-09 are separate fleets), so no block gap occurs; time-varying selectivity within a fleet is not used | none | none |
| `min_age = 0`: `opal_from_legacy()` keeps it (data identical, objective unchanged); the interface from scratch cannot (handover finding 7: ages 0-15 become classes 1-16, S6's peak is 0 instead of -1) | step 1 vs 3 | evidence for the age-0 finding |
| The verb build needs SS3's selectivity estimates as starts and the bias-adjustment ramp spelled out (handover table 2.1) | step 3 | known frictions |
| OSA and plot labels use positions (`CPUE 6`, `LF 20`), not fishery names | step 4 | #348 |
| Simulated data put back through `opal_update(data = )` in the engine's layout, not the long tables | step 4 | handover finding 8 |

No opal bug found; no issue draft. The `-sexavg` twins add nothing beyond the single-sex fits (every step matches the same way), as the orchestrator suggested.

## Reproduce

From a clean checkout, with opal installed at `OPAL_LIB` (default `/opt/opal-320-lib`): `scripts/01-legacy-roundtrip.R`, `scripts/02-refit-osa-sim.R` (about 5 min), then `03a`, `03b`, `03c`, `03d` in order (`03b` writes `/tmp/hr320/`). Run R with `--no-init-file` from outside the repository root.
