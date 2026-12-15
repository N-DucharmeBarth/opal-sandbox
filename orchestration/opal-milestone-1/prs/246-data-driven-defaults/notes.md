# #246 data-driven defaults: worker notes

## Fix check of the Copilot round (2026-12-15): `tmp-246-copilot-fixes` @ fe60e81 (two commits on 3335003)

Report: `fix-check-copilot.md` on `claude/opal-milestone-1-246-fix-check` (79a5239).

* **S1:** when the grid has as many bins as age classes, the default fecundity (weight at length) is written at age, through the starting growth's length distribution at age. Only user vectors at length are refused, and the message names only them. Two tests: an all-at-age configuration builds with fecundity at age; a user vector at length is still refused, and the message does not name fecundity.
* **N1:** a test pins the per-recruit basis taken from `versions`: the same rows read at length give a different per-recruit output.
* **N2:** the spec §5.12 catchability unit cross-references §5.9's stage 1b migration.
* **N3:** the PR draft and NEWS say that B0's start and the growth SDs change for SD-linear variability and off-grid reference ages.
* **Replies:** C1's reply in `copilot-replies-289.md` is updated.
* **Verification:** the touched test files and `test-opal-legacy.R` all pass. The new tests fail on a544429.

## Copilot round, PR 289 (2026-12-15): fork branch `tmp-246-copilot-fixes` @ a544429 (one commit on 3335003)

* All nine comments (C1-C9) were valid and are fixed, each with a test that fails on 3335003. C6 is fixed by refusing legacy `opal_fit(data, obj, opt)` fits with a classed error, not by supporting them. Replies: `copilot-replies-289.md`.
* Review 5's nits are in the same commit: the stale dispersion-row comments in `R/config-parameters.R`, and a test of the non-finite guard (it passes on 3335003 too, because the guard already existed).
* D5 as narrowed by #285: CONFIG-SPEC §5.9 now says the catchability start stays centred in stage 1a and stage 1b converts it (PR 291). No code change.
* Full tests: 0 failures, 10551 pass. R CMD check: the same 2 NOTEs as dev; examples and tests OK.

## Rebase and fourth review round (2026-12-15): fork branch `tmp-246-rebase` @ 3335003

The branch is the four commits of `tmp-246-review-fixes` (c5fe40b..806f5c8) rebased onto upstream `dev` 11d5520 (#242 and #279 merged), plus one new commit. Review: `review-4.md` on `claude/opal-milestone-1-246-review4` (9f30eb1).

* **Rebase conflict resolutions:**
  * `R/opal-config.R`, roxygen: #246's `@param biology` text. For `@param preset`, #242's text in the first commit; from the second-review commit on, #246's per-preset text plus #242's sentence "[opal_from_legacy()] imports an opal 0.2.0 model with the legacy preset".
  * `R/opal-config.R`, end of `opal_config()`: #242's legacy origin loop, then `cfg <- structure(...)` and `.opal_config_defaults(cfg, biology)`.
  * `dev/CONFIG-SPEC.md`: #246's `verb_form_values` row followed by #242's `verb_phase_table` row.
  * `man/opal_config.Rd`: regenerated.
  * The three `test-opal-legacy.R` expectations (:226, :229, :449) were patched in the rebased second-review commit (8103051).
* **Rebased commits:** e541afc (was c5fe40b), 47fc199 (ba6b8ab), 8103051 (eab549b), c7771f1 (806f5c8).
* **New commit 3335003:**
  * **One-rule decision:** under the default preset every dispersion row, Dirichlet or Dirichlet-multinomial, is estimated with the prior, whether `opal_config()` or `weights()` writes it. Under the legacy preset it is fixed, with no prior. Roxygen and spec 5.10 and 6.2 updated.
  * **S1:** `weights()` writes only the rows it adds. An existing row is kept, so a `parameter_values()` estimate edit survives `weights()` with the same distribution. Tested for the DM with `n_cap` and for the Dirichlet with `lambda`.
  * **S2:** a fit with random effects gives a classed `weights_fit` error; so do non-finite terms.
  * **N1:** the objective check is tested by mocking the report.
  * **N2:** gone, since an existing row is no longer touched.
  * **N3:** the PR draft and NEWS now describe the per-preset `weights()` behaviour.
* **Tests that fail before the new commit:** the one-rule test, S1 and S2. The N1 test covers the existing guard and would fail without it.
* **Verification:** full tests on 3335003: 0 failures, 10528 pass (now with #242's suite), 4 skipped. R CMD check: the same 2 NOTEs as dev; examples and tests OK.

## Third review fix round (2026-12-15): `tmp-246-review-fixes` @ 806f5c8 (three commits on c5fe40b)

Review: `review-3.md` on `claude/opal-milestone-1-246-review3` (811deec).

* **S1:** the at-bound flag finds each dispersion element by its position in `opt$par` (the map's level k, then the k-th element of that name), because a single active element is named without `[k]`. The fake-fit test is replaced by real fits at an upper bound of -0.5: one active element `factor(c(1, NA))` gives TRUE, FALSE; a shared level `factor(c(1, 1))` gives TRUE, TRUE; two elements give TRUE, TRUE.
* **S2:** under the default preset, `weights(distribution = )` sets an existing dispersion row's `estimate` by the same rule as a new row (Dirichlet-multinomial estimated, Dirichlet fixed), keeping its value and prior (a prior the user removed stays removed). So multinomial -> dirichlet -> dirichlet_multinomial ends with theta estimated, and `opal_config()` -> dirichlet with theta fixed. Under the legacy preset, existing rows are unchanged. Roxygen and spec 6.2 updated.
* **N1:** `print()` of a column subset prints it plainly.
* **N2:** `opal_data_weights()` checks the weighted total against `fn(par)` and stops (`weights_fit`) on a relative difference above 1e-8.
* **N3:** `set.seed()` removed from `bio_data()` (it drew nothing).
* DQ1 and DQ2 are left to the orchestrator.
* The S1, S2 and N1 tests fail on eab549b. Full tests: 0 failures, 9598 pass. R CMD check: the same 2 NOTEs as dev; examples and tests OK.

## Second review fix round (2026-12-15): `tmp-246-review-fixes` @ eab549b (two commits on c5fe40b)

Review: `review-2.md` on `claude/opal-milestone-1-246-review2` (a290abc).

* **S1:** `opal_data_weights()` sums the seven weighted report terms (`lp_prior_w`, `lp_penalty_w`, `lp_rec_w`, `lp_init_rec_w`, `lp_cpue_w`, `lp_lf_w`, `lp_wf_w`) and has an `initial_recruitment` row. Tested with `init_rdev_a` and lambdas (rec 2, prior 0.5): `sum(nll)` equals the objective to 1e-10.
* **S2:** under the default preset, `weights()` writes the Dirichlet-multinomial's dispersion row estimated with the default prior, as `opal_config()` does; the multinomial-and-back round trip gives the same row except origin "user". The Dirichlet's row is fixed with the prior. Under the legacy preset both are fixed with no prior. Roxygen, spec 6.2 and 5.10 updated; `test-opal-verbs.R`'s expected row is now estimated.
* **N1:** the at-bound flag reads the fit's bounds of the active element (`log_lf_tau[k]`, through the map).
* **N2:** the Dirichlet's effective n is n theta + 1 (docs and code).
* **N3:** `@param preset` and the `weights()` roxygen are current.
* **N4:** only the samples the likelihood uses are counted (removal fleets and n = 0 excluded), with the integer n under the Dirichlet-multinomial (documented).
* Each fix has a test that fails on ba6b8ab.
* Full tests: 0 failures, 9593 pass. R CMD check: the same 2 NOTEs as dev; examples and tests OK.

## Review fix round (2026-12-15): fork branch `tmp-246-review-fixes` @ ba6b8ab (one commit on c5fe40b)

Review: `prs/246-data-driven-defaults/review.md` on `claude/opal-milestone-1-246-review` (818cd8b). The project lead's decisions came through the orchestrator. `246-data-driven-defaults` is unchanged (c5fe40b).

* **Decision 1, Dirichlet-multinomial by default (default preset).** `.opal_config_compositions()` (`R/config-defaults.R`) gives every composition row `"dirichlet_multinomial"` (0.2.0's linear form) and writes one dispersion row per fleet and type: `length_comp_theta`/`weight_comp_theta`, init 1, estimated, origin "default", and the default prior lognormal(1, 2), which is 0.2.0's normal(0, 2) on log theta (added to `.opal_default_prior_rules`). The rows go after the index observation rows. The message `config_default_likelihood` names `opal_data_weights()`. The legacy preset keeps the multinomial. `weights()` gives the dispersion rows it adds the same prior under the default preset; it leaves them fixed, as #244 does, because the decision named only the prior. Spec 5.9, 5.10 and 9.2 are updated.
* **Decision 2, `opal_data_weights(fit, cfg = NULL)`** (new file `R/opal-data-weights.R`, exported, in `_pkgdown.yml`). Per component and target it gives n_obs, the weighted nll and its share of the objective, the distribution, the input n and effective n (medians), theta with an at-bound flag, and the index SD. It returns a data frame (class `opal_data_weights`) with a print method. The shares sum to 1 because the objective is the sum of the weighted terms. It accepts the fitted `opal_obj` that `opal_fit()` returns. Error id `weights_fit`. Example on WCPO bigeye A, the defaults under DM:

```
 component          target   n_obs nll   share distribution          input_n
 index              index_1  268     119 0.1%  lognormal                    
 length_composition fleet_08 122   25200 23.1% dirichlet_multinomial  2210  
 length_composition fleet_09  88    9990 9.2%  dirichlet_multinomial   252  
 weight_composition fleet_02 112   73300 67.3% dirichlet_multinomial 19300  
 recruitment                   1     197 0.2%                               
 prior                         1     161 0.1%                               
 penalty                       1       0 0.0%                               
 effective_n theta theta_at_bound sd_log
                                  0.19  
  24.0        23.3                      
  27.2        29.3                      
 291.0       294.0                      
                                        
                                        
                                        
```

* **Decision 3:** the PR text keeps "Closes #246" and reports the DM acceptance below. WCPO bigeye B is reported as a genuine fit problem (harvest-penalty check), and io_yft B/C under the multinomial reference #288.
* **S1:** under the legacy preset, the rows `.opal_config_defaults()` writes as defaults now have origin "preset" (relabelled after the defaults, in `parameters` and `likelihood`). Rows set from the data keep "data", rows from `biology()` keep "user".
* **S1, merge with #242 (`242-legacy-preset` ae6861b):**
  * conflicts in `R/opal-config.R` (as before) and in one `dev/CONFIG-SPEC.md` row (keep #246's `verb_form_values` text and #242's new `verb_phase_table` row);
  * three expectations in #242's `test-opal-legacy.R` are intended changes for whichever PR lands second: :226 and :229 (origins "data") and :449 (`form()` starts from the compositions);
  * with this patch, `test-opal-legacy.R` passes on the merge (golden-opaka skipped as on CRAN):

```diff
diff --git a/tests/testthat/test-opal-legacy.R b/tests/testthat/test-opal-legacy.R
index 36dee6f..f3ac203 100644
--- a/tests/testthat/test-opal-legacy.R
+++ b/tests/testthat/test-opal-legacy.R
@@ -223,10 +223,13 @@ test_that("opal_config(preset = 'legacy') writes the import's structure", {
                                  NULL))
   expect_identical(pre$version_map, `row.names<-`(cfg$version_map[!is.na(cfg$version_map$target), ],
                                                   NULL))
-  expect_true(all(pre$parameters$origin == "preset"))
+  # Rows written as defaults are the preset's; values derived from the data
+  # (catchability, selectivity starts; #246) keep "data".
+  expect_true(all(pre$parameters$origin %in% c("preset", "data")))
+  expect_false(any(pre$parameters$origin == "default"))
   expect_true(all(pre$likelihood$origin == "preset"))
   def <- suppressMessages(suppressWarnings(opal_config(cfg$data, dt = 0.25)))
-  expect_true(all(def$parameters$origin == "default"))
+  expect_true(all(def$parameters$origin %in% c("default", "data")))
 })
 
 test_that("an index with seasonal catchability versions is written as separate indices (U1)", {
@@ -446,7 +449,11 @@ test_that("verbs keep the legacy record, and their edits reach the adapter", {
   expect_message(out <- .opal_adapter(edited), "Parameters changed",
                  class = "opal_setup_legacy_recomputed")
   expect_identical(out$data$sel_type_f[2], 2)
-  expect_identical(out$parameters$par_sel[2, ], c(0, 0, 0, 0, -9, -9))
+  # The double normal starts from the fleet's compositions (#246); slots 5-6 at -9.
+  p <- edited$parameters
+  expect_identical(out$parameters$par_sel[2, ],
+                   p$init[p$quantity == "selectivity_length" & p$version %in% fleets[2]])
+  expect_identical(out$parameters$par_sel[2, 5:6], c(-9, -9))
   m <- matrix(as.character(out$map$par_sel), length(fleets), 6)
   expect_false(anyNA(m[2, 1:4]))
   expect_true(all(is.na(m[2, 5:6])))
```

* **S2:** `form()` on growth applies the default priors only to the rows it creates. A kept row the user set to prior "none" stays "none".
* **S3:** when the catch rule cannot apply (no positive catch in the model years, or spawning output or biomass per recruit not positive), B0 keeps 1 with origin "default" and no prior. The new message `config_b0_not_derived` says why and how to set it.
* **N1, N2:** wording in spec 5.9, the roxygen and the `config_default_priors` message:
  * "0.2.0's prior types and SDs, centred on the starts (0.2.0 centres selectivity on 0)";
  * catchability bounds are scaled by the start under both presets.
* **N3, not applied, with the reason recorded in the code comment.** `opal_model()` calls `get_growth()` without `min_age`, so the engine's growth ages are 1, ..., n_age for every `min_age` (`R/model.R:118,130`). `.opal_growth_curve()` reproduces that exactly. Passing `min_age` through would part it from the engine. The review's "engine's 6.00" for Opakapaka is L1 at A1 = 0, not the engine's mean length of class 1.
* **N5:** these notes.
* **DQ4:** the multiple 20 and its calibration, and the unfished mean weight for catch in numbers (which errs high), are documented in the code, the roxygen and spec 5.9. The derived B0 message says "a multiple calibrated on the bundled models", plus a note when catch in numbers was weighed.
* **Tests:** each fix has a test in `test-config-biology.R` that fails on c5fe40b: S1, S2, S3, DM default and weights() prior, `opal_data_weights()`, and the no-biology rows (now with dispersion rows). Existing tests are updated for the DM default: `test-config-parameters.R`, and in `test-opal-verbs.R` the weights() tests start from the multinomial.
* **Verification on ba6b8ab:**
  * full tests: 0 failures, 9572 pass, 4 skipped, 32 warnings all from untouched tests;
  * R CMD check --no-manual: 2 NOTEs, both on dev too (`.renvignore`; `head`/`tail` in the existing composition-scheme code); examples and tests OK;
  * Rd pages rendered without warnings: `opal_data_weights`, `weights.opal_config`, `opal_config`, `opal_config_parameters`.

### Acceptance under the new default (DM), local merge with ae6861b

| model | run | start finite | passes | passes (KKT) | objective | max gr | max gr KKT | at bound | B0 | depl. end | lp_lf | lp_wf | s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| opakapaka | A: defaults | TRUE | TRUE | TRUE | 1782.22 | 1.3e-11 | 1.3e-11 | | 4119 | 0.773 | 1806.3 | 0 | 5 |
| opakapaka | B: + bundled selectivity forms | TRUE | TRUE | TRUE | 1755.75 | 1.6e-12 | 1.6e-12 | | 4197 | 0.717 | 1783.7 | 0 | 4 |
| io_yft | A: defaults | TRUE | TRUE | TRUE | 12379.86 | 1.4e-10 | 1.4e-10 | | 1.875e6 | 0.126 | 12223.5 | 0 | 103 |
| io_yft | B: + bundled selectivity forms | TRUE | TRUE | TRUE | 12181.72 | 2.1e-10 | 2.1e-10 | | 2.731e6 | 0.287 | 12012.9 | 0 | 78 |
| io_yft | C: B + seasonal catchability | TRUE | TRUE | TRUE | 12176.85 | 4.9e-10 | 4.9e-10 | | 2.793e6 | 0.292 | 12013.3 | 0 | 71 |
| WCPO bigeye (opal_baseline_data) | A: defaults | TRUE | TRUE | TRUE | 108968.28 | 2.9e-07 | 2.9e-07 | | 4.053e5 | 0.076 | 35171.3 | 73320.5 | 188 |
| WCPO bigeye (opal_baseline_data) | B: + bundled selectivity forms | TRUE | FALSE | FALSE | 105244.88 | 4.0 | 4.2e-10 | par_sel[38] par_sel[39] | 4.944e5 | 0.122 | 33209.3 | 71592.2 | 212 |

These are identical to the DM experiment (`dm-experiment.md`), where the DM rows were set by hand, so the default writes the same model. Opakapaka's start objective is 3392.43 in both. WCPO bigeye B is KKT-converged with a positive Hessian and a valid population, but fails the harvest-penalty check (0.41): catch is constrained in some step, a genuine fit problem of the bundled forms under these weights. Under the multinomial, io_yft B/C failed only on a selectivity width at its bound, which is #288's at-bounds case.

## Follow-ups (orchestrator records)

DQ1 (B0 per pool), DQ2 (per growth version with partitions) and DQ3 (slot count from the registry) are the review's design questions.

---

## First round (c5fe40b)

* Fork branch `246-data-driven-defaults`, head c5fe40b (one commit), base upstream `dev` 6e7878b.
* Touches: new `R/config-biology.R`, `R/config-defaults.R`, `tests/testthat/test-config-biology.R`, `man/biology.Rd`; edits to `R/opal-config.R` (the `biology` argument; one call at the end of `opal_config()`), `R/opal-verbs-form.R` (`.opal_form_defaults()`: selectivity, catchability, cessation and growth-SD starts, priors), message texts in `R/opal-verbs.R`, `R/opal-verbs-vary.R` and `R/opal-config-summary.R`, roxygen in `R/config-parameters.R`, `_pkgdown.yml` (adds `biology`), `dev/CONFIG-SPEC.md` (5.2, 5.5, 5.9, 6.1, 6.2 `form()`, 9.2, 9.3, 11), and existing tests.
* Not touched: `R/opal-legacy.R` (#242) and the 0.2.2 files (`R/opal-object.R`, `opal-fit.R`, `opal-lifecycle.R`, `opal-cache.R`); NEWS.md.
* Merge with #242 (`tmp-242-rebase` dd71442): conflicts only in `R/opal-config.R`. One is roxygen text for `preset` and `biology` (keep both). The other is two adjacent code blocks at the end of `opal_config()`: keep #242's legacy origin loop, then `cfg <- structure(...)` and `.opal_config_defaults(cfg, biology)`. `_pkgdown.yml` and `NAMESPACE` merge cleanly. `dev/CONFIG-SPEC.md` merged cleanly with `tmp-242-rebase` dd71442; against `242-legacy-preset` ae6861b one row conflicts (see the review fix round, S1).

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

## Rebase 2 onto upstream/dev aa6b48c (after PR 291 / #285)

Fork branch `tmp-246-rebase-2`, head 2168f30 (7 commits, fe60e81's rebased).

Conflicts and resolutions:
- R/opal-verbs.R `setting()` roxygen: #285's `config_format` sentence kept, plus #246's n_age wording ("e.g. `n_age` of a configuration built without [biology()]"); `verb_setting_read_only` remedy keeps #246's wording.
- man/setting.Rd: regenerated (a fixup into the first commit restores #285's config_format sentence); roxygenise leaves the tree clean.
- dev/CONFIG-SPEC.md: `setting()` and `verb_setting_read_only` rows merge #285's text with #246's n_age/remedy wording; §5.12 catchability row is #285's; §5.9's catchability paragraph now says the start stays centred through stage 1a and stage 1b converts it (cross-reference to §5.12, no duplicated sentences); the §5.9 bounds line names the centred unit of stage 1a.
- Semantic (no textual conflict): #285 added `version_map$month`; `.opal_config_add_versions()` (R/config-biology.R) now writes `month = NA`, folded into the first commit. It was the only #246 writer of version_map or outputs rows.

Verification: full suite 0 failed, 0 errors, 15 skipped, 10502 passed; R CMD check 0 errors, 0 warnings, 2 NOTEs (`.renvignore`; `tail` in upstream's R/composition-schemes.R), both already in upstream/dev.
