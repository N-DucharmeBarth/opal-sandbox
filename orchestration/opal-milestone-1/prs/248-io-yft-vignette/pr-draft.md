# #248 Indian Ocean yellowfin articles on the configuration interface (PR draft)

Closes #248 (milestone 1, stage 1a; DESIGN §2 principle 1, invariant 12).

## What

Two articles that build the simulated Indian Ocean yellowfin model with the stage 1a interface only.

* **`vignettes/io-yft-new-interface.qmd` (user article, the idiomatic build).**
  * *A first model from the defaults:* `opal_data(io_yft_obs)`, `biology()` and `opal_config()`, the tables and setup messages shown, `opal_setup()`, a fit and diagnostics, and composition weighting (Dirichlet-multinomial default against multinomial, `opal_data_weights()`, `weights()`). One documented call, `opal_fit(newton_steps = 5L)`, converges and passes `opal_check()`; nothing is tuned.
  * *A refined model, one verb at a time,* with comments in fishery terms (the SS3 setting each call matches and what the default would be): SS3's biology, composition weights, a catchability per quarter (`vary(..., by = by_seasons())`), dome-shaped selectivity by fishery (`form()`), `by_mirror()` for the troll fisheries, SS3's age-specific K (a direct table edit, stated as such), the recruitment bias ramp (`get_bias_adj_vector()`). It fits from the defaults in one call and passes `opal_check()`; its fit is compared with C2's.
  * What stage 1a does not run, with the stage that adds each, at the end; the setup message for `catch_method = "pope"` shown live.
* **`dev/vignettes/io-yft-matches-0.2.0.qmd` (developer article, the exact replication; opal's `dev/vignettes` convention, Rbuildignored, so neither the package build nor pkgdown renders it, and the user article links to its source on GitHub; render it with `quarto render dev/vignettes/io-yft-matches-0.2.0.qmd`).** The configuration of opal 0.2.0's fit C2 ("LEN" of `io_yft_data`) built with verbs and direct table edits (not `opal_from_legacy()`), `init_from()` with C2's stored estimates, and the objective compared with the 0.2.0 inputs' term by term.

Also: `inst/extdata/io_yft_new_interface_cache.rds` (stored fits; C2's estimates are read from the bundled `io_yft_multistart.rds`, so the generator needs no outside file) and `data-raw/generate-io-yft-new-interface-cache.R`; tests; `_pkgdown.yml` (the user article listed); one-paragraph pointers in `quickstart.qmd` and `io-yft-ss3-comparison.qmd`, both kept.

## Numbers

* **Code lines** (R chunks, comments and blanks excluded): the first version of the article had 189 in one article (672 lines in all); now 97 in the user article (53 in the refined section; 506 lines in all) and 139 in the developer article (399 lines).
* **Refined model, one `opal_fit(newton_steps = 5L)` call from the defaults:** 310 free parameters, passes `opal_check()`; objective 14125.02, B0 4,096,941, terminal depletion 0.301, likelihood terms `lp_cpue` -240.42, `lp_lf` 14041.29, `lp_rec` 136.08. Fit C2: B0 4,095,647, depletion 0.307, `lp_cpue` -240.26, `lp_lf` 14054.76, `lp_rec` 136.28. The models differ on purpose (default priors centred on the starting values, one prior for mirrored fisheries and for the index selectivity, four logistic fisheries, rebinned compositions, no per-quarter index scaling, 0.2.0's initial state and `add_to_comp`).
* **Replication (developer article):** the likelihood terms equal the 0.2.0 reference's term by term (absolute < 1e-8), and the objective plus the priors 0.2.0 puts on 20 unused `log_lf_tau` (45.4965, computed from the legacy priors) equals the reference to 4e-12. The reference is the 0.2.0 model with the fixed initial F of the three mirrored index fisheries (18-20) removed (7.4e-7 of the stored objective, computed from the stored objective). Priors count per row; `priors(..., version = "llcpue", lambda = 4)` reproduces 0.2.0's counting of the index selectivity prior once for each of its four mirrored fisheries (a 0.2.0 artefact; a new model leaves `lambda = 1`), so that C2's estimates stay the optimum. A refit stays at C2 (B0 4,095,647, depletion 0.307).

## Render time and CI

* Renders locally (Quarto, one core, fits cached): user article about 4 min (206-258 s across runs); the developer article, rendered by hand, about 1 min. pkgdown gains about 4 min.
* R-CMD-check builds with `--no-build-vignettes` and checks with `--ignore-vignettes`, so the user article costs only the pkgdown job and `render-rmarkdown.yaml` (which renders changed `vignettes/*.qmd` on push; on the fork it took 7 min 45 s for the first version).
* The developer article is not built by pkgdown or CI (checked: it renders from `dev/vignettes`, 55 s).
* The pkgdown article build and `dev/check-site-links.py` need network hosts that were blocked in the work environment; `check_pkgdown()` passes.

## Tests

* **Default tier** (`skip_on_cran()`): `test-io-yft-new-interface-part1.R` (the default preset sets up on `io_yft_obs` with the rebinning message; 308 free parameters; the first model's configuration is identical to the article's own chunks) and `-refined.R` (the article's `r-*` chunks build the refined model; 310 free parameters; the stored fit is its optimum, one RTMB tape). About 41 s together in the full suite (64 s in one standalone run; 41 s in the installed layout). The article's chunks are read from the source tree through `OPAL_SOURCE_ROOT`, so the tests run in CI's installed layout; a missing article or cache fails rather than skips where a source tree exists. The duplicate `io_yft_obs` build in `test-opal-setup.R` was removed (its assertions moved to part 1; the catalogue test lists `setup_bins_rebinned` under part 1).
* **Extended tier** (`OPAL_EXTENDED_TESTS=true`, set by the test-coverage workflow): the Dirichlet-multinomial and multinomial optima and fresh fits; a fresh refined fit; `test-io-yft-matches-0.2.0.R`, the replication identity (absolute 1e-8), refits and the unchanged-data build. All pass in both layouts: 26, 15 and 37 expectations in about 264-299 s, 105-110 s and 253-261 s. The replication identity is extended-only because with the 0.2.0 reference tape it costs about 60 s in the default tier.
* Full suite on an earlier head of this branch: 12047 passed, 0 failed. R CMD check with CI's arguments on the first reviewed head: 0 errors, 0 warnings, 2 NOTEs (also on dev). Mutation checks: dropping `by_seasons()` or the `var_adjust` loop in the refined model fails the default tier; `lambda = 4` to 1 and the `switch-multinomial` and `obs2` chunks fail the extended tier.

## Review items

Pre-PR review, a Gemini review (PR 332), a usability review and two fix checks were applied.

* **Applied:** the random-effects, catchability and stage-table rows rewritten from what setup runs and rejects (each verified by running it); the Dirichlet-multinomial described as the saturating form (SS3 CompError 2; the earlier "linear" wording was backwards); absolute 1e-8 identity against the reference with the mirrored-fishery initial F removed; `lambda = 4` documented as a 0.2.0 artefact; tests that cannot skip silently, evaluate the `switch-multinomial` chunk and keep the article's `obs2`; the generator reading LEN from the bundled `io_yft_multistart.rds`; 15 of 16 fisheries with compositions, the single off-grid 198 cm edge, fleet names in `opal_data_weights()`, the engine-warning sentence, links to the cross-model article.
* **Moved to the developer article with their text:** the relabelling, the index scaling and the three 0.2.0 artefacts (priors on unused `log_lf_tau`, mirrored initial F, `lambda = 4`).
* **Dropped:** a default-tier check of the stored multinomial fit (extended instead, for the time budget); the "interpolated biology" row of the stage table (that setting alone sets up); the generalised-size-bin `weights-tails` subsection (the verb-and-rows idea is shown on the multinomial switch; `tails` is one sentence).
* **Not done here:** the interface gaps in the usability review are tracked separately: per-fleet `var_adjust` in `weights()` and a single-call mirror (#336), selectivity parameters by name (#337), and the age-specific K, bias-ramp and `opal_data_weights()` items for stage 1b. The article writes the current idiom for each.

## NEWS entry (for the release-prep PR)

* New articles "Indian Ocean yellowfin tuna with the configuration interface" (`vignette("io-yft-new-interface")`), which builds a first model from the defaults and then a refined model one verb at a time, and "Reproducing opal 0.2.0's Indian Ocean yellowfin fit with the configuration interface" (`dev/vignettes/io-yft-matches-0.2.0.qmd`, a developer article), which reproduces fit C2 of `io_yft_data` term by term.
