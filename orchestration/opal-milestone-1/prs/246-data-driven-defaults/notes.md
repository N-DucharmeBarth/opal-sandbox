# #246 data-driven defaults: worker notes

* Fork branch `246-data-driven-defaults`, head c5fe40b (one commit), base upstream `dev` 6e7878b.
* Touches: new `R/config-biology.R`, `R/config-defaults.R`, `tests/testthat/test-config-biology.R`, `man/biology.Rd`; edits to `R/opal-config.R` (the `biology` argument; one call at the end of `opal_config()`), `R/opal-verbs-form.R` (`.opal_form_defaults()`: selectivity, catchability, cessation and growth-SD starts, priors), message texts in `R/opal-verbs.R`, `R/opal-verbs-vary.R` and `R/opal-config-summary.R`, roxygen in `R/config-parameters.R`, `_pkgdown.yml` (adds `biology`), `dev/CONFIG-SPEC.md` (5.2, 5.5, 5.9, 6.1, 6.2 `form()`, 9.2, 9.3, 11), and existing tests.
* Not touched: `R/opal-legacy.R` (#242) and the 0.2.2 files (`R/opal-object.R`, `opal-fit.R`, `opal-lifecycle.R`, `opal-cache.R`); NEWS.md.
* Merge with #242 (`tmp-242-rebase` dd71442): conflicts only in `R/opal-config.R`. One is roxygen text for `preset` and `biology` (keep both). The other is two adjacent code blocks at the end of `opal_config()`: keep #242's legacy origin loop, then `cfg <- structure(...)` and `.opal_config_defaults(cfg, biology)`. `_pkgdown.yml` and `NAMESPACE` merge cleanly. `dev/CONFIG-SPEC.md` merged cleanly in my local merge.

## Verification

* Full tests (`testthat::test_local()`): 0 failures, 0 errors, 9529 expectations pass, 4 skipped (as dev: fresh-process, benchmark, self-test). The 32 warnings all come from untouched existing tests (prep-wf, likelihood schemes, portable fit).
* `R CMD check --no-manual` (R 4.6.2): 2 NOTEs, both on dev too (`.renvignore` hidden file; `head`/`tail` undeclared in the existing composition-scheme code); examples and tests OK.
* Reference pages rendered (Rd2HTML, no warnings): biology, opal_config, opal_config_parameters, form, setting. pkgdown's site build needs a vignette dependency missing here; CI's pkgdown job covers the site (`biology` added to `_pkgdown.yml`). No article uses the configuration interface.

## Decisions (early message; changes since)

* Q1: the acceptance fits ran on a local, unpushed merge of this branch with `tmp-242-rebase`, through `.opal_adapter()` and `opal_obj()`/`opal_fit()`. The branch does not touch `R/opal-legacy.R`.
* Q2: `biology()` returns an `opal_biology` holding the validated inputs; `opal_config(biology = )` writes the rows. The verb messages now point at `opal_config(biology = biology(...))`.
* Q3 (changed): catchability starts at the **geometric mean of the index**, still in today's centred unit, with 0.2.0's bounds (0.001-10) scaled by it. The io_yft acceptance showed that the centred unit is not scale-free for raw indices: io_yft's index is about 50,000, the centred prediction's geometric mean is 1, so q is about the index's level, and the 0.2.0 bound of 10 crashed the fit. When D5 makes the stored unit uncentred q, the start becomes `exp(mean log index - mean log predicted vulnerable biomass at the start)` (spec 5.9 says so).
* Q4: under preset "legacy", biology rows and data-derived starts are written, but no default priors.
* Q5: origins as proposed. Selectivity rows are "data" when started from compositions, else "default".
* Q6 (B0 multiple changed): unfished total biomass = **20** x the largest annual catch, not 10. Calibrated on the two bundled models whose reference fit passes: Opakapaka's fitted ratio is 18.6 and io_yft's 9.7. The multiple errs high because an underestimate crashes the start (10 crashed Opakapaka), while an overestimate only moves the start; the B0 prior (lognormal SD 1) is centred on it.
* Cessation start (M2): least squares on the relative differences at the age classes, weighted 100 at A1 and A2, with `t50` fitted on the log scale (its bound is 0). The fitted curve is within 0.2% of L1 and L2 at A1 and A2 in every case tried, and within a few percent at other ages (up to 10-16% at the youngest ages for steep von Bertalanffy curves).
* Growth curves must be positive at every age class (`config_biology`). Cessation needs A1 and A2 on age classes: Opakapaka's bundled A1 = 0 is not one when `min_age = dt`.

## Acceptance: bundled models from observations and biological inputs

Script: `/tmp` scratch, summarised below. Observations:
* Opakapaka and opal_baseline (WCPO bigeye with compositions): `opal_from_legacy()$data`.
* io_yft: `io_yft_obs`.
* Opakapaka's index `sd_log` is set to sqrt(se^2 + 0.1^2). Its bundled se are 1e-4 placeholders, and its observation error is the fixed `log_cpue_tau` 0.1.

Biological inputs come from the bundled lists in fishery terms: M at age (annual), L1, L2, k, A1, A2, CVs, maturity and fecundity (at age or length), length-weight, steepness, sigma_R and `n_age`. No start values were given. The forms are logistic for every fleet in A. B sets the bundled selectivity forms with `form()`, structure only. C is B plus `vary(catchability, by = by_seasons())`, io_yft C2's structure. All are fitted with `opal_fit(obj, newton_steps = 5)` plus up to three refinement passes, the quickstart's recipe. REF fits the bundled lists with the same recipe.

| model | run | start finite | passes | objective | max gr | max gr KKT | at bound | B0 | depl. end | depl. min | lp_cpue | lp_lf | lp_wf | lp_rec | lp_prior | s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| opakapaka | REF: bundled lists (quickstart) | TRUE | TRUE | 1832.41 | 9.0e-12 | 9.0e-12 | | 4499 | 0.682 | 0.335 | -111.7 | 1823.8 | 0 | 41.8 | 66.3 | 5 |
| opakapaka | A: defaults | TRUE | TRUE | 1839.63 | 2.4e-12 | 2.4e-12 | | 4062 | 0.864 | 0.353 | -103.0 | 1862.1 | 0 | 49.7 | 30.7 | 4 |
| opakapaka | B: A + bundled selectivity forms | TRUE | TRUE | 1778.93 | 2.3e-11 | 2.3e-11 | | 4212 | 0.720 | 0.360 | -111.7 | 1816.2 | 0 | 43.5 | 30.9 | 4 |
| opakapaka | A, cessation growth (cv) | TRUE | TRUE | 1801.89 | 5.0e-11 | 5.0e-11 | | 4229 | 0.812 | 0.359 | -105.4 | 1820.6 | 0 | 49.6 | 37.1 | 4 |
| opakapaka | A, cessation growth (sd) | TRUE | TRUE | 1810.64 | 2.6e-11 | 2.6e-11 | | 4301 | 0.806 | 0.362 | -105.8 | 1832.3 | 0 | 49.0 | 35.2 | 5 |
| io_yft | REF: bundled lists (C2) | TRUE | TRUE | 14406.58 | 1.4e-11 | 1.4e-11 | | 4.096e6 | 0.329 | 0.271 | -240.3 | 14054.8 | 0 | 136.3 | 444.4 | 96 |
| io_yft | A: defaults | TRUE | TRUE | 12240.72 | 5.4e-11 | 5.4e-11 | | 3.249e6 | 0.247 | 0.219 | -227.6 | 12169.5 | 0 | 131.0 | 167.8 | 95 |
| io_yft | B: A + bundled selectivity forms | TRUE | FALSE | 12002.37 | 4.5e-02 | 5.8e-09 | par_sel[44] | 6.929e6 | 0.460 | 0.451 | -225.3 | 11907.6 | 0 | 131.9 | 188.2 | 178 |
| io_yft | C: B + seasonal catchability | TRUE | FALSE | 11995.56 | 4.9e-02 | 1.5e-11 | par_sel[44] | 7.263e6 | 0.467 | 0.458 | -236.1 | 11907.4 | 0 | 132.2 | 192.1 | 180 |
| io_yft | A, cessation growth (sd) | TRUE | TRUE | 12110.05 | 8.5e-12 | 8.5e-12 | | 2.246e6 | 0.131 | 0.111 | -229.2 | 11964.4 | 0 | 135.0 | 239.8 | 108 |
| opal_baseline | REF: bundled lists (baseline map) | TRUE | FALSE | 1622411.97 | 1.4 | 4.8e-11 | log_B0 | 3.585e9 | 0.299 | 0.299 | 611.5 | 381424.7 | 1147212.1 | 717.8 | 92445.9 | 211 |
| opal_baseline | A: defaults | TRUE | FALSE | 691773.07 | 8.8e4 | 8.8e4 | rdev_y[266] | 6.529e5 | 1.877 | 0.008 | 2232.7 | 181046.9 | 507313.8 | 1014.1 | 165.6 | 359 |
| opal_baseline | B: A + bundled selectivity forms | TRUE | FALSE | 574967.46 | 1.2e2 | 6.4e-07 | 14 par_sel slots | 4.625e5 | 0.094 | 0.094 | 168.7 | 107113.2 | 465904.8 | 363.4 | 183.5 | 331 |
| opal_baseline | diagnostic: A, n_cap 50 | TRUE | FALSE | 18969.83 | 2.3e5 | 2.3e5 | | 2.682e5 | 0.027 | | 14.0 | 10887.8 | 7609.6 | | | 353 |
| opal_baseline | diagnostic: B, n_cap 50 | TRUE | FALSE | 16962.24 | 1.7 | 5.6e-09 | par_sel slots | 5.849e5 | 0.175 | | -94.1 | 9326.6 | 7372.8 | | | 243 |

Reading the table:
* **Finite objective and gradient at the start: every model and variant.**
* **Opakapaka:** every variant passes `opal_fit()`'s checks from the defaults, including cessation growth under `"cv"` and `"sd"` (M2). Defaults alone reach an objective within 7 of the bundled fit (1839.6 against 1832.4). The bundled fit's own priors differ (their lp_prior is 66 against 31), and its A1 = 0 and min_age = 0 against dt here. B0 is 4062 against 4499.
* **io_yft:** the defaults (A) and cessation growth pass. With C2's double-normal forms (B, and C with seasonal q), the fit converges by KKT (6e-9 and 2e-11) with one width slot of one fleet at its +-7 bound. `opal_check()` tests the raw gradient, so it does not pass. The bundled C2 fit has custom bounds and maps for those slots (the io-yft vignette's `age_bounds()`). The objectives are not comparable to C2's 14406.6: different priors, min_age, and C2's 20 fleets (four index fleets) against 17 here.
* **opal_baseline / wcpo_bet (WCPO bigeye):** the start is finite, but no variant passes, and neither does the bundled reference. With the baseline map, B0 goes to its upper bound (objective 1.6e6); the bundled `dev/vignettes/bet.qmd` workflow uses bespoke bounds and leaves the standard checks unrun. Both composition likelihoods are in the 1e5-5e5 range (large sample sizes). Capping effective n at 50 (a weighting choice, like MFCL's divisor) and using the bundled forms gives KKT convergence (5.6e-9), a positive Hessian and a valid population, with only selectivity slots at bounds. `wcpo_bet`'s bundled list has no compositions (they are in separate objects) and its bundled start is non-finite, so I used `opal_baseline_data`, the same model with compositions. A first run on `wcpo_bet`'s data (catch and index only) converged by gradient but failed the harvest-penalty check.
* The baseline needed the legacy weight-grid settings, written as rows: the #242 adapter maps weight compositions only through 0.2.0's two-stage grid. #243 replaces this.

## Open questions

1. **WCPO bigeye defaults (acceptance not met).** Should composition weighting get a data-driven default, such as an `n_cap`? The issue lists "likelihood weights and sample-size multipliers from defaults". The n_cap = 50 diagnostic converges by KKT, but choosing that value is a modelling decision, so I left #240's defaults (no cap) unchanged.
2. **Fit check at bounds.** `opal_check()` passes only on the raw gradient, so a converged fit with a selectivity slot at the registry bound (+-7) fails (io_yft B and C, baseline B). Should the default bounds of the double-normal width slots be wider, or should the check accept KKT convergence? The latter is `R/opal-lifecycle.R`, a 0.2.2 file.
3. **Index observation error.** Opakapaka's se placeholders: a converter or user who stores the real error in `index_extra_sd` needs `sd_log` set accordingly. Should `opal_from_legacy()` (#242) fold a fixed `log_cpue_tau` into `sd_log`? It does not now, and the round trip relies on that.
4. **Engine ambiguity:** `resolve_bio_vector()` treats a vector of length `n_age == n_len` as at age. A length-based biology vector on a grid with as many bins as age classes would be misread. Should setup (#243) check this?
5. **Priors on fixed rows** follow 0.2.0 (priors on fixed growth parameters add a constant). Composition dispersion rows written by `weights()` (#244) get no default prior; 0.2.0's `log_lf_tau` prior is normal(0, 2), which would be a follow-up in `weights()`.
6. **Form registry:** each form's defaults live in `.opal_selectivity_forms` (slots, estimated), `.opal_selectivity_start()` (data rule per form), `.opal_default_prior_rules` (priors by parameter), and the growth branch of `.opal_form_defaults()`, ready to move into the registry. New code assumes no fixed six slots except through `.opal_selectivity_forms`.
7. **Legacy preset under `opal_config()`:** starts are data-derived, with no priors. Spec 8.1 (#242) says the legacy preset's values come from `biology()` and #246's defaults, which is consistent.

## NEWS entry (for the release PR)

* `opal_config()` writes starting values derived from the data and, with the new `biology()`, the biological inputs of a new stock (#246). Each fleet's selectivity starts from its compositions and each index's catchability from its scale. With `biology()`, B0 starts from the catch, and the growth, natural mortality, maturity, length-weight and stock-recruitment rows are written. Under the default preset, B0, catchability, selectivity and growth get opal 0.2.0's priors centred on their starts. Messages list every default and its rule. Cessation growth now starts near the von Bertalanffy curve of the inputs, in `biology()` and in `form()`.
