# #320: swpo-alb (South Pacific albacore, MFCL model M3, region 1) through the stage 1a interface

## Final run (2026-12-24)

Date 2026-12-24. opal `dev` 59bd47ab, private library, R 4.6.2. The scripts in `scripts/` ran **unchanged**: no interface change since 12864ad3 broke one. The first run's tables are in `first-run/` subfolders; the new ones are at the old paths. By-name outputs: `../named-outputs.R` (tables `10-*`).

**Result: as in the first run.** No stored fit is in scope; the annual variant replicates exactly.

| Figure | First run | Final run |
|---|---|---|
| Annual legacy round trip | identical | identical |
| Setup refit objective | 5785.065 | the same |
| Verb build at legacy estimates, bias adjustments 0 / 1 | 5783.734 / 14340.40 | the same |
| Verb refit objective, B0, bounds | 5782.894, 388,457, 7 | the same |
| Estimates table | 35 selectivity rows | 106 rows, all quantities (#348); the 35 rows identical |
| OSA dataset names | `CPUE n`, `LF n` | fleet names |

One message of the first run no longer appears: "multinomial have large input sample sizes". `setup_composition_n` now applies `n_cap` and `var_adjust` first, so the sizes it judges are under 1000. Correct.

**By name** (verb build, bias adjustments 0): recruitment years align with MFCL's October model years (correlation 0.52 at lag 0, lower at other lags). Fleet names are right: the troll and troll-survey selectivities correlate with their own MFCL curves at 0.97 or more (`10-selectivity-vs-mfcl.csv`); the longline curves of this build differ in form from MFCL's, so they do not discriminate. `B0` has no standard error. The parameters at bounds are reported by name.

**Messages:** unit conversion and defaults, true. The build with adjustment 1 gets no bias-adjustment message (a shared initial deviation and `init_rec` lambda 0 make `opal_bias_adjust()` refuse, and setup is then silent by specification) although its recruitment deviations are adjusted; the 14340 above is what that costs. #379 should be checked against this model.

**Silent:** `LL_index` `l50` is estimated at 178 cm on a grid whose bin midpoints end at 129 cm (`../issue-draft-selectivity-messages.md`).

---

The first run (2026-12-18, opal 12864ad3) follows as it was written.

Worker report, 2026-12-18. Base: opal upstream `dev` 12864ad3 (0.2.3), private library; R 4.6.2.
Scripts in `scripts/` (`00`, `01`, `02`, `03a`, `03b`, `03d`, `03e`), tables in `tables/`, one figure in `figures/`.

## Summary

* **None of the 15 stored fits can go through the interface today.** (An earlier message of mine said 20; the five caches hold 15 fits.) 11 use `n_season = 4` (out of scope, user decision 2026-12-18), 4 use quarterly steps with annual recruitment (stage 7); the O1 family also stores fixed selectivity at age, which `opal_from_legacy()` refuses (stage 5). Each gap has one owner in section 2.
* **Optional annual M3 variant** (not a stored fit; labelled `O2-annual`): the sandbox's O2 rebuilt with `n_season = 1` (the year's catch removed at the start of the October-September year), 106 estimated parameters, objective 5785.065, maximum gradient 0.48, 10 parameters at bounds, `opal_check()` fails (as the sandbox's O2 does: widths on bounds).
  * Step 1, legacy round trip: exact. `params`/`map` identical, active vector identical, objective and gradient difference exactly 0 (data identical except the legacy-only key `max_age`).
  * Step 2, refit through `opal_setup()`: identical to the legacy-engine refit to the last digit, from the estimates and from a perturbed start (3.4-4.3 s each).
  * Step 3, verb-built configuration: at the legacy estimates its objective is 5783.734 against 5785.065 (-1.33, all in the compositions: the `lf_addtocomp` floor, section 5) **once its bias adjustments are set to 0**; with opal's default of 1 the legacy estimates give 14340 (section 5). Its own refit gives 5782.894.
  * Step 4: OSA runs (SDNR 0.87-1.08 except two series); one simulated data set refits (internal level).
* Friction met: none new. Section 6 lists the known #347/#348 material and one thing worth knowing for users (the bias-adjustment default).

## 1. Stored fits and what was checked

| Cache | Fits | Form | In the data file |
|---|---|---|---|
| `swpo-alb-opal-fits.rds` | O1, O1-mid | full opal objects, contract v6 (`check_opal_contract()` passes) | data, parameters, map |
| `swpo-alb-opal-sel-fits.rds`, `-age-sel-fits.rds`, `-hybrid-fits.rds` | 13 fits | sandbox fit lists (estimates and results; no data, which scripts 05, 08, 09 rebuild); opal_sha `02a0ad2`, i.e. contract v6 | estimates only |

No stored fit needed a refit for the contract. `tables/01-gap-table.csv` has the full list.

## 2. Gap table (all 15 stored fits; one owner each)

| Fit(s) | Gap | Owner |
|---|---|---|
| O1, O1-mid, O1i, O2, O2-split, O3, O3-SD2, O3-all, O4, O4-all, O4-fix (11) | seasons within a step (`n_season = 4`, annual ages): the configuration writes `n_season = 1` and has one catch pulse at the step start (handover finding 2) | out of scope (user decision 2026-12-18) |
| O1q, O2q, O4q, O4q-fix (4) | quarterly steps (`dt = 0.25`) with annual recruitment: `recruitment(deviations = "per_year")`; the stand-in (three of four deviations fixed at -5) gives a non-finite start (handover findings 2, 4) | stage 7 |
| O1, O1-mid, O1i, O1q | MFCL's selectivity at age fixed (`sel_fa_external`): `opal_from_legacy()` stops with "fixed selectivity at age (`sel_fa_external`) is not imported in this version" (checked on O1; O1i and O1q are the same model class) | stage 5 (selectivity forms and blocks) |
| O2-split | one fishery per season for fisheries 1-7 | out of scope with the seasons; no separate owner |

The `n_season = 4` rows are therefore *not run*; steps 1-4 are reported only for the annual variant. For the O1 family the only step with a result is the refusal above.

## 3. The annual variant (optional, not a stored fit)

`scripts/00-annual-legacy.R` runs the sandbox's converter with `n_season = 1` (`mfcl_to_opal()` needed two array-drop fixes for that; results for `n_season > 1` are unchanged, `shared/mfcl-to-opal/mfcl-convert.R`), builds O2 as `05-fit-opal-selectivity.r` does (own length-based double normal, MFCL's groups sharing, logistic index, initial population estimated, `init_rec` and prior lambdas 0) and fits it with the sandbox's `fit_model()`.

**Start.** From the sandbox's own start (MFCL-matched initial population, seeds fitted to MFCL's selectivity) the annual model runs to the `log_B0` upper bound: nine multistart fits end at 6700-7700, B0 up to 3.6e9 (exp 22), maximum gradient 1e7-1e8. Starting `opal_fit()` from `log_B0` 13.5 or 14.5 ends at the same bound (objective 7686-7701). The scale of this model is weakly determined (the handover review saw the same for the seasonal O1). The start used here is the handover review's verb-built fit (`03b`; same 106 estimated parameters in the same engine layout), evaluated on the sandbox's legacy data and refitted by `fit_model()`. That fit is the "legacy" reference below. At the verb fit's parameters the legacy data give 5848 and a small refit brings it to 5785.065.

| Quantity | Annual legacy (this variant) | Sandbox O2 (four seasons, stored) |
|---|---|---|
| Objective | 5785.065 | 5784.822 |
| Maximum gradient | 0.48 | 1.44 |
| At bounds | 10 (`par_sel[2, 6, 8, 9, 11, 12, 15, 17, 30, 31]`) | 16 |
| B0 | 391,136 | 378,382 |
| Spawning biomass, first / last | 948,406 / 213,646 | 557,252 / 209,550 |
| Depletion, last year | 0.546 | 0.431 |

The objectives agree; the first-year biomass and depletion do not (the handover review's reasons: the whole year's catch is removed before natural mortality, and the scale is weakly determined).

## 4. Steps 1, 2 and 4 on the annual variant

**Step 1** (`tables/01-legacy-roundtrip-annual.csv`): `opal_from_legacy(d, list(first_year = 1954, dt = 1, year_start_month = 10), parameters, map, bounds)`, `opal_setup()`, `opal_obj()`. Parameters, map and the active vector are identical, the objective (5785.065) and the gradient differ by exactly 0. Data are identical except that the legacy list has `max_age`, which the imported data do not. Setup messages are the known ones: several selectivity widths above the grid span (a descending width of 108.8 cm against 98 cm, and so on).

**Step 2** (`tables/02-refit-*.csv`, `02-trajectory-diffs-*.csv`): `opal_fit(newton_steps = 5)` through the setup route and through the legacy engine route, from the estimates and from a perturbed start (log B0 + 0.3, recruitment and initial deviations 0).

| Start | Route | Objective | Max gradient | B0 | Depletion, last | At bounds | Check |
|---|---|---|---|---|---|---|---|
| (reference) | legacy estimates | 5785.065 | 0.4805 | 391,136 | 0.5462 | 10 | fails |
| estimates | legacy refit = setup refit | 5785.065 | 0.4805 | 391,136 | 0.5462 | 10 | fails |
| perturbed | legacy refit = setup refit | 5785.065 | 0.4805 | 391,138 | 0.5462 | 9 | fails |

The two routes give the same result to the last digit (parameter difference 0, spawning biomass 0). Against the reference the parameters differ by at most 6.5e-5 (estimates start) and 9.5e-4 (perturbed start), spawning biomass by 7e-7 and 8e-6 relative. `opal_check()` fails exactly as for the sandbox's O2: selectivity parameters at bounds, Hessian not positive definite. The interface adds no new failure.

**Step 4** (`tables/02-osa.csv`, `figures/osa-sdnr.png`; OSA on the setup refit): runs, with the message that fractional multinomial counts are rounded for the PIT residuals. SDNR: CPUE 1 0.87, **CPUE 2 1.65**; length compositions 0.88-1.08 (LF 3, 4, 6-10, 12, 15) except **LF 11 1.64**; LF 13 and 14 have no residuals at all (100 and 2850 values excluded, n = 0; handover finding). Labels are `CPUE n` and `LF n`, n the position among the fleets (#348). One simulated data set (`obj$simulate()`, seed 11) put back with `opal_update(data = )` (internal level) refits to objective 5759.9 with B0 -5.5% and last-year depletion +6.7% (`tables/02-simulation.csv`).

## 5. Step 3: verb-built configuration

The handover review's build (`03a` runs the sandbox converter for the inputs, `03b` builds with `opal_data()`, `biology()`, `opal_config()`, `form()`, `vary()`, `parameter_values()` and `opal_setup()`; copies of its scripts with the library path made configurable). It reproduces the handover result on this machine: objective 5783.152 in 4 s, three setup messages.

**The legacy estimates do not carry over unchanged.** The verb build keeps opal's recruitment and initial-age bias adjustments at 1 (`recruitment_bias_adjustment`, `initial_bias_adjustment`); the sandbox's converter has none (0, as MFCL). That moves recruitment by exp(-sigma_R^2/2) and the legacy estimates then deplete the stock: objective 14340, penalty 8411 (`tables/03-verb-bias0-at-legacy-estimates.csv`). Setting both to 0 is one `parameter_values()` call each (`03d`); no gap.

| Verb build at the legacy estimates | Objective | CPUE | Compositions | Recruitment |
|---|---|---|---|---|
| bias adjustments 1 (as `03b`) | 14340.40 | 105.12 | 5777.01 | 46.52 |
| bias adjustments 0 | **5783.734** | -4.957 | 5741.649 | 46.524 |
| Legacy | 5785.065 | -4.957 | 5742.980 | 46.524 |

With the adjustments at 0 the index and recruitment terms agree to 1e-6 and the whole difference (-1.331) is in the compositions. **Source: `lf_addtocomp`, an opal unit dependence** (`scripts/03e-composition-floor.R`, `tables/03-composition-floor*.csv`, `03-composition-inputs-check.csv`). The two builds have identical observed counts, effective sample sizes, variance divisors and bin ranges, and their predicted proportions agree to 4e-8, but the tail bins differ by exactly a factor 1000 (7.6e-14 against 7.6e-11). opal adds `lf_addtocomp` (1e-8) to the predicted catch at length, in number units, *before* normalising (`R/likelihoods.R:213`), so the floor is relative to the units of the numbers: individuals in the legacy build, thousands in the verb build. Dividing the verb build's floor by 1000 gives 5785.065, the legacy objective, to the digit; multiplying the legacy floor by 1000 gives 5783.734, the verb value. It is neither a model choice nor an interface limit: the documentation says the constant is added to *proportions*, the code does not, and the objective depends on a units choice. The 1.33 is spread over 12 fleets (fleet 12, the troll fishery 1d, carries 0.69). Issue draft: `issue-draft-lf-addtocomp-units.md`.

Refit of the verb build with the adjustments at 0, default start, `newton_steps = 5` (`tables/03-verb-bias0-refit.csv`): objective 5782.894 (1.4 below the legacy 5785.065 through the same -1.3 offset), maximum gradient 0.067, 7 parameters at bounds, check fails. B0 388,457 against 391,136; spawning biomass differs by -6.8% to +1.4% over the years (median -2.4%), last-year depletion 0.554 against 0.546.

## 6. Gaps and frictions

* Gaps with a stage owner: see section 2.
* Known frictions met, nothing to fix here: #347 (a several-samples-per-step composition input stops setup; the annual build uses one sample per fleet and model year, dated January, as the handover review did; non-finite start messages), #348 (OSA labels in engine positions), the first age class cannot be age 0 (handover finding 7: M3's ages start at 1, so not met), `biology()` takes growth parameters, not lengths at age (a curve is fitted first), weights and fecundity multiplied by 1000 by hand (handover findings, class A/C).
* Worth recording for users, not a defect: the **bias adjustments default to 1** in the verb build and to 0 in the legacy converter, so a legacy fit's estimates are only reproduced after `parameter_values(..., init = 0)` on both bias tables, and `opal_from_legacy()` is the route that preserves the legacy choice.
* Sandbox change made for this job, as its own commit (a2e296a): `mfcl_to_opal()` (shared converter) dropped array dimensions at `n_season = 1`; two `matrix(..., n_season, ...)` wrappers fix it.
* One opal issue draft: `issue-draft-lf-addtocomp-units.md` (the composition floor depends on the units of the numbers).

## 7. Reproduce

With R at `/opt/renv46` (CLAUDE.md) and opal at 12864ad3 installed in `/home/user/rlib` (`OPAL_LIB`): `03a-verb-inputs.R`, `03b-verb-build.R`, `00-annual-legacy.R`, `01-legacy-roundtrip.R`, `02-refit-osa-sim.R`, `03d-verb-bias0.R`, `03e-composition-floor.R`, run from the repository root with `Rscript --no-init-file`; about 10 minutes in total, no Hessians. `cache/` (not committed) holds the intermediate objects.
