# #320 replication: io-yft (simulated Indian Ocean yellowfin) through the stage 1a interface

## Final run (2026-12-24)

Date 2026-12-24. opal `dev` 59bd47ab, private library, R 4.6.2. The scripts in `scripts/` ran **unchanged**: no interface change since 12864ad3 broke one. The first run's tables are in `first-run/` subfolders; the new ones are at the old paths. By-name outputs: `../named-outputs.R` (tables `10-*`).

**Result: replicates, as in the first run.**

| Figure | First run | Final run |
|---|---|---|
| Legacy round trip, F1_C2 and F2_AGESF | identical | identical |
| Refit objective, F1_C2 / F2_AGESF | 14406.5848 / 15601.9872 | the same |
| Verb-built C2, every likelihood term and gradient | equal | equal |
| Refit, derived series, check status, simulated refit | as below | 0 differences |
| OSA composition rows marked `include` | 43446 / 45224 | 24787 / 26259 |
| OSA dataset names | `CPUE 1`, `LF 1` | `CPUE index_1`, `LF fleet_01` |

The two differences are fixes: #349 (`include` is now TRUE only where there is a residual, so the issue draft here is done) and #348 (names). Reading a stored fit warns that the implementation checksum differs; the code changed and the contract (v6) did not.

**By name** (F2_AGESF refit): age-based selectivity is in years and matches `opal_report()$sel_fya` (fleet_01 peak 2.25 yr is where the plateau starts); quarterly year and step labels are right. The import message about 16 selectivity slots set to the limit of their natural unit is true.

**Messages on the article's models** (`io_yft` data): `composition_no_catch` is true (69 of 1114 samples, of `fishing_bb_1`, `fishing_ps_2` and `fishing_ps_4`, are in quarters with no catch and are compared with a flat composition, in the bundled data's C2 fit too); `setup_dm_integerization` and `setup_bias_adjustment` are true.

---

The first run (2026-12-18, opal 12864ad3) follows as it was written.

Date 2026-12-18. opal upstream `dev` 12864ad32d81 (0.2.3), R 4.6.2, installed from a clone of the fork into a private library (`OPAL_LIB`). Scripts in `scripts/` (run with `Rscript --no-init-file`, in order 01-05; 02 and 04 take a fit id), tables in `results/`, issue draft `issue-draft-osa-include-flag.md`.

## Summary

* Both stored fits round-trip through `opal_from_legacy()` -> `opal_setup()` -> `opal_obj()` with identical data, parameters and map and a bit-identical objective and gradient at the stored estimates.
* Both refit through `opal_setup()` from the stored start values to the stored optimum (objective difference 0 and 4e-12; estimates within 2e-12; `opal_check()` "converged", Hessian positive definite). About 2 minutes each.
* C2 built with verbs and table edits (the dev article's Part 2, rerun here) has the legacy model's likelihood terms exactly and its objective up to three named 0.2.0 artefacts.
* OSA runs on both refits (20 s each). One simulated data set refits through the same path for each fit.
* Nothing needed a workaround in opal. One small defect found (`issue-draft-osa-include-flag.md`); frictions and gaps below.
* Not run: the seasonal variants (none: both fits have `n_season = 1`, so nothing is out of scope), the article's "user" model (`io-yft-new-interface`, not meant to match C2), the cache-only variants of the case study (A1, A2, C, endgrowth*, control, which have no stored fit objects).

## Stored fits

| id | file | objective | n par | written by |
|---|---|---|---|---|
| F1_C2 | `case-studies/io-yft/vignettes/data/io-yft-workflow-fit.rds` | 14406.5848 | 310 | opal 0.2.0 (contract v6), R 4.6.2 |
| F2_AGESF | opal `inst/extdata/io_yft_age_sf_fit.rds` | 15601.9872 | 319 | opal 0.2.x, contract v6 |

Both are single season, 20 fisheries (16 length-based or age-based fleets and the four quarterly index series), contract v6 (`check_opal_contract()` passes). F1 equals fit C2 of the age-k cache and of `opal-export/` (same objective).

**Files that could not be used, and why.** `opal-export/inst/extdata/io_yft_{c2,age,age_ss3}_fit.rds` in this repository are opal 0.1.1 snapshots (contract v5) written under R 4.5.3; `opal_read()` rejects them with "Invalid or modified Opal file payload" under R 4.6, as it did under opal 0.2.0. The payload check hashes a canonical copy of the object. opal's NEWS (0.2.1 section, "Object checksums are now portable between R versions") says an object saved under R 4.5 or earlier that carries R's internal serialization flag cannot be verified under R 4.6 and must be re-saved under the R that wrote it; these files are that case, and they are v5 in any case, so they would be refitted. Not an opal defect, no issue. `io_yft_bridge.rds` and `io_yft_multistart.rds` in opal's `inst/extdata` are a data frame and a list of summaries, not `opal_obj` files, so `opal_read()` was never meant to read them.

## 1. Legacy round trip (`01-legacy-round-trip.R`, `results/01-legacy-round-trip.csv`)

Direct = `opal_obj(data, parameters, map, bounds, random, control, phases)` from the stored fit's lists, with the stored estimates as parameters. Setup = `opal_from_legacy(data, list(first_year = 1, dt = 0.25), ...)` -> `opal_setup()` -> `opal_obj(setup)`. The calendar is opal's own convention for io_yft.

| fit | data | parameters | map | `obj$par` | objective | gradient | max abs gradient |
|---|---|---|---|---|---|---|---|
| F1_C2 | identical | identical | identical | identical | identical (14406.5848091557) | identical | 1.1e-11 |
| F2_AGESF | identical | identical | identical | identical | identical (15601.9871525636) | identical | 8.2e-12 |

Both objectives equal the stored fit's.

## 2. Refit through `opal_setup()` (`02-refit.R`, `05-compare-refit.R`)

From the stored start values (`x$parameters`, not the optimum), with the case study's recipe: `opal_fit(n_passes = 2)`, Newton polish (`ss3_newton_polish()`), `opal_attach_fit()`, `opal_check(gradient_tolerance = 1e-4)`.

| fit | start objective | refit objective | stored | difference | max gradient | max abs estimate diff | `opal_check()` | Hessian | time |
|---|---|---|---|---|---|---|---|---|---|
| F1_C2 | 14920.5695 | 14406.5848 | 14406.5848 | 0 | 1.1e-11 | 0 | converged, passes | positive definite | 107 s |
| F2_AGESF | 15661.2025 | 15601.9872 | 15601.9872 | 3.6e-12 | 1.1e-11 | 2.4e-12 | converged, passes | positive definite | 116 s |

Derived quantities (`opal_report()`), refit against stored, maximum relative difference over the series: spawning biomass, static and dynamic depletion, recruits (`number_ysa` age class 1), harvest rate by age, predicted catch, predicted CPUE, B0 and R0 are 0 for F1 and at most 1.7e-13 for F2 (`results/05-refit-vs-stored-derived.csv`). B0 is 4,095,646 (F1) and 4,100,026 (F2). The refit is the stored fit, so there is no stock-status difference to report. Wording: the stored fits' validation record has no `status` field (it was written by 0.2.x before #288/#325 added it, and has no `at_bounds` entry); rerunning `opal_check()` on the stored C2 under this build gives "converged", as do both refits. The record's version tag is still `opal_validation_v3`. No status differs between stored and refit. (The terminal columns of `results/05-refit-vs-stored-check.csv` are the last element of the series, year 257, a projection step; use the year 256 values in this report.)

The refit does not exercise the multistart path or the start check beyond the legacy start; the start objective printed by the script is the same function value the legacy model gives at those values.

## 3. Verb-built configuration of C2 (`03-verb-built.R`, `results/03-verb-built-*.csv`)

The script runs the Part 2 chunks of opal's `dev/vignettes/io-yft-matches-0.2.0.qmd` unchanged (extracted with `knitr::purl()`), on this build: `opal_data()` from `io_yft_obs`, `opal_config()`, `biology()`, `weights()`, `vary()`, `form()`, `parameter_values()`, `priors()`, `initial_state()`, `setting()`, `init_from()`, `opal_setup()`. The dev article, written by opal's workers, is the verb-built model; this step checks it on the base SHA and compares it with the stored legacy fit.

| quantity | value |
|---|---|
| stored C2 objective | 14406.584798 |
| legacy model at C2's estimates (reference) | 14406.584798 |
| verb-built objective | 14361.088338 |
| unused `log_lf_tau` priors (0.2.0 constant) | 45.496460 |
| initial F of the three mirrored index fisheries (0.2.0) | 7.4e-7 |
| verb-built + unused priors - legacy | 0 |

| term | verb-built | legacy | difference |
|---|---|---|---|
| lp_cpue | -240.25503 | -240.25503 | 0 |
| lp_lf | 14054.76004 | 14054.76004 | 0 |
| lp_rec | 136.28319 | 136.28319 | 0 |
| lp_init_rec | 11.42716 | 11.42716 | 0 |
| lp_penalty | 0 | 0 | 0 |

Both have 310 free parameters. Gradients: the two models give the same set of 310 gradient components (sorted values differ by at most 6e-13), but not in the same positions: the verb-built model orders the `par_sel` elements differently from the 0.2.0 layout (the largest components, 3.4e-6, sit at positions 268 and 282). Compare gradients by sorted value or by name and slot, not by position; related to #348's outputs by engine position. The 3.4e-6 gradient is the legacy reference's, whose three mirrored initial F are set to -Inf (the article's choice); the stored fit's gradient is 1e-11.

### Which differences are model choices of the article, which are interface limits

Model choices (not gaps; they are what C2 is, or 0.2.0 artefacts the article reproduces on purpose):

* C2's data preparation: the 198 cm bin edge relabelled to 200 cm, and each quarter's index scaled to mean one (the article's `prepare()`).
* The four mirrored index fisheries (17-20) as one index fleet with a catchability per quarter: initial F counted 4 times in 0.2.0 (7.4e-7), 20 `log_lf_tau` priors that multinomial compositions do not use (45.50), and the index selectivity prior counted four times (`lambda = 4` on the `llcpue` rows). All three are 0.2.0 artefacts; the first two are constants, the third is written into the table so that C2's estimates stay the optimum.
* B0 and catchability priors centred where 0.2.0 centred them, the selectivity prior N(0, 2) on the engine slot.
* Index size compositions switched off (`use = FALSE`), because C2 does not use them.

Interface limits (hand edits the article needs; these are the gaps):

| what the article does by hand | why | stage that adds it |
|---|---|---|
| inserts `growth_k_multiplier` rows into `cfg$parameters`, then `priors()` and `setting(growth_plus_group)` | age-specific K (SS3 GrowthModel 3) has no `biology()` argument | stage 1b (issue #336 draft 28, "not in scope") |
| writes the SS3 bias-adjustment ramp into `recruitment_bias_adjustment` rows | `get_bias_adj_vector()` is a helper, no verb takes the break points | stage 1b (#336 draft 28) |
| drops the `initial_bias_adjustment` rows `initial_state(deviations = TRUE)` writes | 0.2.0 has none | stage 1b (#336 draft 28) |
| sets the selectivity prior in engine units through `opal:::.opal_sel_context()`, `.opal_sel_to_natural()`, `.opal_sel_slope()` | priors on selectivity in natural units and named slots | #337 (draft 29) |
| writes `share` labels row by row for fisheries 14-16 | 0.2.0 counts a shared parameter's prior once per fleet, `by_mirror()` removes the mirrored fleet's rows and priors | by design (model choice of 0.2.0); `by_mirror()` is the interface's way |
| loops `weights()` over fleets | `weights()` took one value per target at this SHA | #336 (draft 28, gaps 1-2), if not yet merged |

Nothing in C2 is inexpressible; the table edits above give the model exactly.

## 4. OSA and simulation (`04-osa-simulation.R`, `results/04-*`)

**OSA** (`opal_osa(fit, seed = 123)`, 20 s each) runs on both refits and writes SDNR and intervals per dataset (`results/04-osa-summary-<fit>.csv`, `04-osa-sdnr-<fit>.png`). Fixed-effect OSA uses the exact conditional CDFs; compositions are rounded to integers for the PIT (a message says so), and for F2 the message says fractional observation lambdas tempered the estimates.

| dataset group | F1_C2 | F2_AGESF |
|---|---|---|
| CPUE 1-4 SDNR | 0.77, 0.66, 0.75, 0.64 | 0.81, 0.65, 0.81, 0.64 |
| LF fleet 1 SDNR (n = 147) | 1.34 (1.20, 1.52) | 1.35 (1.21, 1.52) |
| LF fleet 14 SDNR (n = 14) | 1.22 (0.88, 1.96) | 1.22 (0.88, 1.97) |
| other LF fleets SDNR range | 0.92 to 1.05 | 0.92 to 1.06 (index LF 17, 18, 20: 1.06, 1.12, 1.09; fleet 19: 1.25) |
| residuals, mean / sd (CPUE) | 0.002 / 0.71 | 0.002 / 0.73 |
| residuals, mean / sd (LF, finite) | 0.013 / 0.98 | 0.015 / 0.99 |

The CPUE SDNRs below 1 (0.64 to 0.81) say the index is fitted more closely than its fixed variance implies; the fleet 1 compositions are the only ones clearly above 1. Of the 43,446 (F1) and 45,224 (F2) composition bins, 24,787 and 26,259 have a residual; the rest are bins with exhausted counts (17,545; 17,724) or the constrained final bin (1,114; 1,241). The `include` flag is TRUE for all of them: `issue-draft-osa-include-flag.md`.

**Simulation** is at the internal level, today's option: `opal_rtmb(fit)$simulate()` at the fitted estimates (seed 20261218) gives CPUE and length compositions; they replace the observations in the legacy data lists (`lf_obs_flat`, `lf_obs_ints`, `lf_obs_prop`, `lf_obs_data$obs`, `cpue_data$value`), which go through `opal_from_legacy()` -> `opal_setup()`, and the model is refitted from the stored start values as in step 2. The script checks that the setup's data carry the simulated compositions. There is no exported simulation function in this build; the stage 1a objects have none.

| fit | refit objective | max gradient | `opal_check()` | B0 relative error | terminal SSB relative error | terminal depletion (true, estimate) | max SSB relative error over the series | time |
|---|---|---|---|---|---|---|---|---|
| F1_C2 | 14696.19 | 1.2e-11 | converged | -8.0% | -3.4% | 0.307, 0.323 | 18.0% | 87 s |
| F2_AGESF | 15790.53 | 6.7e-12 | converged | +0.05% | +1.9% | 0.364, 0.371 | 12.5% | 81 s |

One data set per fit is a smoke test, not a performance estimate: the relative errors of one replicate say nothing about bias. Terminal values are element 256 (`n_year`, the last observed year) of `spawning_biomass_y` and `static_depletion_y`; both series have 257 elements, the last being a projection step (C2: depletion 0.307 in year 256, 0.329 in year 257).

## 5. Gaps and frictions

Gaps (invariant 12): none block these fits. The model-expression limits are in the table of step 3, with their stages. Seasons within a step are not used by either fit, so none are listed as out of scope.

Frictions met:

* **Selectivity slots set to the natural-unit limit** (F2, setup message): "16 selectivity slots of 'fleet_01', ... lie beyond the range their natural unit can express and were set to its limit; the legacy record keeps the exact values." The objective is identical, so the record works, but the table no longer holds the fitted values for those slots; a user who edits the table gets the limit. Related to #337 (natural-unit selectivity).
* **Order of `par_sel` between a verb-built and a legacy model differs** (step 3); outputs by engine position (#348).
* **`include` in the OSA residual table** (issue draft).
* **R 4.5 snapshot files** in this repository's `opal-export/` are unreadable under R 4.6 (documented in opal's NEWS). They are labelled snapshots; I did not change them.
* #347 (start messages, several composition samples per step, `years =`): not met by these fits; the first age class is age 0 neither in the stored fits nor in the round trip (handover finding 7 did not arise).
* The `opal_setup()` messages (non-finite start, catchability fixed or shared on the 0.2.0 engine) were not triggered by the legacy path.

## Reproducing

```bash
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
# opal upstream dev into OPAL_LIB (default /home/user/rlib320); OPAL_SRC is the opal clone (default /home/user/opal)
R_PROFILE_USER=/dev/null RENV_CONFIG_AUTOLOADER_ENABLED=FALSE R CMD INSTALL --no-docs --library=/home/user/rlib320 /home/user/opal
cd orchestration/opal-milestone-1/replication/io-yft/scripts
Rscript --no-init-file 01-legacy-round-trip.R
for f in F1_C2 F2_AGESF; do Rscript --no-init-file 02-refit.R $f; done   # fits go to WORK_DIR (default /home/user/work320)
Rscript --no-init-file 03-verb-built.R
for f in F1_C2 F2_AGESF; do Rscript --no-init-file 04-osa-simulation.R $f; done
Rscript --no-init-file 05-compare-refit.R
```

Total about 10 minutes on four cores (`OPAL_LIB` may need `R CMD INSTALL` run from outside the repository root so that `.Rprofile` does not start renv).
