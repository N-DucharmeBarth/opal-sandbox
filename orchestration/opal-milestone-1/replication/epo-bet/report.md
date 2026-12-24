# #320: epo-bet (EPO bigeye B1, quarterly) through the stage 1a interface

## Final run (2026-12-24)

Date 2026-12-24. opal `dev` 59bd47ab, private library, R 4.6.2. The scripts in `scripts/` ran **unchanged**: no interface change since 12864ad3 broke one. The first run's tables are in `first-run/` subfolders; the new ones are at the old paths. By-name outputs: `../named-outputs.R` (tables `10-*`).

**Result: replicates, as in the first run.** O2 identical; O1 is the same gap.

| Figure | First run | Final run |
|---|---|---|
| Legacy round trip of O2 | identical | identical |
| Refit, `jitter_2` / default start | 6169.818 / 6180.923 | the same |
| Verb-built at the stored estimates, difference | 8.2e-8 | the same |
| Verb setup messages, simulated refit, OSA values | as below | the same; dataset names are now fleet names |

**By name:** names (`fleet_02` ... as the legacy import gives them), units (cm), shared selectivity, calendar years, steps and OSA quarters are right; the refit's recruitment equals the cached O2's, and on the same calendar the cached O0 (SS3's parameters) matches SS3 at lag 0 with correlation 1.000. O2's estimated recruitment correlates better with SS3's one quarter later (0.83) than the same quarter (0.77); this is in the stored fit too and is not from the interface.

**Finding (silent, not wrong):** all 262 standard errors are `NA` and nothing says why. The Hessian is not positive definite (9 negative eigenvalues). Draft `../issue-draft-silent-na-se.md`.

`plot_composition()` draws one panel per sample (57 for `fleet_15`): `../issue-draft-plot-arguments.md`.

The first run's "wrong" message about Dirichlet-multinomial integerization for multinomial fleets no longer appears (#347).

---

The first run (2026-12-18, opal 12864ad3) follows as it was written.

Worker report, 2026-12-19. Base: opal upstream `dev` 12864ad3 (0.2.3), installed in a private library; R 4.6.2.
Scripts in `scripts/` (`01`, `02a`, `02`, `03`, `04a`, `04b`), tables in `tables/`, one figure in `figures/`.
Stored fits: `case-studies/epo-bet/vignettes/data/epo-bet-opal-fits.rds`, two fits (O1, O2), both contract v6 (no refit needed). Quarterly model: `n_season = 1`, calendar `first_year = 1975, dt = 0.25`, 188 steps, 41 age classes (`min_age = 0`), 23 fleets, 1 index, two composition bin schemes (2 cm lengths, 10 cm generalised size compositions).

## Summary

| Fit | Seasons | Legacy round trip (step 1) | Refit through `opal_setup()` (step 2) | Verb-built configuration (step 3) | OSA, simulated refit (step 4) |
|---|---|---|---|---|---|
| O2 | 1 | exact | exact (same end point as the legacy route and the stored fit) | objective matches to 8e-8 | run, run |
| O1 (SS3 selectivity at age fixed) | 1 | **gap**: `sel_fa_external` not imported | not reachable | not reachable | not run |

* O2 imports exactly: `identical()` data, parameters and map, objective and gradient difference exactly 0 at the stored estimates.
* Refit through `opal_setup()` from the same starts as the stored fit gives the legacy route's result to the last digit (parameters, trajectories, objective all differ by exactly 0), and reproduces the stored O2 exactly from the start that produced it.
* The configuration built with the verbs (cessation growth, SD-linear growth variability, two composition schemes, 23 fleets with shared selectivity, initial state) reproduces the stored objective at the stored estimates: 6169.81798002 against 6169.81797994, difference 8e-8.
* The remaining differences are the ridge of the model itself (section 1) and three interface gaps (section 6): O1's fixed selectivity at age, the age-0 first age class, and the lack of a verb for the growth age offset.

## 1. Fit diagnostics first

`opal_check()` on the refits (`tables/02-refit.csv`, `tables/02-comparisons.csv`):

| Fit | Start | objective | max gradient | parameters | at bounds | positive-definite Hessian | check |
|---|---|---|---|---|---|---|---|
| Stored O2 (best of 7 starts, `jitter_2`) | | 6169.818 | 0.199 | 262 | 0 | no | fails |
| Setup refit | converter's `jitter_2` start | 6169.818 | 0.199 | 262 | 0 | no | fails |
| Legacy refit | converter's `jitter_2` start | 6169.818 | 0.199 | 262 | 0 | no | fails |
| Setup refit | converter's default start | 6180.923 | 0.0135 | 262 | 3 (`par_sel[4]`, `[12]`, `[36]`, lower bound -22.9) | no | fails |
| Legacy refit | converter's default start | 6180.923 | 0.0135 | 262 | 3 | no | fails |

The sandbox's own conclusion carries over unchanged: O2 has a flat ridge in B0 and the selectivity parameters. From the converter's default start the fit ends 11.1 objective units higher (6180.9) with B0 389,083 against 451,135, last-year spawning biomass 130,620 against 173,449 and depletion 0.336 against 0.384; the `jitter_2` end point is the stored O2, and its maximum gradient (0.199) and Hessian do not pass the check. The ridge is a property of the model, not of the interface: both routes reproduce both end points exactly. Nothing in this report asserts convergence of O2.

OSA (`opal_osa()` on the setup refits; `tables/03-osa-new_jit2.csv`, `tables/03-osa-new_default.csv`, `figures/osa-sdnr-O2.png`) runs on both, with the message that fractional multinomial counts are rounded for the PIT residuals. On the stored O2's end point: the index (`CPUE 1`) SDNR 1.19 (1.08-1.33, 187 values); the five length compositions of fleets 15-19 SDNR 0.88-1.16 (`LF 19`: no residuals, see below); the generalised size compositions of fleets 2-7 and 23 SDNR 0.67-0.88. Labels are positions (`CPUE 1`, `LF 15`), not fleet names.

`LF 19` has 0 residuals: its effective sample sizes are 0.13-2.3, so after rounding to integer counts all its rows are excluded (`excluded` 7920). Fleet 17 has 8 residuals for the same reason. The multinomial likelihood itself uses the fractional counts, so this affects only OSA.

## 2. Step 1: legacy round trip

`opal_from_legacy(f$data, list(first_year = 1975, dt = 0.25), f$fit$parameters, f$map, bounds, random, phases)`, then `opal_setup()` and `opal_obj()`, compared with `opal_obj(f$data, f$fit$parameters, f$map, bounds)` at the stored estimates (`tables/01-legacy-roundtrip.csv`).

| Fit | `identical()` data / parameters / map | objective, legacy / new | objective difference | max gradient difference (max gradient) |
|---|---|---|---|---|
| O2 | TRUE / TRUE / TRUE | 6169.818 / 6169.818 | 0 | 0 (0.199) |
| O1 | not imported: `opal_from_legacy()` stops, "fixed selectivity at age (`sel_fa_external`) is not imported in this version" | | | |

Setup messages on import of O2:

* **"140 index rows have a month outside their step; placed at the step's first month."** The message is right for the interface's convention, and the data are the cause. The converter labels every index observation with month 1 (`index: month_labels: [1]`, "observed in month 1 of each quarter"), a month within the quarter; the interface reads `month` as a calendar month, so the 140 rows in quarters 2-4 (187 x 3/4) have a month outside their step. It is a converter note, not an opal defect. The objective is unaffected: the index is observed at the step start in both routes (timing fraction 0), the round trip is exact, and `identical()` holds for `cpue_data` including its month. For a verb-built configuration the importer's placement is used (calendar months 1, 4, 7, 10).
* The length grid ends at 200 cm, below mean length + 2 SD of the oldest age (209.8 cm); length-at-age is renormalised over the grid (the sandbox's own grid, unchanged).

## 3. Step 2: refit

Both routes start from the same parameters as the stored fit's own starts, reconstructed by running the sandbox converter (`scripts/02a`): the default start (O1's estimates with the selectivity at SS3's curves) and its `jitter_2` start (`opal_jitter(seed = 11, scale = 0.05, around = "fit")` from the default end point, the start that gave the stored O2). Objective at the default start is 6336.46 in both routes. Each fit is the converter's `fit_opal()`: `opal_fit(n_passes = 3)` and a Newton polish, 90-106 s.

| Quantity | Stored O2 | Setup refit, `jitter_2` start | Legacy refit, `jitter_2` start | Setup refit, default start |
|---|---|---|---|---|
| Objective | 6169.818 | 6169.818 | 6169.818 | 6180.923 |
| Maximum gradient | 0.199 | 0.199 | 0.199 | 0.0135 |
| B0 | 451,135 | 451,135 | 451,135 | 389,083 |
| Spawning biomass, first / last | 447,100 / 173,449 | same | same | 367,274 / 130,620 |
| Depletion, last year | 0.3845 | same | same | 0.3357 |
| Maximum harvest rate | 0.2797 | same | same | 0.3063 |
| Seconds | 76 (stored) | 99 | 96 | 106 (legacy 90) |

Setup against legacy, and setup against stored: parameter difference 0, spawning-biomass, depletion and harvest-rate trajectory differences 0, objective difference 0 (`tables/02-comparisons.csv`). The interface adds no difference at all, so no tolerance is needed; the only difference in this report is the ridge between the two starts (parameter difference up to 20, 11.1 objective units).

## 4. Step 3: verb-built configuration

`scripts/04a`, `04b`. The observation tables (catch, index, compositions, and their calendar placement) and SS3's biology vectors are read from the legacy import of the stored O2, since assembling them from SS3's files is the converter's job and is not under test; the structure is written with the interface: `opal_data()`, `biology(growth_form = "cessation", growth_variability = "sd")`, `opal_config(dt = 0.25, catch_method = "harvest_rate", length_bins = c(start = 20, width = 2, count = 90))`, `weights()` (multinomial, SS3's variance adjustment per fleet, add-to-comp 1e-5, prior lambda 0), `timing()` (catch, index, compositions at the start of the step, spawning at its end), `form()` (double normals; OBJ-Disc, fleet 20, age-based), `vary(by_mirror())` (fleets 9-14 share with 2-7, 21 with 15, 22 with 19) and `initial_state()`. The stored estimates, bounds and estimate flags are then copied into the parameter table by key (one table edit, no unmatched estimated row).

Result (`tables/04-verb-vs-legacy-at-stored.csv`): objective 6169.81798002 against 6169.81797994 for the legacy object at the stored estimates, difference 8.2e-8; 262 estimated parameters on both sides, identical names, parameter vectors identical (3.6e-15, after sorting: the shared selectivity parameters are numbered in a different order); sorted gradients differ by 3.6e-4 against a maximum gradient of 0.199. So the verb configuration expresses the stored model. The needed edits beyond the verbs:

* `growth_age_offset = -0.25`: a row of the table that no verb writes (`biology()` writes the cessation parameters but not the offset); without it (shifting `growth_t50` by +0.25 instead) the objective is 501 above the legacy one; with the row it is 0.51 above, and 8e-8 after the next edit.
* The age-based selectivity of fleet 20 has its peak in years, so the stored value moves by +0.25 (one age class): the stored model's first class is age 0, the interface's is age dt (handover finding 7). That raised the objective by 0.51 until corrected.
* A fleet with no catch rows (the index fleet 23) gets `catch_units_f = 1` (weight), the stored model has 2 (numbers). Harmless: it has no catch.

No refit of the verb configuration was run: it would repeat step 2 on a configuration whose objective is the stored one to 8e-8.

## 5. Step 4: simulation

One simulated data set per setup refit (`obj$simulate()`, seed 11), put back through the engine route (`opal_update(data = )`, internal level, acceptable today) and refitted (`tables/03-simulation.csv`):

| Refit | Objective | B0, relative | Depletion, last year, relative |
|---|---|---|---|
| `jitter_2` start (stored O2) | 6594.1 | +3.9% | +6.1% |
| default start | 6619.3 | -1.1% | -2.5% |

Both refit without error. One realisation each, not a test of recovery.

## 6. Gaps and findings

| Item | Where | Stage that adds it |
|---|---|---|
| O1: SS3's selectivity at age held fixed (`sel_fa_external`, 23 x 41); `opal_from_legacy()` stops with a message naming the field. O2 replaces it with length-based double normals, which import | steps 1, 2 | stage 5 (form `"fixed"`) |
| Seasons within a step: none (`n_season = 1`; the quarters are steps), so the quarterly model is in scope | none | none |
| `min_age = 0` (first class is age 0): `opal_from_legacy()` keeps it through `growth_age_offset = -0.25` (data identical, objective unchanged); from scratch the first class is age dt, every age label is one class high and age-based peaks and cessation `t50` read +0.25 yr | step 1 vs 3 | evidence for handover finding 7 |
| `growth_age_offset` has no verb or `biology()` argument; a table row is added by hand (`biology()` says "growth_age_offset is not supplied and defaults to 0" at setup) | step 3 | known friction |
| The default start of a verb-built cessation curve (L0 0.0002 cm, t50 3.3 yr) is far from SS3's (L0 22.8 cm, t50 4.06 yr), so SS3's growth values are copied in by table edit | step 3 | none (documented default) |
| Setup message "LF Dirichlet-multinomial integerization skipped 84 observations with total effective sample size 24.1" appears for the verb build although every fleet is multinomial | step 3 | #347 (wrong setup messages) |
| OSA and plot labels use positions (`CPUE 1`, `LF 15`), not fleet names | step 4 | #348 |
| OSA excludes rows whose effective sample size rounds to 0 (all of `LF 19`, most of `LF 17`) | step 4 | none (documented rounding) |
| Simulated data put back through `opal_update(data = )` in the engine's layout, not the long tables | step 4 | handover finding 8 |
| Index months: stored as month within the quarter, read as calendar months | step 1 | converter note (this repository) |

No opal bug found; no issue draft.

## Reproduce

From a clean checkout, with opal installed at `OPAL_LIB` (default `/opt/opal-320-lib`) and scratch files in `EPO320_TMP` (default `/tmp/epo320`), run with `R --no-init-file` from outside the repository root, in order: `scripts/01-legacy-roundtrip.R`; `02a-reconstruct-o2-start.R` (about 3 min; runs the sandbox converter up to the construction of O2); `02-refit.R` (about 7 min, reuses `fits.rds` when present); `03-osa-simulation.R` (about 3 min); `04a-verb-build.R`, `04b-verb-build.R` (about 2 min).
