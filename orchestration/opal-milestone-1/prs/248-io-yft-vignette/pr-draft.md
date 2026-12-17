# #248 Indian Ocean yellowfin article on the configuration interface (PR draft)

Closes #248 (milestone 1, stage 1a; DESIGN §2 principle 1, invariant 12).

## What

Two articles. `vignettes/io-yft-new-interface.qmd` (user article, documented in fishery terms) builds a first model from the defaults and then a refined, C2-like model one verb at a time, and compares its fit with C2's; `vignettes/io-yft-matches-0.2.0.qmd` (developer article) reproduces C2 term by term. The text below describes the replication (Part 2 of the first version) and the first model. The user article builds the simulated Indian Ocean yellowfin model with the stage 1a interface only:

* **Part 1, from the defaults:** `opal_data(io_yft_obs)`, `opal_config()` with `biology()`, the tables and setup messages shown, `opal_setup()`, a fit and diagnostics, composition weighting (Dirichlet-multinomial default against multinomial, `opal_data_weights()`, `weights()`). One documented call, `opal_fit(newton_steps = 5L)`, converges and passes `opal_check()`; no hand-tuning.
* **Part 2, matching fit C2 ("LEN") of `io_yft_data`:** the same data with verbs and direct table edits (not `opal_from_legacy()`), `init_from()` with C2's stored estimates, the objective compared with the 0.2.0 inputs' at those estimates.
* A table of what stage 1a does not run, with the stage that adds each; the setup message for `catch_method = "pope"` shown live.
* Wave-2 carry-overs: the last length bins relabelled in one visible line and a section with the data unchanged; `tails = "accumulate"` and why; observations at f = 0.
* Gap items U1 (`vary("catchability", "llcpue", by = by_seasons())`), A12 (per-quarter index scaling, one line), A16 (`get_bias_adj_vector()` with a logical).

Also: `inst/extdata/io_yft_new_interface_cache.rds` (stored fits and C2's estimates, read from the bundled `io_yft_multistart.rds`, so the generator is self-contained) with `data-raw/generate-io-yft-new-interface-cache.R`; `tests/testthat/test-io-yft-new-interface.R`; `_pkgdown.yml` (article listed); one-paragraph pointers in `quickstart.qmd` and `io-yft-ss3-comparison.qmd`, both kept.

## Result for the milestone's acceptance

* See "Acceptance: objective identity" below.
* A refit from C2's estimates stays at them (B0 4095646, terminal depletion 0.307).

## Acceptance: objective identity

Part 2's likelihood terms equal the 0.2.0 reference's term by term (absolute difference < 1e-8), and the objective plus the priors 0.2.0 puts on 20 unused `log_lf_tau` (45.4965, computed in the test from the legacy priors) equals the reference to 4e-12. The reference is the 0.2.0 model with the fixed initial F of the three mirrored index fisheries (18-20) removed (7.4e-7 of the stored objective, computed from the stored objective): the configuration has one index fleet. The 0.2.0 stored objective is therefore reproduced up to two computed 0.2.0 terms, not an interface limitation of the population or the likelihood. Priors count per row; `priors(..., version = "llcpue", lambda = 4)` reproduces 0.2.0's counting of the index selectivity prior once for each of its four mirrored fisheries (a 0.2.0 artefact; a new model of this stock leaves `lambda = 1`), so that C2's estimates stay the optimum.

## Render time and CI

Rendered locally with Quarto in 3 min 4 s (one core). R CMD check builds with `--no-build-vignettes` and checks with `--ignore-vignettes`, so the article costs only the pkgdown job (and `render-rmarkdown.yaml`, which renders changed `vignettes/*.qmd` on push). Fits are cached; the render runs the setup, objectives and one fit check.

## Findings for issue drafts (not fixed here)

1. `initial_state(initial_f = )` writes rows for the 16 fisheries only; `opal_setup()` then fails on the survey fleet.
2. `initial_state(deviations = TRUE)` writes `initial_bias_adjustment` rows that change the initial population against 0.2.0's inputs.
3. `init_from()` drops `log_init_F_f` silently when the configuration has no `initial_f` rows.

## NEWS entry (for the release-prep PR)

* New article "Indian Ocean yellowfin tuna with the configuration interface" (`vignette("io-yft-new-interface")`): the stage 1a interface from the defaults, and a configuration that reproduces fit C2 of `io_yft_data`.

## Test plan

* `test-io-yft-new-interface-part1.R`, `-part2.R` and `-multinomial.R` (under 60 s each, plus `-multinomial.R`; `skip_on_cran()`; they fail, not skip, when the article or cache is missing where a source tree exists): Part 2's configuration against the 0.2.0 reference at C2's estimates (absolute 1e-8); Part 1's stored estimates are the optimum of the article's model; every cached number the article prints is checked. The multinomial optimum, a fresh Part 1 fit, and the unchanged-data build with fresh refits run under `OPAL_EXTENDED_TESTS`. The duplicate `io_yft_obs` build in `test-opal-setup.R` was removed (its assertions moved to Part 1).
* Full suite (11900 passed, 0 failed), R CMD check with the CI arguments (0 errors, 0 warnings, 2 NOTEs present on dev), article render; `check_pkgdown()` passes. The pkgdown article build and `dev/check-site-links.py` need network hosts blocked here: CI.

## Review notes

The article describes `"dirichlet_multinomial"` as the saturating parameterisation (concentration theta times the predicted proportions, SS3 CompError 2), after a review found the earlier "linear" wording backwards; the reserved distribution name `"dirichlet_multinomial_saturating"` (opal-forms.R, config-defaults.R, CONFIG-SPEC) is a separate question for the maintainers.
