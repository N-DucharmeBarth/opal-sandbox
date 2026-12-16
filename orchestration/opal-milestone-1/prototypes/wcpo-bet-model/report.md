# opal's bundled WCPO bigeye and the SC22 models

Investigation for the milestone 1 orchestrator, 2026-12-16. It covers what the
package's WCPO bigeye (`opal_baseline_*`, `wcpo_bet_*`) is, why it fails
`opal_check()`, how it compares with the WCPFC SC22 bigeye fits in
opal-documentation, and whether to replace it before #320.

Read only: nothing was written to opal or opal-documentation. Scripts are in
this folder (numbered in the order they were run). Software: R 4.6.2; opal
0.2.1 = upstream `main` `e02006d` (`/opt/lib-main`); opal `dev` `249d89c`
(`/opt/lib-dev`, version string still 0.2.1); opal-documentation `main` `11d31ea`.

## Recommendation

1. **Replace `opal_baseline_data`, `opal_baseline_parameters` and
   `opal_baseline_map` with the SC22 retained 15-fishery model**
   ("directional_moderate"). Apply one data fix: MFCL's missing-catch code -1
   (fleet 12, step 265) becomes 0. Also bundle its bounds as a new
   `opal_baseline_bounds`. It is the model of record presented to SC22. It
   uses the same data and the same 15 fleets as `wcpo_bet_*`. It reproduces
   to the last digit on 0.2.1 and `dev`, and with its own bounds it refits to
   the stored optimum and passes `opal_check()` on `dev` (needs #292, which
   is on `dev` and `release-0.2.2`).
2. **Fix the biology check's message regardless** (small, 0.2.x): an invalid
   observed catch is reported as `max_relative_catch_error = Inf`, which reads
   like a reconstruction failure. The Inf is not a division by zero.
3. **Do it in milestone 1, before #319 (benchmarks) and #320 (replication).**
   Both would otherwise be rebaselined twice. Keep `wcpo_bet_*` as raw MFCL
   inputs: `wcpo_bet_lf` and `wcpo_bet_wf` feed the prep and opal_data tests.
   Fixing the -1 in `wcpo_bet_data` too is optional (see the impact list).

Fallback if the 4-6x slower fn/gr of the 15-fishery model is unwanted: the
SC22 six-fishery sensitivity `agg6_dw0p1`. It is clean on 0.2.1 with opal's
default bounds and needs no data fix. But it is an aggregation sensitivity
that the WP says is "not to replace the retained diagnostic model", and its
fleets no longer match `wcpo_bet_*`.

## 1. Inventory

### SC22 bigeye caches (opal-documentation `assets/cached/`)

The WP's own header says the results were made with opal 0.0.3 (`5f4e10fe`,
2026-07-08). The analysis scripts source opal's `R/` from Darcy Webber's
checkout, and the BET diagnostic scripts they call are in commit `7a89041`,
which exists only on opal's `explore/state-space-numbers-at-age` branch. No
cache records an opal SHA or contract. They are plain lists, not `opal_obj`s.

| File | What it is | Data, parameters, map, bounds | Fit status |
|---|---|---|---|
| `bet/bet_reweight_directional_moderate/wf_index_results.rds` | **Retained 15-fishery diagnostic model** (raw fit, `[[1]]`) | yes (`$fit$data`, `$par_list`, `$fit$map`, `$fit$bounds`; also `sel_specs` and the weighting settings) | objective 4087.164083, 294 free parameters, nlminb code 0 (880 iterations), raw max gradient 0.133, KKT 0.0018 (selectivity slots on bounds), positive-definite Hessian (min eigenvalue 7.4e-4), MLE 69 s |
| `bet/opal_bet_fit.rds` | WP summary of the same fit (`source` = the file above): report, diagnostics, residuals, sdreport biomass, `objective_components` | data only (no parameters or map) | as above |
| `bet/agg6_dw0p1/agg6_result.rds` | **Six-fishery aggregation sensitivity**, LF/WF downweighted to 0.1 (raw fit in `$result`), plus grouping table and metrics | yes | objective 2424.579180, 284 free parameters, KKT 0.0088 |
| `bet/opal_bet_agg6_summary.rds` | Summaries of seven six-fishery variants (`full_g5`, `no_desc`, `downweight0p1/0p25/0p5`, `upweight2/4`) | no (summaries only) | only `downweight0p1` has a raw fit |
| `bet/opal_bet_agg6_comp_residuals.rds`, `agg6_dw0p1/*.csv` | composition residuals and metrics | no | |
| `bet/wcpo_bet_xmodel_{biomass,cpue,selex}.rds` | MFCL v11 and SS3 (`01-bet-base`, `02-fix-sel`) comparison tables (copies of the sandbox `case-studies/wcpo-bet/data/` files) | no | |
| `pres/bet-biomass.rds`, `pres/bet-cpue-fit.rds` | ggplot objects for the presentation | no | |

No MCMC exists for bigeye. The only MCMC in the caches is 'opakapaka.
Settings of the two runnable fits:

| | retained 15-fishery | six-fishery `agg6_dw0p1` |
|---|---|---|
| Fleets | 15 (MFCL v11 single-region fleets) | 6 groups: G1 = F8, G2 = F10, G3 = F9+12+13+14, G4 = F11, G5 = F1-7, G6 = F15 (index) |
| LF | F8-F14, `lf_var_adjust` 400 (F8 25000, F10 1600) | groups 1-4 |
| WF | F1, 2, 3, 4, 6, 7, 15, `wf_var_adjust` 10000 (F3, F6, F7 40000) | groups 5-6 |
| CPUE | 4 seasonal indices (one per quarter, own q), tau fixed at 1e-8 | same |
| Free | log_B0, 4 log_cpue_q, 21 selectivity slots, 268 rdev | log_B0, 4 q, 11 selectivity slots, 268 rdev |
| Fixed | h, sigma_R, growth (L1, L2, k, CVs), M, maturity | same |
| Priors | none (`data$priors` empty) | none |
| Bounds | log_B0 [12, 22], log q +-2.3, selectivity slots +-7 or tighter | same scheme |
| B0 (t), final SB/SB0 | 872,989, 0.197 | 1,023,476, 0.238 |

### The package's bigeye

* **`wcpo_bet_data`, `wcpo_bet_parameters`, `wcpo_bet_lf`, `wcpo_bet_wf`**
  (opal commit `e72ba79`, 2026-02-19, "add new data and update selex tests").
  These are MFCL v11 single-region inputs (2020 diagnostic case simplified to
  fleets-as-areas). They come from the sandbox's `case-studies/wcpo-bet`
  (`scripts/rtmb/00-prep-data-for-rtmb.r`). No `data-raw/` script exists in
  opal. `wcpo_bet_data` has no composition fields (not runnable as given;
  `test-opal-setup.R` skips it). The start values give a NaN objective
  (`log_B0` 12 is below what the catch needs).
* **`opal_baseline_data/parameters/map`** (and `opal_baseline`). These are
  written by `dev/vignettes/baseline.qmd` (commit `5be8f93`, 2026-03-03,
  "create/use/save baseline data for profiling/testing"; revised `43231bf`).
  It is a **numerical regression and profiling fixture, not a fitted
  assessment**. It takes `wcpo_bet_data` with LF from F8 and F9 only and WF
  from F2 only, and the compositions are unweighted (var_adjust 1, so input N
  = raw counts, median 970 for LF and 19,288 for WF). The start is
  `log_B0 = 20`. Every selectivity, growth and stock-recruit parameter is
  fixed at `wcpo_bet_parameters` (start values, not estimates). The priors
  come from `get_priors()`, including N(0, 1.5) on log_B0. The free
  parameters are log_B0, one log_cpue_q and 268 rdev. The data has one CPUE
  index (`n_index` NULL, so 1), where SC22 has four. `opal_baseline` stores
  the fn and gr at the start, not at an optimum.
* **Correspondence:** none of the SC22 models. They share the data source
  (catch, CPUE values, biology, growth and length/weight bins are identical
  to the retained SC22 model's) and nothing else. The table below lists the
  differences.

| | package `opal_baseline_*` | SC22 retained |
|---|---|---|
| CPUE indices (q) | 1 | 4 seasonal |
| LF fleets / weighting | F8, F9 / raw counts | F8-F14 / var_adjust 400-25000 |
| WF fleets / weighting | F2 / raw counts | F1-4, 6, 7, 15 / 10000-40000 |
| Selectivity | all fixed (start values) | 21 slots estimated |
| CPUE tau | log -Inf (0) | 1e-8 |
| Priors | `get_priors()` (log_B0 N(0, 1.5), growth, selectivity, q) | none |
| Bounds | opal defaults (log_B0 [0, 22]) | log_B0 [12, 22], q +-2.3, selectivity +-7 |
| Data years, biology, catch | identical | identical |

## 2. Diagnosis of the package model (opal 0.2.1, quickstart settings)

Reproduced: objective 1622411.9664, log_B0 = 22 (upper bound), gradient
-1.43 (outward), every other gradient below 5e-11, Hessian positive. The
biology check fails only on `catch_reconstruction`
(`max_relative_catch_error = Inf`). Scripts `01-` and `02-`.

**The Inf:** fleet 12, step 265 (1952 Q1 + 264 steps = 2018 Q1) holds
**-1, MFCL's missing-catch code**, in both `opal_baseline_data` and
`wcpo_bet_data` (CONFIG-SPEC 8 already records it). The cell is not a zero
catch and not a capped harvest rate.
* The engine removes catch only where `catch_obs_ysf > 0` (`R/dynamics.R`),
  so -1 is fished as zero. The predicted catch is 0, and the finite relative
  error at that cell is 1.
* `.opal_diagnose_report()` (`R/opal-validation.R`) sets the error to `Inf`
  whenever `data$catch_obs_ysf` has any negative or non-finite value. Inf is
  a sentinel for invalid data; the code divides by `pmax(1, observed)`, so a
  zero observed catch cannot make it Inf.
* Setting the cell to 0 leaves the objective unchanged (1622411.97 both
  ways), and every biology check then passes (script `06-`).

**B0 on its bound:** this is not an optimiser failure. The profile over
log_B0 (other parameters re-optimised; script `02-`):

| log_B0 | 15 | 16 | 17 | 18 | 20 | 22 | 24 |
|---|---|---|---|---|---|---|---|
| objective - 1622000 | 2571.2 | 1738.2 | 1132.4 | 760.5 | 459.5 | 411.97 | 422.6 |
| max harvest rate | 3.7e-3 | 2.8e-3 | 1.9e-3 | 1.1e-3 | 2.8e-4 | 4.4e-5 | 6.1e-6 |

The WF (F2, raw N up to 56,698) and CPUE terms keep improving as the stock
becomes effectively unfished. The fixed selectivities and growth cannot fit
the compositions any other way. Only the N(0, 1.5) prior on log_B0 turns the
curve, near log_B0 = 23, so B0 = 3.6e9 t against SC22's 8.7e5 t. Below
log_B0 = 15 the catch cannot be taken (NaN). The model has no scientific
optimum inside the bounds. That is also why it was the one bundled model to
fail #246's harvest-penalty check once Dirichlet-multinomial let the
compositions weigh themselves (#246 notes, run B).

## 3. SC22 candidates on opal 0.2.1 (and dev)

| | retained 15-fishery | six-fishery `agg6_dw0p1` |
|---|---|---|
| Builds on 0.2.1 from the cached data, parameters and map | yes, same parameter layout | yes |
| Objective at stored estimates (0.2.1) | 4087.16408339, difference 0 | 2424.57917981, difference 0 |
| Biology check at stored estimates | fails only `catch_reconstruction` (the same -1) | passes (the -1 is summed into group 3) |
| Refit, quickstart settings, opal default bounds (0.2.1) | 4087.142542 (0.022 lower), 154 s; two selectivity slots at -7; raw max gradient 0.0018 > 0.001; **fails** | 2424.579180 (= stored), 54 s, max gradient 3e-12, nothing at bounds; **passes** |
| Refit, quickstart settings, SC22 bounds, -1 set to 0 (`dev`) | 4087.164083 (= stored), 153 s, KKT 1.5e-11 with three slots at bounds (accepted by #292); **passes** | not needed |
| Refit, opal default bounds, -1 set to 0 (`dev`) | 4087.142542; fails `harvest_penalty` (1.7e-4 > 1e-10) | |
| Contract | refits carry `opal_model_contract_v6`. The caches have none but rebuild exactly under v6 | same |
| #242 legacy adapter on `dev` | data, parameters and map identical; same objective | same |
| fn / gr (ms), build (s) | 21 / 62, 20 | 11.5 / 30, 6 |

The package model is 5.7 / 10.8 ms and 20 s. The 15-fishery model under
opal's wider default bounds moves one selectivity slot past SC22's bound
(`par_sel[6]`) and buys 0.02 of objective with a binding harvest cap. With
SC22's bounds it does not. So the model ships with its bounds, or the
quickstart cannot reproduce it.

Not tested here: the candidates under #246's defaults (`opal_config()` from
observations and biology alone, Dirichlet-multinomial). The replacement PR
should rerun #246's A/B experiment on the new model and report it in place of
"WCPO bigeye A/B".

## 4. The check fix (independent of the replacement)

In `.opal_diagnose_report()`:
* Split data validity from reconstruction. Add a check `catch_data`
  (observed catch finite and >= 0), with a metric naming the bad cells
  (fleet, step, value).
* Compute `max_relative_catch_error` over the valid cells (as the engine
  does, treating a negative cell as no catch), and return `NA` rather than
  `Inf` when dims differ or the prediction is invalid.

`opal_data()` already rejects negative catch on `dev`. The legacy list path
(`opal_obj(data = ...)`, `opal_from_legacy()`) does not, so it should warn
there. It is a few lines plus tests and a NEWS entry, and fits 0.2.x (0.2.3)
or milestone 1.

## 5. What a replacement touches in opal (`dev` 249d89c)

Data and docs
* `data/opal_baseline_{data,parameters,map}.rda` (new contents) and new
  `data/opal_baseline_bounds.rda`. `data/opal_baseline.rda` is regenerated by
  `dev/vignettes/baseline.qmd` (which must be rewritten: today it builds the
  fixture from `wcpo_bet_*` with the settings above).
* A new `data-raw/generate-wcpo-bet-baseline.R`. It builds from
  `wcpo_bet_*` with the SC22 settings (the scripts are not in opal; port the
  LF/WF selection, var_adjust, four-index CPUE, selectivity map and bounds
  from the SC22 cache) and sets the -1 to 0.
* `R/data.R` (four entries; the `opal_baseline` text says "pre-refactoring
  baseline"), `man/opal_baseline*.Rd`, `R/get-data.R` (`get_data("opal_baseline")`
  must also return bounds, or document `opal_baseline_bounds`), `_pkgdown.yml`
  if a new object is added, and NEWS.
* `dev/CONFIG-SPEC.md` section 8 (the -1 note at line ~1504, the legacy model
  table) and the `dev/vignettes/bet.qmd` / `profile.qmd` / `lf_benchmark.qmd`
  dev articles that start from `wcpo_bet_*`.

Tests
* `test-opal-legacy.R`: the identity test for `opal_baseline` holds by
  construction. Two things in it are tied to the old fixture and must change.
  `legacy_recompute_exceptions$opal_baseline` (the recompute fields that
  differ today) must be re-derived. The -1 restore (#242, CONFIG-SPEC 8.4)
  becomes unnecessary for `opal_baseline`, but stays for `wcpo_bet` unless
  `wcpo_bet_data` is fixed too. Lines 209-215, 290, 347, 391, 413, 610
  build configs from it, and any expectation on its fleets, bins or
  objective changes.
* The golden test (`test-golden-opaka.R`) is Opakapaka only: unaffected.
* #243: `helper-opal-setup.R`, `test-opal-setup.R` (lines 26, 329, 748, 831)
  and `test-opal-setup-fuzz.R`. The fuzz weights and the
  `opal_baseline` entry (weight 0.02) stay. Every mutation must still produce
  its expected error on a model with estimated selectivity and four indices.
* `helper-config-parameters.R`, `helper-opal-data.R` (its comment on the -1),
  `test-opal-structure.R` (builds `opal_data()` from both bigeye lists),
  `test-opal-data.R`, `test-plot-opal-data.R`, `test-data-accessors.R`,
  `test-config-parameters.R`, `test-opal-config.R`.
* `test-prep-lf.R`, `test-prep-wf.R`, `test-selectivity-integration.R` use
  `wcpo_bet_*`: unaffected if `wcpo_bet_*` stay.

Benchmarks
* `tests/testthat/helper-benchmark.R`: the `bet_*` cases (makeadfun, fn, gr,
  trajectory, fit, sdreport) load `opal_baseline_*` and need the bounds.
  fn and gr are about 4x and 6x the current cost, and `bet_fit` takes about
  2.5 min (`dev/update-benchmark-trajectories.R` too). The smoke profile
  (PR CI A/B) runs no `bet_*` case, so PR CI is unaffected. The full profile
  and the committed `tests/testthat/_benchmark/baseline.rds` need a baseline
  refresh (memory and instruction artifacts, `dev/combine-benchmark-baseline.R`).
  The PR needs the `performance-accepted` label and a `Performance rationale:`
  line. Fold this into #319 if it has not started.

Vignettes and numbers
* No user vignette in `vignettes/` uses the bigeye. `vignettes/assessment-tools.qmd`
  and `inst/scripts/run_model.R` use `get_data()`/`wcpo_bet`: check their output.
* #246's acceptance numbers (PR #289 text, sandbox
  `prs/246-data-driven-defaults/notes.md`: "WCPO bigeye A/B", the
  harvest-penalty failure, and the `opal_data_weights()` example) are
  historical records. They stay as written, and the replacement PR reports
  new ones. `inst/extdata/seasonal-cpue-impact/bundled-inputs.csv` and
  `dev/seasonal-cpue/compare.R` name the bundled bigeye.

Sandbox and opal-documentation
* Sandbox `case-studies/wcpo-bet` holds only MFCL and SS3 (no opal fit) and
  is the source of `wcpo_bet_*`: unaffected. No other case study (epo-bet
  included) uses the bundled bigeye.
* opal-documentation: the SC22 WP and presentation stay as submitted. If
  #320 replicates SC22 bigeye on the new API, the bundled model is its
  reference, which is the main reason to prefer the retained model.

## Cost and placement

* Replacement: one worker PR (data-raw script, data, docs, test updates),
  about the size of #242's test changes, plus one benchmark baseline refresh.
  Milestone 1, before #319 and #320, because both depend on the bigeye
  fixture. It needs #292 (on `dev`) for `opal_check()` to pass.
* Check fix: a small separate PR; 0.2.x or milestone 1.
* Six-fishery fallback: the same touch list, about half the benchmark cost,
  and it passes on 0.2.1 too. But it does not replicate the SC22 model of
  record.

## Scripts

| Script | Runs on | What |
|---|---|---|
| `01-diagnose-package.R` | 0.2.1 | quickstart fit of `opal_baseline_*`, catch error location |
| `02-package-details.R` | 0.2.1 | the -1 cell, priors, composition N, log_B0 profile |
| `03-inventory-sc22.R` | any | structure of every SC22 bigeye cache |
| `04-evaluate-sc22.R` | 0.2.1 | objective and gradient at stored estimates; `BET_MODE=fit` refits with quickstart settings and `opal_check()` |
| `05-compare-package-sc22.R` | 0.2.1 | package versus SC22 data, parameters, map, priors, bounds |
| `06-check-details-and-catch-fix.R` | 0.2.1 | why the refits fail; effect of -1 to 0 (needs `04-` with `BET_MODE=fit` first) |
| `07-legacy-roundtrip-dev.R` | dev | #242 adapter identity and objective for both SC22 models |
| `08-timing.R` | 0.2.1 | fn/gr/build cost of the three models |
| `09-retained15-fixed-dev.R` | dev | retained model with -1 set to 0, refit with SC22 and default bounds |

Scripts `01-` and `02-` read and write `/tmp/pkg-fit.rds`; `04-` writes
`/tmp/sc22-refits.rds`. They read opal-documentation from
`/home/user/opal-documentation`.
